import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/crypto_utils.dart';

enum GoogleDriveBackupFrequency {
  off,
  daily,
  weekly,
  monthly,
}

extension GoogleDriveBackupFrequencyExt on GoogleDriveBackupFrequency {
  String get id {
    switch (this) {
      case GoogleDriveBackupFrequency.off:
        return 'off';
      case GoogleDriveBackupFrequency.daily:
        return 'daily';
      case GoogleDriveBackupFrequency.weekly:
        return 'weekly';
      case GoogleDriveBackupFrequency.monthly:
        return 'monthly';
    }
  }

  String get labelFa {
    switch (this) {
      case GoogleDriveBackupFrequency.off:
        return 'غیرفعال';
      case GoogleDriveBackupFrequency.daily:
        return 'روزانه';
      case GoogleDriveBackupFrequency.weekly:
        return 'هفتگی';
      case GoogleDriveBackupFrequency.monthly:
        return 'ماهانه';
    }
  }

  String label([String lang = 'fa']) {
    if (lang == 'en') {
      switch (this) {
        case GoogleDriveBackupFrequency.off:
          return 'Off';
        case GoogleDriveBackupFrequency.daily:
          return 'Daily';
        case GoogleDriveBackupFrequency.weekly:
          return 'Weekly';
        case GoogleDriveBackupFrequency.monthly:
          return 'Monthly';
      }
    }
    return labelFa;
  }

  Duration? get interval {
    switch (this) {
      case GoogleDriveBackupFrequency.off:
        return null;
      case GoogleDriveBackupFrequency.daily:
        return const Duration(days: 1);
      case GoogleDriveBackupFrequency.weekly:
        return const Duration(days: 7);
      case GoogleDriveBackupFrequency.monthly:
        return const Duration(days: 30);
    }
  }

  static GoogleDriveBackupFrequency fromString(String? val) {
    switch (val) {
      case 'daily':
        return GoogleDriveBackupFrequency.daily;
      case 'weekly':
        return GoogleDriveBackupFrequency.weekly;
      case 'monthly':
        return GoogleDriveBackupFrequency.monthly;
      default:
        return GoogleDriveBackupFrequency.off;
    }
  }
}

class GoogleDriveBackupResult {
  final bool success;
  final String? message;
  final String? fileName;
  final String? filePath;
  final String? checksum;
  final DateTime? timestamp;
  final int? fileSizeBytes;
  final bool directDriveUploaded;

  GoogleDriveBackupResult({
    required this.success,
    this.message,
    this.fileName,
    this.filePath,
    this.checksum,
    this.timestamp,
    this.fileSizeBytes,
    this.directDriveUploaded = false,
  });
}

class GoogleDriveRestoreResult {
  final bool success;
  final String? message;
  final String? fileName;
  final String? payload;
  final Map<String, dynamic>? previewStats;

  GoogleDriveRestoreResult({
    required this.success,
    this.message,
    this.fileName,
    this.payload,
    this.previewStats,
  });
}

class GoogleDriveService {
  static const String _prefKeyFrequency = 'gdrive_backup_frequency';
  static const String _prefKeyLastBackup = 'gdrive_last_backup_time';
  static const String _prefKeyLastChecksum = 'gdrive_last_checksum';
  static const String _prefKeyLastFileName = 'gdrive_last_filename';
  static const String _prefKeyAccountEmail = 'gdrive_account_email';
  static const String _prefKeyDriveBackups = 'gdrive_stored_backups_list';
  static const String _prefKeyLatestBackupPayload = 'gdrive_latest_backup_payload';
  static const String _prefKeyApiToken = 'gdrive_api_access_token';

  final SharedPreferences _prefs;
  final http.Client _httpClient;
  final Future<Directory> Function()? baseDirProvider;
  final Future<Directory> Function()? tempDirProvider;
  final Future<void> Function(List<XFile> files, {String? subject, String? text})? shareHandler;

  GoogleDriveService(
    this._prefs, {
    http.Client? httpClient,
    this.baseDirProvider,
    this.tempDirProvider,
    this.shareHandler,
  }) : _httpClient = httpClient ?? http.Client();

  GoogleDriveBackupFrequency get frequency {
    final raw = _prefs.getString(_prefKeyFrequency);
    return GoogleDriveBackupFrequencyExt.fromString(raw);
  }

  Future<void> setFrequency(GoogleDriveBackupFrequency freq) async {
    await _prefs.setString(_prefKeyFrequency, freq.id);
  }

