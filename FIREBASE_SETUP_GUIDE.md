# 🔥 Firebase & Package Name Konfiguration

## KRITISCH: Diese Schritte müssen VOR dem Production-Release durchgeführt werden!

---

## 1️⃣ Package Name ändern

### Aktueller Status: ❌ `YOUR_PACKAGE_NAME` (Platzhalter)
### Ziel: ✅ `com.vitoai.fitness` (oder Ihre gewünschte Package ID)

### Schritte:

1. **Android Package Name ändern:**
   
   Datei: `android/app/build.gradle`
   ```gradle
   # Zeile 22 & 45:
   namespace "com.vitoai.fitness"
   applicationId "com.vitoai.fitness"
   ```

2. **AndroidManifest.xml aktualisieren:**
   
   Datei: `android/app/src/main/AndroidManifest.xml`
   ```xml
   # Zeile 3:
   package="com.vitoai.fitness"
   ```

3. **MainActivity Package ändern:**
   
   Datei: `android/app/src/main/kotlin/YOUR_PACKAGE_NAME/MainActivity.kt`
   - Ordner umbenennen: `YOUR_PACKAGE_NAME` → `com/vitoai/fitness`
   - In MainActivity.kt erste Zeile ändern:
   ```kotlin
   package com.vitoai.fitness
   ```

4. **iOS Bundle Identifier (falls iOS-Build):**
   
   Datei: `ios/Runner.xcodeproj/project.pbxproj`
   ```
   PRODUCT_BUNDLE_IDENTIFIER = com.vitoai.fitness;
   ```

---

## 2️⃣ Firebase Projekt erstellen

### Schritte:

1. **Firebase Console öffnen:**
   - Gehe zu: https://console.firebase.google.com
   - Klicke auf "Projekt hinzufügen"

2. **Projekt erstellen:**
   - Projektname: `VITO AI Fitness` (oder gewünschter Name)
   - Google Analytics aktivieren (empfohlen)

3. **Android App hinzufügen:**
   - Klicke auf Android-Symbol
   - **Android-Paketname**: `com.vitoai.fitness` (muss mit Schritt 1 übereinstimmen!)
   - **App-Nickname**: `VITO AI` (optional)
   - **Debug-Signaturzertifikat SHA-1**: Optional für Development
     ```bash
     # SHA-1 Key abrufen:
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```

4. **google-services.json herunterladen:**
   - Firebase lädt automatisch `google-services.json` herunter
   - Datei speichern nach:
     ```
     android/app/google-services.json
     ```

5. **Firebase Services aktivieren:**
   - **Authentication**: Email/Password, Google Sign-In aktivieren
   - **Firestore Database**: Datenbank im Production-Modus erstellen
   - **Cloud Storage**: Bucket erstellen für User-Uploads
   - **Crashlytics**: Aktivieren für Error-Tracking
   - **Analytics**: Automatisch aktiviert
   - **Cloud Messaging**: Für Push-Notifications

6. **API-Keys konfigurieren:**
   - Gehe zu: Projekt-Einstellungen → Allgemein
   - Notiere dir:
     - Web-API-Key (für ChatGPT / OpenAI Backend)
     - Server-Key für FCM

---

## 3️⃣ OpenAI API Backend Setup (EMPFOHLEN)

### ⚠️ SICHERHEIT: Client-Side API-Keys sind unsicher!

**Aktuelle Situation:** API-Key wird in der App gespeichert (INSECURE!)
**Lösung:** Backend-Proxy implementieren

### Option A: Firebase Cloud Functions (Empfohlen)

1. **Cloud Function erstellen:**
   ```javascript
   // functions/index.js
   const functions = require('firebase-functions');
   const { Configuration, OpenAIApi } = require('openai');
   
   const configuration = new Configuration({
     apiKey: functions.config().openai.key, // Sicher in Firebase Config
   });
   const openai = new OpenAIApi(configuration);
   
   exports.analyzeFoodImage = functions.https.onCall(async (data, context) => {
     // Authentifizierung prüfen
     if (!context.auth) {
       throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
     }
     
     try {
       const response = await openai.createChatCompletion({
         model: 'gpt-4-vision-preview',
         messages: data.messages,
         max_tokens: 500,
       });
       
       return { result: response.data.choices[0].message.content };
     } catch (error) {
       throw new functions.https.HttpsError('internal', error.message);
     }
   });
   ```

2. **API-Key in Firebase Config setzen:**
   ```bash
   firebase functions:config:set openai.key="sk-YOUR_OPENAI_KEY_HERE"
   ```

