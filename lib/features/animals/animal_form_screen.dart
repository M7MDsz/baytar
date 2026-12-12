import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';
import '../../core/catalog.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/navigation.dart';
import '../../core/storage.dart';
import '../../core/validators.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import 'animal.dart';
import 'animal_photo.dart';
import 'animals_repository.dart';

/// US-01 (create) and US-02 (edit, when [animalId] is given).
class AnimalFormScreen extends StatefulWidget {
  const AnimalFormScreen({super.key, this.animalId});

  final String? animalId;

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _form = GlobalKey<FormState>();
  final _repo = AnimalsRepository();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _conditions = TextEditingController();
  final _allergies = TextEditingController();
  String? _species;
  String? _sex;
  DateTime? _birthDate;
  String? _photoPath;
  XFile? _newPhoto;
  bool _loading = false;
  bool _saving = false;

  bool get _editing => widget.animalId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _fill(await _repo.byId(widget.animalId!));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fill(Animal a) {
    _name.text = a.name;
    _breed.text = a.breed ?? '';
    _age.text = a.ageYears?.toString() ?? '';
    _weight.text = a.weightKg?.toString() ?? '';
    _conditions.text = a.conditions ?? '';
    _allergies.text = a.allergies ?? '';
    _species = a.species;
    _sex = a.sex;
    _birthDate = a.birthDate;
    _photoPath = a.photoPath;
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (file == null) return;
    final ext = extensionOf(file.name);
    if (!['jpg', 'jpeg', 'png'].contains(ext)) {
      if (mounted) showSnack(context, l10n.animals.photoFormat, error: true);
      return;
    }
    setState(() => _newPhoto = file);
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? now,
      firstDate: DateTime(now.year - 60),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  String? _trimmed(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    // Every invalid field shows its own message; nothing is saved until all are valid.
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _repo.save(
        id: widget.animalId,
        photo: _newPhoto,
        fields: {
          'name': _name.text.trim(),
          'species': _species,
          'sex': _sex,
          'breed': _trimmed(_breed),
          // The database's yyyy-MM-dd in both languages (formatDate shows «Dec 12, 2026» in English).
          'birth_date': _birthDate == null
              ? null
              : dateFormat('yyyy-MM-dd', 'yyyy-MM-dd', localized: false).format(_birthDate!.toLocal()),
          'age_years': _birthDate == null ? num.parse(_age.text.trim()) : null,
          'weight_kg': _trimmed(_weight) == null ? null : num.parse(_weight.text.trim()),
          'conditions': _trimmed(_conditions),
          'allergies': _trimmed(_allergies),
        },
      );
      if (!mounted) return;
      showSnack(context, _editing ? l10n.animals.changesSaved : l10n.animals.profileSaved);
      context.leave('/animals', true);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _age, _weight, _conditions, _allergies]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.animals.editProfile : l10n.animals.newAnimal)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                Center(
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(clipBehavior: Clip.none, children: [
                      _newPhoto != null
                          ? CircleAvatar(radius: 52, backgroundImage: pickedImage(_newPhoto!.path))
                          : AnimalPhoto(path: _photoPath, species: _species, radius: 52),
                      PositionedDirectional(
                        bottom: 0,
                        end: -2,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Palette.juniper,
                            shape: BoxShape.circle,
                            border: Border.all(color: Palette.canvas, width: 3),
                          ),
                          child: const Icon(Icons.photo_camera_outlined, size: 18, color: Colors.white),
                        ),
                      ),
                    ]),
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickPhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.animals.photoOptional),
                ),
                const SizedBox(height: 4),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(labelText: requiredLabel(l10n.animals.name)),
                      validator: (v) => requiredText(v, l10n.animals.nameField),
                    ),
                    gap,
                    DropdownButtonFormField<String>(
                      initialValue: _species,
                      decoration: InputDecoration(labelText: requiredLabel(l10n.animals.species)),
                      items: [
                        for (final e in speciesLabels.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => setState(() => _species = v),
                      validator: (v) => requiredChoice(v, l10n.animals.speciesField),
                    ),
                    gap,
                    TextFormField(controller: _breed, decoration: InputDecoration(labelText: l10n.animals.breed)),
                    gap,
                    FormField<String>(
                      initialValue: _sex,
                      validator: (_) => requiredChoice(_sex, l10n.animals.sex),
                      builder: (field) => InputDecorator(
                        decoration: InputDecoration(
                          labelText: requiredLabel(l10n.animals.sex),
                          errorText: field.errorText,
                        ),
                        child: SegmentedButton<String>(
                          emptySelectionAllowed: true,
                          segments: [
                            for (final e in sexLabels.entries) ButtonSegment(value: e.key, label: Text(e.value)),
                          ],
                          selected: {?_sex},
                          onSelectionChanged: (s) => setState(() => _sex = s.firstOrNull),
                        ),
                      ),
                    ),
                    gap,
                    FormField<void>(
                      validator: (_) => ageOrBirthDate(age: _age.text, birthDate: _birthDate),
                      builder: (field) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 56),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
                              ),
                              onPressed: _pickBirthDate,
                              icon: const Icon(Icons.cake_outlined),
                              label: Text(_birthDate == null ? l10n.animals.birthDate : formatDate(_birthDate!)),
                            ),
                          ),
                          if (_birthDate != null)
                            IconButton(
                              tooltip: l10n.animals.clearDate,
                              onPressed: () => setState(() => _birthDate = null),
                              icon: const Icon(Icons.close),
                            ),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l10n.animals.or)),
                          Expanded(
                            child: TextFormField(
                              controller: _age,
                              enabled: _birthDate == null,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(labelText: l10n.animals.ageInYears),
                            ),
                          ),
                        ]),
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            field.errorText ?? l10n.animals.ageOrBirthDateRequired,
                            style: TextStyle(
                              fontSize: 12,
                              color: field.hasError
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ]),
                    ),
                    gap,
                    TextFormField(
                      controller: _weight,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.animals.weightInKg),
                      validator: (v) => optionalPositiveNumber(v, l10n.animals.weight),
                    ),
                    gap,
                    TextFormField(
                      controller: _conditions,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: l10n.animals.conditions),
                    ),
                    gap,
                    TextFormField(
                      controller: _allergies,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: l10n.animals.allergies),
                    ),
                  ]),
                ),
                const SizedBox(height: 20),
                BusyButton(busy: _saving, onPressed: _save, label: l10n.animals.save),
              ]),
            ),
    );
  }
}
