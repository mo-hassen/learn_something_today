import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/reminder_service.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/routes.dart';
import '../../articles/presentation/widgets/language_toggle.dart';
import '../../auth/data/auth_notifier.dart';
import '../data/reminder_notifier.dart';
import '../data/settings_notifier.dart';
import '../data/storage_notifier.dart';
import '../domain/app_settings.dart';

/// Language, text size, notifications and the account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Language', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: LanguageToggle(
            selected: settings.preferredLanguage,
            onChanged: notifier.setLanguage,
          ),
        ),
        const SizedBox(height: 24),
        Text('Text size', style: theme.textTheme.titleMedium),
        Slider(
          value: settings.fontScale,
          min: AppSettings.minFontScale,
          max: AppSettings.maxFontScale,
          divisions: 8,
          label: '${(settings.fontScale * 100).round()}%',
          semanticFormatterCallback: (value) =>
              'Text size ${(value * 100).round()} percent',
          onChanged: notifier.setFontScale,
        ),
        const Text('Learn something new every day.'),
        const SizedBox(height: 16),
        const _ReminderSection(),
        const Divider(),
        const _AccountTile(),
        const Divider(),
        const _ClearSavedArticlesTile(),
      ],
    );
  }
}

/// The daily reminder: the switch, its time, and what to do when
/// notifications are not allowed.
class _ReminderSection extends ConsumerWidget {
  const _ReminderSection();

  static const deniedMessage =
      'WikiDaily may not show notifications, so there is no reminder. '
      'Switch it on again and choose Allow.';
  static const blockedMessage =
      'Notifications are blocked for WikiDaily. Allow them in the app '
      'settings, then switch the reminder on.';

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
      helpText: 'Reminder time',
    );
    if (picked == null) return;
    await ref
        .read(dailyReminderProvider.notifier)
        .setTime(hour: picked.hour, minute: picked.minute);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final permission = ref.watch(dailyReminderProvider);
    final reminder = ref.read(dailyReminderProvider.notifier);
    final on = settings.dailyNotification;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Daily article reminder'),
          subtitle: Text(
            on
                ? 'Every day at ${settings.reminderLabel}'
                : 'A notification each day with the article of the day.',
          ),
          value: on,
          onChanged: (enabled) =>
              enabled ? reminder.switchOn() : reminder.switchOff(),
        ),
        if (on)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: const Text('Reminder time'),
            trailing: Text(
              settings.reminderLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            onTap: () => _pickTime(context, ref),
          ),
        if (!on && permission == ReminderPermission.denied)
          const _Notice(text: deniedMessage),
        if (!on && permission == ReminderPermission.blocked)
          _Notice(
            text: blockedMessage,
            action: OutlinedButton(
              onPressed: reminder.openSettings,
              child: const Text('Open app settings'),
            ),
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.notifications_off_outlined,
                color: colors.onSecondaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
              ),
            ],
          ),
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.account_circle_outlined),
        title: const Text('You are not signed in'),
        subtitle: const Text('Sign in to sync your favourites.'),
        trailing: FilledButton(
          onPressed: () => context.push(Routes.signIn),
          child: const Text('Sign in'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.account_circle),
          title: Text(user.displayName),
          subtitle: Text(user.email),
          trailing: OutlinedButton(
            onPressed: () => _signOut(context, ref),
            child: const Text('Sign out'),
          ),
        ),
        TextButton.icon(
          onPressed: () => _deleteAccount(context, ref),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_forever_outlined),
          label: const Text('Delete my account'),
        ),
      ],
    );
  }

  static Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(authProvider.notifier).signOut();
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Signed out. Your favourites stay in your account and come back '
          'when you sign in.',
        ),
      ),
    );
  }

  static Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'Your account and the favourites saved in it are deleted, in the '
          'cloud and on this phone. This cannot be undone. Favourites you '
          'saved as a guest stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await ref.read(authProvider.notifier).deleteAccount();
      messenger.showSnackBar(
        const SnackBar(content: Text('Your account was deleted.')),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

/// Empties what the phone keeps for offline reading; favourites stay.
class _ClearSavedArticlesTile extends ConsumerWidget {
  const _ClearSavedArticlesTile();

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear saved articles?'),
        content: const Text(
          'The articles kept for reading offline are removed from this '
          'phone. Your favourites stay. Articles load again from Wikipedia '
          'when you are online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(savedDataProvider.notifier).clearReadingData();
    messenger.showSnackBar(
      const SnackBar(content: Text('Saved articles cleared.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.cleaning_services_outlined),
      title: const Text('Clear saved articles'),
      subtitle: const Text(
        'Removes articles kept for offline reading. Favourites stay.',
      ),
      onTap: () => _clear(context, ref),
    );
  }
}
