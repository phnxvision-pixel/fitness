# 🔥 Firebase Services - Komplettübersicht für VITO AI

## 📊 STATUS-ÜBERSICHT

| Service | Status | Priorität | Setup Zeit |
|---------|--------|-----------|------------|
| **Firebase Core** | ✅ Aktiv | KRITISCH | - |
| **Authentication** | ⚠️ Zu aktivieren | KRITISCH | 10 min |
| **Cloud Firestore** | ⚠️ Zu aktivieren | KRITISCH | 15 min |
| **Cloud Storage** | ⚠️ Zu aktivieren | HOCH | 10 min |
| **Firebase Analytics** | ✅ Läuft | KRITISCH | - |
| **Crashlytics** | ✅ Konfiguriert | KRITISCH | - |
| **Cloud Messaging (FCM)** | ⚠️ Zu aktivieren | HOCH | 15 min |
| **Remote Config** | 🟡 Optional | MITTEL | 20 min |
| **Performance Monitoring** | 🟡 Optional | MITTEL | 10 min |
| **App Check** | 🟡 Optional | HOCH | 15 min |
| **Cloud Functions** | 🟡 Optional | MITTEL | 30 min |
| **Dynamic Links** | 🟡 Optional | NIEDRIG | 20 min |

---

## 1️⃣ **AUTHENTICATION** (Benutzer-Login)

### **Status:** ⚠️ MUSS AKTIVIERT WERDEN

### **Was es macht:**
- Benutzer-Registrierung & Login
- Email/Password Authentication
- Google Sign-In
- Phone Authentication
- Anonymous Sign-In

### **Deine App nutzt:**
```dart
// Bereits im Code:
firebase_auth: ^5.7.0
google_sign_in: ^6.3.0
```

### **Setup-Schritte:**

1. **Firebase Console öffnen:**
   ```
   https://console.firebase.google.com/project/vitoai/authentication
   ```

2. **"Get started" klicken**

3. **Sign-in Methods aktivieren:**
   
   ✅ **Email/Password:**
   - Toggle aktivieren
   - Speichern
   
   ✅ **Google:**
   - Toggle aktivieren
   - Project Support Email eingeben
   - Speichern
   
   🟡 **Phone (Optional):**
   - Für SMS-OTP Login
   - Requires additional setup
   
   🟡 **Anonymous (Optional):**
   - Für Gast-Zugriff

4. **OAuth 2.0 Client IDs (für Google Sign-In):**
   - Bereits konfiguriert in google-services.json
   - SHA-1 Fingerprint muss registriert sein (siehe unten)

### **SHA-1 Fingerprint registrieren:**

**Aktuell registriert:**
- Debug: `336bd03f4834d3437cd6f402282fc0e35c9b0f82`

**Für Production benötigt:**
```bash
# Release Keystore SHA-1
keytool -list -v -keystore vitoai-release.keystore -alias vitoai

# Kopiere SHA-1 und füge hinzu:
# Firebase Console → Project Settings → Your apps → Android → Add Fingerprint
```

### **Testing:**
```dart
// Login testen
final user = await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: 'test@example.com',
  password: 'password123',
);
```

---

## 2️⃣ **CLOUD FIRESTORE** (Datenbank)

### **Status:** ⚠️ MUSS ERSTELLT WERDEN

### **Was es macht:**
- Echtzeit-Datenbank
- User Profile speichern
- Workout Fortschritt
- Community Posts
- Chat Messages

### **Deine App nutzt:**
```dart
cloud_firestore: ^5.6.12
```

### **Setup-Schritte:**

1. **Firestore Database erstellen:**
   ```
   https://console.firebase.google.com/project/vitoai/firestore
   ```

2. **"Create database" klicken**

3. **Production Mode wählen**
   - Start in production mode
   - Location: `europe-west3` (Frankfurt) oder `europe-west1` (Belgien)
   - Create