3. **Flutter App anpassen:**
   ```dart
   // lib/screens/food_analysis_screen.dart
   // Ersetze direkten OpenAI Call durch Firebase Function Call
   
   final result = await FirebaseFunctions.instance
       .httpsCallable('analyzeFoodImage')
       .call({'messages': messages});
   ```

### Option B: Eigener Backend-Server (Node.js, Python, etc.)
- Setup analog zu Cloud Functions
- Deploy auf Heroku, AWS, Google Cloud, etc.

---

## 4️⃣ OneSignal Konfiguration

**Aktuell in AndroidManifest.xml:**
```xml
<meta-data android:name="onesignal_app_id" 
           android:value="f754eb7f-c0f5-4edb-b41d-2788237899eb" />
```

### Schritte:

1. Gehe zu: https://onesignal.com
2. Erstelle neues App-Projekt
3. Konfiguriere Android FCM mit deinem Firebase Server-Key
4. Ersetze `onesignal_app_id` in AndroidManifest.xml mit deiner App-ID
5. Teste Push-Notifications

---

## 5️⃣ AdMob Produktiv-IDs einrichten

**Aktuell Test-ID in AndroidManifest.xml:**
```xml
<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
           android:value="ca-app-pub-3940256099942544~3347511713"/>
```

### Schritte:

1. Gehe zu: https://admob.google.com
2. Erstelle neues App
3. Erstelle Ad Units:
   - Banner Ad
   - Interstitial Ad
4. Ersetze in AndroidManifest.xml und in Firebase Remote Config:
   - `APPLICATION_ID`
   - Banner-IDs für Android & iOS
   - Interstitial-IDs für Android & iOS

---

## 6️⃣ Signing Config für Release erstellen

### Schritte:

1. **Keystore generieren:**
   ```bash
   cd android/app
   keytool -genkey -v -keystore vitoai-release.keystore -alias vitoai -keyalg RSA -keysize 2048 -validity 10000
   ```
   
   **WICHTIG:** Passwörter sicher aufbewahren!

2. **key.properties erstellen:**
   
   Datei: `android/key.properties`
   ```properties
   storePassword=DEIN_STORE_PASSWORD
   keyPassword=DEIN_KEY_PASSWORD
   keyAlias=vitoai
   storeFile=/pfad/zu/vitoai-release.keystore
   ```

3. **build.gradle anpassen:**
   
   In `android/app/build.gradle` nach Zeile 15 einfügen:
   ```gradle
   def keystoreProperties = new Properties()
   def keystorePropertiesFile = rootProject.file('key.properties')
   if (keystorePropertiesFile.exists()) {
       keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
   }
   
   android {
       ...
       signingConfigs {
           release {
               keyAlias keystoreProperties['keyAlias']
               keyPassword keystoreProperties['keyPassword']
               storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
               storePassword keystoreProperties['storePassword']
           }
       }
       buildTypes {
           release {
               signingConfig signingConfigs.release  // DIESE ZEILE AKTIVIEREN
               ...
           }
       }
   }
   ```

4. **.gitignore prüfen:**
   ```
   # Stelle sicher, dass diese Files NICHT committed werden:
   android/key.properties
   android/app/*.keystore
   ```

---

## 7️⃣ Checkliste vor Production-Build

- [ ] Package Name überall geändert (`YOUR_PACKAGE_NAME`)
- [ ] Firebase Projekt erstellt
- [ ] `google-services.json` hinzugefügt
- [ ] Firebase Services aktiviert (Auth, Firestore, Storage, etc.)
- [ ] OpenAI API über Backend-Proxy (nicht client-side!)
- [ ] OneSignal App-ID aktualisiert
- [ ] AdMob Produktiv-IDs eingefügt
- [ ] Release Keystore erstellt
- [ ] `key.properties` konfiguriert
- [ ] ProGuard Rules getestet
- [ ] Test-Build erfolgreich: `flutter build apk --release`
- [ ] App getestet auf physischem Gerät
- [ ] Crashlytics funktioniert
- [ ] Analytics-Events tracken

---

## 8️⃣ Build-Befehle

### Debug-Build:
```bash
flutter build apk --debug
```

### Release-Build:
```bash
flutter clean
flutter pub get
flutter build apk --release

# Oder für App Bundle (Google Play):
flutter build appbundle --release
```

### Output:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

---

## 🆘 Support

Bei Problemen:
1. Prüfe Flutter Logs: `flutter logs`
2. Prüfe Android Logs: `adb logcat`
3. Firebase Console → Crashlytics
4. Firebase Console → Analytics → DebugView

---

**Letzte Aktualisierung:** 2025-12-05
**Status:** ⚠️ KONFIGURATION ERFORDERLICH