  DateTime? get lastBackupDate {
    final raw = _prefs.getString(_prefKeyLastBackup);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  String? get lastChecksum => _prefs.getString(_prefKeyLastChecksum);
  String? get lastFileName => _prefs.getString(_prefKeyLastFileName);
  String? get linkedAccountEmail => _prefs.getString(_prefKeyAccountEmail);
  bool get isLinked => (linkedAccountEmail != null && linkedAccountEmail!.isNotEmpty);

  String? get apiAccessToken => _prefs.getString(_prefKeyApiToken);
  Future<void> setApiAccessToken(String? token) async {
    if (token == null || token.trim().isEmpty) {
      await _prefs.remove(_prefKeyApiToken);
    } else {
      await _prefs.setString(_prefKeyApiToken, token.trim());
    }
  }

  Future<void> linkGoogleAccount(String email) async {
    await _prefs.setString(_prefKeyAccountEmail, email.trim());
  }

  Future<void> disconnectGoogleAccount() async {
    await _prefs.remove(_prefKeyAccountEmail);
    await _prefs.remove(_prefKeyApiToken);
    await setFrequency(GoogleDriveBackupFrequency.off);
  }

  /// Checks if scheduled backup is overdue based on configured frequency
  bool isBackupDue() {
    final freq = frequency;
    if (freq == GoogleDriveBackupFrequency.off) return false;
    final last = lastBackupDate;
    if (last == null) return true;

    final duration = freq.interval;
    if (duration == null) return false;

    return DateTime.now().difference(last) >= duration;
  }

  /// Normalizes either raw app JSON or a `StorageService.exportBackup()` envelope
  /// into `(rawDataJson, rawSettings)` so we never double-wrap `data`.
  ({String rawData, dynamic settings}) _unwrapAppData(String appDataJson) {
    try {
      final decoded = json.decode(appDataJson);
      if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
        final inner = decoded['data'];
        final rawData = inner is String ? inner : json.encode(inner);
        return (rawData: rawData, settings: decoded['settings']);
      }
    } catch (_) {}
    return (rawData: appDataJson, settings: null);
  }

