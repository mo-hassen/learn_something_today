import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/reminder_service.dart';
import '../../../core/network/api_config.dart';
import '../../../core/router/routes.dart';
import '../../articles/presentation/widgets/language_toggle.dart';
import '../../auth/data/auth_notifier.dart';
import '../data/reminder_notifier.dart';
import '../data/settings_notifier.dart';
import '../data/storage_notifier.dart';
import '../domain/app_settings.dart';

/// The account, reading, appearance, notifications and the data on the
/// phone, each in its own section.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _AccountCard(),
            const _Section('Reading'),
            // Language at the left edge, theme at the right edge, each with
            // its own title. OverflowBar keeps them in one row while they
            // fit, and puts the theme under the language when they do not
            // (a narrow phone, or large text).
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowSpacing: 16,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Language'),
                    LanguageToggle(
                      selected: settings.preferredLanguage,
                      onChanged: notifier.setLanguage,
                    ),
                  ],
                ),
                // The title centred above the three icons.
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [_Label('Theme'), _ThemeChoice()],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Label('Text size: ${(settings.fontScale * 100).round()}%'),
            Slider(
              value: settings.fontScale,
              min: AppSettings.minFontScale,
              max: AppSettings.maxFontScale,
              divisions: 8,
              // No `label`: the title above shows the value, and with a
              // label TalkBack said it twice (ACCESSIBILITY.md row 6).
              semanticFormatterCallback: (value) =>
                  'Text size ${(value * 100).round()} percent',
              onChanged: notifier.setFontScale,
            ),
            const Text('Learn something new every day.'),
            const _Section('Notifications'),
            const _ReminderSection(),
            const _Section('Data on this phone'),
            const _ClearSavedArticlesTile(),
            const _Section('About'),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline),
              title: Text('WikiDaily ${ApiConfig.appVersion}'),
              subtitle: Text(
                'Articles from Wikipedia, CC BY-SA. A student project of '
                'Addis Ababa University.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A section title, with space above it.
class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// Light, dark, or as the phone is set.
class _ThemeChoice extends ConsumerWidget {
  const _ThemeChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    // Icons only, to fit next to the language; each has a tooltip, which
    // is also what TalkBack reads.
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(
          value: ThemeMode.system,
          icon: Icon(Icons.brightness_auto_outlined),
          tooltip: 'Theme as the phone',
        ),
        ButtonSegment(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode_outlined),
          tooltip: 'Light theme',
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode_outlined),
          tooltip: 'Dark theme',
        ),
      ],
      selected: {mode},
      showSelectedIcon: false,
      // Narrow segments, but each still a 48 dp tap target.
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 48)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
        iconSize: WidgetStatePropertyAll(20),
      ),
      onSelectionChanged: (choice) =>
          ref.read(settingsProvider.notifier).setThemeMode(choice.single),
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

/// The account at the top: the profile for a signed-in reader, the
/// sign-in button for a guest.
class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final colors = Theme.of(context).colorScheme;
    if (user == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.account_circle_outlined, size: 40),
          title: const Text('You are not signed in'),
          subtitle: const Text('Sign in to sync your favourites.'),
          trailing: FilledButton(
            onPressed: () => context.push(Routes.signIn),
            child: const Text('Sign in'),
          ),
        ),
      );
    }
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Text(user.initials),
        ),
        title: Text(user.displayName),
        subtitle: Text(user.email),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.profile),
      ),
    );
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
