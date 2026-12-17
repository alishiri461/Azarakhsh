# آذرخش | AZARAKHSH

**آذرخش: شهر بی‌قانون** — بازی سه‌بعدی Open-World Action / Crime برای Android Mobile و Android TV.

## وضعیت

پروژه در مرحله‌ی Foundation / Greybox قرار دارد. کدهای پایه‌ی Player، Vehicle، Input، Save، Mission، Health، Wallet و Wanted در مخزن ایجاد شده‌اند؛ اما تا زمان اجرای پروژه در Godot، هیچ‌کدام Runtime-Verified یا Accepted محسوب نمی‌شوند.

## فناوری و هدف

- Godot 4.7.2 / GDScript
- Third-person 3D
- Single Player / Offline
- Android Mobile و Android TV / Google TV
- Touch برای موبایل، Gamepad و TV Remote برای منوها
- فارسی و English
- Modular Monolith

## شروع

1. مخزن را Clone کنید.
2. پروژه را با Godot 4.7.2 باز کنید.
3. Scene اصلی `res://scenes/menus/main_menu.tscn` اجرا می‌شود.
4. با Start Game وارد Greybox شوید.
5. آزمون‌های پایه را طبق [Test Strategy](tests/README.md) اجرا کنید.

## کنترل‌های Greybox

- WASD / Arrow Keys یا Left Stick: حرکت
- Shift یا Left Stick Button: دویدن
- Space یا Gamepad A: پرش
- Mouse یا Right Stick: دوربین
- E یا Gamepad X: ورود / خروج خودرو
- F / Mouse Left / Gamepad RB: شلیک آزمایشی به هدف
- W/S یا Triggerها: گاز / ترمز
- A/D یا Left Stick: فرمان
- Escape یا Gamepad Start یا دکمه MENU موبایل: Pause
- TV Remote / D-Pad: جابه‌جایی Focus در منوها

## مستندات

- [GDD](docs/GDD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Input Design](docs/INPUT_DESIGN.md)
- [QA Plan](docs/QA_PLAN.md)
- [Build Guide](docs/BUILD_GUIDE.md)
- [Sprint 0](docs/SPRINT_0.md)
- [Security and Local Data](docs/SECURITY_AND_DATA.md)

## وضعیت Qualification

| حوزه | وضعیت |
|---|---|
| Repository source scaffold | Created |
| Foundation source code | Authored |
| Headless tests | Authored, not executed |
| Main/Pause menu focus flow | Implemented in source, not verified |
| Godot import / parse | Not verified |
| Desktop runtime | Not verified |
| Android export | Not verified |
| Android Mobile | Not verified |
| Android TV / Remote / Gamepad | Not verified |
| Touch UI | Implemented in source, not verified |
| Hitscan combat greybox | Implemented in source, not verified |
| Vehicle save/restore | Implemented in source, not verified |
| Final art / animation / city assets | Not implemented |
