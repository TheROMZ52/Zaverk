# Žavërk Mobile (Flutter)

آفلاین مترجم ژاورک برای اندروید.

## بیلد با GitHub Actions

روی تب **Actions** ریپو، ورک‌فلو **Build Android APK** را دستی اجرا کن (`workflow_dispatch`).

بعد از اتمام، از بخش Artifacts فایل `zaverk-release-apk` را دانلود کن.

## بیلد محلی

```bash
cd mobile
# یا از ریشه ریپو:
flutter create --project-name zaverk --org com.theromz52 ../zaverk_build
# سپس lib و assets را کپی کنید و:
flutter build apk --release
```
