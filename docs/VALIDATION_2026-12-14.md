# Evidencia de laboratorio — Windows Dell Inspiron 5567 — 2026-12-14

Origen: salidas de PowerShell proporcionadas durante pruebas dirigidas por el usuario. Es un resumen transcrito, no telemetría independiente.

- CPU: Intel Core i7-7500U 2C/4T. RAM total 15,89 GB; Intel HD Graphics 620, Vulkan visible en Sokuji.
- Rust 1.100.1 MSVC; Visual Studio Build Tools 2022 funcional. Se compilaron y probaron ocho tests del prototipo local (V10), biblioteca DLL de 116 KiB según salida anterior.
- V11: Python ctypes cargó DLL; eco_abi_version=1, AVX2=1, FMA=1, hilos=4. Esto **no** significa que la DLL esté conectada a Sokuji.
- Sokuji instalado desde GitHub oficial versión 0.57.1; SHA256 del instalador: 214B2F57097C6038FDC57EF4BE1DD537C128753F9878E8D1E4250FBAD20627DF; Authenticode válido según PowerShell del usuario.
- Modelos visibles en Sokuji con marca "Activo": Parakeet Ultra Q8_0 740 MB, PLaMo 3 Translate 0.8B 573 MB, Supertonic 3 313 MB. **No comprobado el inicio de sesión en modo exclusivamente local ni la ruta bidireccional.**
- V12: 30 muestras aproximadamente entre 10:52:04 y 10:53:34; CPU global media 9,9667%, pico 32%; memoria media de procesos seleccionados ~867,03 MB (suma de working sets, potencialmente compartidos); RAM libre media 9,699 GB, mínimo 9,68 GB.
- CSV de mediciones generado en la PC de usuario: ruta local ECOTranslate/sokuji/ecotranslate-performance.csv. **El CSV no está subido** por privacidad y porque no tenemos acceso directo a su máquina.
- Sin resultado sobre latencia extremo-a-extremo, exactitud ES-EN, ejecución desconectada, carga en videollamada o rendimiento de Rust integrado.

## Siguiente evidencia requerida

Capturas de Configuración > Sesión y audio confirmando Native en los tres pasos, muestra de frase con texto y voz en ambos sentidos, tiempos de ASR/MT/TTS, luego Teams simulada y comparaciones Auto/CPU/GPU.

