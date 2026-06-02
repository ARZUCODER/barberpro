import 'package:flutter/material.dart';

class WebPrivacyScreen extends StatelessWidget {
  const WebPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            "Privacy Policy / Maxfiylik / Конфиденциальность",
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
            _PrivacyContent(lang: 'uz'),
            _PrivacyContent(lang: 'en'),
            _PrivacyContent(lang: 'ru'),
          ],
        ),
      ),
    );
  }
}

class _PrivacyContent extends StatelessWidget {
  final String lang;
  const _PrivacyContent({required this.lang});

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
      case 'en': return 'Privacy Policy';
      case 'ru': return 'Политика конфиденциальности';
      default:   return "Maxfiylik Siyosati";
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
      case 'en': return '''1. General Provisions
This Privacy Policy determines the procedure for collecting, storing, and protecting personal data of users of the BarberPro application.

2. Data We Collect
• Full name
• Phone number
• Location data (only when permission is granted)
• Profile pictures
• Booking history
• Device information (for push notifications)

3. How We Use Your Data
We use collected data to:
• Provide and improve our services
• Connect clients with barbers
• Send booking confirmations and reminders
• Improve application performance and user experience

4. Data Storage
Your data is stored securely on Google Firebase servers. We apply industry-standard security measures to protect your personal information.

5. Data Sharing
We do not sell or share your personal data with third parties, except:
• When required by law
• With your explicit consent
• With service providers who assist in operating our application

6. Your Rights
You have the right to:
• Access your personal data
• Correct inaccurate data
• Request deletion of your account and data
• Withdraw consent at any time

7. Account Deletion
You can request account deletion through the application or by visiting our account deletion page. All your data will be permanently removed within 30 days.

8. Cookies and Analytics
We use anonymous analytics to improve the application. No personally identifiable information is shared with analytics providers.

9. Children's Privacy
Our service is not directed to children under 16. We do not knowingly collect data from children.

10. Contact Us
If you have questions about this Privacy Policy, contact us at: support@barberpro.uz''';

      case 'ru': return '''1. Общие положения
Настоящая Политика конфиденциальности определяет порядок сбора, хранения и защиты персональных данных пользователей приложения BarberPro.

2. Собираемые данные
• Полное имя
• Номер телефона
• Данные о местоположении (только при предоставлении разрешения)
• Фотографии профиля
• История бронирований
• Информация об устройстве (для push-уведомлений)

3. Использование данных
Собранные данные используются для:
• Предоставления и улучшения наших услуг
• Соединения клиентов с барберами
• Отправки подтверждений и напоминаний о записях
• Улучшения работы приложения и пользовательского опыта

4. Хранение данных
Ваши данные надёжно хранятся на серверах Google Firebase. Мы применяем отраслевые стандарты безопасности для защиты вашей личной информации.

5. Передача данных
Мы не продаём и не передаём ваши персональные данные третьим лицам, за исключением:
• Случаев, предусмотренных законом
• При наличии вашего явного согласия
• Поставщикам услуг, которые помогают в работе нашего приложения

6. Ваши права
Вы имеете право:
• Получить доступ к своим персональным данным
• Исправить неточные данные
• Запросить удаление аккаунта и данных
• Отозвать согласие в любое время

7. Удаление аккаунта
Вы можете запросить удаление аккаунта через приложение или на странице удаления аккаунта. Все ваши данные будут безвозвратно удалены в течение 30 дней.

8. Аналитика
Мы используем анонимную аналитику для улучшения приложения. Никакие персонально идентифицируемые данные не передаются поставщикам аналитики.

9. Защита данных детей
Наш сервис не предназначен для лиц младше 16 лет. Мы намеренно не собираем данные детей.

10. Контакты
Если у вас есть вопросы по данной Политике конфиденциальности, свяжитесь с нами: support@barberpro.uz''';

      default: return '''1. Umumiy qoidalar
Ushbu Maxfiylik siyosati BarberPro ilovasi foydalanuvchilarining shaxsiy ma'lumotlarini yig'ish, saqlash va himoya qilish tartibini belgilaydi.

2. Yig'iladigan ma'lumotlar
• To'liq ism
• Telefon raqami
• Joylashuv ma'lumotlari (faqat ruxsat berilganda)
• Profil rasmlari
• Band qilish tarixi
• Qurilma ma'lumotlari (push-bildirishnomalar uchun)

3. Ma'lumotlardan foydalanish
Yig'ilgan ma'lumotlar quyidagi maqsadlarda ishlatiladi:
• Xizmatlarimizni taqdim etish va yaxshilash
• Mijozlarni sartaroshlar bilan bog'lash
• Band qilish tasdiqlashlari va eslatmalarini yuborish
• Ilova ishlashini va foydalanuvchi tajribasini yaxshilash

4. Ma'lumotlarni saqlash
Sizning ma'lumotlaringiz Google Firebase serverlarida xavfsiz saqlanadi. Shaxsiy ma'lumotlaringizni himoya qilish uchun sanoat standartlaridagi xavfsizlik choralarini qo'llaymiz.

5. Ma'lumotlarni ulashish
Biz sizning shaxsiy ma'lumotlaringizni uchinchi shaxslarga sotmaymiz yoki ulashmaymiz, bundan mustasno:
• Qonun talab qilgan hollarda
• Sizning aniq roziligingiz bilan
• Ilovamizni ishlatishda yordam beruvchi xizmat ko'rsatuvchilar bilan

6. Sizning huquqlaringiz
Sizda quyidagi huquqlar mavjud:
• Shaxsiy ma'lumotlaringizga kirishni talab qilish
• Noto'g'ri ma'lumotlarni tuzatish
• Hisobingiz va ma'lumotlaringizni o'chirishni so'rash
• Istalgan vaqtda rozilikni qaytarib olish

7. Hisobni o'chirish
Siz ilovadan yoki hisobni o'chirish sahifamizga tashrif buyurib hisobingizni o'chirishni so'rashingiz mumkin. Barcha ma'lumotlaringiz 30 kun ichida butunlay o'chirib tashlanadi.

8. Analitika
Ilovani yaxshilash uchun anonim analitikadan foydalanamiz. Hech qanday shaxsiy ma'lumot analitika provayderlari bilan ulashilmaydi.

9. Bolalar maxfiyligi
Bizning xizmatimiz 16 yoshdan kichiklarga mo'ljallanmagan. Biz bolalar ma'lumotlarini ongli ravishda to'plamaymiz.

10. Bog'lanish
Ushbu Maxfiylik siyosati bo'yicha savollaringiz bo'lsa, biz bilan bog'laning: support@barberpro.uz''';
    }
  }

  String get _contact {
    switch (lang) {
      case 'en': return 'For data deletion requests, visit: barberpro.uz/delete-account';
      case 'ru': return 'Для запроса на удаление данных: barberpro.uz/delete-account';
      default:   return "Ma'lumotlarni o'chirish uchun: barberpro.uz/delete-account";
    }
  }
}
