import 'package:flutter/material.dart';

import '../../core/catalog.dart';
import '../../l10n/l10n.dart';
import 'vet_summary.dart';

Map<int, String> get availabilityLabels => l10n.vets.availability;

/// US-09: choose any combination of specialty, animal type, language and availability.
class VetFiltersSheet extends StatefulWidget {
  const VetFiltersSheet({super.key, required this.initial});

  final VetFilters initial;

  @override
  State<VetFiltersSheet> createState() => _VetFiltersSheetState();
}

class _VetFiltersSheetState extends State<VetFiltersSheet> {
  late String? _specialty = widget.initial.specialty;
  late String? _animalType = widget.initial.animalType;
  late String? _language = widget.initial.language;
  late int? _withinDays = widget.initial.withinDays;

  Widget _group<T>(String title, Map<T, String> options, T? value, ValueChanged<T?> onChanged) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 10),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in options.entries)
            FilterChip(
              label: Text(e.value),
              selected: value == e.key,
              onSelected: (on) => onChanged(on ? e.key : null),
            ),
        ]),
      ]);

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.vets.filterTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Divider(),
            _group(l10n.vets.specialty, specialtyLabels, _specialty, (v) => setState(() => _specialty = v)),
            _group(l10n.vets.animalType, speciesLabels, _animalType, (v) => setState(() => _animalType = v)),
            _group(l10n.vets.language, languageLabels, _language, (v) => setState(() => _language = v)),
            _group(l10n.vets.available, availabilityLabels, _withinDays, (v) => setState(() => _withinDays = v)),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                VetFilters(specialty: _specialty, animalType: _animalType, language: _language, withinDays: _withinDays),
              ),
              child: Text(l10n.vets.apply),
            ),
            TextButton(onPressed: () => Navigator.pop(context, const VetFilters()), child: Text(l10n.vets.clearAll)),
          ]),
        ),
      );
}
