# آذرخش | AZARAKHSH

**آذرخش: شهر بی‌قانون** — یک بازی سه‌بعدی Open-World Action / Crime با تمرکز بر Android Mobile و Android TV.

## وضعیت پروژه

این مخزن در مرحله‌ی **Sprint 0 — Foundation** است. ایجاد فایل‌های پایه به معنی تأیید اجرای پروژه، سازگاری Renderer یا موفقیت Export نیست؛ این موارد باید روی محیط و دستگاه واقعی Qualification شوند.

## مشخصات هدف

- Engine: Godot 4.7.2
- Language: GDScript
- Genre: 3D Open-World Action / Crime
- Camera: Third Person
- Mode: Single Player, Offline
- Platforms: Android Mobile, Android TV / Google TV
- Inputs: Touch, Gamepad؛ ریموت تلویزیون برای منوها و تعاملات ساده
- Languages: فارسی و English
- Visual target: Realistic Optimized
- World: شهر خیالی، فشرده و متراکم

## اصول توسعه

1. ابتدا Android Mobile و Android TV را از روز اول در چرخه‌ی آزمون نگه دارید.
2. هیچ قابلیت یا پلتفرمی بدون آزمون Runtime، تأییدشده محسوب نمی‌شود.
3. Renderer و Performance Budget باید روی دستگاه‌های مرجع انتخاب و اندازه‌گیری شوند.
4. فایل‌های حجیم و Binary Assetها فقط پس از بررسی نیاز و سیاست Git LFS وارد مخزن شوند.
5. Scope یک‌ماهه کنترل می‌شود؛ کیفیت Release و QA قربانی افزودن Feature نخواهد شد.

## شروع کار

1. Godot 4.7.2 را نصب کنید.
2. پروژه را با فایل `project.godot` باز کنید.
3. Scene اصلی فعلی `res://scenes/bootstrap/game_root.tscn` است.
4. وضعیت Export Android و نصب روی دستگاه را طبق [راهنمای Build](docs/BUILD_GUIDE.md) بررسی کنید.

## مستندات

- [Game Design Document](docs/GDD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [QA Plan](docs/QA_PLAN.md)
- [Build Guide](docs/BUILD_GUIDE.md)
- [Sprint 0 Checklist](docs/SPRINT_0.md)

## وضعیت اعتبارسنجی

| مورد | وضعیت |
|---|---|
| Repository scaffold | Created |
| Godot editor import | Not verified |
| Runtime launch | Not verified |
| Android export | Not verified |
| Android Mobile device QA | Not verified |
| Android TV device QA | Not verified |

## License

فعلاً مجوز انتشار تعریف نشده است. پیش از انتشار عمومی، مجوز پروژه و مجوز تمام Assetهای ثالث باید تعیین شوند.