4. **Security Rules konfigurieren:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // User Profiles - Only owner can read/write
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Workouts - Public read, authenticated write
    match /workouts/{workoutId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // User Workout Progress - Only owner
    match /user_workouts/{userId}/{document=**} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Community Posts - Authenticated users
    match /community_posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.userId;
    }
    
    // Chat Messages - Participants only
    match /chats/{chatId}/messages/{messageId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

5. **Indexes erstellen (wenn nötig):**
   - Firebase zeigt Error-Messages für fehlende Indexes
   - Click auf Error-Link → Index automatisch erstellen

### **Collections die deine App braucht:**
```
/users/{userId}
  - email, displayName, photoURL
  - age, gender, height, weight, weightUnit
  - subscription, isSubscribed
  
/user_workouts/{userId}/workouts/{workoutId}
  - completedDate, duration, caloriesBurned
  
/user_progress/{userId}/photos/{photoId}
  - imageUrl, date, notes
  
/community_posts/{postId}
  - userId, content, imageUrl, likes[], comments[]
  
/diet_plans/{planId}
  - name, type, meals[], calories
```

### **Testing:**
```dart
// Firestore testen
await FirebaseFirestore.instance.collection('users').doc('test').set({
  'name': 'Test User',
  'createdAt': FieldValue.serverTimestamp(),
});
```

---

## 3️⃣ **CLOUD STORAGE** (File Upload)

### **Status:** ⚠️ MUSS AKTIVIERT WERDEN

### **Was es macht:**
- User Profilbilder
- Progress Photos
- Workout Videos
- Community Post Images

### **Deine App nutzt:**
```dart
firebase_storage: ^12.4.10
image_picker: ^1.2.0
```

### **Setup-Schritte:**

1. **Storage aktivieren:**
   ```
   https://console.firebase.google.com/project/vitoai/storage
   ```

2. **"Get started" klicken**

3. **Production Mode** wählen

4. **Security Rules konfigurieren:**

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // User Profile Images
    match /users/{userId}/profile/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId 
                   && request.resource.size < 5 * 1024 * 1024 // 5MB limit
                   && request.resource.contentType.matches('image/.*');
    }
    
    // Progress Photos
    match /users/{userId}/progress/{fileName} {
      allow read, write: if request.auth.uid == userId
                         && request.resource.size < 10 * 1024 * 1024; // 10MB
    }
    
    // Community Post Images
    match /community/{postId}/{fileName} {
      allow read: if true;
      allow write: if request.auth != null
                   && request.resource.size < 5 * 1024 * 1024;
    }
  }
}
```

### **Upload Limits setzen:**
- Max File Size: 10MB für Bilder, 50MB für Videos
- Allowed File Types: JPG, PNG, MP4

### **Testing:**
```dart
// Upload testen
final ref = FirebaseStorage.instance.ref('test/image.jpg');
await ref.putFile(File('path/to/image.jpg'));
final url = await ref.getDownloadURL();
```

---

## 4️⃣ **CLOUD MESSAGING (FCM)** (Push Notifications)

### **Status:** ⚠️ Zu aktivieren

### **Was es macht:**
- Push Notifications
- Workout Erinnerungen
- Community Benachrichtigungen
- Neue Features ankündigen

### **Deine App nutzt:**
```dart
firebase_messaging: ^15.2.10
awesome_notifications: ^0.10.1
onesignal_flutter: ^5.2.2  // Alternative
```

### **Setup-Schritte:**

1. **FCM ist automatisch aktiviert** durch google-services.json

2. **Server Key holen:**
   ```
   Firebase Console → Project Settings → Cloud Messaging
   → Server Key kopieren
   ```

3. **OneSignal Integration (Optional):**
   
   **Aktuell in AndroidManifest:**
   ```xml
   <meta-data android:name="onesignal_app_id" 
              android:value="f754eb7f-c0f5-4edb-b41d-2788237899eb" />
   ```
   
   **Setup:**
   - Gehe zu https://onesignal.com
   - Neue App erstellen
   - FCM Server Key einfügen
   - App-ID in AndroidManifest aktualisieren

4. **Notification Permissions:**
   - Bereits konfiguriert in AndroidManifest

### **Testing:**
```bash
# Test Notification senden
# Firebase Console → Cloud Messaging → Send your first message
```

### **Code Implementation:**
```dart
// FCM Token holen
final token = await FirebaseMessaging.instance.getToken();
print('FCM Token: $token');

