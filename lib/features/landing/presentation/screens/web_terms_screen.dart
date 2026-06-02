import 'package:flutter/material.dart';

class WebTermsScreen extends StatelessWidget {
  const WebTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            "Terms of Service / Foydalanish Shartlari / Условия использования",
            style: TextStyle(fontSize: 14),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: "O'zbek"),
              Tab(text: "English"),
              Tab(text: "Русский"),
            ],
            labelColor: Color(0xFFD4AF37),
            unselectedLabelColor: Colors.white54,
            indicatorColor: Color(0xFFD4AF37),
          ),
        ),
        body: const TabBarView(
          children: [
            _TermsContent(lang: 'uz'),
            _TermsContent(lang: 'en'),
            _TermsContent(lang: 'ru'),
          ],
        ),
      ),
    );
  }
}

class _TermsContent extends StatelessWidget {
  final String lang;
  const _TermsContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD4AF37),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _subtitle,
                style: const TextStyle(fontSize: 14, color: Colors.white54),
              ),
              const SizedBox(height: 32),
              Text(
                _body,
                style: const TextStyle(fontSize: 16, height: 1.8, color: Colors.white70),
              ),
              const SizedBox(height: 40),
              Text(
                _contact,
                style: const TextStyle(fontSize: 14, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _title {
    switch (lang) {
      case 'en': return 'Terms of Service';
      case 'ru': return 'Условия использования';
      default:   return "Foydalanish Shartlari";
    }
  }

  String get _subtitle {
    switch (lang) {
      case 'en': return 'Last updated: January 2026';
      case 'ru': return 'Последнее обновление: январь 2026';
      default:   return "Oxirgi yangilanish: 2026-yil yanvar";
    }
  }

  String get _body {
    switch (lang) {
      case 'en': return '''1. Acceptance of Terms
By downloading or using the BarberPro application, you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use the application.

2. Description of Service
BarberPro is a mobile application that connects clients with barbers and salons, allowing users to book appointments, view barber profiles, and manage their barbershop business.

3. User Accounts
• You must provide accurate and complete information when creating an account.
• You are responsible for maintaining the confidentiality of your account credentials.
• You are responsible for all activities that occur under your account.
• You must be at least 16 years old to use this service.

4. Booking Policy
• Bookings are subject to barber availability.
• Cancellations must be made in a timely manner to avoid inconvenience.
• Both clients and barbers are expected to honor confirmed bookings.

5. User Conduct
You agree not to:
• Violate any applicable laws or regulations.
• Post false, misleading, or offensive content.
• Harass, abuse, or harm other users.
• Attempt to access other users' accounts without authorization.

6. Intellectual Property
All content, trademarks, and data on this application are the property of BarberPro or its licensors.

7. Limitation of Liability
BarberPro is not liable for any direct, indirect, incidental, or consequential damages resulting from your use of the service.

8. Termination
We reserve the right to terminate or suspend accounts that violate these terms without prior notice.

9. Changes to Terms
We may update these terms at any time. Continued use of the application after changes constitutes acceptance of the new terms.''';

      case 'ru': return '''1. Принятие условий
Загружая или используя приложение BarberPro, вы соглашаетесь соблюдать настоящие Условия использования. Если вы не согласны с этими условиями, пожалуйста, не используйте приложение.

2. Описание сервиса
BarberPro — мобильное приложение, которое соединяет клиентов с барберами и салонами, позволяя пользователям бронировать записи, просматривать профили мастеров и управлять своим бизнесом.

3. Учётные записи
• При создании аккаунта необходимо предоставить точные и полные данные.
• Вы несёте ответственность за сохранность учётных данных.
• Вы несёте ответственность за все действия, совершённые в вашем аккаунте.
• Для использования сервиса вам должно быть не менее 16 лет.

4. Политика бронирования
• Бронирование зависит от доступности мастера.
• Отмена записи должна производиться заблаговременно.
• Как клиенты, так и барберы обязаны соблюдать подтверждённые записи.

5. Правила поведения
Вы соглашаетесь не:
• Нарушать применимые законы и нормативные акты.
• Размещать ложный, вводящий в заблуждение или оскорбительный контент.
• Преследовать, оскорблять или причинять вред другим пользователям.
• Пытаться получить несанкционированный доступ к чужим аккаунтам.

6. Интеллектуальная собственность
Всё содержимое, товарные знаки и данные в приложении являются собственностью BarberPro или её лицензиаров.

7. Ограничение ответственности
BarberPro не несёт ответственности за прямой, косвенный, случайный или consequential ущерб, возникший в результате использования сервиса.

8. Прекращение действия
Мы оставляем за собой право без предварительного уведомления заблокировать или удалить аккаунты, нарушающие настоящие условия.

9. Изменения условий
Мы можем обновлять настоящие условия в любое время. Продолжение использования приложения после внесения изменений означает принятие новых условий.''';

      default: return '''1. Shartlarni qabul qilish
BarberPro ilovasini yuklab olish yoki foydalanish orqali siz ushbu Foydalanish Shartlarini qabul qilasiz. Agar siz ushbu shartlarga rozi bo'lmasangiz, iltimos, ilovadan foydalanmang.

2. Xizmat tavsifi
BarberPro — mijozlarni sartaroshlar va salonlar bilan bog'laydigan mobil ilova bo'lib, foydalanuvchilarga band qilish, sartarosh profillarini ko'rish va sartaroshlik biznesini boshqarish imkonini beradi.

3. Foydalanuvchi hisoblari
• Hisob yaratishda aniq va to'liq ma'lumot taqdim etishingiz kerak.
• Hisob ma'lumotlarining maxfiyligini saqlash sizning javobgarligingizda.
• Hisobingiz ostida amalga oshirilgan barcha amallar uchun siz javobgarsiz.
• Xizmatdan foydalanish uchun kamida 16 yoshda bo'lishingiz kerak.

4. Band qilish siyosati
• Band qilish sartaroshning bo'sh vaqtiga bog'liq.
• Bekor qilishlar o'z vaqtida amalga oshirilishi kerak.
• Mijozlar ham, sartaroshlar ham tasdiqlangan uchrashuvlarni hurmat qilishi kerak.

5. Foydalanuvchi xulq-atvori
Siz quyidagilarga rozi bo'lasiz:
• Amaldagi qonun va qoidalarni buzmaslik.
• Yolg'on, chalg'ituvchi yoki haqoratli kontent joylashmaslik.
• Boshqa foydalanuvchilarga zarar yetkazmaslik yoki ta'qib qilmaslik.
• Boshqa foydalanuvchilarning hisoblariga ruxsatsiz kirishga urinmaslik.

6. Intellektual mulk
Ilovadagi barcha kontent, savdo belgilari va ma'lumotlar BarberPro yoki uning litsenziaorlariga tegishli.

7. Javobgarlikni cheklash
BarberPro xizmatdan foydalanish natijasida yuzaga kelgan to'g'ridan-to'g'ri yoki bilvosita zararlar uchun javobgar emas.

8. To'xtatish
Ushbu shartlarni buzgan hisoblarni oldindan ogohlantirmasdan to'xtatib qo'yish yoki bloklash huquqini o'zimizda saqlaymiz.

9. Shartlar o'zgarishi
Biz ushbu shartlarni istalgan vaqtda yangilashimiz mumkin. O'zgarishlardan so'ng ilovadan foydalanishni davom ettirish yangi shartlarni qabul qilish degan ma'noni anglatadi.''';
    }
  }

  String get _contact {
    switch (lang) {
      case 'en': return 'Contact: support@barberpro.uz';
      case 'ru': return 'Контакт: support@barberpro.uz';
      default:   return "Aloqa: support@barberpro.uz";
    }
  }
}
