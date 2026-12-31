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

## انتشار خودکار

- `feat:` نسخهٔ minor را افزایش می‌دهد.
- `fix:` نسخهٔ patch را افزایش می‌دهد.
- `feat!:` یا بخش `BREAKING CHANGE:` نسخهٔ major را افزایش می‌دهد.

وقتی نسخهٔ جدید لازم باشد، semantic-release خروجی وب و APK را می‌سازد، تگ و GitHub Release ایجاد می‌کند و فایل‌ها را به Release پیوست می‌کند. سپس صفحهٔ معرفی و برنامهٔ وب را با هم در Vercel منتشر می‌کند. تغییراتی مانند `docs:` و `style:` به‌تنهایی انتشار ایجاد نمی‌کنند.

اگر انتشار Vercel پس از ساخته شدن Release ناموفق بود، از Actions، workflow با نام **Redeploy an existing Darsato release** را با تگ همان نسخه اجرا کنید. این workflow آرشیو منتشرشده را دوباره استفاده می‌کند.

## نکات انتشار

- APK فعلی با تنظیمات debug signing پروژه ساخته می‌شود. پیش از توزیع عمومی، امضای پایدار نسخهٔ production را برای Android تنظیم و فرایند به‌روزرسانی را آزمایش کنید. کلید debug در محیط‌های تازهٔ CI ممکن است تغییر کند.
- لینک دانلود APK به GitHub Release همان نسخه اشاره می‌کند. برای دانلود بدون ورود، مخزن و Release باید برای بازدیدکننده قابل دسترسی باشند.
- اندازهٔ APK در زمان ساخت محاسبه و در صفحه نمایش داده می‌شود. حداقل نسخهٔ فعلی اندروید ۷ است.
- تنظیم نسخهٔ خروجی از شمارهٔ semantic-release و شمارهٔ اجرای GitHub Actions انجام می‌شود.
