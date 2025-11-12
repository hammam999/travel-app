# دليل إعداد Firebase للمشروع

هذا الدليل يشرح خطوة بخطوة كيفية إعداد Firebase لتطبيق تأشيرات العمرة.

## 📋 الخطوة 1: إنشاء مشروع Firebase

1. انتقل إلى [Firebase Console](https://console.firebase.google.com/)
2. اضغط على "إضافة مشروع" (Add project)
3. أدخل اسم المشروع: `Travel Visa App` (أو أي اسم تفضله)
4. اختر إذا كنت تريد تفعيل Google Analytics (اختياري)
5. انقر على "إنشاء المشروع"

## 📱 الخطوة 2: إضافة التطبيق لـ Android

### 2.1 تسجيل التطبيق:
1. في Firebase Console، اضغط على أيقونة Android
2. أدخل Package name: `com.travelapp.travel_app`
3. أدخل App nickname (اختياري): `Travel App`
4. اضغط "تسجيل التطبيق"

### 2.2 تنزيل ملف التكوين:
1. قم بتنزيل ملف `google-services.json`
2. ضع الملف في المسار: `android/app/google-services.json`

### 2.3 تعديل ملفات Android:

**ملف `android/build.gradle`:**
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

**ملف `android/app/build.gradle`:**
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21
    }
}

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
}
```

## 🍎 الخطوة 3: إضافة التطبيق لـ iOS

### 3.1 تسجيل التطبيق:
1. في Firebase Console، اضغط على أيقونة iOS
2. أدخل Bundle ID: `com.travelapp.travelApp`
3. اضغط "تسجيل التطبيق"

### 3.2 تنزيل ملف التكوين:
1. قم بتنزيل ملف `GoogleService-Info.plist`
2. افتح Xcode وقم بإضافة الملف إلى مجلد `Runner`

### 3.3 تعديل ملف `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

ثم قم بتشغيل:
```bash
cd ios && pod install && cd ..
```

## 🌐 الخطوة 4: إضافة التطبيق لـ Web (اختياري)

1. في Firebase Console، اضغط على أيقونة Web
2. أدخل App nickname
3. انسخ كود التكوين
4. أضف الكود في `web/index.html` قبل `</body>`

## 🔒 الخطوة 5: تفعيل Firebase Authentication

1. في Firebase Console، اذهب إلى **Authentication**
2. اضغط على "Get Started"
3. في تبويب "Sign-in method"، فعّل:
   - **Email/Password**

## 🗄️ الخطوة 6: إعداد Cloud Firestore

### 6.1 تفعيل Firestore:
1. في Firebase Console، اذهب إلى **Firestore Database**
2. اضغط "Create database"
3. اختر "Start in test mode" (سنضيف القواعد لاحقاً)
4. اختر المنطقة الجغرافية القريبة

### 6.2 قواعد الأمان:

في تبويب "Rules"، أضف القواعد التالية:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    function isSignedIn() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isSignedIn() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    function isOwner(userId) {
      return isSignedIn() && request.auth.uid == userId;
    }
    
    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn();
      allow update: if isOwner(userId) || isAdmin();
      allow delete: if isAdmin();
    }
    
    match /products/{productId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /categories/{categoryId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /banners/{bannerId} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /orders/{orderId} {
      allow read: if isOwner(resource.data.userId) || isAdmin();
      allow create: if isSignedIn();
      allow update: if isAdmin();
      allow delete: if isAdmin();
    }
    
    match /settings/{document=**} {
      allow read: if true;
      allow write: if isAdmin();
    }
  }
}
```

### 6.3 إنشاء الفهارس (Indexes):

في تبويب "Indexes"، أنشئ الفهارس التالية:

**للمنتجات:**
- Collection: `products`
- Fields: `isActive` (Ascending), `createdAt` (Descending)

**للطلبات:**
- Collection: `orders`
- Fields: `userId` (Ascending), `createdAt` (Descending)

## 📦 الخطوة 7: إعداد Firebase Storage

### 7.1 تفعيل Storage:
1. في Firebase Console، اذهب إلى **Storage**
2. اضغط "Get Started"
3. اختر "Start in test mode"

### 7.2 قواعد الأمان:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    function isSignedIn() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isSignedIn();
    }
    
    match /products/{allPaths=**} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /categories/{allPaths=**} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /banners/{allPaths=**} {
      allow read: if true;
      allow write: if isAdmin();
    }
    
    match /payment_proofs/{orderId}/{fileName} {
      allow read: if isAdmin();
      allow write: if isSignedIn();
      allow delete: if isAdmin();
    }
  }
}
```

## 🔔 الخطوة 8: إعداد Cloud Messaging (FCM)

### 8.1 للـ Android:
1. في Firebase Console، اذهب إلى **Project Settings**
2. في تبويب "Cloud Messaging"
3. انسخ "Server key" (ستحتاجه لإرسال الإشعارات)

### 8.2 للـ iOS:
1. حمل Apple Push Notification Authentication Key من Apple Developer
2. في Firebase Console > Project Settings > Cloud Messaging
3. في iOS app configuration، حمل الـ APNs Authentication Key

### 8.3 تعديل ملف `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <!-- الكود الموجود -->
        
        <meta-data
            android:name="com.google.firebase.messaging.default_notification_channel_id"
            android:value="default_channel" />
    </application>
</manifest>
```

## 👤 الخطوة 9: إنشاء مستخدم Admin

بعد تشغيل التطبيق لأول مرة، قم بالتالي:

1. سجل حساب جديد في التطبيق
2. اذهب إلى Firebase Console > Firestore Database
3. افتح collection `users`
4. افتح المستند الخاص بحسابك
5. غيّر حقل `role` من `user` إلى `admin`
6. احفظ التغييرات

الآن يمكنك الدخول كـ Admin!

## ✅ الخطوة 10: التحقق من الإعداد

تأكد من أن:
- [ ] ملفات التكوين موجودة في المكان الصحيح
- [ ] Authentication مفعّل
- [ ] Firestore مفعّل مع القواعد
- [ ] Storage مفعّل مع القواعد
- [ ] Cloud Messaging مفعّل
- [ ] تم إنشاء حساب Admin

## 🚀 تشغيل المشروع

بعد إكمال جميع الخطوات:

```bash
flutter clean
flutter pub get
flutter run
```

## 🐛 حل المشاكل الشائعة

### مشكلة: "Google Services file is missing"
**الحل:** تأكد من وجود `google-services.json` في `android/app/`

### مشكلة: "Could not resolve com.google.gms:google-services"
**الحل:** تحقق من إضافة classpath في `android/build.gradle`

### مشكلة: Firestore permission denied
**الحل:** تحقق من قواعد Firestore Security Rules

### مشكلة: FCM لا يعمل
**الحل:** تأكد من إضافة meta-data في AndroidManifest.xml

## 📚 موارد مفيدة

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)

## 💡 نصائح مهمة

1. **لا تشارك** ملفات التكوين (`google-services.json`, `GoogleService-Info.plist`) على GitHub
2. أضف هذه الملفات إلى `.gitignore`
3. استخدم **test mode** فقط أثناء التطوير
4. غيّر قواعد الأمان إلى **production mode** عند الإطلاق
5. راقب استخدام Firebase في Console لتجنب تجاوز الحدود المجانية

---

**ملاحظة:** هذا الدليل يفترض استخدام Firebase في وضع المجاني (Spark Plan). لميزات متقدمة، قد تحتاج للترقية إلى Blaze Plan.
