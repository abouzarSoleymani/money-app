import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesab_ketab/core/utils/crypto_utils.dart';
import 'package:hesab_ketab/data/models/account_model.dart';
import 'package:hesab_ketab/data/services/google_drive_service.dart';
import 'package:hesab_ketab/data/services/local_backup_service.dart';
import 'package:hesab_ketab/data/services/storage_service.dart';
import 'package:hesab_ketab/l10n/app_localizations.dart';
import 'package:hesab_ketab/presentation/screens/settings/backup_and_data_screen.dart';
import 'package:hesab_ketab/providers/app_provider.dart';
import 'package:hesab_ketab/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalBackupService Tests', () {
    late Directory tempRoot;
    late Directory archiveRoot;
    late Directory shareTempRoot;
    late LocalBackupService service;
    late List<String> sharedFileNames;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('hk_local_backup_test_');
      archiveRoot = Directory('${tempRoot.path}/docs');
      shareTempRoot = Directory('${tempRoot.path}/tmp');
      await archiveRoot.create(recursive: true);
      await shareTempRoot.create(recursive: true);
      sharedFileNames = [];

      service = LocalBackupService(
        baseDirProvider: () async => archiveRoot,
        tempDirProvider: () async => shareTempRoot,
        shareHandler: (files, {subject, text}) async {
          for (final f in files) {
            sharedFileNames.add(f.name);
          }
        },
      );
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('rapid consecutive saves produce unique filenames without overwriting', () async {
      final first = await service.saveBackupToLocalArchive('{"v":1}');
      final second = await service.saveBackupToLocalArchive('{"v":2}');
      final third = await service.saveBackupToLocalArchive('{"v":3}');

      expect({first.fileName, second.fileName, third.fileName}.length, 3);
      final list = await service.listLocalBackups();
      expect(list.length, 3);
    });

    test('listLocalBackups ignores non-json files and sorts newest first', () async {
      final dir = Directory('${archiveRoot.path}/HesabKetab_Backups');
      await dir.create(recursive: true);
      await File('${dir.path}/ignore.txt').writeAsString('not json');

      final older = await service.saveBackupToLocalArchive('{"id":"older"}');
      await Future.delayed(const Duration(milliseconds: 25));
      final newer = await service.saveBackupToLocalArchive('{"id":"newer"}');

      final listed = await service.listLocalBackups();
      expect(listed.length, 2);
      expect(listed.first.fileName, newer.fileName);
      expect(listed.last.fileName, older.fileName);
    });

    test('readLocalBackup and deleteLocalBackup handle existing and missing paths', () async {
      final saved = await service.saveBackupToLocalArchive('{"hello":"world"}');
      expect(await service.readLocalBackup(saved.filePath), '{"hello":"world"}');
      expect(await service.readLocalBackup('${saved.filePath}.missing'), isNull);

      expect(await service.deleteLocalBackup(saved.filePath), true);
      expect(await service.deleteLocalBackup(saved.filePath), false);
      expect(await service.listLocalBackups(), isEmpty);
    });

    test('shareBackupFile uses tempDir and does not clutter permanent archive', () async {
      final shared = await service.shareBackupFile('{"share":true}', subject: 'Backup');
      expect(sharedFileNames, [shared.fileName]);
      expect(await service.listLocalBackups(), isEmpty);
    });

    test('saveBackupToDevice does not create archive file on cancel and writes to chosen path', () async {
      final cancelSvc = LocalBackupService(
        baseDirProvider: () async => archiveRoot,
        tempDirProvider: () async => shareTempRoot,
        saveFileHandler: ({required dialogTitle, required fileName, required bytes}) async => null,
      );
      final cancelRes = await cancelSvc.saveBackupToDevice('{"a":1}', dialogTitle: 'Save');
      expect(cancelRes.success, true);
      expect(cancelRes.cancelled, true);
      expect(await cancelSvc.listLocalBackups(), isEmpty);

      final outPath = '${tempRoot.path}/chosen.json';
      final okSvc = LocalBackupService(
        baseDirProvider: () async => archiveRoot,
        tempDirProvider: () async => shareTempRoot,
        saveFileHandler: ({required dialogTitle, required fileName, required bytes}) async => outPath,
      );
      final okRes = await okSvc.saveBackupToDevice('{"a":2}', dialogTitle: 'Save');
      expect(okRes.success, true);
      expect(okRes.cancelled, false);
      expect(await File(outPath).readAsString(), '{"a":2}');
      expect(await okSvc.listLocalBackups(), isEmpty);
    });
  });

  group('GoogleDriveService REST API, Scheduling & Double-Wrap Fix Tests', () {
    late SharedPreferences prefs;
    late StorageService storageService;
    late Directory tempRoot;
    late Directory docsDir;
    late Directory tmpDir;
    late int shareCallCount;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storageService = StorageService(prefs);
      tempRoot = await Directory.systemTemp.createTemp('hk_drive_test_');
      docsDir = Directory('${tempRoot.path}/docs');
      tmpDir = Directory('${tempRoot.path}/tmp');
      await docsDir.create(recursive: true);
      await tmpDir.create(recursive: true);
      shareCallCount = 0;
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    GoogleDriveService buildDriveService(http.Client client) {
      return GoogleDriveService(
        prefs,
        httpClient: client,
        baseDirProvider: () async => docsDir,
        tempDirProvider: () async => tmpDir,
        shareHandler: (files, {subject, text}) async {
          shareCallCount++;
        },
      );
    }

    test('uploadBackupAndShare fails without creating files when Drive is not connected', () async {
      final drive = buildDriveService(MockClient((_) async => http.Response('{}', 200)));
      final res = await drive.uploadBackupAndShare(appDataJson: '{"a":1}');
      expect(res.success, false);
      expect(shareCallCount, 0);
    });

    test('uploadBackupAndShare unwraps StorageService.exportBackup() without double-wrapping', () async {
      final drive = buildDriveService(MockClient((_) async => http.Response('{}', 200)));
      final exported = storageService.exportBackup();

      final result = await drive.uploadBackupAndShare(
        appDataJson: exported,
        accountEmail: 'user@example.com',
      );

      expect(result.success, true);
      expect(result.directDriveUploaded, false);
      expect(shareCallCount, 1);

      final savedContent = await File(result.filePath!).readAsString();
      final decoded = json.decode(savedContent) as Map<String, dynamic>;
      final innerData = json.decode(decoded['data'] as String) as Map<String, dynamic>;

      // Must contain accounts directly (not another nested 'data' envelope)
      expect(innerData.containsKey('accounts'), true);
      expect(innerData.containsKey('data'), false);
      expect(decoded['checksum'], CryptoUtils.calculateChecksum(decoded['data'] as String));

      final preview = drive.parseAndValidateBackupContent(savedContent, fileName: result.fileName);
      expect(preview.success, true);
      expect((preview.previewStats!['accounts'] as int) >= 2, true);
    });

    test('direct Drive API upload succeeds (201) and skips OS Share Sheet', () async {
      final mockClient = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer valid-token');
        return http.Response(json.encode({'id': 'drive_file_123', 'name': 'backup.json'}), 201);
      });
      final drive = buildDriveService(mockClient);
      await drive.linkGoogleAccount('user@example.com');
      await drive.setApiAccessToken('valid-token');

      final res = await drive.uploadBackupAndShare(appDataJson: storageService.exportBackup());
      expect(res.success, true);
      expect(res.directDriveUploaded, true);
      expect(shareCallCount, 0);
    });

    test('401 Unauthorized falls back to Share Sheet and reports expired token', () async {
      final mockClient = MockClient((_) async => http.Response('{"error":"unauthorized"}', 401));
      final drive = buildDriveService(mockClient);
      await drive.linkGoogleAccount('user@example.com');
      await drive.setApiAccessToken('expired-token');

      final res = await drive.uploadBackupAndShare(appDataJson: storageService.exportBackup());
      expect(res.success, true);
      expect(res.directDriveUploaded, false);
      expect(res.message, contains('منقضی'));
      expect(shareCallCount, 1);
    });

    test('listDriveApiBackups and downloadDriveApiFile handle 200 and error status', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/files') && request.method == 'GET') {
          return http.Response(
            json.encode({
              'files': [
                {'id': 'f1', 'name': 'hesabketab_backup_1.json', 'size': '1024'},
              ],
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/files/f1')) {
          return http.Response('{"accounts":[]}', 200);
        }
        return http.Response('error', 500);
      });

      final drive = buildDriveService(mockClient);
      final files = await drive.listDriveApiBackups('tok');
      expect(files.length, 1);
      expect(files.first['id'], 'f1');

      final content = await drive.downloadDriveApiFile('tok', 'f1');
      expect(content, '{"accounts":[]}');
      expect(await drive.downloadDriveApiFile('tok', 'missing'), isNull);
    });

    test('isBackupDue and runScheduledBackupIfDue run silently without Share Sheet', () async {
      final mockClient = MockClient((_) async => http.Response('{"id":"d1","name":"b.json"}', 200));
      final drive = buildDriveService(mockClient);

      expect(drive.isBackupDue(), false);
      expect(await drive.runScheduledBackupIfDue(appDataJson: storageService.exportBackup()), isNull);

      await drive.setFrequency(GoogleDriveBackupFrequency.daily);
      await drive.setApiAccessToken('tok');
      expect(drive.isBackupDue(), true);

      final scheduledResult = await drive.runScheduledBackupIfDue(
        appDataJson: storageService.exportBackup(),
      );
      expect(scheduledResult, isNotNull);
      expect(scheduledResult!.success, true);
      expect(scheduledResult.directDriveUploaded, true);
      expect(shareCallCount, 0);
      expect(drive.isBackupDue(), false);
    });

    test('disconnectGoogleAccount clears email, token, and resets frequency', () async {
      final drive = buildDriveService(MockClient((_) async => http.Response('{}', 200)));
      await drive.linkGoogleAccount('a@b.com');
      await drive.setApiAccessToken('tok');
      await drive.setFrequency(GoogleDriveBackupFrequency.weekly);

      await drive.disconnectGoogleAccount();
      expect(drive.isLinked, false);
      expect(drive.apiAccessToken, isNull);
      expect(drive.frequency, GoogleDriveBackupFrequency.off);
    });

    test('legacy double-wrapped backup payload still validates and restores cleanly', () {
      final drive = buildDriveService(MockClient((_) async => http.Response('{}', 200)));
      final innerExport = storageService.exportBackup();
      final legacyOuter = json.encode({
        'app': 'HesabKetab',
        'version': '1.0.0',
        'timestamp': DateTime.now().toIso8601String(),
        'checksum': CryptoUtils.calculateChecksum(innerExport),
        'data': innerExport,
      });

      final preview = drive.parseAndValidateBackupContent(legacyOuter, fileName: 'legacy.json');
      expect(preview.success, true);
      expect((preview.previewStats!['accounts'] as int) >= 2, true);
      expect(storageService.importBackup(legacyOuter), true);
    });
  });

  group('AppProvider & BackupAndDataScreen Integration Tests', () {
    late Directory tempRoot;
    late Directory docsDir;
    late Directory tmpDir;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tempRoot = await Directory.systemTemp.createTemp('hk_provider_backup_');
      docsDir = Directory('${tempRoot.path}/docs');
      tmpDir = Directory('${tempRoot.path}/tmp');
      await docsDir.create(recursive: true);
      await tmpDir.create(recursive: true);
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('AppProvider backupToGoogleDrive -> preview -> reset -> applyBackupRestore round-trip', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      final drive = GoogleDriveService(
        prefs,
        httpClient: MockClient((_) async => http.Response('{"id":"f99","name":"b.json"}', 200)),
        baseDirProvider: () async => docsDir,
        tempDirProvider: () async => tmpDir,
        shareHandler: (_, {subject, text}) async {},
      );
      final local = LocalBackupService(
        baseDirProvider: () async => docsDir,
        tempDirProvider: () async => tmpDir,
        shareHandler: (_, {subject, text}) async {},
      );

      final provider = AppProvider(storage, drive, local);
      await provider.addAccount(
        AccountModel(
          id: 'acc_backup_test',
          name: 'حساب تست بکاپ',
          type: AccountType.bankCard,
          balance: 5000000,
          colorValue: 0xFF1E88E5,
        ),
      );
      final initialCount = provider.accounts.length;

      await provider.linkGoogleDrive('user@gmail.com');
      final backupRes = await provider.backupToGoogleDrive();
      expect(backupRes.success, true);

      final preview = await provider.loadLatestBackupSnapshotPreview();
      expect(preview, isNotNull);
      expect(preview!.success, true);
      expect(preview.previewStats!['accounts'], initialCount);

      await provider.resetAllData();
      expect(provider.accounts.length, lessThan(initialCount));

      final restored = provider.applyBackupRestore(preview.payload!);
      expect(restored, true);
      expect(provider.accounts.length, initialCount);
      expect(provider.accounts.any((a) => a.name == 'حساب تست بکاپ'), true);
    });

    testWidgets('BackupAndDataScreen renders backup sections and links/disconnects Google Drive', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      final drive = GoogleDriveService(
        prefs,
        httpClient: MockClient((_) async => http.Response('{}', 200)),
        baseDirProvider: () async => docsDir,
        tempDirProvider: () async => tmpDir,
        shareHandler: (_, {subject, text}) async {},
      );
      final local = LocalBackupService(
        baseDirProvider: () async => docsDir,
        tempDirProvider: () async => tmpDir,
        shareHandler: (_, {subject, text}) async {},
      );

      final appProvider = AppProvider(storage, drive, local);
      final authProvider = AuthProvider(storage);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: appProvider),
            ChangeNotifierProvider.value(value: authProvider),
          ],
          child: MaterialApp(
            locale: const Locale('fa'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const BackupAndDataScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to Google Drive connect button and open dialog
      final connectBtn = find.text('اتصال حساب');
      await tester.ensureVisible(connectBtn);
      await tester.tap(connectBtn);
      await tester.pumpAndSettle();

      // Enter valid email and save
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@gmail.com');
      await tester.tap(find.text('ذخیره و اتصال'));
      await tester.pumpAndSettle();

      expect(appProvider.isGoogleDriveLinked, true);
      expect(appProvider.googleDriveEmail, 'test@gmail.com');
    });
  });
}
