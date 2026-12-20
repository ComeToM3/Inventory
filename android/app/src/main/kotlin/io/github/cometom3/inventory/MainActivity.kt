package io.github.cometom3.inventory

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.github.cometom3.inventory.reminders.ReminderActionReceiver
import io.github.cometom3.inventory.reminders.ReminderAlarmController
import io.github.cometom3.inventory.reminders.ReminderInterventionHandler
import io.github.cometom3.inventory.reminders.ReminderMethodChannel
import io.github.cometom3.inventory.reminders.ReminderPendingInterventions
import io.github.cometom3.inventory.reminders.ReminderPresentationOrchestrator
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException

class MainActivity : FlutterActivity() {
    private val launchChannelName = "io.github.cometom3.inventory/launch"
    private val channelName = "io.github.cometom3.inventory/documents"
    private val reminderEventsChannelName =
        "io.github.cometom3.inventory/reminder_events"
    private val createDocumentRequest = 39121
    private val openDocumentRequest = 39122
    private val pickBackupFolderRequest = BackupFolderBridge.pickRequest
    private var pendingPickerResult: MethodChannel.Result? = null
    private var pendingFolderPick = false
    private var reminderEvents: MethodChannel? = null
    private var pendingReminderId: String? = null
    private var flutterReady = false
    private var interventionReceiverRegistered = false

    private val interventionReceiver =
        object : BroadcastReceiver() {
            override fun onReceive(
                context: Context?,
                intent: Intent?,
            ) {
                if (intent?.action != ReminderInterventionHandler.ACTION_INTERVENTION_APPLIED) {
                    return
                }
                val kind = intent.getStringExtra(ReminderInterventionHandler.EXTRA_KIND)
                val reminderId =
                    intent.getStringExtra(ReminderInterventionHandler.EXTRA_REMINDER_ID)
                if (kind.isNullOrBlank() || reminderId.isNullOrBlank()) return
                reminderEvents?.invokeMethod(
                    "interventionApplied",
                    mapOf("kind" to kind, "reminderId" to reminderId),
                )
            }
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Window chrome for this launch. Android 12+ starting window uses the
        // theme persisted by setSplashScreenTheme on the previous session.
        setTheme(HarmonyLaunchCache.launchThemeRes(this))
        installSplashScreen()
        applyCachedLaunchChrome()
        persistSplashScreenTheme()
        super.onCreate(savedInstanceState)
        // Flutter applies NormalTheme after the engine starts; keep the window
        // on the mirrored harmony rather than the Minéral fallback.
        applyCachedLaunchChrome()
    }

