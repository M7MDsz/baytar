part of '../l10n.dart';

/// Sign in, sign up, email activation, password reset and the account page (US-29, US-30, US-35, US-40).
class AuthStrings extends _Strings {
  const AuthStrings(super.isEnglish);

  // Sign-in page.
  String get tagline => _t('طبيبك البيطري عن بُعد', 'Your vet, wherever you are');
  String get email => _t('البريد الإلكتروني', 'Email');
  String get password => _t('كلمة المرور', 'Password');
  String get showPassword => _t('إظهار', 'Show password');
  String get hidePassword => _t('إخفاء', 'Hide password');
  String get forgotPassword => _t('نسيت كلمة المرور؟', 'Forgot password?');
  String get signIn => _t('تسجيل الدخول', 'Sign in');
  String get signUpAsOwner => _t('إنشاء حساب مالك حيوان', 'Sign up as an animal owner');
  String get registerAsVet => _t('أنا طبيب بيطري، أريد التسجيل', 'Are you a vet? Register here');
  String get enterPassword => _t('أدخل كلمة المرور', 'Enter your password');
  String get wrongCredentials => _t('البريد الإلكتروني أو كلمة المرور غير صحيحة', 'The email or password is incorrect.');
  String get signInLocked => _t(
        'تم إيقاف تسجيل الدخول لهذا الحساب مؤقتاً بعد 5 محاولات خاطئة. حاول بعد 15 دقيقة.',
        'Sign-in to this account is paused after 5 wrong attempts. Try again in 15 minutes.',
      );
  String get serverUnreachable => _t(
        'تعذّر الوصول إلى خادم بيطار. تأكد من اتصال الإنترنت ثم حاول مرة أخرى.',
        "Couldn't reach the Baytar server. Check your internet connection and try again.",
      );
  String get passwordChanged => _t(
        'تم تغيير كلمة المرور وتسجيل الخروج من كل الأجهزة. سجّل الدخول بكلمة المرور الجديدة.',
        'Your password was changed and you were signed out on all devices. Sign in with your new password.',
      );

  // Sign-up page.
  String get createAccountTitle => _t('إنشاء حساب', 'Create account');
  String get fullName => _t('الاسم الكامل', 'Full name');
  String get mobileNumber => _t('رقم الجوال', 'Mobile number');
  String get passwordHelper => _t('8 أحرف على الأقل، حروف وأرقام', 'At least 8 characters, with letters and numbers');
  String get createAccount => _t('إنشاء الحساب', 'Create account');

  // Sign-up refusals.
  String get accountExists => _t('يوجد حساب مسجّل بهذا البريد الإلكتروني', 'An account with this email already exists');
  String get emailInvalid => _t(
        'البريد الإلكتروني غير صالح. تأكد منه وحاول مرة أخرى.',
        "This email address isn't valid. Check it and try again.",
      );
  String get codeNotSent => _t(
        'تعذّر إرسال رمز التحقق الآن، حاول لاحقاً.',
        "We couldn't send the verification code right now. Try again later.",
      );
  String get weakPassword => _t(
        'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل تجمع بين حروف وأرقام.',
        'This password is too weak. Use at least 8 characters with both letters and numbers.',
      );

  // Password reset (US-40).
  String get resetTitle => _t('نسيت كلمة المرور', 'Reset password');
  String get resetIntro =>
      _t('أعد تعيين كلمة المرور برمز يصل إلى بريدك', 'Reset your password with a code sent to your email');
  String get resetCodeStep => _t('أدخل الرمز وكلمة المرور الجديدة', 'Enter the code and your new password');
  String resetCodeSent(String email) => _t(
        'إن كان $email مسجلاً في بيطار فقد أرسلنا إليه رمزاً من 6 أرقام. الرمز صالح لمدة 10 دقائق ولمرة واحدة.',
        "If $email is registered with Baytar, we've sent it a 6-digit code. The code is valid for 10 minutes and can be "
            'used once.',
      );
  String get sixDigitCode => _t('الرمز المكوّن من 6 أرقام', '6-digit code');
  String get newPassword => _t('كلمة المرور الجديدة', 'New password');
  String get newPasswordHelper =>
      _t('8 أحرف على الأقل تجمع بين حروف وأرقام', 'At least 8 characters, mixing letters and numbers');
  String get confirmPassword => _t('تأكيد كلمة المرور', 'Confirm password');
  String get changePassword => _t('تغيير كلمة المرور', 'Change password');
  String get sendCode => _t('إرسال الرمز', 'Send code');
  String get changeEmail => _t('تغيير البريد', 'Change email');
  String resendIn(int seconds) => _t('إعادة الإرسال بعد $seconds ث', 'Resend in ${seconds}s');
  String get resendCode => _t('إعادة إرسال الرمز', 'Resend code');
  String get resetWait => _t(
        'أُرسل رمز قبل قليل. يمكنك طلب رمز جديد بعد دقيقة.',
        'A code was sent a moment ago. You can request a new one in a minute.',
      );
  String get resetInvalidCode => _t('الرمز غير صحيح أو انتهت صلاحيته.', 'The code is incorrect or has expired.');
  String get resetTooManyAttempts =>
      _t('أُدخل رمز خاطئ 5 مرات. اطلب رمزاً جديداً.', 'A wrong code was entered 5 times. Request a new code.');

