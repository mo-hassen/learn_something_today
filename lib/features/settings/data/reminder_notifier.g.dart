// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Switches the daily article reminder on and off, and moves it.
///
/// The notification permission is asked when the reader switches the
/// reminder on, never at start-up. The switch is only saved as on when the
/// permission is given and the reminder is set.

@ProviderFor(DailyReminder)
final dailyReminderProvider = DailyReminderProvider._();

/// Switches the daily article reminder on and off, and moves it.
///
/// The notification permission is asked when the reader switches the
/// reminder on, never at start-up. The switch is only saved as on when the
/// permission is given and the reminder is set.
final class DailyReminderProvider
    extends $NotifierProvider<DailyReminder, ReminderPermission?> {
  /// Switches the daily article reminder on and off, and moves it.
  ///
  /// The notification permission is asked when the reader switches the
  /// reminder on, never at start-up. The switch is only saved as on when the
  /// permission is given and the reminder is set.
  DailyReminderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyReminderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyReminderHash();

  @$internal
  @override
  DailyReminder create() => DailyReminder();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderPermission? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderPermission?>(value),
    );
  }
}

String _$dailyReminderHash() => r'd61b2baeb7b66e1b5ef5c3e6fb86558aaeb21bf8';

/// Switches the daily article reminder on and off, and moves it.
///
/// The notification permission is asked when the reader switches the
/// reminder on, never at start-up. The switch is only saved as on when the
/// permission is given and the reminder is set.

abstract class _$DailyReminder extends $Notifier<ReminderPermission?> {
  ReminderPermission? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ReminderPermission?, ReminderPermission?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReminderPermission?, ReminderPermission?>,
              ReminderPermission?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
