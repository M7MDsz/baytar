import 'package:flutter/widgets.dart';

/// Letters of the right-to-left scripts: Hebrew, Arabic, Syriac, Thaana, NKo and the Arabic presentation forms.
bool _rtlLetter(int c) => (c >= 0x0590 && c <= 0x08FF) || (c >= 0xFB1D && c <= 0xFDFF) || (c >= 0xFE70 && c <= 0xFEFF);

final _letter = RegExp(r'\p{L}', unicode: true);

/// The direction of text someone wrote, from its first letter: Arabic reads right to left, English left to right,
/// whatever the app's language. Digits, spaces and punctuation are skipped. Null when there is no letter, so the
/// page's direction applies. Without it, an English sentence on an Arabic page puts its full stop on the wrong side.
TextDirection? textDirectionOf(String? text) {
  if (text == null) return null;
  for (final rune in text.runes) {
    if (!_letter.hasMatch(String.fromCharCode(rune))) continue;
    return _rtlLetter(rune) ? TextDirection.rtl : TextDirection.ltr;
  }
  return null;
}

/// [text] kept in its own direction inside a line of the app's language (U+2068 … U+2069), as the reminder sheet
/// does for medicine lines: «4 drops» stays whole next to «لمدة».
String isolate(String text) => '\u2068${text.trim()}\u2069';
