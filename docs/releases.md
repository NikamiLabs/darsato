# انتشار درساتو

این پروژه سه خروجی دارد

- صفحهٔ معرفی در Vercel روی مسیر `/`
- برنامهٔ Flutter Web در همان دامنه روی مسیر `/app/`
- فایل APK اندروید و آرشیو وب در GitHub Releases

## راه‌اندازی

۱. در Vercel پروژهٔ `darsato` را بسازید یا از پروژهٔ موجود استفاده کنید. اتصال GitHub مجاز است. مقدار Ignored Build Step پروژه را `exit 0` بگذارید تا ساخت‌های Git لغو شوند. انتشار خروجی کامل از طریق GitHub Actions انجام می‌شود.

۲. پروژه را با Vercel CLI به پوشهٔ محلی `landing` متصل کنید. پس از اجرای `vercel link` در آن پوشه، فایل `.vercel/project.json` شناسه‌های `orgId` و `projectId` را نشان می‌دهد.

۳. در GitHub، در Settings → Secrets and variables → Actions، سه repository secret بسازید.

- `VERCEL_TOKEN` توکن دسترسی Vercel
- `VERCEL_ORG_ID` مقدار `orgId`
- `VERCEL_PROJECT_ID` مقدار `projectId`

۴. در Settings → Actions → General، اجازهٔ نوشتن workflow در محتوای مخزن را بررسی کنید. فایل workflow مجوز `contents: write` را درخواست می‌کند.

۵. تغییرات را با پیام Conventional Commits روی `main` ارسال کنید. برای راه‌اندازی نخستین انتشار، یک commit مانند `feat: add release pipeline` لازم است. نخستین انتشار در نبود تگ نسخه از `1.0.0` شروع می‌شود.

## امضای نسخهٔ اندروید

برای اولین انتشار، یک کلید امضای پایدار بسازید و نسخهٔ پشتیبان آن را در محل امن نگه دارید. از دست‌دادن کلید می‌تواند انتشار به‌روزرسانی با همان شناسهٔ برنامه را ناممکن کند.

```sh
keytool -genkeypair -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias darsato-upload
```

`keytool` گذرواژه‌ها را تعاملی می‌پرسد. سپس فایل محلی `android/key.properties` را با این مقادیر بسازید:

```properties
storeFile=upload-keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=darsato-upload
keyPassword=YOUR_KEY_PASSWORD
```

هر دو فایل `android/upload-keystore.jks` و `android/key.properties` در `.gitignore` هستند؛ آن‌ها را در مخزن ثبت نکنید. برای ساخت محلی، `flutter build apk --release` از این تنظیمات استفاده می‌کند.

برای انتشار GitHub Actions، این چهار مقدار را در **Settings → Secrets and variables → Actions → Repository secrets** اضافه کنید:

- `ANDROID_KEYSTORE_BASE64`: خروجی `base64 < android/upload-keystore.jks | tr -d '\n'`
- `ANDROID_KEYSTORE_PASSWORD`: گذرواژهٔ keystore
- `ANDROID_KEY_ALIAS`: `darsato-upload`
- `ANDROID_KEY_PASSWORD`: گذرواژهٔ کلید

گردش‌کار انتشار فایل keystore را موقتاً در runner می‌سازد و APK را با همان کلید امضا می‌کند.

## انتشار خودکار

- `feat:` نسخهٔ minor را افزایش می‌دهد.
- `fix:` نسخهٔ patch را افزایش می‌دهد.
- `feat!:` یا بخش `BREAKING CHANGE:` نسخهٔ major را افزایش می‌دهد.

وقتی نسخهٔ جدید لازم باشد، semantic-release خروجی وب و APK را می‌سازد، تگ و GitHub Release ایجاد می‌کند و فایل‌ها را به Release پیوست می‌کند. سپس صفحهٔ معرفی و برنامهٔ وب را با هم در Vercel منتشر می‌کند. تغییراتی مانند `docs:` و `style:` به‌تنهایی انتشار ایجاد نمی‌کنند.

اگر انتشار Vercel پس از ساخته شدن Release ناموفق بود، از Actions، workflow با نام **Redeploy an existing Darsato release** را با تگ همان نسخه اجرا کنید. این workflow آرشیو منتشرشده را دوباره استفاده می‌کند.

## نکات انتشار

- ساخت release اندروید بدون کلید امضای production متوقف می‌شود؛ قبل از انتشار، `key.properties` محلی یا چهار secret مربوط به keystore را در GitHub Actions تنظیم کنید.
- لینک دانلود APK به GitHub Release همان نسخه اشاره می‌کند. برای دانلود بدون ورود، مخزن و Release باید برای بازدیدکننده قابل دسترسی باشند.
- اندازهٔ APK در زمان ساخت محاسبه و در صفحه نمایش داده می‌شود. حداقل نسخهٔ فعلی اندروید ۷ است.
- تنظیم نسخهٔ خروجی از شمارهٔ semantic-release و شمارهٔ اجرای GitHub Actions انجام می‌شود.