    /**
     * Paints the Activity window with the mirrored harmony dominant before Flutter
     * draws — closes the gap after the system splash (V4-UX-03-C4).
     */
    private fun applyCachedLaunchChrome() {
        val raw = HarmonyLaunchCache.dominantColor(this)
        val dominant =
            if (HarmonyLaunchCache.isValidArgb(raw)) {
                raw
            } else {
                HarmonyLaunchCache.DEFAULT_DOMINANT
            }
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        val deepRaw = HarmonyLaunchCache.dominantDeepColor(this)
        val dominantDeep =
            if (HarmonyLaunchCache.isValidArgb(deepRaw)) {
                deepRaw
            } else {
                HarmonyLaunchCache.DEFAULT_DOMINANT_DEEP
            }
        window.statusBarColor = dominantDeep
        window.navigationBarColor = dominant
        // Keep the centered ScoopInventoryBox until Flutter paints; a solid
        // dominant fill would blank the mark between splash and first frame.
        window.setBackgroundDrawableResource(
            HarmonyLaunchCache.launchBackgroundRes(this),
        )
        WindowCompat.setDecorFitsSystemWindows(window, true)
        val controller = WindowInsetsControllerCompat(window, window.decorView)
        // Dominants are deep; keep light system icons for readability.
        controller.isAppearanceLightStatusBars = false
        controller.isAppearanceLightNavigationBars = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isNavigationBarContrastEnforced = false
            window.isStatusBarContrastEnforced = false
        }
    }

    /**
     * Android 12+ reads the starting-window theme before [onCreate]. Persisting
     * the mirrored [LaunchTheme] here makes the next cold start use it.
     * [android.window.SplashScreen.setSplashScreenTheme] does not restyle the
     * splash already on screen.
     */
    private fun persistSplashScreenTheme() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        splashScreen.setSplashScreenTheme(HarmonyLaunchCache.launchThemeRes(this))
    }

    override fun onStop() {
        persistSplashScreenTheme()
        super.onStop()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, launchChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "persistSplashTheme" -> {
                        persistSplashScreenTheme()
                        applyCachedLaunchChrome()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        ReminderMethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            activityProvider = { this },
        ).register()
        reminderEvents =
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                reminderEventsChannelName,
            ).also { channel ->
                channel.setMethodCallHandler { call, result ->
                    when (call.method) {
                        "consumePending" -> {
                            val id = pendingReminderId
                            pendingReminderId = null
                            result.success(id)
                        }
                        else -> result.notImplemented()
                    }
                }
            }
        registerInterventionReceiver()
        flutterReady = true
        captureReminderFromIntent(intent)?.let { emitReminderNavigation(it) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "createDocument" -> {
                        if (pendingPickerResult != null) {
                            result.error("BUSY", "A document picker is already open.", null)
                            return@setMethodCallHandler
                        }
                        val suggestedName = call.argument<String>("suggestedName")
                        val mimeType =
                            call.argument<String>("mimeType") ?: "application/octet-stream"
                        if (suggestedName.isNullOrBlank()) {
                            result.error("INVALID", "suggestedName is required.", null)
                            return@setMethodCallHandler
                        }
                        pendingPickerResult = result
                        val intent =
                            Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = mimeType
                                putExtra(Intent.EXTRA_TITLE, suggestedName)
                            }
                        startActivityForResult(intent, createDocumentRequest)
                    }

                    "openDocument" -> {
                        if (pendingPickerResult != null) {
                            result.error("BUSY", "A document picker is already open.", null)
                            return@setMethodCallHandler
                        }
                        val mimeTypes =
                            call.argument<List<String>>("mimeTypes")
                                ?: listOf("application/octet-stream", "*/*")
                        pendingPickerResult = result
                        val intent =
                            Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                                putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
                            }
                        startActivityForResult(intent, openDocumentRequest)
                    }

                    "writeDocument" -> {
                        val uriValue = call.argument<String>("uri")
                        val bytes = call.argument<ByteArray>("bytes")
                        if (uriValue.isNullOrBlank() || bytes == null) {
                            result.error("INVALID", "uri and bytes are required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriValue)
                            contentResolver.openOutputStream(uri, "wt").use { output ->
                                if (output == null) {
                                    result.error("WRITE_FAILED", "Unable to open output stream.", null)
                                    return@setMethodCallHandler
                                }
                                output.write(bytes)
                                output.flush()
                            }
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("WRITE_FAILED", error.message, null)
                        }
                    }

                    "writeDocumentFromPath" -> {
                        val uriValue = call.argument<String>("uri")
                        val path = call.argument<String>("path")
                        if (uriValue.isNullOrBlank() || path.isNullOrBlank()) {
                            result.error("INVALID", "uri and path are required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val source = File(path)
                            if (!source.isFile) {
                                result.error("WRITE_FAILED", "Source file missing.", null)
                                return@setMethodCallHandler
                            }
                            val uri = Uri.parse(uriValue)
                            contentResolver.openOutputStream(uri, "wt").use { output ->
                                if (output == null) {
                                    result.error("WRITE_FAILED", "Unable to open output stream.", null)
                                    return@setMethodCallHandler
                                }
                                FileInputStream(source).use { input ->
                                    val chunk = ByteArray(64 * 1024)
                                    while (true) {
                                        val read = input.read(chunk)
                                        if (read < 0) break
                                        output.write(chunk, 0, read)
                                    }
                                }
                                output.flush()
                            }
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("WRITE_FAILED", error.message, null)
                        }
                    }

                    "copyDocumentToPath" -> {
                        val uriValue = call.argument<String>("uri")
                        val path = call.argument<String>("path")
                        val maxBytes =
                            call.argument<Int>("maxBytes") ?: (512 * 1024 * 1024)
                        if (uriValue.isNullOrBlank() || path.isNullOrBlank()) {
                            result.error("INVALID", "uri and path are required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriValue)
                            val target = File(path)
                            target.parentFile?.mkdirs()
                            contentResolver.openInputStream(uri).use { input ->
                                if (input == null) {
                                    result.error("UNREADABLE", "Unable to open input stream.", null)
                                    return@setMethodCallHandler
                                }
                                FileOutputStream(target).use { output ->
                                    val chunk = ByteArray(64 * 1024)
                                    var total = 0L
                                    while (true) {
                                        val read = input.read(chunk)
                                        if (read < 0) break
                                        total += read
                                        if (total > maxBytes) {
                                            result.error(
                                                "TOO_LARGE",
                                                "Document exceeds size limit.",
                                                null,
                                            )
                                            return@setMethodCallHandler
                                        }
                                        output.write(chunk, 0, read)
                                    }
                                    output.flush()
                                }
                            }
                            result.success(target.absolutePath)
                        } catch (error: IOException) {
                            result.error("UNREADABLE", error.message, null)
                        } catch (error: Exception) {
                            result.error("UNREADABLE", error.message, null)
                        }
                    }

                    "readDocument" -> {
                        val uriValue = call.argument<String>("uri")
                        if (uriValue.isNullOrBlank()) {
                            result.error("INVALID", "uri is required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriValue)
                            contentResolver.openInputStream(uri).use { input ->
                                if (input == null) {
                                    result.error("UNREADABLE", "Unable to open input stream.", null)
                                    return@setMethodCallHandler
                                }
                                result.success(input.readBytes())
                            }
                        } catch (error: IOException) {
                            result.error("UNREADABLE", error.message, null)
                        } catch (error: Exception) {
                            result.error("UNREADABLE", error.message, null)
                        }
                    }

                    "readDocumentLimited" -> {
                        val uriValue = call.argument<String>("uri")
                        val maxBytes = call.argument<Int>("maxBytes") ?: (512 * 1024 * 1024)
                        if (uriValue.isNullOrBlank()) {
                            result.error("INVALID", "uri is required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = Uri.parse(uriValue)
                            contentResolver.openInputStream(uri).use { input ->
                                if (input == null) {
                                    result.error("UNREADABLE", "Unable to open input stream.", null)
                                    return@setMethodCallHandler
                                }
                                val buffer = ByteArrayOutputStream()
                                val chunk = ByteArray(8192)
                                var total = 0
                                while (true) {
                                    val read = input.read(chunk)
                                    if (read < 0) break
                                    total += read
                                    if (total > maxBytes) {
                                        result.error("TOO_LARGE", "Document exceeds size limit.", null)
                                        return@setMethodCallHandler
                                    }
                                    buffer.write(chunk, 0, read)
                                }
                                result.success(buffer.toByteArray())
                            }
                        } catch (error: IOException) {
                            result.error("UNREADABLE", error.message, null)
                        } catch (error: Exception) {
                            result.error("UNREADABLE", error.message, null)
                        }
                    }

                    "pickBackupFolder" -> {
                        if (pendingPickerResult != null) {
                            result.error("BUSY", "A document picker is already open.", null)
                            return@setMethodCallHandler
                        }
                        pendingPickerResult = result
                        pendingFolderPick = true
                        startActivityForResult(
                            BackupFolderBridge.pickIntent(),
                            pickBackupFolderRequest,
                        )
                    }

                    "describeBackupFolder" -> {
                        val tree = call.argument<String>("uri")
                        val folder = call.argument<String>("folderUri")
                        if (tree.isNullOrBlank()) {
                            result.error("INVALID", "uri is required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val treeUri = Uri.parse(tree)
                            val described =
                                if (folder.isNullOrBlank()) {
                                    BackupFolderBridge.describe(contentResolver, treeUri)
                                } else {
                                    BackupFolderBridge.describeStored(
                                        contentResolver,
                                        treeUri,
                                        Uri.parse(folder),
                                    )
                                }
                            result.success(described)
                        } catch (error: Exception) {
                            result.error("UNREADABLE", error.message, null)
                        }
                    }

                    "listBackupFolder" -> {
                        val tree = call.argument<String>("uri")
                        val folder = call.argument<String>("folderUri")
                        if (tree.isNullOrBlank() || folder.isNullOrBlank()) {
                            result.error("INVALID", "uri and folderUri are required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            result.success(
                                BackupFolderBridge.listNames(
                                    contentResolver,
                                    Uri.parse(tree),
                                    Uri.parse(folder),
                                ),
                            )
                        } catch (error: Exception) {
                            result.error("UNREADABLE", error.message, null)
                        }
                    }

                    "createBackupInFolder" -> {
                        val tree = call.argument<String>("uri")
                        val folder = call.argument<String>("folderUri")
                        val name = call.argument<String>("name")
                        val mimeType =
                            call.argument<String>("mimeType") ?: "application/octet-stream"
                        if (tree.isNullOrBlank() || folder.isNullOrBlank() || name.isNullOrBlank()) {
                            result.error("INVALID", "uri, folderUri and name are required.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val created =
                                BackupFolderBridge.createFile(
                                    contentResolver,
                                    Uri.parse(tree),
                                    Uri.parse(folder),
                                    name,
                                    mimeType,
                                )
                            BackupFolderBridge.persistDocument(contentResolver, created)
                            result.success(created.toString())
                        } catch (error: Exception) {
                            result.error("WRITE_FAILED", error.message, null)
                        }
                    }

                    "documentAvailable" -> {
                        val uriValue = call.argument<String>("uri")
                        if (uriValue.isNullOrBlank()) {
                            result.error("INVALID", "uri is required.", null)
                            return@setMethodCallHandler
                        }
                        result.success(
                            BackupFolderBridge.documentAvailable(
                                contentResolver,
                                Uri.parse(uriValue),
                            ),
                        )
                    }

                    "openBackupFolder" -> {
                        val folder = call.argument<String>("folderUri")
                        if (folder.isNullOrBlank()) {
                            result.error("INVALID", "folderUri is required.", null)
                            return@setMethodCallHandler
                        }
                        result.success(
                            BackupFolderBridge.openFolder(this, Uri.parse(folder)),
                        )
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureReminderFromIntent(intent)?.let { emitReminderNavigation(it) }
    }

    override fun onResume() {
        super.onResume()
        // Cloche covers attention inside Inventory — hide cross-app banner.
        ReminderPresentationOrchestrator.onInventoryForegroundChanged(this, foreground = true)
    }

    override fun onPause() {
        // Leaving Inventory: restore floating banner if attention remains.
        ReminderPresentationOrchestrator.onInventoryForegroundChanged(this, foreground = false)
        super.onPause()
    }

    override fun onDestroy() {
        if (interventionReceiverRegistered) {
            unregisterReceiver(interventionReceiver)
            interventionReceiverRegistered = false
        }
        super.onDestroy()
    }

    private fun registerInterventionReceiver() {
        if (interventionReceiverRegistered) return
        val filter = IntentFilter(ReminderInterventionHandler.ACTION_INTERVENTION_APPLIED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(interventionReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(interventionReceiver, filter)
        }
        interventionReceiverRegistered = true
    }

    private fun captureReminderFromIntent(intent: Intent?): String? {
        val id = intent?.getStringExtra("reminder_id")?.takeIf { it.isNotBlank() } ?: return null
        if (intent.getStringExtra(ReminderAlarmController.EXTRA_REMINDER_ACTION) ==
            ReminderPendingInterventions.Entry.KIND_CONSULT
        ) {
            // Consumed once: a re-delivered intent must not re-apply Consulter.
            intent.removeExtra(ReminderAlarmController.EXTRA_REMINDER_ACTION)
            val occurrence =
                intent.getLongExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, -1L)
                    .takeIf { it > 0L }
            ReminderInterventionHandler.onConsultOpened(this, id, occurrence)
        }
        if (ReminderAlarmController.isNonMetierReminderId(id)) return null
        pendingReminderId = id
        return id
    }

    private fun emitReminderNavigation(reminderId: String) {
        if (!flutterReady) return
        reminderEvents?.invokeMethod(
            "openedFromNotification",
            mapOf("reminderId" to reminderId),
        )
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != createDocumentRequest &&
            requestCode != openDocumentRequest &&
            requestCode != pickBackupFolderRequest
        ) {
            return
        }
        val pending = pendingPickerResult
        val folderPick = pendingFolderPick
        pendingPickerResult = null
        pendingFolderPick = false
        if (pending == null) return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending.success(null)
            return
        }
        if (folderPick || requestCode == pickBackupFolderRequest) {
            try {
                BackupFolderBridge.persistTree(this, uri)
                pending.success(BackupFolderBridge.describe(contentResolver, uri))
            } catch (error: Exception) {
                pending.error("UNREADABLE", error.message, null)
            }
            return
        }
        BackupFolderBridge.persistDocument(contentResolver, uri)
        pending.success(uri.toString())
    }
}
