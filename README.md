# سكينة — Sakinah

تطبيق iOS عربي للقرآن الكريم ومواقيت الصلاة والأذكار والقبلة والمسبحة.
واجهة SwiftUI أصلية، تعمل بلا إنترنت، بواجهة عربية من اليمين إلى اليسار.

An Arabic-first native iOS app: full Quran (604 Madani pages), prayer times with
adhan, morning/evening adhkar with counters, qibla compass, and a tasbih counter.

## المتطلبات / Requirements

- Xcode 15 أو أحدث (يُبنى على GitHub Actions مع Xcode 16 و iOS 17 SDK)
- iOS 17.0 أو أحدث على الجهاز

## البناء / Build

```bash
open Sakinah.xcodeproj
# أو من الطرفية:
xcodebuild -project Sakinah.xcodeproj -scheme Sakinah \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO build
```

للتثبيت على جهاز حقيقي يجب توقيع التطبيق بمُعرِّف Apple Developer (انظر `INSTALL.md`).

## البنية / Layout

```
Sakinah/
  App/          نقطة الدخول والتبويبات
  Core/         الثيم، الخطوط، أدوات مساعدة
  Models/       مخازن البيانات، حساب مواقيت الصلاة، الموقع، القبلة، الأذان
  Views/        الشاشات
  Components/   عناصر مشتركة (بطاقات، حلقة تقدم، صفحة المصحف)
  Resources/    quran.json، adhkar.json، الخطوط، صوت الأذان
  Assets.xcassets
.github/workflows/build-unsigned-ipa.yml
data/build_data.py        سكربت توليد البيانات من المصادر الأصلية
SOURCES.md                مصادر النصوص والتراخيص
INSTALL.md                خطوات التثبيت على الآيفون
```

## المصادر / Sources

كل النصوص الدينية مأخوذة من مصادر رقمية موثقة، ولم يُكتب أي نص قرآني من الذاكرة.
التفاصيل الكاملة في `SOURCES.md`.
