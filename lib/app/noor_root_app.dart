import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/database_providers.dart';
import '../core/theme/app_theme.dart';
import '../data/database/drift/noor_database.dart';
import '../services/backup/backup_restore_service.dart';
import 'app.dart';
import 'recovery_required_screen.dart';

/// Root application widget that enforces fail-closed startup recovery gating.
///
/// Ensures normal app usage, routes, and repository providers are exposed ONLY
/// when recovery returns [RecoveryStatus.noRecoveryNeeded] or
/// [RecoveryStatus.recoveredSuccessfully].
///
/// If recovery fails or the journal is corrupt, repositories are NOT exposed,
/// and the user is presented with [NoorRecoveryRequiredScreen]. When the user
/// successfully resolves recovery via retry, this widget transitions seamlessly
/// to the normal [NoorApp].
class NoorRootApp extends StatefulWidget {
  const NoorRootApp({
    super.key,
    required this.db,
    required this.backupService,
    required this.initialRecoveryResult,
    this.router,
  });

  final NoorDatabase db;
  final BackupRestoreService backupService;
  final RestoreRecoveryResult initialRecoveryResult;
  final GoRouter? router;

  @override
  State<NoorRootApp> createState() => _NoorRootAppState();
}

class _NoorRootAppState extends State<NoorRootApp> {
  late RestoreRecoveryResult _recoveryResult;

  @override
  void initState() {
    super.initState();
    _recoveryResult = widget.initialRecoveryResult;
  }

  void _handleRecoveryResolved() {
    setState(() {
      _recoveryResult = RestoreRecoveryResult.noRecoveryNeeded;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_recoveryResult.isSuccess) {
      return MaterialApp(
        title: 'NOOR - Data Recovery Required',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: NoorRecoveryRequiredScreen(
          recoveryResult: _recoveryResult,
          backupService: widget.backupService,
          onRecoveryResolved: _handleRecoveryResolved,
        ),
      );
    }

    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(widget.db),
        backupRestoreServiceProvider.overrideWithValue(widget.backupService),
      ],
      child: NoorApp(router: widget.router),
    );
  }
}
