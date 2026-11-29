D-Side Redux Mobile

<p align="center">
  <img src="https://static.wikia.nocookie.net/fridaynightfunking/images/f/fc/DSideReduxLogo.png/revision/latest/scale-to-width/360?cb=20261128102908" alt="D-Side Redux Logo">
</p><p align="center">
  **Una adaptación móvil de D-Side Redux para Android.**
</p>---

Acerca del proyecto

D-Side Redux Mobile es un port móvil de D-Side Redux, desarrollado sobre "NightmareVision Mobile" (https://github.com/BrenninhoTools/NightmareVision-Mobile).

El objetivo del proyecto es llevar la experiencia original de D-Side Redux a dispositivos Android, conservando su contenido, identidad visual y jugabilidad, mientras se incorporan adaptaciones específicas para pantallas táctiles.

Características

- Adaptación para dispositivos Android.
- Controles táctiles para jugar sin teclado físico.
- Compatibilidad con pantallas panorámicas (Wide).
- Mejoras de compatibilidad para la carga de recursos y atlas.
- Optimizaciones orientadas a dispositivos móviles.
- Conservación del contenido original de D-Side Redux.

Proyecto base

Este port utiliza como base:

"NightmareVision Mobile" (https://github.com/BrenninhoTools/NightmareVision-Mobile)

Desarrollado originalmente sobre el ecosistema de Psych Engine.

Compilación

Requisitos

- Haxe 4.3.6.
- Haxelib 4.2.0 o superior.
- Git.
- Android SDK y NDK.
- Java JDK.
- Las bibliotecas indicadas en ".hxpkg".

Instalación de dependencias

Desde el directorio del proyecto:

haxelib git hxpkg https://github.com/ADA-Funni/hxpkg add-hmm-compatibility
haxelib run hxpkg install

Preparación de Lime

haxelib run lime rebuild cpp -release

Para obtener instrucciones adicionales sobre la configuración del entorno, consulta la documentación de "NightmareVision Mobile" (https://github.com/BrenninhoTools/NightmareVision-Mobile).

Créditos y agradecimientos

Agradecimientos especiales a:

- D-Side Redux Team: por crear el mod original.
- BrenninhoTools: por NightmareVision Mobile, la base de este port.
- ShadowMario y colaboradores: por Psych Engine.
- Nebula_Zorua: por EXE Psych Fork y su backend de Modcharts.
- Rozebud: por las contribuciones al Chart Editor.
- FunkinCrew: por sus forks de Lime, OpenFL y HXCPP.
- MaybeMaru: por MoonChart y Flixel Animate.

Aviso

Este proyecto es un port no oficial desarrollado con fines de preservación y compatibilidad móvil.

Todos los derechos de los recursos originales pertenecen a sus respectivos autores y creadores.

---

D-Side Redux Mobile

Port móvil desarrollado por HendrixFunker.
