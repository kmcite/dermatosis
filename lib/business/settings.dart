import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

final settingsProvider = ChangeNotifierProvider<SettingsProvider>(create: 
  (_) => SettingsProvider(),
);

class SettingsProvider with ChangeNotifier {
  bool dark = false;
  ThemeMode? themeMode;
  String clinicName = '';
  void set({
    bool? dark,
    ThemeMode? themeMode,
    String? clinicName,
  }) {
    this.dark = dark ?? this.dark;
    this.themeMode = themeMode ?? this.themeMode;
    this.clinicName = clinicName ?? this.clinicName;
    notifyListeners();
  }
}
