import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../core/widgets.dart';
import 'l10n.dart';

/// A small pill that switches to the other language, labelled in that language («English» in Arabic, «العربية»
/// in English) so a first-time user can read it. Used at the top of the sign-in page.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.onDark = false});

  /// White on the juniper header instead of juniper on a light page.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : Palette.juniper;
    final other = AppLanguage.instance.isEnglish ? AppLanguage.arabic : AppLanguage.english;
    return Semantics(
      button: true,
      label: l10n.common.switchLanguageHint,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('language-toggle'),
          borderRadius: BorderRadius.circular(999),
          onTap: () => AppLanguage.instance.choose(other),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 14, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: onDark ? Colors.white.withValues(alpha: 0.12) : Palette.surface,
              border: Border.all(color: onDark ? Colors.white.withValues(alpha: 0.35) : Palette.lineStrong),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.translate_rounded, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                l10n.common.switchToOther,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(color: color, fontSize: 14),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The language row on the account page: Arabic or English, saved on this device.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
        child: Row(children: [
          const IconTile(Icons.translate_rounded, size: 40),
          const SizedBox(width: 16),
          Expanded(child: Text(l10n.common.language, style: Theme.of(context).textTheme.titleMedium)),
          SegmentedButton<Locale>(
            key: const ValueKey('language-picker'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: AppLanguage.arabic, label: Text(l10n.common.arabic)),
              ButtonSegment(value: AppLanguage.english, label: Text(l10n.common.english)),
            ],
            selected: {AppLanguage.instance.value},
            onSelectionChanged: (s) => AppLanguage.instance.choose(s.first),
          ),
        ]),
      );
}