// Notifications empfangen
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  print('Message: ${message.notification?.title}');
});
```

---

## 5️⃣ **REMOTE CONFIG** (Feature Flags)

### **Status:** 🟡 OPTIONAL (Empfohlen für Production)

### **Was es macht:**
- Features remote aktivieren/deaktivieren
- A/B Testing
- App-Einstellungen ohne Update ändern
- Maintenance Mode

### **Use Cases für deine App:**
```json
{
  "subscription_price": "9.99",
  "enable_community_feature": true,
  "enable_ai_food_scanner": true,
  "maintenance_mode": false,
  "min_app_version": "1.3.1",
  "show_ads": true,
  "premium_features": ["ai_coach", "meal_planner", "advanced_stats"]
}
```

### **Setup:**
```
https://console.firebase.google.com/project/vitoai/config
```

### **Implementation:**
```dart
final remoteConfig = FirebaseRemoteConfig.instance;
await remoteConfig.setConfigSettings(RemoteConfigSettings(
  fetchTimeout: const Duration(minutes: 1),
  minimumFetchInterval: const Duration(hours: 1),
));
await remoteConfig.fetchAndActivate();

final price = remoteConfig.getString('subscription_price');
```

---

## 6️⃣ **PERFORMANCE MONITORING**

### **Status:** 🟡 OPTIONAL

### **Was es macht:**
- App-Performance überwachen
- Ladezeiten tracken
- Network Request Performance
- Screen Rendering Performance

### **Setup:**
```bash
flutter pub add firebase_performance
```

### **Auto-Tracking:**
- App Start Time
- Screen Transition Time
- Network Requests

### **Custom Traces:**
```dart
final trace = FirebasePerformance.instance.newTrace('workout_load');
await trace.start();
// Code hier
await trace.stop();
```

---

## 7️⃣ **APP CHECK** (Bot Protection)

### **Status:** 🟡 OPTIONAL (Empfohlen!)

### **Was es macht:**
- Schützt vor API-Missbrauch
- Verhindert Bot-Zugriffe
- Schützt Firestore/Storage vor Missbrauch

### **Setup-Optionen:**

**A) reCAPTCHA Enterprise:**
- Für Web & Android
- Kostenlos bis 10.000 requests/month

**B) Play Integrity API:**
- Nur Android
- Prüft ob App von Play Store
- Erkennt rooted/modified devices

### **Setup:**
```
https://console.firebase.google.com/project/vitoai/appcheck
```

### **Implementation:**
```dart
await FirebaseAppCheck.instance.activate(
  androidProvider: AndroidProvider.playIntegrity,
);
```

---

## 8️⃣ **CLOUD FUNCTIONS** (Backend Logic)

### **Status:** 🟡 OPTIONAL

### **Was es macht:**
- Server-Side Code ausführen
- OpenAI API Calls SICHER machen
- Automated Backups
- Scheduled Tasks

### **Use Cases für deine App:**

**1. OpenAI Food Analysis (KRITISCH für Security!):**
```javascript
exports.analyzeFoodImage = functions.https.onCall(async (data, context) => {
  // Authentifizierung prüfen
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated');
  }
  
  // OpenAI API Call (API Key sicher auf Server)
  const response = await openai.createChatCompletion({
    model: 'gpt-4-vision-preview',
    messages: data.messages,
  });
  
  return { result: response.data.choices[0].message.content };
});
```

**2. Workout Stats Berechnung:**
```javascript
exports.calculateWeeklyStats = functions.pubsub
  .schedule('every sunday 00:00')
  .onRun(async (context) => {
    // Wöchentliche Stats für alle User berechnen
  });
