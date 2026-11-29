D-Side Redux Mobile

Hello! We hit single.

Have fun with D-Side Redux Mobile, a mobile-focused adaptation of D-Side Redux powered by NightmareVision Mobile.

https://static.wikia.nocookie.net/fridaynightfunking/images/f/fc/DSideReduxLogo.png/revision/latest/scale-to-width/360?cb=20261128102908

---

About the Port

D-Side Redux Mobile is a mobile adaptation built on top of "NightmareVision Mobile" (https://github.com/BrenninhoTools/NightmareVision-Mobile).

This project aims to bring the D-Side Redux experience to Android devices while preserving its original content and gameplay.

Features

- Android-focused optimizations.
- Mobile touchscreen controls.
- Widescreen support improvements.
- Flixel Animate atlas loading fixes and compatibility work.
- Mobile-friendly gameplay experience.
- GitHub Actions build workflow.

Some features may still be under development.

---

How to Compile

Requirements

- Haxe 4.3.6
- Haxelib 4.2.0 or newer.
- Git.
- Android SDK and NDK.
- Java Development Kit (JDK).
- Required libraries listed in ".hxpkg".

Install Dependencies

Open a terminal in the project directory and run:

haxelib git hxpkg https://github.com/ADA-Funni/hxpkg add-hmm-compatibility
haxelib run hxpkg install

Setup Lime

After installing the required libraries:

haxelib run lime rebuild cpp -release

Build

For Windows:

haxelib run lime test windows -release

For Android:

haxelib run lime build android -release

Additional Android SDK/NDK configuration may be required.

---

Special Thanks

- ShadowMario and the Psych Engine team for "Psych Engine" (https://github.com/ShadowMario/FNF-PsychEngine).

- BrenninhoTools and the NightmareVision team for "NightmareVision Mobile" (https://github.com/BrenninhoTools/NightmareVision-Mobile), which serves as the foundation for this port.

- Nebula_Zorua for "EXE Psych Fork" (https://github.com/nebulazorua/exe-psych-fork) and its Modchart backend.

- Rozebud for the Chart Editor little buddies and "FPS Plus" (https://github.com/ThatRozebudDude/FPS-Plus-Public).

- FunkinCrew for their "Lime" (https://github.com/FunkinCrew/lime), "OpenFL" (https://github.com/FunkinCrew/openfl) and "Hxcpp" (https://github.com/FunkinCrew/hxcpp) forks.

- MaybeMaru for "MoonChart" (https://github.com/MaybeMaru/moonchart) and "Flixel Animate" (https://github.com/MaybeMaru/flixel-animate).

- DuskieWhy for the original NightmareVision project and its contributions.

- The D-Side Redux team for the original mod and its content.

---

Project Information

Project: D-Side Redux Mobile
Developer / Port Maintainer: HendrixFunker
Base Engine: NightmareVision Mobile
Original Engine: Psych Engine
Target Platform: Android

This is an unofficial community port. All original assets, trademarks and contributions belong to their respective owners.

---

Have fun playing D-Side Redux on mobile!

Made by HendrixFunker.
