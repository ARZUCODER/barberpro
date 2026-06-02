import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onDocumentCreated, onDocumentUpdated } from "firebase-functions/v2/firestore";
import { onSchedule } from "firebase-functions/v2/scheduler";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import { GoogleGenerativeAI } from "@google/generative-ai";

// Firebase Adminni ishga tushirish
admin.initializeApp();
const db = admin.firestore();

// Gemini API key — Remote Config orqali olinadi (Firebase Console → Remote Config)
let _cachedGeminiKey = "";
let _cacheExpiry = 0;

async function getGeminiApiKey(): Promise<string> {
    const now = Date.now();
    if (_cachedGeminiKey && now < _cacheExpiry) return _cachedGeminiKey;
    try {
        const template = await admin.remoteConfig().getTemplate();
        const param = template.parameters["gemini_api_key"];
        const val = (param?.defaultValue as { value?: string } | undefined)?.value ?? "";
        _cachedGeminiKey = val;
        _cacheExpiry = now + 60 * 60 * 1000; // 1 soat cache
        return _cachedGeminiKey;
    } catch (e) {
        logger.warn("Remote Config dan Gemini API key olib bo'lmadi", e);
        return _cachedGeminiKey; // eski cache qaytariladi
    }
}

// --- YORDAMCHI FUNKSIYALAR ---

// Subcollection dokumentlarini bo'lib-bo'lib o'chirish (max 499 per batch)
const deleteSubcollection = async (
    parentRef: admin.firestore.DocumentReference,
    subcollectionName: string
): Promise<void> => {
    const snapshot = await parentRef.collection(subcollectionName).get();
    if (snapshot.empty) return;
    const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
    for (let i = 0; i < snapshot.docs.length; i += 499) {
        chunks.push(snapshot.docs.slice(i, i + 499));
    }
    for (const chunk of chunks) {
        const b = db.batch();
        chunk.forEach((doc) => b.delete(doc.ref));
        await b.commit();
    }
};

type Lang = "uz" | "ru" | "en";

const NOTIF_STRINGS: { [key: string]: { uz: string; ru: string; en: string } } = {
    notif_newBooking_title: {
        uz: "Yangi mijoz! 💇‍♂️",
        ru: "Новый клиент! 💇‍♂️",
        en: "New client! 💇‍♂️",
    },
    notif_newBooking_body: {
        uz: "{name} {date} kuni soat {time} ga yozildi.",
        ru: "{name} записался на {date} в {time}.",
        en: "{name} booked for {date} at {time}.",
    },
    notif_bookingConfirmed_title: {
        uz: "Buyurtma tasdiqlandi ✅",
        ru: "Запись подтверждена ✅",
        en: "Booking confirmed ✅",
    },
    notif_bookingConfirmed_body: {
        uz: "{name} buyurtmangizni tasdiqladi.",
        ru: "{name} подтвердил вашу запись.",
        en: "{name} confirmed your booking.",
    },
    notif_bookingCancelledByBarber_title: {
        uz: "Buyurtma bekor qilindi ❌",
        ru: "Запись отменена ❌",
        en: "Booking cancelled ❌",
    },
    notif_bookingCancelledByBarber_body: {
        uz: "{name} buyurtmangizni bekor qildi. Sabab: {reason}",
        ru: "{name} отменил вашу запись. Причина: {reason}",
        en: "{name} cancelled your booking. Reason: {reason}",
    },
    notif_bookingCancelledByClient_title: {
        uz: "Mijoz buyurtmani bekor qildi",
        ru: "Клиент отменил запись",
        en: "Client cancelled the booking",
    },
    notif_bookingCancelledByClient_body: {
        uz: "{name} o'z buyurtmasini bekor qildi.",
        ru: "{name} отменил свою запись.",
        en: "{name} cancelled their booking.",
    },
    notif_bonusAdded_title: {
        uz: "🎉 +{coins} bonus tanga!",
        ru: "🎉 +{coins} бонусных монет!",
        en: "🎉 +{coins} bonus coins!",
    },
    notif_bonusAdded_body: {
        uz: "Buyurtmani yakunlaganingiz uchun hisobingizga {coins} tanga qo'shildi.",
        ru: "За завершённую запись вам начислено {coins} монет.",
        en: "You earned {coins} coins for completing the booking.",
    },
    notif_newReview_title: {
        uz: "Yangi izoh ⭐",
        ru: "Новый отзыв ⭐",
        en: "New review ⭐",
    },
    notif_newReview_body: {
        uz: "{name} sizga {rating} yulduzli izoh qoldirdi.",
        ru: "{name} оставил вам отзыв на {rating} звёзд.",
        en: "{name} left you a {rating}-star review.",
    },
    notif_reminder1h_title: {
        uz: "Eslatma ⏰",
        ru: "Напоминание ⏰",
        en: "Reminder ⏰",
    },
    notif_reminder1h_body: {
        uz: "{name} bilan navbatingizga 1 soat qoldi (soat {time}).",
        ru: "До записи к {name} остался 1 час (в {time}).",
        en: "1 hour left until your appointment with {name} (at {time}).",
    },
    notif_reminder30m_title: {
        uz: "Eslatma ⏰",
        ru: "Напоминание ⏰",
        en: "Reminder ⏰",
    },
    notif_reminder30m_body: {
        uz: "{name} bilan navbatingizga 30 daqiqa qoldi (soat {time}).",
        ru: "До записи к {name} осталось 30 минут (в {time}).",
        en: "30 minutes left until your appointment with {name} (at {time}).",
    },
    notif_timeUp_title: {
        uz: "Navbat vaqti bo'ldi 💈",
        ru: "Время записи наступило 💈",
        en: "Appointment time 💈",
    },
    notif_timeUp_body: {
        uz: "{name} bilan navbatingiz vaqti keldi.",
        ru: "Наступило время вашей записи к {name}.",
        en: "It's time for your appointment with {name}.",
    },
    notif_leaveReview_title: {
        uz: "Xizmat yakunlandi ✅",
        ru: "Услуга завершена ✅",
        en: "Service completed ✅",
    },
    notif_leaveReview_body: {
        uz: "{name} xizmatni yakunladi. Iltimos, izoh qoldiring ⭐",
        ru: "{name} завершил услугу. Пожалуйста, оставьте отзыв ⭐",
        en: "{name} completed the service. Please leave a review ⭐",
    },
};

