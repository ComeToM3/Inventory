import 'dart:io';

import 'package:path/path.dart' as p;

/// Free space of the volume that holds [directory], in bytes.
/// Returns null when the platform measure cannot be read.
Future<int?> availableBytesOnVolume(String directory) async {
  try {
    if (Platform.isWindows) {
      final root = p.rootPrefix(p.absolute(directory));
      final drive = root.replaceAll(r'\', '').replaceAll(':', '');
      if (drive.isEmpty) return null;
      final result = await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        '(Get-PSDrive -Name $drive).Free',
      ]);
      if (result.exitCode != 0) return null;
      return int.tryParse(result.stdout.toString().trim());
    }
    final df = File('/system/bin/df').existsSync() ? '/system/bin/df' : 'df';
    final result = await Process.run(df, ['-Pk', directory]);
    if (result.exitCode != 0) return null;
    final lines = result.stdout
        .toString()
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length < 2) return null;
    final columns = lines.last.split(RegExp(r'\s+'));
    if (columns.length < 4) return null;
    final availableKib = int.tryParse(columns[3]);
    if (availableKib == null) return null;
    return availableKib * 1024;
  } on Exception {
    return null;
  }
}

/// Bytes required to write the safety copy beside the base, with a margin
/// for the temporary file. [baseBytes] is the size of the schema 25 file.
int schema26CopyBudget(int baseBytes) => baseBytes * 2 + 1024 * 1024;
