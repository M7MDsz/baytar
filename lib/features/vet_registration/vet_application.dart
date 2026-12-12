import '../../core/storage.dart';
import '../../core/supabase.dart';
import '../../l10n/l10n.dart';

Map<String, String> get vetRegistrationErrors => {
      'license_taken': l10n.vetRegistration.errorLicenseTaken,
      'license_expiry_not_future': l10n.vetRegistration.errorExpiryNotFuture,
      'missing_fields': l10n.vetRegistration.errorMissingFields,
      'already_registered': l10n.vetRegistration.errorAlreadyRegistered,
      'not_a_vet_account': l10n.vetRegistration.errorNotVetAccount,
    };

const maxLicenseBytes = 10 * 1024 * 1024;
const licenseExtensions = {'pdf', 'jpg', 'jpeg', 'png'};

/// Returns the reason, in the language in use, when the license file is not accepted.
String? licenseFileRejection(String extension, int sizeBytes) {
  if (!licenseExtensions.contains(extension.toLowerCase())) return l10n.vetRegistration.licenseWrongType;
  if (sizeBytes > maxLicenseBytes) return l10n.vetRegistration.licenseTooBig;
  return null;
}

/// Professional details collected by US-31; saved after the email code is confirmed.
class VetApplication {
  const VetApplication({
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.licenseFile,
    required this.specialties,
    required this.animalTypes,
    required this.languages,
    required this.gender,
    this.bio,
  });

  final String licenseNumber;
  final DateTime licenseExpiry;
  final PickedFile licenseFile;
  final List<String> specialties;
  final List<String> animalTypes;
  final List<String> languages;

  /// male or female.
  final String gender;
  final String? bio;

  static Future<bool> licenseNumberTaken(String number) async =>
      await db.rpc('license_number_taken', params: {'p_number': number.trim()}) as bool;

  /// Uploads the license and creates the Pending verification profile. Needs a signed-in vet account.
  Future<void> submit() async {
    final ext = licenseFile.extension;
    final path = await uploadPicked(
      'licenses',
      userFilePath('license', ext),
      licenseFile,
      contentType: ext == 'pdf' ? 'application/pdf' : (ext == 'png' ? 'image/png' : 'image/jpeg'),
    );
    final expiry = licenseExpiry;
    await db.rpc('register_vet_profile', params: {
      'p_license_number': licenseNumber.trim(),
      'p_license_expiry': '${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}',
      'p_license_path': path,
      'p_specialties': specialties,
      'p_animal_types': animalTypes,
      'p_languages': languages,
      'p_bio': bio,
      'p_gender': gender,
    });
  }
}