const translate = (lang: string, key: string, args: { [k: string]: string } = {}): string => {
    const l: Lang = (["uz", "ru", "en"].includes(lang) ? lang : "uz") as Lang;
    let str = NOTIF_STRINGS[key]?.[l] ?? NOTIF_STRINGS[key]?.uz ?? key;
    for (const [k, v] of Object.entries(args)) {
        str = str.replace(new RegExp(`\\{${k}\\}`, "g"), v);
    }
    return str;
};

const notifyUser = async (
    userId: string,
    titleKey: string,
    bodyKey: string,
    args: { [k: string]: string },
    data: { [key: string]: string }
) => {
    if (!userId) return;
    try {
        const userDoc = await db.collection("users").doc(userId).get();
        const userData = userDoc.data();
        const lang = (userData?.languageCode as string) || "uz";

        const title = translate(lang, titleKey, args);
        const body = translate(lang, bodyKey, args);

        await db.collection("users").doc(userId).collection("notifications").add({
            title,
            body,
            titleKey,
            bodyKey,
            args,
            data,
            isRead: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        if (userData?.fcmToken) {
            await admin.messaging().send({
                token: userData.fcmToken,
                notification: { title, body },
                data: data,
                android: {
                    priority: "high",
                    notification: {
                        sound: "default",
                        clickAction: "FLUTTER_NOTIFICATION_CLICK",
                    },
                },
                apns: {
                    payload: {
                        aps: {
                            sound: "default",
                            badge: 1,
                        },
                    },
                },
            });
        }
    } catch (error) {
        logger.error(`Failed to notify user ${userId}`, error);
    }
};


// --- ASOSIY FUNKSIYALAR ---

// 1. AI STILIST (Gemini Vision)
export const generateStyleAI = onCall({ region: "us-central1", timeoutSeconds: 60, memory: "512MiB" }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Tizimga kirish talab qilinadi.");

    const uid = request.auth.uid;
    const { imageBase64 } = request.data;

    if (!imageBase64) throw new HttpsError("invalid-argument", "Rasm ma'lumotlari yetishmayapti.");

    try {
        // Remote Config dan API keyni olish va model yaratish
        const apiKey = await getGeminiApiKey();
        if (!apiKey) throw new HttpsError("failed-precondition", "Gemini API key sozlanmagan.");
        const genAI = new GoogleGenerativeAI(apiKey);
        const model = genAI.getGenerativeModel({ model: "gemini-1.5-flash" });
        const prompt = `
            You are a professional hair stylist AI.
            Analyze the face shape, skin tone, and hair texture from the image.
            Suggest 3 distinct, modern hairstyles that would perfectly suit this person.
            For each style, provide a name and a short description of why it fits.
            Format the output as valid JSON:
            {
              "analysis": "Brief face analysis...",
              "styles": [
                {"name": "Style Name", "description": "Why it fits..."}
              ]
            }
            Return ONLY JSON, no markdown blocks.
        `;

        const result = await model.generateContent([prompt, { inlineData: { data: imageBase64, mimeType: "image/jpeg" } }]);
        const response = await result.response;
        const text = response.text();

        // JSON formatini tozalash
        const cleanText = text.replace(/```json/g, "").replace(/```/g, "").trim();

        // AI ishlatilgan vaqtni yozib qo'yish (Limit uchun)
        await db.collection("users").doc(uid).update({
            lastAiUse: admin.firestore.FieldValue.serverTimestamp()
        });

        return { success: true, data: JSON.parse(cleanText) };
    } catch (error: any) {
        logger.error("AI Error", error);
        throw new HttpsError("internal", error.message || "AI xatolik yuz berdi.");
    }
});


// 2. YANGI BUYURTMA (TRIGGER) - Sartaroshga xabar berish
export const handleNewBooking = onDocumentCreated("bookings/{bookingId}", async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const booking = snapshot.data();
    const bookingId = event.params.bookingId;

    if (!booking.barberId || !booking.clientId) return;

    // Parse time directly from ISO string to avoid UTC misinterpretation
    // booking.dateTime is stored as local Tashkent time without timezone suffix
    const isoStr = booking.dateTime as string;
    const datePart = isoStr.split('T')[0];
    const timePart = isoStr.split('T')[1]?.substring(0, 5) ?? "";
    const [, month, day] = datePart.split('-').map(Number);
    const dateString = `${String(day).padStart(2, "0")}.${String(month ?? 1).padStart(2, "0")}`;

    const data = { type: "new_booking", bookingId: bookingId, click_action: "FLUTTER_NOTIFICATION_CLICK" };

    await notifyUser(
        booking.barberId,
        "notif_newBooking_title",
        "notif_newBooking_body",
        { name: booking.clientName || "Mijoz", date: dateString, time: timePart },
        data
    );
});


