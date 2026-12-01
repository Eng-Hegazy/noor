import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../services/backup/backup_restore_service.dart';

/// Screen displayed when NOOR startup detects an unresolved recovery failure
/// or corrupt recovery journal.
///
/// Gating & Safety:
/// - App navigation and repositories are blocked (fail-closed) to protect user data.
/// - The recovery journal is preserved in storage; it is NEVER automatically deleted.
/// - The user can retry recovery, view diagnostics, or copy technical details.
class NoorRecoveryRequiredScreen extends StatefulWidget {
  const NoorRecoveryRequiredScreen({
    super.key,
    required this.recoveryResult,
    required this.backupService,
    this.onRecoveryResolved,
  });

  final RestoreRecoveryResult recoveryResult;
  final BackupRestoreService backupService;
  final VoidCallback? onRecoveryResolved;

  @override
  State<NoorRecoveryRequiredScreen> createState() =>
      _NoorRecoveryRequiredScreenState();
}

class _NoorRecoveryRequiredScreenState
    extends State<NoorRecoveryRequiredScreen> {
  late RestoreRecoveryResult _currentResult;
  bool _isRetrying = false;
  String? _statusFeedback;

  @override
  void initState() {
    super.initState();
    _currentResult = widget.recoveryResult;
  }

  Future<void> _handleRetry() async {
    if (_isRetrying) return;

    setState(() {
      _isRetrying = true;
      _statusFeedback = null;
    });

    try {
      final result = await widget.backupService.retryRecovery();
      if (!mounted) return;

      if (result.isSuccess) {
        widget.onRecoveryResolved?.call();
      } else {
        setState(() {
          _isRetrying = false;
          _currentResult = result;
          _statusFeedback = result.errorMessage ?? 'Recovery retry failed.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isRetrying = false;
        _statusFeedback = 'Unexpected error during retry: $e';
      });
    }
  }

  void _copyDiagnostics() {
    final payload = {
      'status': _currentResult.status.name,
      'errorMessage': _currentResult.errorMessage,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'journalPreserved': true,
      'journalKey': BackupRestoreService.restoreJournalKey,
    };

    Clipboard.setData(ClipboardData(text: jsonEncode(payload)));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Diagnostic details copied to clipboard / تم نسخ تفاصيل التشخيص',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCorrupt = _currentResult.status == RecoveryStatus.corruptJournal;

    return Scaffold(
      key: const Key('recovery_required_screen'),
      appBar: AppBar(
        title: const Text('Data Recovery Required / مطلوب استعادة البيانات'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
            // Header icon & status badge
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 40,
                  color: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              isCorrupt
                  ? 'Corrupt Recovery Journal / سجل الاستعادة تالف'
                  : 'Interrupted Restore Safeguard / حماية استعادة البيانات',
              style: AppTypography.headlineMedium(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            Container(
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'STATUS: ${_currentResult.status.name.toUpperCase()}',
                  key: const Key('recovery_status_text'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Card 1: Data Safety & Journal Preservation Guarantee
            Card(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                side: BorderSide(
                  color: AppColors.gold.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, color: AppColors.gold, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Data Safety Guarantee / ضمان سلامة البيانات',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.gold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your recovery journal (\'noor_backup_restore_journal_v1\') remains intact in persistent storage. NOOR will NEVER delete your journal automatically while recovery is unresolved.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'سجل الاستعادة محفوظ بأمان في الذاكرة الدائمة، ولن يحذفه التطبيق أبداً تلقائياً لضمان عدم ضياع بياناتك.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card 2: Explanation
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why is normal access blocked? / لماذا تم إيقاف التطبيق؟',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'An interrupted backup restore was detected from a previous session. To protect your Quran bookmarks, reading history, and worship logs from partial overwrite or corruption, NOOR has entered fail-closed mode.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'تم تفعيل وضع الحماية الصارم لمنع تلف أو تعارض بيانات المصحف والعبادات بعد توقف مفاجئ لعملية الاستعادة السابقة.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card 3: Error Details
            if (_currentResult.errorMessage != null) ...[
              Card(
                color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Technical Diagnostics / تفاصيل الخطأ:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        _currentResult.errorMessage!,
                        key: const Key('recovery_error_message'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_statusFeedback != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusFeedback!,
                  key: const Key('status_feedback_text'),
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action Buttons
            ElevatedButton.icon(
              key: const Key('retry_recovery_button'),
              icon: _isRetrying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh),
              label: Text(
                _isRetrying
                    ? 'Retrying Recovery... / جارٍ المحاولة...'
                    : 'Retry Recovery / إعادة محاولة الاستعادة',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tealPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              onPressed: _isRetrying ? null : _handleRetry,
            ),
            const SizedBox(height: 10),

            OutlinedButton.icon(
              key: const Key('copy_diagnostics_button'),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text(
                'Copy Diagnostic Details / نسخ تفاصيل الخطأ',
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              onPressed: _copyDiagnostics,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
  }
}
