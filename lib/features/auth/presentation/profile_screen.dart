import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/router/navigation.dart';
import '../../ai/data/ai_notifiers.dart';
import '../../favourites/data/favourites_notifier.dart';
import '../data/auth_notifier.dart';
import '../domain/app_user.dart';

/// The signed-in reader's account: who they are, what is saved in the
/// account, and the actions on it (name, password, sign out, delete).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const _SignedOut()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _Header(user: user),
                    const SizedBox(height: 16),
                    _Stats(user: user),
                    const SizedBox(height: 16),
                    _AccountActions(user: user),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_circle_outlined, size: 48),
            const SizedBox(height: 12),
            const Text('You are not signed in.', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: context.popOrGoHome,
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}

String _monthYear(DateTime date) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  return '${months[date.month - 1]} ${date.year}';
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Text(user.initials, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 12),
        Text(
          user.displayName,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        Text(user.email, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Chip(
          avatar: Icon(
            user.signsInWithGoogle ? Icons.g_mobiledata : Icons.mail_outline,
          ),
          label: Text(
            user.signsInWithGoogle
                ? 'Signed in with Google'
                : 'Signed in with e-mail',
          ),
        ),
        Text(
          'Member since ${_monthYear(user.createdAt)}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// What the account holds: favourites synced to it, and quizzes taken.
class _Stats extends ConsumerWidget {
  const _Stats({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites =
        ref.watch(favouritesProvider).value?.length.toString() ?? '…';
    final quizzes = ref
        .watch(quizResultsProvider)
        .where((r) => r.userId == user.id)
        .length;
    return Row(
      children: [
        Expanded(
          child: _Stat(
            icon: Icons.bookmark_outline,
            value: favourites,
            label: 'Favourites',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Stat(
            icon: Icons.quiz_outlined,
            value: '$quizzes',
            label: 'Quizzes taken',
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          label: '$value $label',
          excludeSemantics: true,
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.headlineSmall),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountActions extends ConsumerWidget {
  const _AccountActions({required this.user});

  final AppUser user;

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(initial: user.displayName),
    );
    if (name == null) return;
    try {
      await ref.read(authProvider.notifier).updateDisplayName(name);
      messenger.showSnackBar(const SnackBar(content: Text('Name changed.')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await _confirm(
      context,
      title: 'Change your password?',
      body:
          'We send a link to ${user.email}. Open it to choose a new '
          'password. You stay signed in on this phone.',
      action: 'Send link',
    );
    if (!sure) return;
    try {
      await ref.read(authProvider.notifier).sendPasswordReset(user.email);
      messenger.showSnackBar(
        SnackBar(content: Text('A link was sent to ${user.email}.')),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await _confirm(
      context,
      title: 'Sign out?',
      body:
          'Your favourites stay in your account and come back when you sign '
          'in again. They are removed from this phone until then.',
      action: 'Sign out',
    );
    if (!sure || !context.mounted) return;
    await ref.read(authProvider.notifier).signOut();
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Signed out. Your favourites stay in your account and come back '
          'when you sign in.',
        ),
      ),
    );
    if (context.mounted) context.popOrGoHome();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await _confirm(
      context,
      title: 'Delete your account?',
      body:
          'Your account and the favourites saved in it are deleted, in the '
          'cloud and on this phone. This cannot be undone. Favourites you '
          'saved as a guest stay.',
      action: 'Delete',
      destructive: true,
    );
    if (!sure) return;
    try {
      await ref.read(authProvider.notifier).deleteAccount();
      messenger.showSnackBar(
        const SnackBar(content: Text('Your account was deleted.')),
      );
      if (context.mounted) context.popOrGoHome();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = Theme.of(context).colorScheme.error;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Change name'),
            subtitle: Text(user.displayName),
            onTap: () => _editName(context, ref),
          ),
          if (!user.signsInWithGoogle) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text('Change password'),
              subtitle: const Text('Get a link by e-mail'),
              onTap: () => _changePassword(context, ref),
            ),
          ],
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context, ref),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: error),
            title: Text('Delete my account', style: TextStyle(color: error)),
            subtitle: const Text('The account and its favourites'),
            onTap: () => _delete(context, ref),
          ),
        ],
      ),
    );
  }
}

/// A yes/no question; true only when the reader taps [action].
Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async {
  final colors = Theme.of(context).colorScheme;
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onError,
                )
              : null,
          child: Text(action),
        ),
      ],
    ),
  );
  return sure ?? false;
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _name.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change name'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'Enter a name.' : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
