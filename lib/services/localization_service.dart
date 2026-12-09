import 'package:flutter/material.dart';

/// Translates ExamReady's own interface text using the active app locale.
extension ExamReadyLocalization on BuildContext {
  bool get isMalay => Localizations.localeOf(this).languageCode == 'ms';

  String tr(String english, String malay) => isMalay ? malay : english;
}
