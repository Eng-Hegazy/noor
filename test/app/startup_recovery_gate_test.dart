import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/app/app.dart';
import 'package:noor/app/noor_root_app.dart';
import 'package:noor/app/recovery_required_screen.dart';
import 'package:noor/core/routing/app_router.dart';
import 'package:noor/core/routing/onboarding_preferences.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/features/home/presentation/screens/home_screen.dart';
import 'package:noor/features/settings/presentation/screens/onboarding_language_screen.dart';
import 'package:noor/services/backup/backup_restore_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase mockDb;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);
    mockDb = NoorDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await mockDb.close();
    OnboardingPreferences.setForTesting(false);
  });

  group('Startup Recovery Gating & Fail-Closed Protection', () {
    testWidgets('startup flow: recoveryFailed blocks normal app use and displays NoorRecoveryRequiredScreen',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final journalPayload = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': <Map<String, dynamic>>[],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journalPayload));

      final failedService = BackupRestoreService(
        mockDb,
        onSqliteRollbackHook: () async {
          throw Exception('Simulated database lock failure during startup');
        },
      );
      final recovery = await failedService.ensureInitialized();
      expect(recovery.status, equals(RecoveryStatus.recoveryFailed));

      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: failedService,
          initialRecoveryResult: recovery,
        ),
      );
      await tester.pumpAndSettle();

      // Screen must be NoorRecoveryRequiredScreen, not normal app screens
      expect(find.byType(NoorRecoveryRequiredScreen), findsOneWidget);
      expect(find.byKey(const Key('recovery_required_screen')), findsOneWidget);
      expect(find.byKey(const Key('recovery_status_text')), findsOneWidget);
      expect(find.text('STATUS: RECOVERYFAILED'), findsOneWidget);

      // Normal app screens and providers must NOT be mounted (fail-closed)
      expect(find.byType(NoorApp), findsNothing);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.byType(OnboardingLanguageScreen), findsNothing);

      // Retry and diagnostics buttons must be present
      expect(find.byKey(const Key('retry_recovery_button')), findsOneWidget);
      expect(find.byKey(const Key('copy_diagnostics_button')), findsOneWidget);

      // Journal remains preserved in storage
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);
    });

    testWidgets('startup flow: corruptJournal blocks normal app use, displays NoorRecoveryRequiredScreen, and preserves journal',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      const corruptJson = '{"status":"in_progress", "malformed": true}';
      await prefs.setString(BackupRestoreService.restoreJournalKey, corruptJson);

      final corruptService = BackupRestoreService(mockDb);
      final recovery = await corruptService.ensureInitialized();
      expect(recovery.status, equals(RecoveryStatus.corruptJournal));

      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: corruptService,
          initialRecoveryResult: recovery,
        ),
      );
      await tester.pumpAndSettle();

      // Verify recovery screen is shown with corrupt journal indication
      expect(find.byType(NoorRecoveryRequiredScreen), findsOneWidget);
      expect(find.text('STATUS: CORRUPTJOURNAL'), findsOneWidget);

      // Normal app screens must NOT be mounted
      expect(find.byType(NoorApp), findsNothing);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.byType(OnboardingLanguageScreen), findsNothing);

      // Journal must NOT be deleted just because it is corrupt
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), equals(corruptJson));
    });

    testWidgets('startup flow: successful retry unblocks normal app and mounts NoorApp',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final journalPayload = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': <Map<String, dynamic>>[],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journalPayload));

      bool shouldFail = true;
      final retryableService = BackupRestoreService(
        mockDb,
        onSqliteRollbackHook: () async {
          if (shouldFail) {
            throw Exception('Temporary startup lock');
          }
        },
      );
      final initialRecovery = await retryableService.ensureInitialized();
      expect(initialRecovery.status, equals(RecoveryStatus.recoveryFailed));

      final router = createAppRouter();
      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: retryableService,
          initialRecoveryResult: initialRecovery,
          router: router,
        ),
      );
      await tester.pumpAndSettle();

      // Initially blocked
      expect(find.byType(NoorRecoveryRequiredScreen), findsOneWidget);
      expect(find.byType(NoorApp), findsNothing);

      // Now clear the failure hook and tap retry
      shouldFail = false;
      await tester.ensureVisible(find.byKey(const Key('retry_recovery_button')));
      await tester.tap(find.byKey(const Key('retry_recovery_button')));
      await tester.pumpAndSettle();

      // Recovery screen is gone, NoorApp is mounted!
      expect(find.byType(NoorRecoveryRequiredScreen), findsNothing);
      expect(find.byType(NoorApp), findsOneWidget);
      expect(find.byType(OnboardingLanguageScreen), findsOneWidget);

      // Journal has been cleaned up following successful recovery
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNull);
    });

    testWidgets('startup flow: failed retry remains on NoorRecoveryRequiredScreen and preserves journal',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final journalPayload = {
        'status': 'in_progress',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'sqliteSnapshot': {
          'bookmarks': <Map<String, dynamic>>[],
          'khatmah': <Map<String, dynamic>>[],
          'tasbeeh': <Map<String, dynamic>>[],
          'appSettings': null,
          'notifications': <Map<String, dynamic>>[],
        },
        'prefsSnapshot': <String, dynamic>{},
      };
      await prefs.setString(BackupRestoreService.restoreJournalKey, jsonEncode(journalPayload));

      final persistentFailureService = BackupRestoreService(
        mockDb,
        onSqliteRollbackHook: () async {
          throw Exception('Persistent filesystem corruption');
        },
      );
      final initialRecovery = await persistentFailureService.ensureInitialized();
      expect(initialRecovery.status, equals(RecoveryStatus.recoveryFailed));

      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: persistentFailureService,
          initialRecoveryResult: initialRecovery,
        ),
      );
      await tester.pumpAndSettle();

      // Tap retry
      await tester.ensureVisible(find.byKey(const Key('retry_recovery_button')));
      await tester.tap(find.byKey(const Key('retry_recovery_button')));
      await tester.pumpAndSettle();

      // Screen remains NoorRecoveryRequiredScreen (fail-closed)
      expect(find.byType(NoorRecoveryRequiredScreen), findsOneWidget);
      expect(find.byType(NoorApp), findsNothing);

      // Journal is still preserved
      expect(prefs.getString(BackupRestoreService.restoreJournalKey), isNotNull);
    });

    testWidgets('startup flow: normal startup without pending recovery directly boots NoorApp',
        (tester) async {
      final normalService = BackupRestoreService(mockDb);
      final recovery = await normalService.ensureInitialized();
      expect(recovery.status, equals(RecoveryStatus.noRecoveryNeeded));

      final router = createAppRouter();
      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: normalService,
          initialRecoveryResult: recovery,
          router: router,
        ),
      );
      await tester.pumpAndSettle();

      // NoorApp boots immediately
      expect(find.byType(NoorApp), findsOneWidget);
      expect(find.byType(NoorRecoveryRequiredScreen), findsNothing);
      expect(find.byType(OnboardingLanguageScreen), findsOneWidget);
    });

    testWidgets('startup flow: copy diagnostics button copies error details to clipboard',
        (tester) async {
      String? copiedClipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map;
            copiedClipboardText = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      final failedService = BackupRestoreService(
        mockDb,
        autoInitialize: false,
      );
      const recovery = RestoreRecoveryResult(
        status: RecoveryStatus.recoveryFailed,
        errorMessage: 'Custom diagnostics message for test',
      );

      await tester.pumpWidget(
        NoorRootApp(
          db: mockDb,
          backupService: failedService,
          initialRecoveryResult: recovery,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('copy_diagnostics_button')));
      await tester.tap(find.byKey(const Key('copy_diagnostics_button')));
      await tester.pump();

      expect(copiedClipboardText, isNotNull);
      expect(copiedClipboardText, contains('recoveryFailed'));
      expect(copiedClipboardText, contains('Custom diagnostics message for test'));
      expect(copiedClipboardText, contains(BackupRestoreService.restoreJournalKey));
    });
  });
}
