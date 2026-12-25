import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class LocalBackupFileInfo {
  final String fileName;
  final String filePath;
  final DateTime modifiedAt;
  final int sizeBytes;

  const LocalBackupFileInfo({
    required this.fileName,
    required this.filePath,
    required this.modifiedAt,
    required this.sizeBytes,
  });
}

class LocalBackupSaveResult {
  final bool success;
  final bool cancelled;
  final LocalBackupFileInfo? archiveFile;
  final String? savedUri;
  final String? errorMessage;

  const LocalBackupSaveResult({
    required this.success,
    this.cancelled = false,
    this.archiveFile,
    this.savedUri,
    this.errorMessage,
  });
}

class LocalBackupService {
  final Future<Directory> Function()? baseDirProvider;

  LocalBackupService({this.baseDirProvider});

  Future<Directory> _getBackupDirectory() async {
    final baseDir = baseDirProvider != null
        ? await baseDirProvider!()
        : await getApplicationDocumentsDirectory();
    final backupDir = Directory('${baseDir.path}/HesabKetab_Backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  String _generateFileName([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final slug =
        '${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}_${dt.hour.toString().padLeft(2, '0')}${dt.minute.toString().padLeft(2, '0')}${dt.second.toString().padLeft(2, '0')}';
    return 'hesabketab_local_$slug.json';
  }

  /// Writes a backup JSON file into the app's local `HesabKetab_Backups` archive directory.
  Future<LocalBackupFileInfo> saveBackupToLocalArchive(String backupJson) async {
    final backupDir = await _getBackupDirectory();
    final fileName = _generateFileName();
    final file = File('${backupDir.path}/$fileName');
    await file.writeAsString(backupJson, flush: true);
    final stat = await file.stat();
    return LocalBackupFileInfo(
      fileName: fileName,
      filePath: file.path,
      modifiedAt: stat.modified,
      sizeBytes: stat.size,
    );
  }

  /// Saves a copy in the local archive and opens the OS native Save-As / SAF picker
  /// so the user can store the `.json` file anywhere on their phone (Downloads, Files, etc.).
  Future<LocalBackupSaveResult> saveBackupToDevice(
    String backupJson, {
    required String dialogTitle,
  }) async {
    try {
      final archiveInfo = await saveBackupToLocalArchive(backupJson);
      final bytes = Uint8List.fromList(utf8.encode(backupJson));
      final savedUri = await FilePicker.saveFile(
        dialogTitle: dialogTitle,
        fileName: archiveInfo.fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (savedUri == null) {
        return LocalBackupSaveResult(
          success: true,
          cancelled: true,
          archiveFile: archiveInfo,
        );
      }
      return LocalBackupSaveResult(
        success: true,
        cancelled: false,
        archiveFile: archiveInfo,
        savedUri: savedUri.toString(),
      );
    } catch (e) {
      return LocalBackupSaveResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Writes a temporary `.json` backup file and opens the OS share sheet without
  /// cluttering the permanent local archive with duplicate files.
  Future<LocalBackupFileInfo> shareBackupFile(
    String backupJson, {
    String? subject,
    String? text,
  }) async {
    final fileName = _generateFileName();
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/$fileName');
    await tempFile.writeAsString(backupJson, flush: true);
    final stat = await tempFile.stat();
    await Share.shareXFiles(
      [XFile(tempFile.path, mimeType: 'application/json', name: fileName)],
      subject: subject,
      text: text,
    );
    return LocalBackupFileInfo(
      fileName: fileName,
      filePath: tempFile.path,
      modifiedAt: stat.modified,
      sizeBytes: stat.size,
    );
  }

  /// Lists all `.json` backup files stored in the local `HesabKetab_Backups` directory, newest first.
  Future<List<LocalBackupFileInfo>> listLocalBackups() async {
    final backupDir = await _getBackupDirectory();
    if (!await backupDir.exists()) return [];
    final entries = await backupDir.list().toList();
    final items = <LocalBackupFileInfo>[];
    for (final entity in entries) {
      if (entity is File && entity.path.toLowerCase().endsWith('.json')) {
        final stat = await entity.stat();
        final name = entity.path.split(Platform.pathSeparator).last;
        items.add(LocalBackupFileInfo(
          fileName: name,
          filePath: entity.path,
          modifiedAt: stat.modified,
          sizeBytes: stat.size,
        ));
      }
    }
    items.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return items;
  }

  /// Deletes a locally archived backup file by path.
  Future<bool> deleteLocalBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
