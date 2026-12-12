import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// The terms of use, in the language in use.
String get termsOfUse => l10n.auth.termsOfUse;

/// Required "I accept the terms of use" checkbox (US-29, US-31).
class TermsField extends FormField<bool> {
  TermsField({super.key, required ValueChanged<bool> onChanged})
      : super(
          initialValue: false,
          validator: (v) => v == true ? null : l10n.auth.mustAcceptTerms,
          builder: (field) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: field.value,
              onChanged: (v) {
                field.didChange(v);
                onChanged(v ?? false);
              },
              title: Wrap(children: [
                Text(l10n.auth.iAgreeTo),
                GestureDetector(
                  onTap: () => showDialog<void>(
                    context: field.context,
                    builder: (context) => AlertDialog(
                      title: Text(l10n.auth.termsTitle),
                      content: SingleChildScrollView(child: Text(termsOfUse)),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.auth.close))],
                    ),
                  ),
                  child: Text(
                    l10n.auth.termsLink,
                    style: TextStyle(
                      color: Theme.of(field.context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor: Theme.of(field.context).colorScheme.secondary,
                      decorationThickness: 2,
                    ),
                  ),
                ),
              ]),
            ),
            if (field.hasError)
              Text(field.errorText!, style: TextStyle(color: Theme.of(field.context).colorScheme.error, fontSize: 12)),
          ]),
        );
}
