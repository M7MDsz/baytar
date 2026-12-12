part of '../l10n.dart';

/// Booking an appointment, the owner's appointments and one appointment's page (US-11, US-13, US-14).
class BookingStrings extends _Strings {
  const BookingStrings(super.isEnglish);

  // Booking screen.
  String bookTitle(String? vetName) => _t(
        vetName == null ? 'حجز موعد' : 'حجز موعد مع $vetName',
        vetName == null ? 'Book an appointment' : 'Book with $vetName',
      );
  String get chooseTimeStep => _t('1. اختر الموعد', '1. Choose a time');
  String get chooseCaseStep => _t('2. اختر الحالة', '2. Choose a case');
  String get noBookableCase => _t(
        'لا توجد حالة مرسلة بدون موعد. أرسل حالة لحيوانك أولاً.',
        'You have no submitted case without an appointment. Submit a case for your animal first.',
      );
  String selectedTime(String when) => _t('الموعد المختار: $when', 'Selected time: $when');
  String get confirmBooking => _t('تأكيد الحجز', 'Confirm booking');
  String get chooseTimeAndCaseFirst => _t('اختر الموعد والحالة أولاً', 'Choose a time and a case first');
  String get bookingConfirmed => _t('تم تأكيد الحجز', 'Booking confirmed');
  String bookedFor(String when, String? vetName) => _t(
        'موعدك $when${vetName == null ? '' : ' مع $vetName'}.',
        vetName == null ? 'Your appointment is set for $when.' : 'Your appointment with $vetName is set for $when.',
      );
  String get ok => _t('حسناً', 'OK');

  // Slot picker.
  String get noFreeSlots => _t('لا توجد مواعيد متاحة لهذا الطبيب حالياً.', 'This vet has no available times right now.');

  // Server refusals when booking.
  String get slotUnavailable =>
      _t('لم يعد هذا الموعد متاحاً. اختر موعداً آخر.', 'This time is no longer available. Please choose another one.');
  String get caseNotSubmitted =>
      _t('يجب إرسال الحالة قبل حجز موعد لها.', 'Submit the case before booking an appointment for it.');
  String get caseAlreadyBooked => _t('لهذه الحالة موعد محجوز بالفعل.', 'This case already has a booked appointment.');
  String get caseNotFound => _t('لم يتم العثور على الحالة.', "We couldn't find this case.");

  // My appointments.
  String get myAppointments => _t('مواعيدي', 'My appointments');
  String get upcomingTab => _t('القادمة', 'Upcoming');
  String get pastTab => _t('السجل', 'Past');
  String get noUpcoming =>
      _t('لا توجد مواعيد قادمة.\nاحجز موعداً من صفحة الأطباء.', 'No upcoming appointments.\nBook one from the Vets page.');
  String get noPast => _t('لا توجد مواعيد سابقة.', 'No past appointments.');
  String get findVet => _t('الأطباء', 'Find a vet');

  /// A follow-up (US-41) says so under its time.
  String followUpTime(String when) => _t('$when · متابعة', '$when · Follow-up');

  // Appointment status.
  String get statusCanceled => _t('ملغى', 'Canceled');
  String get statusCompleted => _t('مكتمل', 'Completed');
  String get statusVetMissed => _t('لم ينضم الطبيب', "Vet didn't join");
  String get statusYouMissed => _t('لم تنضم', "You didn't join");
  String get statusEnded => _t('انتهى', 'Ended');
  String get statusUpcoming => _t('قادم', 'Upcoming');
  String get statusInProgress => _t('جارية الآن', 'In progress');

  // Appointment page.
  String get appointmentDetails => _t('تفاصيل الموعد', 'Appointment details');
  String get timeLabel => _t('الموعد', 'Date and time');
  String get vetLabel => _t('الطبيب', 'Vet');
  String get animalLabel => _t('الحيوان', 'Animal');
  String get caseNumberLabel => _t('رقم الحالة', 'Case number');
  String get statusLabel => _t('الحالة', 'Status');
  String get joinConsultation => _t('الانضمام إلى الاستشارة', 'Join consultation');
  String get reschedule => _t('تغيير الموعد', 'Reschedule');
  String get cancelAppointment => _t('إلغاء الموعد', 'Cancel appointment');
  String get cancelQuestion => _t(
        'هل تريد إلغاء هذا الموعد؟ سيصبح الوقت متاحاً لغيرك.',
        'Do you want to cancel this appointment? The time will open up for someone else.',
      );
  String get confirmCancel => _t('تأكيد الإلغاء', 'Confirm cancellation');
  String get appointmentCanceled => _t('تم إلغاء الموعد', 'Appointment canceled');
  String get viewOutcome => _t('عرض نتيجة الاستشارة', 'View consultation outcome');
}