// 3. BUYURTMA HOLATI O'ZGARISHI (TRIGGER)
export const onBookingStatusUpdate = onDocumentUpdated("bookings/{bookingId}", async (event) => {
    if (!event.data) return;

    const before = event.data.before.data();
    const after = event.data.after.data();

    // Agar status o'zgarmagan bo'lsa, to'xtatamiz
    if (before.status === after.status) return;

    const bookingId = event.params.bookingId;
    const clientId = after.clientId;
    const barberId = after.barberId;

    let targetUserId: string | null = null;
    let titleKey = "";
    let bodyKey = "";
    let args: { [k: string]: string } = {};
    const data = { type: "booking_update", bookingId: bookingId, click_action: "FLUTTER_NOTIFICATION_CLICK" };

    if (after.status === "confirmed") {
        targetUserId = clientId;
        titleKey = "notif_bookingConfirmed_title";
        bodyKey = "notif_bookingConfirmed_body";
        args = { name: after.barberName || "" };
    } else if (after.status === "cancelledByBarber") {
        targetUserId = clientId;
        titleKey = "notif_bookingCancelledByBarber_title";
        bodyKey = "notif_bookingCancelledByBarber_body";
        args = { name: after.barberName || "", reason: after.cancellationReason || "—" };
    } else if (after.status === "cancelled") {
        targetUserId = barberId;
        titleKey = "notif_bookingCancelledByClient_title";
        bodyKey = "notif_bookingCancelledByClient_body";
        args = { name: after.clientName || "" };
    } else if (after.status === "completed") {
        const coinsToAdd = 10;
        await db.collection("users").doc(clientId).update({
            bonusCoins: admin.firestore.FieldValue.increment(coinsToAdd)
        });

        await notifyUser(
            clientId,
            "notif_bonusAdded_title",
            "notif_bonusAdded_body",
            { coins: String(coinsToAdd) },
            { type: "bonus_added", click_action: "FLUTTER_NOTIFICATION_CLICK" }
        );

        // Ask the client to leave a review now that the service is finished.
        await notifyUser(
            clientId,
            "notif_leaveReview_title",
            "notif_leaveReview_body",
            { name: after.barberName || "" },
            { type: "leave_review", bookingId: bookingId, click_action: "FLUTTER_NOTIFICATION_CLICK" }
        );
    }

    if (targetUserId) {
        await notifyUser(targetUserId, titleKey, bodyKey, args, data);
    }
});


