package io.github.cometom3.inventory

import android.app.Activity
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import java.io.IOException

/**
 * Persistable SAF folder used as the dedicated backup location.
 *
 * Preferred tree: Documents/Inventory/Sauvegardes on primary storage.
 * A tree on another volume or provider is kept as chosen and reported as
 * not on-device.
 */
internal object BackupFolderBridge {
    const val pickRequest = 39123
    private const val inventoryDir = "Inventory"
    private const val backupDir = "Sauvegardes"
    private const val externalAuthority = "com.android.externalstorage.documents"

    fun pickIntent(): Intent {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION,
            )
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            intent.putExtra(DocumentsContract.EXTRA_INITIAL_URI, documentsHint())
        }
        return intent
    }

    fun persistTree(activity: Activity, treeUri: Uri) {
        val flags =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        activity.contentResolver.takePersistableUriPermission(treeUri, flags)
    }

    fun persistDocument(resolver: ContentResolver, uri: Uri) {
        val flags =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        try {
            resolver.takePersistableUriPermission(uri, flags)
        } catch (_: SecurityException) {
            // Some providers grant access without a persistable URI.
        }
    }

    fun describe(resolver: ContentResolver, treeUri: Uri): Map<String, Any?> {
        val folder = resolveBackupFolder(resolver, treeUri)
        return mapOf(
            "uri" to treeUri.toString(),
            "folderUri" to folder.toString(),
            "label" to labelOf(treeUri, folder),
            "onDevice" to isOnDevice(treeUri),
            "accessible" to isAccessible(resolver, folder),
        )
    }

    fun describeStored(
        resolver: ContentResolver,
        treeUri: Uri,
        folderUri: Uri,
    ): Map<String, Any?> {
        val accessible = isAccessible(resolver, folderUri)
        return mapOf(
            "uri" to treeUri.toString(),
            "folderUri" to folderUri.toString(),
            "label" to labelOf(treeUri, folderUri),
            "onDevice" to isOnDevice(treeUri),
            "accessible" to accessible,
        )
    }

    fun listNames(resolver: ContentResolver, treeUri: Uri, folderUri: Uri): List<String> {
        val children = childrenUri(treeUri, folderUri)
        val names = mutableListOf<String>()
        resolver.query(
            children,
            arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { cursor ->
            val index = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
            if (index < 0) return@use
            while (cursor.moveToNext()) {
                val name = cursor.getString(index) ?: continue
                names.add(name)
            }
        }
        return names
    }

    fun createFile(
        resolver: ContentResolver,
        treeUri: Uri,
        folderUri: Uri,
        name: String,
        mimeType: String,
    ): Uri {
        val parent = documentUri(treeUri, folderUri)
        return DocumentsContract.createDocument(resolver, parent, mimeType, name)
            ?: throw IOException("Unable to create $name")
    }

    fun documentAvailable(resolver: ContentResolver, uri: Uri): Boolean {
        return try {
            resolver.openInputStream(uri)?.use { input ->
                input.read()
                true
            } ?: false
        } catch (_: Exception) {
            false
        }
    }

    fun openFolder(activity: Activity, folderUri: Uri): Boolean {
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(folderUri, DocumentsContract.Document.MIME_TYPE_DIR)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return try {
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun resolveBackupFolder(resolver: ContentResolver, treeUri: Uri): Uri {
        val treeId = DocumentsContract.getTreeDocumentId(treeUri)
        val treeDoc = DocumentsContract.buildDocumentUriUsingTree(treeUri, treeId)
        val name = displayName(resolver, treeDoc) ?: treeId.substringAfterLast(':')
        return when (name) {
            backupDir -> treeDoc
            inventoryDir -> ensureChild(resolver, treeUri, treeDoc, backupDir)
            else -> {
                val inventory = ensureChild(resolver, treeUri, treeDoc, inventoryDir)
                ensureChild(resolver, treeUri, inventory, backupDir)
            }
        }
    }

    private fun ensureChild(
        resolver: ContentResolver,
        treeUri: Uri,
        parent: Uri,
        name: String,
    ): Uri {
        findChild(resolver, treeUri, parent, name)?.let { return it }
        return DocumentsContract.createDocument(
            resolver,
            parent,
            DocumentsContract.Document.MIME_TYPE_DIR,
            name,
        ) ?: throw IOException("Unable to create $name")
    }

    private fun findChild(
        resolver: ContentResolver,
        treeUri: Uri,
        parent: Uri,
        name: String,
    ): Uri? {
        val parentId = documentId(parent)
        val children =
            DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentId)
        resolver.query(
            children,
            arrayOf(
                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            ),
            null,
            null,
            null,
        )?.use { cursor ->
            val idIndex = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
            val nameIndex =
                cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
            if (idIndex < 0 || nameIndex < 0) return@use
            while (cursor.moveToNext()) {
                if (cursor.getString(nameIndex) == name) {
                    return DocumentsContract.buildDocumentUriUsingTree(
                        treeUri,
                        cursor.getString(idIndex),
                    )
                }
            }
        }
        return null
    }

    private fun childrenUri(treeUri: Uri, folderUri: Uri): Uri {
        return DocumentsContract.buildChildDocumentsUriUsingTree(
            treeUri,
            documentId(folderUri),
        )
    }

    private fun documentUri(treeUri: Uri, folderUri: Uri): Uri {
        if (folderUri.toString().contains("/tree/")) return folderUri
        return DocumentsContract.buildDocumentUriUsingTree(treeUri, documentId(folderUri))
    }

    private fun documentId(uri: Uri): String {
        return if (uri.path?.contains("/tree/") == true) {
            try {
                DocumentsContract.getDocumentId(uri)
            } catch (_: Exception) {
                DocumentsContract.getTreeDocumentId(uri)
            }
        } else {
            DocumentsContract.getTreeDocumentId(uri)
        }
    }

    private fun displayName(resolver: ContentResolver, uri: Uri): String? {
        resolver.query(
            uri,
            arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val index = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
                if (index >= 0) return cursor.getString(index)
            }
        }
        return null
    }

    private fun isAccessible(resolver: ContentResolver, folderUri: Uri): Boolean {
        return try {
            resolver.query(
                folderUri,
                arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID),
                null,
                null,
                null,
            )?.use { it.moveToFirst() } ?: false
        } catch (_: Exception) {
            false
        }
    }

    private fun isOnDevice(treeUri: Uri): Boolean {
        if (treeUri.authority != externalAuthority) return false
        val id = try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (_: Exception) {
            return false
        }
        return id.startsWith("primary:")
    }

    private fun labelOf(treeUri: Uri, folderUri: Uri): String {
        val id = try {
            documentId(folderUri)
        } catch (_: Exception) {
            treeUri.toString()
        }
        val path = id.substringAfter(':', id).trim('/')
        return if (path.isEmpty()) id else path.replace(':', '/')
    }

    private fun documentsHint(): Uri {
        return DocumentsContract.buildDocumentUri(
            externalAuthority,
            "primary:Documents",
        )
    }
}
