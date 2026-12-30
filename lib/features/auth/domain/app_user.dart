import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// A signed-in reader.
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String email,
    required String displayName,
    required DateTime createdAt,

    /// True when the account signs in with Google (no password of its own).
    @Default(false) bool signsInWithGoogle,
  }) = _AppUser;

  const AppUser._();

  /// `TA` for "Tigist Alemu", `T` for "tigist": shown in the avatar.
  String get initials {
    final words = displayName.trim().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (words.isEmpty) return '?';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return (first + last).toUpperCase();
  }
}
