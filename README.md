# معرض راديو البحرين ثلاثي الأبعاد

*[English Version](README.en.md)*

معرض تفاعلي مبني بـ Three.js لعرض أعمال راديو البحرين (حلقات وقوائم تشغيل) داخل مساحة متحف افتراضي.  
الإصدار الحالي يركز على التوازن بين الواقعية البصرية وسرعة الأداء.

## أحدث صور الشاشة

### لقطة عامة محدثة

![لقطة عامة محدثة لمعرض راديو البحرين ثلاثي الأبعاد](screenshot-202701020420-overview.png)

### زاوية جولة العرض التلقائية

![زاوية الجوالة التلقائية في معرض راديو البحرين](screenshot-202701020420-screensaver.png)

## أبرز المزايا

- عرض 53 عملًا بصريًا محليًا على الجدران الأربعة
- تنظيم الأعمال تلقائيًا بحسب السنة مع بطاقات سنة داخل المشهد
- بطاقات وصف قصيرة أسفل كل عمل (سطر أو سطرين) بخط Tajawal
- فتح الرابط الصحيح لكل عمل عند النقر على اللوحة أو الإطار أو بطاقة الوصف
- تحسين توازن الإضاءة والألوان لتقليل الـ clipping وتجانس السطوع
- نباتات داخلية خفيفة هندسيًا (Low-Poly) ومتموضعة بعيدًا عن تغطية الأعمال
- خامات PBR محسنة للإطار والزجاج والأرضية
- تحكم كامل: سحب للنظر، WASD/الأسهم للحركة، وعجلة الماوس للتقريب
- زر إعادة ضبط المشهد وزر جولة عرض تلقائية
- شاشة تحميل مع نسبة تقدم ووقت تقديري

## التشغيل المحلي

### تشغيل سريع

```bash
./build-and-run.sh
```

يقوم السكربت بالتحقق من الملفات، تجهيز [dist/](/Users/aldoyh/Sites/RADIOBH/albums-gallery/dist)، تشغيل خادم محلي، ثم فتح:

```text
http://localhost:8080/3D_Podcasts_Gallery.html
```

### خيارات مفيدة

```bash
./build-and-run.sh --port 8081
./build-and-run.sh --no-open
./build-and-run.sh --refresh
./build-and-run.sh --build-only
```

## أدوات التحكم

| الإدخال | الوظيفة |
| --- | --- |
| سحب الفأرة | تدوير النظر |
| سحب باللمس | تدوير النظر على الجوال/اللوحي |
| `W` `A` `S` `D` | الحركة |
| الأسهم | الحركة |
| عجلة الفأرة | تكبير/تصغير |
| Reset View | إعادة زاوية الكاميرا الأساسية |
| Start/Stop Screensaver | تشغيل/إيقاف الجولة التلقائية |

## تحديث البيانات والصور المصغرة

لتحديث بيانات الأعمال، التحقق من الروابط، وتوليد أوصاف مختصرة:

```bash
./update.sh
```

يعتمد المعرض على:

- [thumbs/](/Users/aldoyh/Sites/RADIOBH/albums-gallery/thumbs)
- [radio_bahrain_thumbs_manifest.json](/Users/aldoyh/Sites/RADIOBH/albums-gallery/radio_bahrain_thumbs_manifest.json)

متطلبات سكربت التحديث:

- `yt-dlp`
- `jq`

## ملفات أساسية

- [3D_Podcasts_Gallery.html](/Users/aldoyh/Sites/RADIOBH/albums-gallery/3D_Podcasts_Gallery.html): منطق المشهد والتصيير والواجهة
- [build-and-run.sh](/Users/aldoyh/Sites/RADIOBH/albums-gallery/build-and-run.sh): البناء/التحقق/التشغيل المحلي
- [update.sh](/Users/aldoyh/Sites/RADIOBH/albums-gallery/update.sh): تحديث البيانات والصور
- [radio_bahrain_thumbs_manifest.json](/Users/aldoyh/Sites/RADIOBH/albums-gallery/radio_bahrain_thumbs_manifest.json): بيانات الروابط والوصف والسنة

## التوافق والمتطلبات

- متصفح حديث يدعم WebGL
- يفضل تفعيل Hardware Acceleration
- اتصال إنترنت لتحميل مكتبات CDN (Three.js وTailwind)

## النشر

ملف النشر الآلي عبر GitHub Actions:
[.github/workflows/deploy-here-now.yml](/Users/aldoyh/Sites/RADIOBH/albums-gallery/.github/workflows/deploy-here-now.yml)

---

**التوقيع:** Hasan AlDoy
