# BarberPro 💈

> A barber & salon booking marketplace — clients find barbers on a map and preview hairstyles with AI; barbers run their business; admins run the platform.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![Maps](https://img.shields.io/badge/Google_Maps-4285F4?logo=googlemaps&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Three roles, one Flutter app, a Firebase backend. Clients discover nearby barbers, see their portfolio, book a slot, pay through a wallet, and leave reviews. Barbers manage services, schedule, and earnings. Admins oversee the whole marketplace — all wrapped in a premium iOS "liquid glass" design.

## ✨ Features
- 🗺️ **Map-based discovery** of barbers nearby
- 📅 **Real-time booking** with smart scheduling
- 💇 **AI Stylist** — preview hairstyles on your own photo (Gemini)
- 💳 **Wallet** + promo-code system
- ⭐ Reviews, notifications, and a full **admin panel**
- 🌐 Trilingual: Uzbek / Russian / English

## 🛠️ Tech Stack
- **Languages:** Dart (app), TypeScript (Cloud Functions)
- **Framework:** Flutter (Android, iOS, web)
- **State:** Riverpod
- **Backend:** Firebase — Auth, Firestore, Storage, Messaging, App Check, Remote Config, Cloud Functions
- **AI:** Gemini (image generation) for the AI Stylist
- **Maps:** google_maps_flutter, geolocator, geocoding
- **i18n:** easy_localization

## 📁 Project Structure
```
lib/
├── core/         # theme, routing, services, constants
├── data/         # models, repositories, Firebase sources
├── features/     # auth, booking, ai_stylist, wallet, admin, …
├── widgets/      # shared widgets
└── main*.dart    # client / admin / landing entry points
functions/        # Firebase Cloud Functions (TypeScript)
assets/translations/   # uz / ru / en
```

## 🚀 Getting Started
```bash
flutter pub get
cp .env.example .env              # add GEMINI_API_KEY
flutter run                       # development

# release
flutter build apk --release       # / flutter build ipa
flutter build web --release       # then: firebase deploy --only hosting

# backend
cd functions && npm install && firebase deploy --only functions
```

> The AI Stylist reads `GEMINI_API_KEY` from `.env` (see `.env.example`). The free tier offers 3 generations/month per user; promo codes unlock unlimited use.

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
