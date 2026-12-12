import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/catalog.dart';
import '../../core/errors.dart';
import '../../core/formatting.dart';
import '../../core/session.dart';
import '../../core/storage.dart';
import '../../core/validators.dart';
import '../../core/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_validators.dart';
import '../auth/terms_field.dart';
import '../auth/verify_email_screen.dart';
import 'vet_application.dart';

/// US-31. [completeOnly] is used by a signed-in veterinarian whose professional details were never saved.
class RegisterVetScreen extends StatefulWidget {
  const RegisterVetScreen({super.key, this.completeOnly = false});

  final bool completeOnly;

  @override
  State<RegisterVetScreen> createState() => _RegisterVetScreenState();
}

class _RegisterVetScreenState extends State<RegisterVetScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _license = TextEditingController();
  final _bio = TextEditingController();
  DateTime? _expiry;
  PickedFile? _licenseFile;
  final _specialties = <String>{};
  final _animalTypes = <String>{};
  final _languages = <String>{'ar'};
  String? _gender;
  bool _terms = false;
  bool _busy = false;

  Future<void> _pickLicense() async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);
    final f = files.firstOrNull;
    if (f == null) return;
    final size = await f.length() ?? 0;
    final reason = licenseFileRejection(extensionOf(f.name), size);
    if (!mounted) return;
    if (reason != null) {
      showSnack(context, reason, error: true);
      return;
    }
    // A browser gives no file path, only the file itself: keep its bytes there.
    final path = f.path;
    final file = path != null
        ? PickedFile(name: f.name, size: size, path: path)
        : PickedFile(name: f.name, size: size, bytes: await f.readAsBytes());
    if (!mounted) return;
    setState(() => _licenseFile = file);
  }

  VetApplication _application() => VetApplication(
        licenseNumber: _license.text,
        licenseExpiry: _expiry!,
        licenseFile: _licenseFile!,
        specialties: _specialties.toList(),
        animalTypes: _animalTypes.toList(),
        languages: _languages.toList(),
        gender: _gender!,
        bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
      );

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (await VetApplication.licenseNumberTaken(_license.text)) {
        if (mounted) showSnack(context, vetRegistrationErrors['license_taken']!, error: true);
        return;
      }
      final application = _application();
      if (widget.completeOnly) {
        await application.submit();
        await Session.instance.reload();
        if (mounted) context.go('/vet/profile');
        return;
      }
      final outcome = await AuthRepository().signUp(
        fullName: _name.text,
        email: _email.text,
        mobile: _mobile.text,
        password: _password.text,
        termsAccepted: _terms,
        role: 'vet',
      );
      if (outcome == SignUpOutcome.signedIn) {
        // No emailed code needed: the account is active, so the license step runs now with this session.
        await application.submit();
        await Session.instance.reload();
        if (mounted) context.go('/vet/profile');
        return;
      }
      if (!mounted) return;
      // The email code comes first; the license is saved right after the account is active.
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => VerifyEmailScreen(email: _email.text.trim(), onVerified: application.submit),
      ));
    } on AccountExists catch (e) {
      if (mounted) showSnack(context, signUpErrorMessage(e), error: true);
    } on SignUpRefused catch (e) {
      if (mounted) showSnack(context, signUpErrorMessage(e), error: true);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e, vetRegistrationErrors), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _chips(String title, Map<String, String> options, Set<String> selected) => FormField<void>(
        validator: (_) => selected.isEmpty ? l10n.vetRegistration.chooseAtLeastOne(title) : null,
        builder: (field) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: Text(requiredLabel(title), style: Theme.of(context).textTheme.titleSmall),
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in options.entries)
              FilterChip(
                label: Text(e.value),
                selected: selected.contains(e.key),
                onSelected: (on) => setState(() => on ? selected.add(e.key) : selected.remove(e.key)),
              ),
          ]),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(field.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12.5)),
            ),
        ]),
      );

  @override
  void dispose() {
    for (final c in [_name, _email, _mobile, _password, _license, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final now = DateTime.now();
    // Required; decides the doctor avatar owners see (طبيب or طبيبة).
    final genderField = FormField<String>(
      validator: (_) => requiredChoice(_gender, l10n.vetRegistration.gender),
      builder: (field) => InputDecorator(
        decoration: InputDecoration(
          labelText: requiredLabel(l10n.vetRegistration.gender),
          errorText: field.errorText,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.only(top: 8),
        ),
        child: SegmentedButton<String>(
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 'male', label: Text(l10n.vetRegistration.male), icon: const Icon(Icons.man_outlined)),
            ButtonSegment(value: 'female', label: Text(l10n.vetRegistration.female), icon: const Icon(Icons.woman_outlined)),
          ],
          selected: {?_gender},
          onSelectionChanged: (s) {
            setState(() => _gender = s.firstOrNull);
            field.didChange(_gender);
          },
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.completeOnly ? l10n.vetRegistration.titleComplete : l10n.vetRegistration.titleRegister)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
          if (!widget.completeOnly) ...[
            AppCard(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(controller: _name, decoration: InputDecoration(labelText: requiredLabel(l10n.vetRegistration.fullName)), validator: validateFullName),
                gap,
                genderField,
                gap,
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: requiredLabel(l10n.vetRegistration.email)),
                  validator: validateEmail,
                ),
                gap,
                TextFormField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  maxLength: 10,
                  decoration: InputDecoration(labelText: requiredLabel(l10n.vetRegistration.mobile), hintText: '05XXXXXXXX'),
                  validator: validateMobile,
                ),
                gap,
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: requiredLabel(l10n.vetRegistration.password),
                    helperText: l10n.vetRegistration.passwordHelper,
                  ),
                  validator: validateNewPassword,
                ),
              ]),
            ),
            SectionTitle(l10n.vetRegistration.licenseDetails),
          ],
          AppCard(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (widget.completeOnly) ...[genderField, gap],
              TextFormField(
                controller: _license,
                decoration: InputDecoration(labelText: requiredLabel(l10n.vetRegistration.licenseNumberField)),
                validator: (v) => (v ?? '').trim().isEmpty ? l10n.vetRegistration.enterLicenseNumber : null,
              ),
              gap,
              FormField<void>(
                validator: (_) {
                  if (_expiry == null) return l10n.vetRegistration.chooseLicenseExpiry;
                  if (!_expiry!.isAfter(DateTime(now.year, now.month, now.day))) return vetRegistrationErrors['license_expiry_not_future'];
                  return null;
                },
                builder: (field) => InputDecorator(
                  decoration: InputDecoration(
                    labelText: requiredLabel(l10n.vetRegistration.licenseExpiryField),
                    errorText: field.errorText,
                  ),
                  child: InkWell(
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _expiry ?? now.add(const Duration(days: 365)),
                        firstDate: now,
                        lastDate: DateTime(now.year + 10),
                      );
                      if (d != null) setState(() => _expiry = d);
                    },
                    child: Row(children: [
                      Expanded(
                        child: Text(
                          _expiry == null ? l10n.vetRegistration.chooseDate : formatDate(_expiry!),
                          style: TextStyle(color: _expiry == null ? Palette.muted : Palette.ink),
                        ),
                      ),
                      const Icon(Icons.calendar_today_outlined, size: 20, color: Palette.muted),
                    ]),
                  ),
                ),
              ),
              gap,
              FormField<void>(
                validator: (_) => _licenseFile == null ? l10n.vetRegistration.attachLicenseRequired : null,
                builder: (field) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  OutlinedButton.icon(
                    onPressed: _pickLicense,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
                      backgroundColor: _licenseFile == null ? Palette.canvas : Palette.successSoft,
                      foregroundColor: _licenseFile == null ? Palette.juniper : Palette.success,
                      side: BorderSide(
                        color: field.hasError
                            ? Theme.of(context).colorScheme.error
                            : (_licenseFile == null ? Palette.lineStrong : Palette.success),
                      ),
                    ),
                    icon: Icon(_licenseFile == null ? Icons.upload_file : Icons.check_circle),
                    label: Text(
                      _licenseFile == null ? l10n.vetRegistration.attachLicense : l10n.vetRegistration.licenseAttached,
                    ),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(field.errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12.5)),
                    ),
                ]),
              ),
              _chips(l10n.vetRegistration.specialties, specialtyLabels, _specialties),
              _chips(l10n.vetRegistration.animalsTreated, speciesLabels, _animalTypes),
              _chips(l10n.vetRegistration.languages, languageLabels, _languages),
              gap,
              TextFormField(
                controller: _bio,
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(labelText: l10n.vetRegistration.bioField),
              ),
              if (!widget.completeOnly) ...[gap, TermsField(onChanged: (v) => _terms = v)],
            ]),
          ),
          const SizedBox(height: 20),
          BusyButton(
            busy: _busy,
            onPressed: _submit,
            label: widget.completeOnly ? l10n.vetRegistration.submitForVerification : l10n.vetRegistration.signUp,
          ),
          const SizedBox(height: 14),
          NoticeBanner(
            l10n.vetRegistration.pendingNotice,
            icon: Icons.hourglass_top,
            tone: Tone.accent,
          ),
        ]),
      ),
    );
  }
}
