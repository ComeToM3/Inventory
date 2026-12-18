import 'dart:io';

/// Environment variable that promotes generated qualification annexes into
/// `docs/`. Any other value (or absence) keeps outputs under
/// `build/qualification/`, so routine runs never rewrite historical evidence.
const qualificationPromoteEnv = 'INVENTORY_PROMOTE_QUALIFICATION';

/// Returns the file a qualification test or tool should write for the annex
/// whose documentary location is [archivePath] (must start with `docs/`).
///
/// Default target: `build/qualification/<archivePath without docs/>`.
/// With `INVENTORY_PROMOTE_QUALIFICATION=1` the documentary path itself is
/// returned; promotion is then visible in `git status` and must be committed
/// by an authorised mandate.
File qualificationOutputFile(String archivePath) {
  final file = File(qualificationOutputPath(archivePath));
  file.parent.createSync(recursive: true);
  return file;
}

String qualificationOutputPath(String archivePath) {
  const prefix = 'docs/';
  if (!archivePath.startsWith(prefix)) {
    throw ArgumentError.value(archivePath, 'archivePath', 'must start with $prefix');
  }
  if (Platform.environment[qualificationPromoteEnv] == '1') return archivePath;
  return 'build/qualification/${archivePath.substring(prefix.length)}';
}