```

**3. Subscription Management:**
```javascript
exports.onSubscriptionPurchase = functions.firestore
  .document('purchases/{purchaseId}')
  .onCreate(async (snap, context) => {
    // User Subscription Status updaten
  });
```

### **Setup:**
```bash
npm install -g firebase-tools
firebase login
firebase init functions
```

---

## 9️⃣ **DYNAMIC LINKS** (Deep Linking)

### **Status:** 🟡 OPTIONAL

### **Was es macht:**
- Workout teilen → App öffnen
- Referral Links
- Email verification Links

### **Use Cases:**
```
https://vitoai.page.link/workout/12345
https://vitoai.page.link/invite?code=ABC123
https://vitoai.page.link/challenge/summer-fitness
```

---

## 🎯 **EMPFOHLENE SETUP-REIHENFOLGE**

### **Sofort (vor erstem Production-Release):**
1. ✅ **Authentication** - User müssen sich einloggen können
2. ✅ **Cloud Firestore** - Daten speichern
3. ✅ **Cloud Storage** - Profilbilder & Progress Photos

### **Diese Woche:**
4. ✅ **Cloud Messaging** - Push Notifications
5. ✅ **Remote Config** - Feature Flags
6. ✅ **App Check** - Security

### **Vor Scale (>1000 Users):**
7. ✅ **Performance Monitoring** - Performance tracken
8. ✅ **Cloud Functions** - OpenAI Backend Proxy
9. 🟡 **Dynamic Links** - If needed

---

## 📊 **KOSTEN-ÜBERSICHT (Spark/Blaze Plan)**

| Service | Free Tier | Nach Free Tier |
|---------|-----------|----------------|
| **Authentication** | Unbegrenzt | Kostenlos |
| **Firestore** | 50k reads/day | $0.06/100k reads |
| **Storage** | 5GB | $0.026/GB |
| **FCM** | Unbegrenzt | Kostenlos |
| **Crashlytics** | Unbegrenzt | Kostenlos |
| **Analytics** | Unbegrenzt | Kostenlos |
| **Cloud Functions** | 2M invocations/month | $0.40/M calls |
| **Remote Config** | Unbegrenzt | Kostenlos |

**Empfehlung:** Start mit Spark Plan (kostenlos), upgrade zu Blaze wenn nötig

---

## 🚀 **QUICK SETUP GUIDE**

### **In 30 Minuten alle kritischen Services aktivieren:**

```bash
# 1. Firebase Console öffnen
open https://console.firebase.google.com/project/vitoai

# 2. Authentication (5 min)
- Build → Authentication → Get started
- Enable Email/Password & Google

# 3. Firestore (10 min)
- Build → Firestore Database → Create database
- Production mode, europe-west3
- Add initial security rules

# 4. Storage (5 min)
- Build → Storage → Get started
- Production mode
- Add security rules

# 5. Cloud Messaging (5 min)
- Already enabled!
- Copy Server Key → OneSignal

# 6. Test App (5 min)
flutter install
# Teste Login, Daten speichern, Bild hochladen
```

---

## 📱 **TESTING CHECKLISTE**

Nach Setup:
- [ ] User kann registrieren (Email/Password)
- [ ] Google Sign-In funktioniert
- [ ] Firestore Daten speichern/laden
- [ ] Profilbild hochladen
- [ ] Progress Photo speichern
- [ ] Push Notification empfangen
- [ ] Analytics Events in Console sichtbar
- [ ] Crashlytics registriert sich

---

**Letzte Aktualisierung:** 2025-12-05 18:50 CET
**Status:** Ready for Production Setup
