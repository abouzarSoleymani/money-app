import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/export_utils.dart';
import '../../../core/utils/jalali_engine.dart';
import '../../../data/services/google_drive_service.dart';
import '../../../data/services/local_backup_service.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/auth_provider.dart';

class BackupAndDataScreen extends StatelessWidget {
  const BackupAndDataScreen({super.key});

  void _showConnectGoogleDialog(BuildContext context, AppProvider provider) {
    showDialog<void>(
      context: context,
      builder: (_) => _ConnectGoogleDialog(provider: provider),
    );
  }

  void _showRestoreGoogleDriveSheet(BuildContext context, AppProvider provider) {
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final history = provider.getBackupHistory();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.blue.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.cloud_download_rounded, color: AppColors.blue, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.restoreFromGoogleDrive,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.restoreGoogleDriveDesc,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final messenger = ScaffoldMessenger.of(context);
                      final result = await provider.pickBackupFilePreview();
                      if (result.success && result.payload != null) {
                        if (context.mounted) {
                          _showRestoreConfirmationSheet(context, provider, result);
                        }
                      } else if (result.message != null && !result.message!.contains('لغو')) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(result.message!), backgroundColor: AppColors.coral),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.blue.withOpacity(0.4), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.blue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.file_open_rounded, color: AppColors.blue, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.pickBackupFile, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.pickBackupFileDesc,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.blue),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (provider.lastGoogleDriveFileName != null || provider.lastGoogleDriveBackupDate != null) ...[
                    InkWell(
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        final messenger = ScaffoldMessenger.of(context);
                        final result = await provider.loadLatestBackupSnapshotPreview();
                        if (result != null && result.success && result.payload != null) {
                          if (context.mounted) {
                            _showRestoreConfirmationSheet(context, provider, result);
                          }
                        } else {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.restoreNotFound), backgroundColor: AppColors.coral),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.emerald.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.history_rounded, color: AppColors.emerald, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l10n.restoreLatestSnapshot, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(
                                    provider.lastGoogleDriveFileName ?? l10n.latestBackupFilePlaceholder,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontFamily: 'monospace',
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (history.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.backupArchiveHistory,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...history.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      final fileName = item['fileName'] as String? ?? 'backup.json';
                      final timeStr = item['timestamp'] as String?;
                      final sizeBytes = item['sizeBytes'] as int? ?? 0;
                      final sizeKb = (sizeBytes / 1024).toStringAsFixed(1);
                      DateTime? dt = timeStr != null ? DateTime.tryParse(timeStr) : null;
                      final dateDisplay = dt != null
                          ? (isPersian ? JalaliDate.fromDateTime(dt).formatFull() : dt.toString().substring(0, 16))
                          : (timeStr ?? '');

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.insert_drive_file_outlined, size: 20, color: AppColors.blue),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fileName,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$dateDisplay • $sizeKb KB',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cloud_download_outlined, color: AppColors.emerald, size: 20),
                              tooltip: l10n.confirmAndRestore,
                              onPressed: () async {
                                Navigator.of(ctx).pop();
                                final filePath = item['filePath'] as String?;
                                GoogleDriveRestoreResult? res;
                                if (filePath != null) {
                                  res = await provider.loadBackupFileFromPath(filePath);
                                }
                                if (res == null || !res.success) {
                                  res = await provider.loadLatestBackupSnapshotPreview();
                                }
                                if (res != null && res.success && res.payload != null && context.mounted) {
                                  _showRestoreConfirmationSheet(context, provider, res);
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral, size: 18),
                              onPressed: () => provider.deleteBackupHistoryItem(idx),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRestoreConfirmationSheet(
    BuildContext context,
    AppProvider provider,
    GoogleDriveRestoreResult result,
  ) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = result.previewStats ?? {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified_rounded, color: AppColors.emerald, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.backupFilePreview,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.integrityVerified,
                            style: const TextStyle(fontSize: 11, color: AppColors.emerald, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l10n.fileNameLabel, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                          Text(
                            result.fileName ?? 'backup.json',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                      if (stats['checksum'] != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('SHA-256:', style: TextStyle(fontSize: 10, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                            Text(
                              '${stats['checksum'].toString().substring(0, 16)}...',
                              style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: AppColors.blue),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(l10n.backupContentsLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildStatChip(context, Icons.account_balance_rounded, l10n.accountsCountFull, '${stats['accounts'] ?? 0}'),
                    _buildStatChip(context, Icons.receipt_long_rounded, l10n.transactionsCount, '${stats['transactions'] ?? 0}'),
                    _buildStatChip(context, Icons.category_rounded, l10n.categories, '${stats['categories'] ?? 0}'),
                    _buildStatChip(context, Icons.people_alt_rounded, l10n.contactsAndDebts, '${stats['people'] ?? 0}'),
                    _buildStatChip(context, Icons.account_balance_wallet_rounded, l10n.loansNav, '${stats['loans'] ?? 0}'),
                    _buildStatChip(context, Icons.flag_rounded, l10n.savingsGoals, '${stats['goals'] ?? 0}'),
                    _buildStatChip(context, Icons.diamond_rounded, l10n.valuableAssets, '${stats['assets'] ?? 0}'),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.coral.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.coral, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.restoreConfirmDesc,
                          style: const TextStyle(fontSize: 11, color: AppColors.coral, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          final ok = provider.applyBackupRestore(result.payload!);
                          final messenger = ScaffoldMessenger.of(context);
                          if (ok) {
                            context.read<AuthProvider>().reloadSettings();
                            messenger.showSnackBar(
                              SnackBar(content: Text(l10n.restoreSuccess), backgroundColor: AppColors.emerald),
                            );
                          } else {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l10n.restoreNotFound), backgroundColor: AppColors.coral),
                            );
                          }
                        },
                        icon: const Icon(Icons.cloud_download_rounded, size: 20),
                        label: Text(l10n.confirmAndRestore, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatChip(BuildContext context, IconData icon, String label, String count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.blue),
          const SizedBox(width: 6),
          Text('$label: ', style: const TextStyle(fontSize: 11)),
          Text(count, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.emerald)),
        ],
      ),
    );
  }

  void _exportBackup(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.read<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.exportLocalJson,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.exportLocalJsonDesc,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: AppColors.emerald.withOpacity(0.1),
                  leading: const Icon(Icons.save_alt_rounded, color: AppColors.emerald),
                  title: Text(l10n.saveLocalBackupToPhone, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text(l10n.saveLocalBackupToPhoneDesc, style: const TextStyle(fontSize: 11)),
                  onTap: () async {
                    Navigator.of(sheetCtx).pop();
                    final res = await provider.saveLocalBackupToDevice(dialogTitle: l10n.saveBackupDialogTitle);
                    if (!context.mounted) return;
                    final messenger = ScaffoldMessenger.of(context);
                    if (!res.success) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('${l10n.localBackupSaveError}: ${res.errorMessage ?? ''}'), backgroundColor: AppColors.coral),
                      );
                    } else if (res.cancelled) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.localBackupSavedArchiveOnly(res.archiveFile?.fileName ?? 'backup.json')), backgroundColor: AppColors.blue),
                      );
                    } else {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.localBackupSavedToDevice(res.archiveFile?.fileName ?? 'backup.json')), backgroundColor: AppColors.emerald),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  leading: const Icon(Icons.share_rounded, color: AppColors.blue),
                  title: Text(l10n.shareLocalBackupFile, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  onTap: () async {
                    Navigator.of(sheetCtx).pop();
                    try {
                      final info = await provider.shareLocalBackupFile(
                        subject: l10n.saveBackupDialogTitle,
                        text: l10n.exportLocalJsonDesc,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.localBackupSavedToDevice(info.fileName)), backgroundColor: AppColors.emerald),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${l10n.localBackupSaveError}: $e'), backgroundColor: AppColors.coral),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                  leading: const Icon(Icons.copy_rounded, color: AppColors.violet),
                  title: Text(l10n.copyBackupJsonClipboard, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  onTap: () {
                    final backupJson = provider.exportBackup();
                    Clipboard.setData(ClipboardData(text: backupJson));
                    Navigator.of(sheetCtx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.backupExportSuccessDesc), backgroundColor: AppColors.emerald),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _importBackup(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.read<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPersian = provider.isPersian;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              maxChildSize: 0.92,
              minChildSize: 0.45,
              expand: false,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.blue.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.restore_page_rounded, color: AppColors.blue, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.restoreLocalBackup,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.restoreLocalBackupDesc,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () async {
                          final result = await provider.pickBackupFilePreview();
                          if (!context.mounted) return;
                          if (result.success && result.payload != null) {
                            Navigator.of(sheetCtx).pop();
                            _showRestoreConfirmationSheet(context, provider, result);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(result.message ?? l10n.restoreNotFound), backgroundColor: AppColors.coral),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.emerald.withOpacity(0.35)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.folder_open_rounded, color: AppColors.emerald, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.pickBackupFile, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.emerald)),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.pickBackupFileDesc,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left_rounded, color: AppColors.emerald),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          _showPasteBackupDialog(context, provider);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.paste_rounded, color: AppColors.violet, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.pasteBackupJsonOption, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.pasteBackupJsonOptionDesc,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left_rounded),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        l10n.localBackupsArchiveTitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: FutureBuilder<List<LocalBackupFileInfo>>(
                          future: provider.listLocalBackups(),
                          builder: (_, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            final files = snapshot.data ?? [];
                            if (files.isEmpty) {
                              return Center(
                                child: Text(
                                  l10n.noLocalBackupsFound,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                                  ),
                                ),
                              );
                            }
                            return ListView.separated(
                              controller: scrollController,
                              itemCount: files.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (_, idx) {
                                final file = files[idx];
                                final sizeKb = (file.sizeBytes / 1024).toStringAsFixed(1);
                                final dateStr = provider.isJalaliCalendar
                                    ? JalaliDate.fromDateTime(file.modifiedAt).formatShort()
                                    : '${file.modifiedAt.year}/${file.modifiedAt.month.toString().padLeft(2, '0')}/${file.modifiedAt.day.toString().padLeft(2, '0')}';
                                final localizedMeta = '${CurrencyFormatter.formatDigits(dateStr, usePersianDigits: isPersian)} • ${CurrencyFormatter.formatDigits(sizeKb, usePersianDigits: isPersian)} KB';

                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.description_outlined, color: AppColors.blue, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(file.fileName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 2),
                                            Text(
                                              localizedMeta,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.confirmAndRestore,
                                        icon: const Icon(Icons.restore_rounded, color: AppColors.emerald, size: 20),
                                        onPressed: () async {
                                          final res = await provider.loadBackupFileFromPath(file.filePath);
                                          if (!context.mounted) return;
                                          if (res.success && res.payload != null) {
                                            Navigator.of(sheetCtx).pop();
                                            _showRestoreConfirmationSheet(context, provider, res);
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(res.message ?? l10n.restoreNotFound), backgroundColor: AppColors.coral),
                                            );
                                          }
                                        },
                                      ),
                                      IconButton(
                                        tooltip: l10n.deleteLocalBackupTitle,
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral, size: 20),
                                        onPressed: () async {
                                          final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (delCtx) => AlertDialog(
                                              backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                              title: Text(l10n.deleteLocalBackupTitle, style: const TextStyle(fontSize: 15)),
                                              content: Text(l10n.deleteLocalBackupConfirm(file.fileName), style: const TextStyle(fontSize: 13)),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(delCtx, false), child: Text(l10n.cancel)),
                                                ElevatedButton(
                                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral, foregroundColor: Colors.white),
                                                  onPressed: () => Navigator.pop(delCtx, true),
                                                  child: Text(l10n.delete),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirmed == true) {
                                            await provider.deleteLocalBackup(file.filePath);
                                            setSheetState(() {});
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(l10n.localBackupDeletedToast)),
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _exportCsvTransactions(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    try {
      final csv = ExportUtils.generateTransactionsCsv(
        transactions: provider.transactions,
        accounts: provider.accounts,
        categories: provider.categories,
        isJalali: provider.isJalaliCalendar,
        isPersian: isFa,
      );
      final bytes = Uint8List.fromList(utf8.encode(csv));
      final fileName = 'hesabketab_transactions_${DateTime.now().millisecondsSinceEpoch}.csv';
      final saved = await FilePicker.saveFile(
        dialogTitle: isFa ? 'ذخیره فایل CSV تراکنش‌ها' : 'Save Transactions CSV',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'text/csv',
      );
      if (saved == null) {
        final tempDir = await getTemporaryDirectory();
        final tmp = File('${tempDir.path}/$fileName');
        await tmp.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles([XFile(tmp.path, mimeType: 'text/csv', name: fileName)]);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isFa ? 'فایل CSV با موفقیت ذخیره شد.' : 'CSV exported successfully.'),
            backgroundColor: AppColors.emerald,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${isFa ? 'خطا:' : 'Error:'} $e'), backgroundColor: AppColors.coral),
        );
      }
    }
  }

  Future<void> _exportEncryptedRkzBackup(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    final passCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pass = await showDialog<String>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isFa ? 'رمز عبور فایل بکاپ (.rkz)' : 'Backup Passphrase (.rkz)', style: const TextStyle(fontSize: 15)),
        content: TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: InputDecoration(
            labelText: isFa ? 'رمز عبور رمزنگاری (حداقل ۴ کاراکتر)' : 'Passphrase (min 4 chars)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dlgCtx), child: Text(isFa ? 'انصراف' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.violet, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(dlgCtx, passCtrl.text),
            child: Text(isFa ? 'رمزنگاری و ذخیره' : 'Encrypt & Save'),
          ),
        ],
      ),
    );
    if (pass == null || pass.length < 4 || !context.mounted) return;

    try {
      final plainJson = provider.exportBackup();
      final rkz = ExportUtils.encryptBackupRkz(plainJson, pass);
      final bytes = Uint8List.fromList(utf8.encode(rkz));
      final fileName = 'hesabketab_secure_${DateTime.now().millisecondsSinceEpoch}.rkz';
      final saved = await FilePicker.saveFile(
        dialogTitle: isFa ? 'ذخیره بکاپ رمزدار (.rkz)' : 'Save Encrypted Backup (.rkz)',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/octet-stream',
      );
      if (saved == null) {
        final tempDir = await getTemporaryDirectory();
        final tmp = File('${tempDir.path}/$fileName');
        await tmp.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles([XFile(tmp.path, name: fileName)]);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isFa ? 'بکاپ رمزدار .rkz با موفقیت ذخیره شد.' : 'Encrypted .rkz backup saved.'),
            backgroundColor: AppColors.emerald,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${isFa ? 'خطا:' : 'Error:'} $e'), backgroundColor: AppColors.coral),
        );
      }
    }
  }

  Future<void> _importEncryptedRkzBackup(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final isFa = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    try {
      final picked = await FilePicker.pickFiles(type: FileType.any);
      if (picked.isEmpty || !context.mounted) return;
      final file = picked.first;
      String content = '';
      if (file.path != null && await File(file.path!).exists()) {
        content = await File(file.path!).readAsString();
      } else {
        content = utf8.decode(await file.readAsBytes());
      }

      if (!context.mounted) return;
      final passCtrl = TextEditingController();
      final pass = await showDialog<String>(
        context: context,
        builder: (dlgCtx) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isFa ? 'رمز عبور فایل .rkz را وارد کنید' : 'Enter .rkz Passphrase', style: const TextStyle(fontSize: 15)),
          content: TextField(
            controller: passCtrl,
            obscureText: true,
            decoration: InputDecoration(labelText: isFa ? 'رمز عبور' : 'Passphrase'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dlgCtx), child: Text(isFa ? 'انصراف' : 'Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(dlgCtx, passCtrl.text),
              child: Text(isFa ? 'بازگشایی' : 'Decrypt'),
            ),
          ],
        ),
      );
      if (pass == null || !context.mounted) return;

      final plainJson = ExportUtils.decryptBackupRkz(content, pass);
      if (plainJson == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isFa ? 'رمز عبور اشتباه است یا فایل آسیب دیده است.' : 'Wrong passphrase or corrupted .rkz file.'),
            backgroundColor: AppColors.coral,
          ),
        );
        return;
      }

      final preview = provider.previewBackupContent(plainJson, fileName: file.name);
      if (preview.success && preview.payload != null) {
        _showRestoreConfirmationSheet(context, provider, preview);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(preview.message ?? (isFa ? 'ساختار نامعتبر' : 'Invalid backup')), backgroundColor: AppColors.coral),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${isFa ? 'خطا:' : 'Error:'} $e'), backgroundColor: AppColors.coral),
        );
      }
    }
  }

  void _showPasteBackupDialog(BuildContext context, AppProvider provider) {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.restoreFromFile, style: const TextStyle(fontSize: 16)),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: l10n.pasteBackupCode,
              hintText: '{"app": "HesabKetab", ...}',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                final preview = provider.previewBackupContent(text, fileName: 'clipboard_backup.json');
                Navigator.of(ctx).pop();
                if (preview.success && preview.payload != null) {
                  _showRestoreConfirmationSheet(context, provider, preview);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(preview.message ?? l10n.invalidBackupCode), backgroundColor: AppColors.coral),
                  );
                }
              },
              child: Text(l10n.restoreDataAction),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = context.l10n;
    final isPersian = provider.isPersian;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(isPersian ? 'پشتیبان‌گیری و داده‌ها' : 'Backup & Data'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle(l10n.googleDriveSectionTitle, isDark),
            _buildCard(isDark, [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkElevated : const Color(0xFFEBF3FE),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.add_to_drive_rounded, color: Color(0xFF2684FC), size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.googleDriveTitle,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.googleDriveSyncDesc,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: provider.isGoogleDriveLinked
                                ? (isDark ? AppColors.emerald.withOpacity(0.2) : const Color(0xFFE6F4EA))
                                : (isDark ? AppColors.coral.withOpacity(0.2) : const Color(0xFFFCE8E6)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            provider.isGoogleDriveLinked ? l10n.enabled : l10n.disabled,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: provider.isGoogleDriveLinked ? AppColors.emerald : AppColors.coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            provider.isGoogleDriveLinked ? Icons.check_circle_rounded : Icons.link_off_rounded,
                            color: provider.isGoogleDriveLinked ? AppColors.emerald : AppColors.coral,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              provider.isGoogleDriveLinked ? provider.googleDriveEmail! : l10n.notConnected,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (provider.isGoogleDriveLinked) {
                                provider.disconnectGoogleDrive();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.googleDriveDisconnected)),
                                );
                              } else {
                                _showConnectGoogleDialog(context, provider);
                              }
                            },
                            child: Text(
                              provider.isGoogleDriveLinked ? l10n.disconnect : l10n.connectAccount,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: provider.isGoogleDriveLinked ? AppColors.coral : AppColors.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.autoSyncPeriod, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                      ),
                      child: Row(
                        children: [
                          GoogleDriveBackupFrequency.daily,
                          GoogleDriveBackupFrequency.weekly,
                          GoogleDriveBackupFrequency.monthly,
                          GoogleDriveBackupFrequency.off,
                        ].map((freq) {
                          final isSelected = provider.googleDriveFrequency == freq;
                          return Expanded(
                            child: InkWell(
                              onTap: () => provider.setGoogleDriveFrequency(freq),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? (isDark ? AppColors.darkSurface : Colors.white) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  freq.label(provider.appLanguage),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                    color: isSelected
                                        ? (freq == GoogleDriveBackupFrequency.off ? AppColors.coral : AppColors.emerald)
                                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (!provider.isGoogleDriveLinked) {
                                _showConnectGoogleDialog(context, provider);
                                return;
                              }
                              final messenger = ScaffoldMessenger.of(context);
                              final res = await provider.backupToGoogleDrive();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(res.message ?? (res.success ? l10n.backupSavedToast : l10n.backupErrorToast)),
                                  backgroundColor: res.success ? AppColors.emerald : AppColors.coral,
                                ),
                              );
                            },
                            icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                            label: Text(l10n.backupNowAction, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showRestoreGoogleDriveSheet(context, provider),
                            icon: const Icon(Icons.cloud_download_rounded, size: 18),
                            label: Text(l10n.restoreFromDriveAction, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.emerald,
                              side: const BorderSide(color: AppColors.emerald, width: 1.4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 20),

            _buildSectionTitle(l10n.localAndOfflineBackup, isDark),
            _buildCard(isDark, [
              ListTile(
                leading: const Icon(Icons.file_upload_outlined, color: AppColors.emerald),
                title: Text(l10n.exportLocalJson),
                subtitle: Text(l10n.exportLocalJsonDesc, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _exportBackup(context),
              ),
              Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              ListTile(
                leading: const Icon(Icons.file_download_outlined, color: AppColors.blue),
                title: Text(l10n.restoreLocalBackup),
                subtitle: Text(l10n.restoreLocalBackupDesc, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _importBackup(context),
              ),
              Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              ListTile(
                leading: const Icon(Icons.enhanced_encryption_rounded, color: AppColors.violet),
                title: Text(isPersian ? 'خروجی بکاپ رمزدار (.rkz)' : 'Export Encrypted Backup (.rkz)'),
                subtitle: Text(
                  isPersian ? 'رمزنگاری با رمز عبور کاربر (PBKDF2 + AES-256)' : 'Password-protected PBKDF2 + AES-256 archive',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _exportEncryptedRkzBackup(context),
              ),
              Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              ListTile(
                leading: const Icon(Icons.lock_open_rounded, color: AppColors.violet),
                title: Text(isPersian ? 'بازیابی بکاپ رمزدار (.rkz)' : 'Restore Encrypted Backup (.rkz)'),
                subtitle: Text(
                  isPersian ? 'بازگشایی فایل .rkz با رمز عبور و تایید اصالت' : 'Decrypt .rkz file with passphrase',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _importEncryptedRkzBackup(context),
              ),
              Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              ListTile(
                leading: const Icon(Icons.table_view_rounded, color: AppColors.gold),
                title: Text(isPersian ? 'خروجی اکسل / CSV تراکنش‌ها' : 'Export Transactions CSV'),
                subtitle: Text(
                  isPersian ? 'خروجی استاندارد CSV با تاریخ شمسی جهت باز کردن در Excel' : 'Standard UTF-8 BOM CSV for Excel',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _exportCsvTransactions(context),
              ),
            ]),
            const SizedBox(height: 20),

            _buildSectionTitle(l10n.dangerZone, isDark),
            _buildCard(isDark, [
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: AppColors.coral),
                title: Text(
                  l10n.resetAllData,
                  style: const TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(l10n.eraseAllDataDesc, style: const TextStyle(fontSize: 11)),
                trailing: const Icon(Icons.warning_amber_rounded, color: AppColors.coral),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogCtx) => AlertDialog(
                      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          const Icon(Icons.warning_rounded, color: AppColors.coral),
                          const SizedBox(width: 8),
                          Text(l10n.resetDataConfirmTitle),
                        ],
                      ),
                      content: Text(l10n.resetDataConfirmDesc),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(l10n.cancel)),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral, foregroundColor: Colors.white),
                          onPressed: () async {
                            Navigator.pop(dialogCtx);
                            await provider.resetAllData();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.allDataResetToast)),
                              );
                            }
                          },
                          child: Text(l10n.resetAllData),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8, start: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildCard(bool isDark, List<Widget> children) {
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _ConnectGoogleDialog extends StatefulWidget {
  final AppProvider provider;
  const _ConnectGoogleDialog({required this.provider});

  @override
  State<_ConnectGoogleDialog> createState() => _ConnectGoogleDialogState();
}

class _ConnectGoogleDialogState extends State<_ConnectGoogleDialog> {
  late final TextEditingController _emailCtrl;
  late final TextEditingController _tokenCtrl;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.provider.googleDriveEmail ?? '');
    _tokenCtrl = TextEditingController(text: widget.provider.googleDriveApiToken ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.add_to_drive_rounded, color: AppColors.blue),
          const SizedBox(width: 8),
          Text(l10n.connectGoogleDrive),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.googleDriveEmailPrompt, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 14),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.googleEmailLabel,
                hintText: 'example@gmail.com',
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tokenCtrl,
              decoration: InputDecoration(
                labelText: l10n.googleTokenLabel,
                hintText: l10n.googleTokenHint,
                prefixIcon: const Icon(Icons.vpn_key_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkElevated : AppColors.lightElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.folder_outlined, size: 16, color: AppColors.blue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${l10n.storagePathLabel} Google Drive / HesabKetab_Backups',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.provider.isGoogleDriveLinked)
          TextButton(
            onPressed: () {
              widget.provider.disconnectGoogleDrive();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.googleDriveDisconnected)),
              );
            },
            child: Text(l10n.disconnect, style: const TextStyle(color: AppColors.coral)),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: () {
            final email = _emailCtrl.text.trim();
            if (email.contains('@') && email.contains('.')) {
              widget.provider.linkGoogleDrive(email);
              final token = _tokenCtrl.text.trim();
              widget.provider.setGoogleDriveApiToken(token.isNotEmpty ? token : null);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.googleConnectedToast(email))),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.enterValidEmail)),
              );
            }
          },
          child: Text(l10n.saveAndConnect),
        ),
      ],
    );
  }
}

