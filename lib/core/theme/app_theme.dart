import 'package:flutter/material.dart';

/// The app's two themes, both made from the green of the icon.
abstract final class AppTheme {
  static const seed = Color(0xFF1B5E20);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed),
    useMaterial3: true,
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
