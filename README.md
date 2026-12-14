# ECOTranslate AI

Traducción bidireccional de voz en reuniones internacionales. Proyecto de **Fundación Ecopiensa Evolution** (Colombia), en desarrollo.

![Ícono ECOTranslate AI](%C3%8Dcono%20ECOTranslate%20AI%20con%20globo%20y%20auriculares.png)

## Estado verificable — 14 diciembre 2026

- **Sokuji 0.57.1** instalado en un Dell Inspiron 5567 con Windows; se conservan los derechos y el código del proyecto original.
- **Parakeet Ultra (ASR), PLaMo 3 Translate (MT), Supertonic 3 (TTS)** figuran activos en la interfaz. Activación no equivale a una conversación offline comprobada.
- **VB-Audio Virtual Cable**: entradas/salidas disponibles, pero existe una segunda instancia de controlador con error de inicio; no se elimina automáticamente.
- **Rust 1.100.1** y compilación MSVC verificados. ECOTranslate Core tiene módulos de análisis de audio, latencia y un ABI C de diagnóstico; **no está conectado aún a Sokuji**.
- **Muestra V12 (30 lecturas, ~90 s):** CPU del sistema promedio 9,97%, máximo 32%; suma de working sets de procesos coincidentes ~867 MB; RAM disponible media 9,699 GB. **No mide latencia ni prueba la traducción**, por lo que no demuestra optimización por Rust.
- Aún **no** existe instalador ECOTranslate completo, voz-a-voz verificada, ni paquete de distribución propio.

## Instalación y diagnóstico en Windows

Descargar el proyecto:

~~~powershell
git clone https://github.com/FUNDACIONECOPIENSAEVOLUTION/ECOTranslate.git "$HOME\ECOTranslate\ECOTranslate"
cd "$HOME\ECOTranslate\ECOTranslate"
~~~

Auditar programas y capacidades existentes (sin instalar nada):

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\doctor-windows.ps1
~~~

Revisar plan de dependencias faltantes (sin instalar):

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-windows.ps1
~~~

Instalar **solo Sokuji si falta**, desde release oficial y con verificación obligatoria de SHA256 de GitHub y firma Authenticode:

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-windows.ps1 -InstallMissing
~~~

El instalador NO modifica drivers de audio, NO instala modelos de IA de forma silenciosa y NO ejecuta software arbitrario. El usuario gestiona los modelos desde la interfaz de Sokuji, revisando su licencia.

Compilar el módulo Rust propio:

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\build-rust.ps1
~~~


Comprobar motores locales de IA y estimar viabilidad de memoria, sin instalar ni ejecutar modelos:

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\inspect-ai-windows.ps1 -ModelSizeGB 1.0
~~~

## Documentación

- [Dependencias, enlaces oficiales y permisos](docs/DEPENDENCIES.md)
- [Arquitectura e integración Sokuji/Rust](docs/ARCHITECTURE.md)
- [Plan técnico y pruebas](docs/ROADMAP.md)
- [Evidencia inicial y limitaciones](docs/VALIDATION_2026-12-14.md)
- [Créditos y licencias de terceros](docs/THIRD_PARTY.md)

## Normas del proyecto

Se prioriza software libre y trabajo local sin pagos por minuto. **Gratuito no siempre es código abierto**, y las licencias de los modelos pueden ser distintas a las del programa. No se descargan ni ejecutan componentes desconocidos o drivers sin verificación y autorización. Se utiliza el repositorio original de Sokuji como dependencia y referencia, **no se incorpora una copia no auditada de su código**.

Código original de ECOTranslate Core: licencia MIT (ver LICENSE). Las partes que se deriven o combinen con Sokuji deben cumplir la licencia AGPL-3.0 de Sokuji y los avisos de terceros.