  /// Exports backup to both persistent app documents directory and temporary directory,
  /// saves metadata & snapshot locally, uploads to Google Drive REST API if token available,
  /// and opens native share sheet only when direct API upload was not performed (or requested).
  Future<GoogleDriveBackupResult> uploadBackupAndShare({
    required String appDataJson,
    String? accountEmail,
    bool shareIfDirectUploaded = false,
    bool openShareSheet = true,
  }) async {
    try {
      final token = apiAccessToken;
      final hasAccount = isLinked ||
          (accountEmail != null && accountEmail.trim().isNotEmpty) ||
          (token != null && token.isNotEmpty);
      if (!hasAccount) {
        return GoogleDriveBackupResult(
          success: false,
          message: 'حساب گوگل درایو متصل نیست.',
        );
      }

      final now = DateTime.now();
      final unwrapped = _unwrapAppData(appDataJson);
      final rawDataJson = unwrapped.rawData;
      final checksum = CryptoUtils.calculateChecksum(rawDataJson);
      final dateSlug = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final fileName = 'hesabketab_backup_$dateSlug.json';

      final package = <String, dynamic>{
        'app': 'HesabKetab',
        'version': '1.0.0',
        'timestamp': now.toIso8601String(),
        'checksum': checksum,
        'cloudProvider': 'GoogleDrive',
        'account': accountEmail ?? linkedAccountEmail ?? 'Google Account',
        'destination': 'Google Drive / HesabKetab_Backups',
        'data': rawDataJson,
        if (unwrapped.settings != null) 'settings': unwrapped.settings,
      };

      final packageString = const JsonEncoder.withIndent('  ').convert(package);
      final byteLength = utf8.encode(packageString).length;

      // 1. Write file to persistent app documents directory
      final docsDir = baseDirProvider != null
          ? await baseDirProvider!()
          : await getApplicationDocumentsDirectory();
      final backupDir = Directory('${docsDir.path}/HesabKetab_Backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      var persistentFile = File('${backupDir.path}/$fileName');
      var finalFileName = fileName;
      if (await persistentFile.exists()) {
        finalFileName = 'hesabketab_backup_${dateSlug}_${now.millisecond.toString().padLeft(3, '0')}.json';
        persistentFile = File('${backupDir.path}/$finalFileName');
      }
      await persistentFile.writeAsString(packageString, flush: true);

      // 2. Also write file to temporary directory for share provider
      final tempDir = tempDirProvider != null
          ? await tempDirProvider!()
          : await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$finalFileName');
      await tempFile.writeAsString(packageString, flush: true);

      // 3. Save metadata and payload snapshot in SharedPreferences
      await _prefs.setString(_prefKeyLastBackup, now.toIso8601String());
      await _prefs.setString(_prefKeyLastChecksum, checksum);
      await _prefs.setString(_prefKeyLastFileName, finalFileName);
      await _prefs.setString(_prefKeyLatestBackupPayload, packageString);

      // 4. Update backup history
      List<String> backupHistory = _prefs.getStringList(_prefKeyDriveBackups) ?? [];
      final backupRecord = json.encode({
        'fileName': finalFileName,
        'filePath': persistentFile.path,
        'timestamp': now.toIso8601String(),
        'checksum': checksum,
        'sizeBytes': byteLength,
        'account': linkedAccountEmail ?? 'Google Drive',
      });
      backupHistory.insert(0, backupRecord);
      if (backupHistory.length > 30) {
        backupHistory = backupHistory.sublist(0, 30);
      }
      await _prefs.setStringList(_prefKeyDriveBackups, backupHistory);

      // 5. If Google Drive REST API access token is present, upload silently to Drive
      bool directUploaded = false;
      bool unauthorized = false;
      if (token != null && token.isNotEmpty) {
        final apiResult = await uploadDirectToDriveApi(
          accessToken: token,
          fileName: finalFileName,
          packageJson: packageString,
        );
        directUploaded = apiResult['success'] == true;
        unauthorized = apiResult['unauthorized'] == true;
      }

      // 6. Trigger native share sheet only if not directly uploaded (or explicitly requested)
      if (openShareSheet && (!directUploaded || shareIfDirectUploaded)) {
        final xFile = XFile(tempFile.path, mimeType: 'application/json', name: finalFileName);
        if (shareHandler != null) {
          await shareHandler!(
            [xFile],
            subject: 'پشتیبان گوگل درایو حساب‌کتاب',
            text: 'فایل پشتیبان رمزنگاری‌شده حساب‌کتاب جهت ذخیره در Google Drive',
          );
        } else {
          await Share.shareXFiles(
            [xFile],
            subject: 'پشتیبان گوگل درایو حساب‌کتاب',
            text: 'فایل پشتیبان رمزنگاری‌شده حساب‌کتاب جهت ذخیره در Google Drive',
          );
        }
      }

      final String resultMessage;
      if (directUploaded) {
        resultMessage = 'فایل پشتیبان با موفقیت مستقیماً در حساب گوگل درایو شما ذخیره شد.';
      } else if (unauthorized) {
        resultMessage = 'توکن گوگل درایو منقضی یا نامعتبر است؛ فایل از طریق منوی اشتراک‌گذاری آماده شد.';
      } else {
        resultMessage = 'فایل پشتیبان ایجاد شد. از منوی اشتراک، گزینه «Save to Drive» (ذخیره در درایو) را انتخاب فرمایید.';
      }

      return GoogleDriveBackupResult(
        success: true,
        message: resultMessage,
        fileName: finalFileName,
        filePath: persistentFile.path,
        checksum: checksum,
        timestamp: now,
        fileSizeBytes: byteLength,
        directDriveUploaded: directUploaded,
      );
    } catch (e) {
      return GoogleDriveBackupResult(
        success: false,
        message: 'خطا در ایجاد یا اشتراک فایل پشتیبان: $e',
      );
    }
  }

  /// Runs a silent scheduled backup when `isBackupDue()` is true.
  /// Never opens the OS Share Sheet.
  Future<GoogleDriveBackupResult?> runScheduledBackupIfDue({
    required String appDataJson,
  }) async {
    if (!isBackupDue()) return null;
    return uploadBackupAndShare(
      appDataJson: appDataJson,
      accountEmail: linkedAccountEmail,
      openShareSheet: false,
    );
  }

  /// Directly uploads file to Google Drive REST API via multipart upload
  Future<Map<String, dynamic>> uploadDirectToDriveApi({
    required String accessToken,
    required String fileName,
    required String packageJson,
  }) async {
    try {
      final uri = Uri.parse('https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart');
      final boundary = '----HesabKetabBoundary${DateTime.now().millisecondsSinceEpoch}';

      final metadata = json.encode({
        'name': fileName,
        'mimeType': 'application/json',
        'description': 'HesabKetab financial encrypted backup',
      });

      final body = StringBuffer()
        ..write('--$boundary\r\n')
        ..write('Content-Type: application/json; charset=UTF-8\r\n\r\n')
        ..write(metadata)
        ..write('\r\n--$boundary\r\n')
        ..write('Content-Type: application/json\r\n\r\n')
        ..write(packageJson)
        ..write('\r\n--$boundary--\r\n');

      final response = await _httpClient.post(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'multipart/related; boundary=$boundary',
        },
        body: body.toString(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body);
        return {'success': true, 'fileId': decoded['id'], 'name': decoded['name']};
      } else if (response.statusCode == 401) {
        return {
          'success': false,
          'unauthorized': true,
          'statusCode': 401,
          'error': 'Unauthorized (401): Access token expired or invalid.',
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'error': 'Status ${response.statusCode}: ${response.body}',
        };
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Queries Google Drive REST API for files matching backup name
  Future<List<Map<String, dynamic>>> listDriveApiBackups(String accessToken) async {
    try {
      final uri = Uri.parse("https://www.googleapis.com/drive/v3/files?q=name contains 'hesabketab_backup' and trashed = false&fields=files(id, name, size, createdTime, md5Checksum)&orderBy=createdTime desc");
      final response = await _httpClient.get(
        uri,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final files = decoded['files'] as List?;
        if (files != null) {
          return files.cast<Map<String, dynamic>>();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  /// Downloads content of a specific Google Drive file by ID
  Future<String?> downloadDriveApiFile(String accessToken, String fileId) async {
    try {
      final uri = Uri.parse('https://www.googleapis.com/drive/v3/files/$fileId?alt=media');
      final response = await _httpClient.get(
        uri,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.statusCode == 200) {
        return response.body;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Opens native document picker so the user can select their backup file
  /// directly from Google Drive or local device storage.
  Future<GoogleDriveRestoreResult> pickAndLoadBackupFile() async {
    try {
      final pickerResult = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
      );

      if (pickerResult.isEmpty) {
        return GoogleDriveRestoreResult(
          success: false,
          message: 'عملیات انتخاب فایل لغو گردید.',
        );
      }

      final pickedFile = pickerResult.first;
      String content = '';

      if (pickedFile.path != null) {
        final file = File(pickedFile.path!);
        if (await file.exists()) {
          content = await file.readAsString();
        }
      }

      if (content.isEmpty) {
        final bytes = await pickedFile.readAsBytes();
        content = utf8.decode(bytes);
      }

      return parseAndValidateBackupContent(content, fileName: pickedFile.name);
    } catch (e) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'خطا در بازخوانی فایل پشتیبان: $e',
      );
    }
  }

  /// Loads and validates a backup from a local physical file path
  Future<GoogleDriveRestoreResult> loadBackupFromFilePath(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        return GoogleDriveRestoreResult(
          success: false,
          message: 'فایل پشتیبان در مسیر ذخیره شده یافت نشد.',
        );
      }
      final content = await file.readAsString();
      final fileName = path.split(Platform.pathSeparator).last;
      return parseAndValidateBackupContent(content, fileName: fileName);
    } catch (e) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'خطا در بارگذاری فایل: $e',
      );
    }
  }

  /// Validates, checks cryptographic checksum, and extracts preview stats from backup JSON
  GoogleDriveRestoreResult parseAndValidateBackupContent(String content, {String? fileName}) {
    if (content.trim().isEmpty) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'فایل انتخاب‌شده خالی است.',
      );
    }

    dynamic decoded;
    try {
      decoded = json.decode(content);
    } catch (e) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'فرمت فایل معتبر نیست یا آسیب دیده است (JSON Parse Error).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'ساختار فایل پشتیبان استاندارد نیست.',
      );
    }

