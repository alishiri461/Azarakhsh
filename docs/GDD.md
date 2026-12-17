# Game Design Document — Azarakhsh

## Product Vision

آذرخش یک بازی Single Player سه‌بعدی در سبک Open-World Action / Crime است. هدف نسخه‌ی اول، ارائه‌ی یک تجربه‌ی کوچک اما منسجم در یک شهر خیالی و قابل اجرا به‌صورت Offline روی Android Mobile و Android TV است.

## Target Platforms

- Android Mobile: Touch-first.
- Android TV / Google TV: Gamepad-first؛ TV Remote فقط برای منوها و تعاملات ساده.
- Tizen و webOS خارج از محدوده هستند؛ APK اندروید روی این سیستم‌عامل‌ها اجرا نمی‌شود.

## Core Pillars

1. Third-person character control.
2. رانندگی و تعامل با خودرو.
3. شهر فشرده با نواحی متمایز.
4. مأموریت‌های کوتاه و قابل تکمیل.
5. ذخیره‌سازی محلی و تجربه‌ی کاملاً آفلاین.

## World

شهر خیالی و Compact با پنج ناحیه‌ی هدف:
- Downtown
- Industrial Zone
- Residential
- Highway
- Harbor

این تقسیم‌بندی هدف طراحی است؛ ابعاد و اتصال نواحی در Blockout و Performance Qualification تعیین می‌شود.

## Player and Vehicles

- یک شخصیت اصلی سوم‌شخص.
- چرخه‌های حرکتی هدف: Idle, Walk, Run, Jump, Combat, Enter/Exit Vehicle, Death.
- سه کلاس خودروی هدف: Sedan, Sports Car, SUV.
- رانندگی شامل Steering, Acceleration, Braking, Collision و Camera است.

## Gameplay Scope

- پنج مأموریت/فعالیت کوتاه: هدف اولیه‌ی سه مأموریت داستانی و دو فعالیت جانبی.
- Combat و دشمن پایه.
- Wanted System سه‌سطحی، NPC population و اقتصاد ساده در اولویت بعدی و مشروط به زمان.
- Save/Load محلی.
- رابط کاربری فارسی و انگلیسی.

## Explicit Non-Goals for Version 1

- Multiplayer / Co-op.
- تخریب گسترده و فیزیک تخریب‌پذیر محیط.
- نقشه‌ای هم‌اندازه‌ی GTA V.
- سرویس آنلاین اجباری یا Backend.
- پشتیبانی از Tizen و webOS.

## Delivery Constraint

مهلت هدف ۳۰ روز است. این محدودیت بسیار فشرده است؛ در صورت عقب‌ماندگی، ابتدا قابلیت‌های P1 و جزئیات جهان کاهش می‌یابند. QA، پایداری و Release criteria حذف نمی‌شوند.