// 4. YANGI IZOH (TRIGGER) - Reytingni hisoblash
export const onNewReview = onDocumentCreated("users/{barberId}/reviews/{reviewId}", async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const review = snapshot.data();
    const barberId = event.params.barberId;
    const barberRef = db.collection("users").doc(barberId);

    // Tranzaktsiya orqali o'rtacha reytingni hisoblash
    await db.runTransaction(async (transaction) => {
        const reviewsSnapshot = await transaction.get(barberRef.collection("reviews"));
        let totalRating = 0;

        reviewsSnapshot.forEach((doc) => {
            totalRating += doc.data().rating;
        });

        const averageRating = reviewsSnapshot.size > 0 ? totalRating / reviewsSnapshot.size : 0;

        transaction.update(barberRef, {
            averageRating: parseFloat(averageRating.toFixed(1)),
            reviewCount: reviewsSnapshot.size,
        });
    });

    const data = { type: "new_review", barberId: barberId, click_action: "FLUTTER_NOTIFICATION_CLICK" };

    await notifyUser(
        barberId,
        "notif_newReview_title",
        "notif_newReview_body",
        { name: review.clientName || "", rating: String(review.rating ?? "") },
        data
    );
});


// 4b. BUYURTMA ESLATMALARI (SCHEDULED)
// Runs every 5 minutes and sends "1 hour left", "30 minutes left" and
// "time has come" reminders for confirmed bookings. Booking.dateTime is stored
// as local Tashkent time (UTC+5) without a timezone suffix.
const TASHKENT_OFFSET_MS = 5 * 60 * 60 * 1000;

export const sendBookingReminders = onSchedule(
    { schedule: "every 5 minutes", region: "us-central1", timeZone: "Asia/Tashkent" },
    async () => {
        const now = Date.now();
        // Build a local-time window (stored strings sort chronologically).
        const lower = new Date(now + TASHKENT_OFFSET_MS - 20 * 60 * 1000)
            .toISOString().substring(0, 19);
        const upper = new Date(now + TASHKENT_OFFSET_MS + 70 * 60 * 1000)
            .toISOString().substring(0, 19);

        const snap = await db.collection("bookings")
            .where("dateTime", ">=", lower)
            .where("dateTime", "<=", upper)
            .get();

        for (const doc of snap.docs) {
            const b = doc.data();
            if (b.status !== "confirmed") continue;
            if (!b.clientId) continue;

            const isoStr = b.dateTime as string;
            const timePart = isoStr.split("T")[1]?.substring(0, 5) ?? "";
            // Convert stored Tashkent-local time back to a real UTC epoch.
            const epoch = Date.parse(isoStr + "Z") - TASHKENT_OFFSET_MS;
            if (isNaN(epoch)) continue;
            const minutesUntil = (epoch - now) / 60000;

            const name = b.barberName || "";
            const updates: { [k: string]: boolean } = {};

            if (!b.reminder1hSent && minutesUntil <= 65 && minutesUntil > 40) {
                await notifyUser(b.clientId, "notif_reminder1h_title", "notif_reminder1h_body",
                    { name, time: timePart },
                    { type: "booking_reminder", bookingId: doc.id, click_action: "FLUTTER_NOTIFICATION_CLICK" });
                updates.reminder1hSent = true;
            } else if (!b.reminder30mSent && minutesUntil <= 35 && minutesUntil > 10) {
                await notifyUser(b.clientId, "notif_reminder30m_title", "notif_reminder30m_body",
                    { name, time: timePart },
                    { type: "booking_reminder", bookingId: doc.id, click_action: "FLUTTER_NOTIFICATION_CLICK" });
                updates.reminder30mSent = true;
            } else if (!b.timeUpSent && minutesUntil <= 5 && minutesUntil > -20) {
                await notifyUser(b.clientId, "notif_timeUp_title", "notif_timeUp_body",
                    { name },
                    { type: "booking_timeup", bookingId: doc.id, click_action: "FLUTTER_NOTIFICATION_CLICK" });
                updates.timeUpSent = true;
            }

            if (Object.keys(updates).length > 0) {
                await doc.ref.update(updates);
            }
        }
    }
);