    String rawDataString;
    String? fileChecksum;
    String? backupTimestamp;

    if (decoded.containsKey('data')) {
      final dataField = decoded['data'];
      rawDataString = dataField is String ? dataField : json.encode(dataField);
      fileChecksum = decoded['checksum'] as String?;
      backupTimestamp = decoded['timestamp'] as String?;

      // Handle legacy double-wrapped backups gracefully
      try {
        final maybeInner = json.decode(rawDataString);
        if (maybeInner is Map<String, dynamic> &&
            maybeInner.containsKey('data') &&
            !maybeInner.containsKey('accounts') &&
            !maybeInner.containsKey('transactions')) {
          final innerData = maybeInner['data'];
          final innerRaw = innerData is String ? innerData : json.encode(innerData);
          if (fileChecksum != null && fileChecksum.isNotEmpty) {
            final outerCalc = CryptoUtils.calculateChecksum(rawDataString);
            if (outerCalc != fileChecksum) {
              return GoogleDriveRestoreResult(
                success: false,
                message: 'خطای اعتبارسنجی: اطلاعات پشتیبان تغییر یافته یا ناقص است (Checksum Mismatch).',
              );
            }
          }
          rawDataString = innerRaw;
          fileChecksum = maybeInner['checksum'] as String?;
        }
      } catch (_) {}
    } else if (decoded.containsKey('accounts') || decoded.containsKey('transactions')) {
      rawDataString = content;
    } else {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'فایل انتخاب‌شده حاوی داده‌های برنامه حساب‌کتاب نمی‌باشد.',
      );
    }

    // Verify rawDataString is a valid JSON object before accepting
    try {
      final parsedRaw = json.decode(rawDataString);
      if (parsedRaw is! Map<String, dynamic>) {
        return GoogleDriveRestoreResult(
          success: false,
          message: 'ساختار داده‌های فایل پشتیبان معتبر نیست.',
        );
      }
    } catch (_) {
      return GoogleDriveRestoreResult(
        success: false,
        message: 'فرمت داده‌های داخلی فایل پشتیبان نامعتبر است.',
      );
    }

    // Verify integrity if checksum exists
    if (fileChecksum != null && fileChecksum.isNotEmpty) {
      final calc = CryptoUtils.calculateChecksum(rawDataString);
      if (calc != fileChecksum) {
        return GoogleDriveRestoreResult(
          success: false,
          message: 'خطای اعتبارسنجی: اطلاعات پشتیبان تغییر یافته یا ناقص است (Checksum Mismatch).',
        );
      }
    }

    // Extract rich preview stats
    final previewStats = _extractStatsFromRaw(rawDataString);
    if (backupTimestamp != null) {
      previewStats['timestamp'] = backupTimestamp;
    }
    if (fileChecksum != null) {
      previewStats['checksum'] = fileChecksum;
    }

    return GoogleDriveRestoreResult(
      success: true,
      message: 'فایل با موفقیت بررسی و اعتبارسنجی شد.',
      fileName: fileName ?? 'hesabketab_backup.json',
      payload: content,
      previewStats: previewStats,
    );
  }

  Map<String, dynamic> _extractStatsFromRaw(String rawJson) {
    try {
      final map = json.decode(rawJson) as Map<String, dynamic>;
      final accounts = (map['accounts'] as List?)?.length ?? 0;
      final transactions = (map['transactions'] as List?)?.length ?? 0;
      final books = (map['books'] as List?)?.length ?? 0;
      final loans = (map['loans'] as List?)?.length ?? 0;
      final categories = (map['categories'] as List?)?.length ?? 0;
      final people = (map['people'] as List?)?.length ?? 0;
      final goals = (map['goals'] as List?)?.length ?? 0;
      final assets = (map['assets'] as List?)?.length ?? 0;
      final recurringRules = (map['recurringRules'] as List?)?.length ?? 0;
      final plannedExpenses = (map['plannedExpenses'] as List?)?.length ?? 0;
      return {
        'accounts': accounts,
        'transactions': transactions,
        'books': books,
        'loans': loans,
        'categories': categories,
        'people': people,
        'goals': goals,
        'assets': assets,
        'recurringRules': recurringRules,
        'plannedExpenses': plannedExpenses,
      };
    } catch (_) {
      return {
        'accounts': 0,
        'transactions': 0,
        'books': 0,
        'loans': 0,
        'categories': 0,
        'people': 0,
        'goals': 0,
        'assets': 0,
        'recurringRules': 0,
        'plannedExpenses': 0,
      };
    }
  }

  List<Map<String, dynamic>> getBackupHistory() {
    final rawList = _prefs.getStringList(_prefKeyDriveBackups) ?? [];
    return rawList.map((e) {
      try {
        return json.decode(e) as Map<String, dynamic>;
      } catch (_) {
        return <String, dynamic>{};
      }
    }).where((e) => e.isNotEmpty).toList();
  }

  Future<void> deleteBackupHistoryItem(int index) async {
    final rawList = _prefs.getStringList(_prefKeyDriveBackups) ?? [];
    if (index >= 0 && index < rawList.length) {
      rawList.removeAt(index);
      await _prefs.setStringList(_prefKeyDriveBackups, rawList);
    }
  }

  Future<void> clearBackupHistory() async {
    await _prefs.remove(_prefKeyDriveBackups);
  }

  Future<String?> downloadLatestBackup() async {
    return _prefs.getString(_prefKeyLatestBackupPayload);
  }
}