  // Email activation (US-29).
  String get activateTitle => _t('تفعيل الحساب', 'Activate your account');
  String codeSentTo(String email) => _t(
        'أرسلنا رمزاً من 6 أرقام إلى\n$email\nالرمز صالح لمدة 10 دقائق.',
        'We sent a 6-digit code to\n$email\nThe code is valid for 10 minutes.',
      );
  String get activationCode => _t('رمز التفعيل', 'Activation code');
  String get activate => _t('تفعيل', 'Activate');
  String get codeExpired => _t(
        'الرمز غير صحيح أو انتهت صلاحيته. اطلب رمزاً جديداً.',
        'The code is incorrect or has expired. Request a new one.',
      );
  String get newCodeSent => _t('تم إرسال رمز جديد إلى بريدك', 'A new code was sent to your email');
  String get sendNewCode => _t('إرسال رمز جديد', 'Send a new code');
  String get didNotGetCode => _t('لم يصلك الرمز؟ إعادة الإرسال', "Didn't get the code? Resend");

  // Form checks (sign up, sign in, password reset).
  String get enterFullName => _t('أدخل الاسم الكامل', 'Enter your full name');
  String get nameTooShort => _t('الاسم قصير جداً', 'The name is too short');
  String get enterEmail => _t('أدخل البريد الإلكتروني', 'Enter your email');
  String get invalidEmail => _t('صيغة البريد الإلكتروني غير صحيحة', 'Enter a valid email address');
  String get enterMobile => _t('أدخل رقم الجوال', 'Enter your mobile number');
  String get invalidMobile =>
      _t('رقم الجوال يجب أن يكون 10 أرقام ويبدأ بـ 05', 'The mobile number must be 10 digits and start with 05');
  String get enterNewPassword => _t('أدخل كلمة المرور', 'Enter a password');
  String get passwordTooShort => _t('كلمة المرور 8 أحرف على الأقل', 'The password must be at least 8 characters');
  String get passwordNeedsLettersAndNumbers =>
      _t('كلمة المرور يجب أن تحتوي على حروف وأرقام', 'The password must contain both letters and numbers');
  String get reenterPassword => _t('أعد إدخال كلمة المرور', 'Enter the password again');
  String get passwordsDoNotMatch => _t('كلمتا المرور غير متطابقتين', "The passwords don't match");
  String get enterSixDigitCode => _t('أدخل الرمز المكوّن من 6 أرقام', 'Enter the 6-digit code');

  // Terms of use (US-29, US-31).
  String get iAgreeTo => _t('أوافق على ', 'I agree to the ');
  String get termsLink => _t('شروط الاستخدام', 'terms of use');
  String get termsTitle => _t('شروط الاستخدام', 'Terms of use');
  String get mustAcceptTerms => _t('يجب الموافقة على شروط الاستخدام', 'You must accept the terms of use');
  String get close => _t('إغلاق', 'Close');
  String get termsOfUse => _t(
        '''
باستخدامك تطبيق بيطار فإنك توافق على ما يلي:
• بيطار منصة استشارات بيطرية عن بُعد، ولا تغني عن زيارة العيادة في الحالات الطارئة.
• تلتزم بإدخال معلومات صحيحة عن حيوانك وحالته.
• يقدّم الاستشارات أطباء بيطريون تحقق بيطار من تراخيصهم.
• يمكنك إلغاء الموعد أو تغييره قبل موعده بـ 12 ساعة على الأقل.
• لا يجوز استخدام التطبيق لأي غرض مخالف للأنظمة.
''',
        '''
By using the Baytar app, you agree to the following:
• Baytar is a remote veterinary consultation platform. It does not replace a visit to a clinic in an emergency.
• You will enter accurate information about your animal and its condition.
• Consultations are given by veterinarians whose licenses Baytar has verified.
• You can cancel or reschedule an appointment up to 12 hours before it starts.
• You may not use the app for any purpose that breaks applicable laws and regulations.
''',
      );

  // Account page.
  String get roleOwner => _t('مالك حيوان', 'Animal owner');
  String get roleVet => _t('طبيب بيطري', 'Veterinarian');
  String get roleAdmin => _t('مشرف', 'Admin');
  String get name => _t('الاسم', 'Name');
  String get emailShort => _t('البريد', 'Email');
  String get mobile => _t('الجوال', 'Mobile');
  String get accountType => _t('نوع الحساب', 'Account type');
  String get pushNotifications => _t('الإشعارات الفورية', 'Push notifications');
  String get pushNotificationsHint =>
      _t('عند إيقافها تبقى الإشعارات ظاهرة داخل التطبيق', "When off, you'll still see notifications inside the app");
  String get signOut => _t('تسجيل الخروج', 'Sign out');
  String get signOutQuestion => _t('هل تريد تسجيل الخروج من بيطار؟', 'Do you want to sign out of Baytar?');
  String get signOutConfirm => _t('خروج', 'Sign out');
}