// 5. HISOBNI TO'LIQ O'CHIRISH (CALLABLE)
export const deleteAccountFully = onCall({ region: "us-central1" }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Tizimga kirish talab qilinadi.");

    const uid = request.auth.uid;

    try {
        const userRef = db.collection("users").doc(uid);

        // Subcollectionlarni o'chirish (batch.delete faqat hujjatni o'chiradi, ichidagilarni emas)
        await deleteSubcollection(userRef, "services");
        await deleteSubcollection(userRef, "notifications");
        await deleteSubcollection(userRef, "reviews");

        // O'chiriladigan barcha hujjatlarni yig'ish
        const docsToDelete: admin.firestore.DocumentReference[] = [userRef];

        const clientBookings = await db.collection("bookings").where("clientId", "==", uid).get();
        clientBookings.forEach((doc) => docsToDelete.push(doc.ref));

        const barberBookings = await db.collection("bookings").where("barberId", "==", uid).get();
        barberBookings.forEach((doc) => docsToDelete.push(doc.ref));

        // 499 tadan bo'lib o'chirish (Firestore batch limiti 500)
        for (let i = 0; i < docsToDelete.length; i += 499) {
            const chunk = docsToDelete.slice(i, i + 499);
            const batch = db.batch();
            chunk.forEach((ref) => batch.delete(ref));
            await batch.commit();
        }

        // Oxirida Auth-dan o'chirish
        await admin.auth().deleteUser(uid);

        return { success: true };
    } catch (error: any) {
        logger.error("Delete Account Error", error);
        throw new HttpsError("internal", error.message || "Hisobni o'chirishda xatolik.");
    }
});


// 6. ADMIN BROADCAST (CALLABLE) - Hammaga xabar yuborish
export const sendBroadcastNotification = onCall({ region: "us-central1" }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Tizimga kirish talab qilinadi.");

    const callerUid = request.auth.uid;
    const callerDoc = await db.collection("users").doc(callerUid).get();

    // Faqat admin yubora oladi
    if (callerDoc.data()?.role !== "admin") {
         throw new HttpsError("permission-denied", "Faqat adminlar yubora oladi.");
    }

    const { title, body, targetRole } = request.data;
    if (!title || !body) throw new HttpsError("invalid-argument", "Sarlavha va matn kerak.");

    try {
        let query: admin.firestore.Query = db.collection("users");
        if (targetRole === "client") query = query.where("role", "==", "client");
        if (targetRole === "barber") query = query.where("role", "==", "barber");

        const snapshot = await query.get();
        const tokens: string[] = [];

        snapshot.forEach((doc) => {
            const data = doc.data();
            if (data.fcmToken) tokens.push(data.fcmToken);
        });

        if (tokens.length === 0) return { success: true, message: "Foydalanuvchilar topilmadi." };

        // 500 tadan bo'lib yuborish (Firebase limiti)
        const batchSize = 500;
        let successCount = 0;

        for (let i = 0; i < tokens.length; i += batchSize) {
            const batchTokens = tokens.slice(i, i + batchSize);
            if (batchTokens.length > 0) {
                const response = await admin.messaging().sendEachForMulticast({
                    tokens: batchTokens,
                    notification: { title, body },
                    data: { type: "broadcast", click_action: "FLUTTER_NOTIFICATION_CLICK" },
                });
                successCount += response.successCount;
            }
        }
        return { success: true, message: `${successCount} ta foydalanuvchiga yuborildi.` };
    } catch (error: any) {
        logger.error("Broadcast Error", error);
        throw new HttpsError("internal", error.message || "Xabarnoma yuborishda xatolik.");
    }
});


