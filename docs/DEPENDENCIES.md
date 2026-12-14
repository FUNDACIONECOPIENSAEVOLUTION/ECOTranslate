# Dependencias, fuentes oficiales y política de instalación

| Componente | Función | Descarga oficial | Régimen y control |
|---|---|---|---|
| Sokuji | Aplicación base de interpretación | https://github.com/kizuna-ai-lab/sokuji/releases | AGPL-3.0, el proyecto **no** es ECOTranslate |
| Rust / rustup | Compilar núcleo opcional | https://rustup.rs/ | Open source; solo para desarrollo |
| Git | Control de versiones | https://git-scm.com/download/win | Open source |
| CMake | Compilar fuente nativa de Sokuji | https://cmake.org/download/ | Open source, **no requerido** para usar el instalador Sokuji |
| Node.js | Compilar aplicación Electron | https://nodejs.org/en/download | Open source; uso de desarrollo |
| Visual Studio Build Tools | Toolchain MSVC en Windows | https://visualstudio.microsoft.com/visual-cpp-build-tools/ | Herramienta de Microsoft, licencia propia; no se presenta como software libre |
| VB-Audio Virtual Cable | Micrófono virtual | https://vb-audio.com/Cable/ | Donationware/propietario. **No** es software libre. Instalación manual por permisos de driver |
| Modelos ASR/MT/TTS | Reconocimiento, traducción y voz | En Sokuji: Configuración > Modelos locales y almacenamiento | Revisar licencia y compatibilidad ES/EN *individualmente* |

## Política de detección

1. Comprobar instalados por PATH y rutas conocidas; leer versiones y arquitectura, sin asumir que "no está en PATH" significa "no existe".
2. Confirmar disponibilidad de CPU, GPU y memoria; no confundir Vulkan detectado con aceleración demostrada.
3. En modo estándar, generar **solo informe**; si se autoriza -InstallMissing, únicamente descargar e instalar Sokuji cuando falte.
4. Descargar desde GitHub oficial, verificar digest SHA256 publicado en su API y firma válida del instalador. Si falta digest o firma, detener.
5. No reemplazar una instalación existente ni instalar controladores en automático. El driver virtual puede exigir reinicio y revisión de licencia.
6. Modelos se descargan por UI de Sokuji; no se redistribuyen modelos ni se asume permiso comercial ilimitado.
7. Cualquier incorporación de herramientas (Ollama, Whisper, Piper, etc.) exige una ficha de requisitos/licencia, prueba y plan de reversión. Que exista en el equipo no implica que ECOTranslate lo use.

## Inicio sin conexión

El objetivo es que ASR, MT y TTS funcionen localmente y sin cuentas. Debe verificarse con red desconectada, tanto el reconocimiento como las dos traducciones y la generación de voz. Una sesión puede seleccionar accidentalmente Bing/Edge aunque haya modelos descargados.

## Audio

Sokuji entrega audio traducido al cable virtual, y Teams/Zoom/Meet consumen su extremo de captura. Verificar que el micrófono físico no entre directo simultáneamente; evitar capturar audio traducido como audio fuente. Se detectó segunda instancia ROOT\\MEDIA\\0001 con fallo de inicio en un Windows de prueba: NO eliminar automáticamente hasta confirmar su función.

