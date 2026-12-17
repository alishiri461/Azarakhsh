# آذرخش | AZARAKHSH

**آذرخش: شهر بی‌قانون** — بازی سه‌بعدی Open-World Action / Crime برای Android Mobile و Android TV.

## وضعیت

پروژه در مرحله‌ی Foundation / Greybox قرار دارد. کدهای پایه‌ی Player، Vehicle، Input، Save و Mission در مخزن ایجاد شده‌اند؛ اما تا زمان اجرای پروژه در Godot، هیچ‌کدام Runtime-Verified یا Accepted محسوب نمی‌شوند.

## فناوری و هدف

- Godot 4.7.2 / GDScript
- Third-person 3D
- Single Player / Offline
- Android Mobile و Android TV / Google TV
- Touch و Gamepad؛ ریموت تلویزیون برای منوها
- فارسی و English
- Modular Monolith

## شروع

1. مخزن را Clone کنید.
2. پروژه را با Godot 4.7.2 باز کنید.
3. Scene اصلی `res://scenes/bootstrap/game_root.tscn` را اجرا کنید.
4. کنترل‌های Keyboard و تعامل با خودروی Greybox را بررسی کنید.
5. نتیجه‌ی Import و Runtime را در [Test Strategy](tests/README.md) ثبت کنید.

## مستندات

- [GDD](docs/GDD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Input Design](docs/INPUT_DESIGN.md)
- [QA Plan](docs/QA_PLAN.md)
- [Build Guide](docs/BUILD_GUIDE.md)
- [Sprint 0](docs/SPRINT_0.md)
- [Security and Local Data](docs/SECURITY_AND_DATA.md)

## کنترل‌ها در نسخه‌ی Greybox

- WASD / Arrow Keys: حرکت
- Shift: دویدن
- Space: پرش
- Mouse: چرخش دوربین
- E: ورود / خروج خودرو
- WASD: کنترل خودرو
- Escape: آزادسازی / گرفتن نشانگر ماوس

## وضعیت Qualification

| حوزه | وضعیت |
|---|---|
| Repository source scaffold | Created |
| Godot import / parse | Not verified |
| Desktop runtime | Not verified |
| Android export | Not verified |
| Android Mobile | Not verified |
| Android TV / Gamepad | Not verified |
| Touch UI | Not implemented |
| Final art / animation / city assets | Not implemented |