// 8. BO'SH VAQTLARNI HISOBLASH (CALLABLE)
// Bu funksiya serverda bo'sh vaqtlarni aniq hisoblab beradi
export const getAvailableSlots = onCall({ region: "us-central1" }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Tizimga kirish talab qilinadi.");

    const { barberId, date, serviceDurationMinutes } = request.data;
    if (!barberId || !date || !serviceDurationMinutes) throw new HttpsError("invalid-argument", "Ma'lumotlar yetishmayapti.");

    try {
        // Sana stringdan (ISO) Date obyektiga
        const requestDate = new Date(date);
        const year = requestDate.getFullYear();
        const month = requestDate.getMonth();
        const day = requestDate.getDate();

        // Sartarosh ma'lumotlarini olish
        const barberDoc = await db.collection("users").doc(barberId).get();
        if (!barberDoc.exists) throw new HttpsError("not-found", "Sartarosh topilmadi.");

        const barberData = barberDoc.data();
        let workHours = barberData?.workHours;

        // Default ish vaqti
        if (!workHours || !workHours.startTime || !workHours.endTime) {
            workHours = { startTime: "09:00", endTime: "18:00" };
        }

        // Ish kunini tekshirish
        if (workHours.days) {
            let currentDayIndex = requestDate.getDay();
            if (currentDayIndex === 0) currentDayIndex = 7; // Yakshanba = 7

            const isWorkingDay = workHours.days[currentDayIndex.toString()];
            if (isWorkingDay === false) {
                return []; // Bugun ish kuni emas
            }
        }

        const [startH, startM] = workHours.startTime.split(":").map(Number);
        const [endH, endM] = workHours.endTime.split(":").map(Number);

        // UTC vaqtida hisoblash (Server vaqti bilan bog'liq muammolarni oldini olish uchun)
        const workStart = new Date(Date.UTC(year, month, day, startH, startM));
        const workEnd = new Date(Date.UTC(year, month, day, endH, endM));

        const dayStartQuery = new Date(Date.UTC(year, month, day, 0, 0, 0));
        const dayEndQuery = new Date(Date.UTC(year, month, day, 23, 59, 59));

        // Mavjud buyurtmalarni olish
        const bookingsSnapshot = await db.collection("bookings")
            .where("barberId", "==", barberId)
            .where("dateTime", ">=", dayStartQuery.toISOString())
            .where("dateTime", "<=", dayEndQuery.toISOString())
            .get();

        const existingBookings = bookingsSnapshot.docs
            .map(doc => doc.data())
            .filter(b => b.status !== 'cancelled' && b.status !== 'cancelledByBarber')
            .map(data => ({
                start: new Date(data.dateTime).getTime(),
                end: new Date(data.dateTime).getTime() + (data.totalDuration * 60000),
            }));

        const slots: string[] = [];
        const intervalMinutes = 30;
        const serviceMs = serviceDurationMinutes * 60000;

        let currentSlot = workStart.getTime();
        const endTimeMs = workEnd.getTime();
        const nowMs = Date.now();

        while (currentSlot + serviceMs <= endTimeMs) {
            // O'tib ketgan vaqtlarni ko'rsatmaslik (faqat bugun uchun)
            // Agar sana bugun bo'lsa, hozirgi vaqtdan oldingilarini o'tkazib yuborish
            const isToday = new Date().toDateString() === requestDate.toDateString();
            if (isToday && currentSlot < nowMs) {
                currentSlot += intervalMinutes * 60000;
                continue;
            }

            const slotStart = currentSlot;
            const slotEnd = currentSlot + serviceMs;
            let isBooked = false;

            for (const booking of existingBookings) {
                // Kesişish: (SlotStart < BookingEnd) && (SlotEnd > BookingStart)
                if (slotStart < booking.end && slotEnd > booking.start) {
                    isBooked = true;
                    break;
                }
            }

            if (!isBooked) {
                slots.push(new Date(currentSlot).toISOString());
            }

            currentSlot += intervalMinutes * 60000;
        }

        return slots;

    } catch (error: any) {
        logger.error("Get Available Slots Error", error);
        throw new HttpsError("internal", "Bo'sh vaqtlarni olishda xatolik.");
    }
});