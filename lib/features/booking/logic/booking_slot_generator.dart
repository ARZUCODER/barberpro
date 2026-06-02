import 'package:barberpro/data/models/booking_model.dart';

class BookingSlotGenerator {

  /// Berilgan kun uchun bo'sh vaqtlarni hisoblab chiqadi
  static List<DateTime> generateSlots({
    required DateTime selectedDate,
    required Map<String, dynamic> workHours, // {'startTime': '09:00', 'endTime': '18:00', 'days': {...}}
    required List<BookingModel> existingBookings,
    required int serviceDurationMinutes,
    int intervalMinutes = 30, // Har 30 daqiqada slot ochish
  }) {
    final List<DateTime> slots = [];

    // 1. Bugungi kun ish kunimi?
    final daysMap = workHours['days'];
    if (daysMap != null && daysMap[selectedDate.weekday.toString()] != true) {
      return []; // Ish kuni emas
    }

    // 2. Ish vaqtini olish
    final String? startStr = workHours['startTime'];
    final String? endStr = workHours['endTime'];

    if (startStr == null || endStr == null) return [];

    final startParts = startStr.split(':');
    final endParts = endStr.split(':');

    final DateTime workStart = DateTime(
      selectedDate.year, selectedDate.month, selectedDate.day,
      int.parse(startParts[0]), int.parse(startParts[1]),
    );

    final DateTime workEnd = DateTime(
      selectedDate.year, selectedDate.month, selectedDate.day,
      int.parse(endParts[0]), int.parse(endParts[1]),
    );

    // 3. Hozirgi vaqt (faqat BUGUN uchun o'tib ketgan vaqtlarni yashirish uchun)
    final DateTime now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    // 3.1. Faqat faol (bekor qilinmagan) bandliklar.
    final List<BookingModel> activeBookings = existingBookings
        .where((b) =>
            b.status != BookingStatus.cancelled &&
            b.status != BookingStatus.cancelledByBarber)
        .toList();

    final Duration serviceDuration = Duration(minutes: serviceDurationMinutes);

    // 4. Toza, fiksirlangan panjara bo'yicha aylanish: 8:00, 8:30, 9:00 ...
    // Ish boshlanishidan interval qadami bilan ketamiz — mayda daqiqalar (9:50) chiqmaydi.
    DateTime currentSlot = workStart;

    // Slot tugash vaqti ish vaqtidan oshib ketmasligi kerak (slotEnd <= workEnd)
    while (!currentSlot.add(serviceDuration).isAfter(workEnd)) {
      final DateTime slotEnd = currentSlot.add(serviceDuration);

      // 4.1. Faqat bugun uchun: local vaqtdan oldingi slotlarni yashiramiz.
      // Kelajak kunlar uchun barcha slotlar ko'rinaveradi. (Soat 7:30 bo'lsa 8:00 ko'rinadi.)
      if (isToday && currentSlot.isBefore(now)) {
        currentSlot = currentSlot.add(Duration(minutes: intervalMinutes));
        continue;
      }

      // 5. Bandlik bilan kesishishni tekshirish (har bir slot ALOHIDA tekshiriladi,
      // shu sababli bitta bron oldingi bo'sh soatlarni "yeb" yubormaydi).
      bool isBooked = false;
      for (final b in activeBookings) {
        final DateTime bookingStart = b.dateTime;
        final DateTime bookingEnd =
            bookingStart.add(Duration(minutes: b.totalDuration));

        // Kesişish logikasi: (StartA < EndB) && (EndA > StartB)
        if (currentSlot.isBefore(bookingEnd) && slotEnd.isAfter(bookingStart)) {
          isBooked = true;
          break;
        }
      }

      if (!isBooked) {
        slots.add(currentSlot);
      }

      // Har doim toza panjara qadami bilan oldinga.
      currentSlot = currentSlot.add(Duration(minutes: intervalMinutes));
    }

    return slots;
  }
}