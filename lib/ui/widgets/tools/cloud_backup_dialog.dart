import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/cloud_backup_model.dart';
import '../../../services/cloud_backup_service.dart';
import '../../../services/google_auth_service.dart';
import '../../../services/language_service.dart';
import '../../../utils/app_strings.dart';
import 'dart:async';
import '../../theme/syndicate_theme.dart';
import '../../view_models/investigation_view_model.dart';

class CloudBackupDialog extends ConsumerStatefulWidget {
  const CloudBackupDialog({super.key});

  @override
  ConsumerState<CloudBackupDialog> createState() => _CloudBackupDialogState();
}

class _CloudBackupDialogState extends ConsumerState<CloudBackupDialog> {
  bool _isLoading = false;
  DateTime? _lastBackupTime;
  String? _accountEmail;
  StreamSubscription<GoogleSignInAccount?>? _authSubscription;
  StreamSubscription<String?>? _emailSubscription;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
    final authService = ref.read(googleAuthServiceProvider);
    _authSubscription = authService.onCurrentUserChanged.listen((account) {
      if (mounted) {
        setState(() {
          _accountEmail = account?.email ?? authService.currentEmail;
        });
      }
    });
    _emailSubscription = authService.onEmailChanged.listen((email) {
      if (mounted) {
        setState(() {
          _accountEmail = email;
        });
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _emailSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialState() async {
    setState(() => _isLoading = true);
    final authService = ref.read(googleAuthServiceProvider);
    
    final account = await authService.signInSilently();
    final email = account?.email ?? await authService.getSignedInEmail();
    final time = await ref.read(cloudBackupServiceProvider).getLastBackupTime();
    
    if (mounted) {
      setState(() {
        _accountEmail = email;
        _lastBackupTime = time;
        _isLoading = false;
      });
    }
  }

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    final authService = ref.read(googleAuthServiceProvider);
    final account = await authService.signIn();
    final email = account?.email ?? authService.currentEmail ?? await authService.getSignedInEmail();
    if (!mounted) return;
    setState(() {
      _accountEmail = email;
      _isLoading = false;
    });
  }

  Future<void> _signOut() async {
    setState(() => _isLoading = true);
    await ref.read(googleAuthServiceProvider).signOut();
    if (!mounted) return;
    setState(() {
      _accountEmail = null;
      _isLoading = false;
    });
  }

  Future<void> _performBackup(String lang) async {
    setState(() => _isLoading = true);
    final vm = ref.read(investigationViewModelProvider);
    final srs = ref.read(srsCasebookServiceProvider);
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final model = CloudBackupModel(
      unlockedActs: vm.unlockedActs,
      solvedHotspotIds: vm.solvedHotspotIds,
      activeSpecialist: vm.activeSpecialist,
      casebookEntries: srs.allWords,
      appLanguage: lang,
      hasSeenTutorialV1: prefs.getBool('has_seen_tutorial_v1') ?? false,
      timestamp: DateTime.now(),
      storyState: vm.storyState,
    );

    final success = await ref.read(cloudBackupServiceProvider).backupToDrive(model);
    
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.get(success ? 'backup_success' : 'backup_failed', lang)),
        backgroundColor: success ? SyndicateColors.neonCyan : SyndicateColors.neonAmber,
      ),
    );
    if (success) {
      final time = await ref.read(cloudBackupServiceProvider).getLastBackupTime();
      if (!mounted) return;
      setState(() => _lastBackupTime = time);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _performRestore(String lang) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SyndicateColors.background,
        title: Text(AppStrings.get('restore_warning_title', lang), style: const TextStyle(color: SyndicateColors.neonAmber)),
        content: Text(AppStrings.get('restore_warning_body', lang), style: const TextStyle(color: SyndicateColors.textPrimary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppStrings.get('btn_cancel', lang), style: const TextStyle(color: SyndicateColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: SyndicateColors.neonAmber),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppStrings.get('btn_confirm', lang), style: const TextStyle(color: SyndicateColors.background)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    final backup = await ref.read(cloudBackupServiceProvider).restoreFromDrive();
    
    if (!mounted) return;

    if (backup != null) {
      final vm = ref.read(investigationViewModelProvider.notifier);
      vm.restoreFromBackup(
        unlockedActs: backup.unlockedActs,
        solvedHotspotIds: backup.solvedHotspotIds,
        activeSpecialist: backup.activeSpecialist,
        storyState: backup.effectiveStoryState,
      );
      
      ref.read(srsCasebookServiceProvider).restoreFromBackup(backup.casebookEntries);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_tutorial_v1', backup.hasSeenTutorialV1);
      
      if (!mounted) return;

      // Update app language if changed
      if (ref.read(appLanguageProvider) != backup.appLanguage) {
        ref.read(appLanguageProvider.notifier).setLanguage(backup.appLanguage);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('restore_success', lang)),
          backgroundColor: SyndicateColors.neonCyan,
        ),
      );
      
      final time = await ref.read(cloudBackupServiceProvider).getLastBackupTime();
      if (!mounted) return;
      setState(() {
        _lastBackupTime = time;
        _isLoading = false;
      });
      Navigator.of(context).pop(); // Close dialog on success
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('restore_failed', lang)),
          backgroundColor: SyndicateColors.neonAmber,
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(appLanguageProvider);

    return Dialog(
      backgroundColor: SyndicateColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: SyndicateColors.neonCyan, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_sync, color: SyndicateColors.neonCyan),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.get('cloud_backup_title', lang),
                    style: const TextStyle(
                      color: SyndicateColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: SyndicateColors.neonCyan))
            else if (_accountEmail == null) ...[
              ElevatedButton.icon(
                icon: const Icon(Icons.login),
                label: Text(AppStrings.get('btn_sign_in_google', lang)),
                onPressed: _signIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.neonCyan,
                  foregroundColor: SyndicateColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else ...[
              Text(
                _accountEmail!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SyndicateColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _signOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: SyndicateColors.textSecondary,
                  side: const BorderSide(color: SyndicateColors.textSecondary),
                ),
                child: Text(AppStrings.get('btn_sign_out', lang)),
              ),
              const SizedBox(height: 20),
              if (_lastBackupTime != null)
                Text(
                  AppStrings.format('backup_last_time', lang, [
                    '${_lastBackupTime!.year}-${_lastBackupTime!.month.toString().padLeft(2, '0')}-${_lastBackupTime!.day.toString().padLeft(2, '0')} ${_lastBackupTime!.hour.toString().padLeft(2, '0')}:${_lastBackupTime!.minute.toString().padLeft(2, '0')}'
                  ]),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SyndicateColors.neonCyan, fontSize: 12),
                )
              else
                Text(
                  AppStrings.get('backup_no_time', lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SyndicateColors.textMuted, fontSize: 12),
                ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: Text(AppStrings.get('btn_backup_drive', lang)),
                onPressed: () => _performBackup(lang),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.neonCyan,
                  foregroundColor: SyndicateColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.download),
                label: Text(AppStrings.get('btn_restore_drive', lang)),
                onPressed: () => _performRestore(lang),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SyndicateColors.neonAmber,
                  foregroundColor: SyndicateColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppStrings.get('btn_close', lang),
                style: const TextStyle(color: SyndicateColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
