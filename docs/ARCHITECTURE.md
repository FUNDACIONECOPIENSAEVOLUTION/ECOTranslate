# Arquitectura ECOTranslate

## Dos productos separados

- **Sokuji upstream**: aplicación completa Electron/TypeScript, motor nativo C/C++ (ASR, traducción, TTS) y backend CPU/Vulkan; descarga y actualización desde https://github.com/kizuna-ai-lab/sokuji.
- **ECOTranslate Core**: biblioteca independiente Rust, sin acceso directo todavía al audio ni al motor de Sokuji. Contiene medición de latencia, cálculo RMS/pico, detección básica de silencio y ABI C de diagnóstico.

No se duplicará el ASR/MT/TTS que Sokuji ya implementa. En vez de sustituirlo, se investigarán los puntos medibles de mejora y las interfaces autorizadas de extensión.

## Integración prevista

Sokuji (Electron/Node) -> adaptador Node-API o proceso sidecar -> ECOTranslate Rust Core -> funciones específicas, con métricas. El núcleo Rust **no** expone actualmente ni implementa un adaptador Node-API. El C ABI de Rust (versión 1) es propio y **no es** el ABI 4 de Sokuji. No deben confundirse.

## Seguridad y rendimiento

- Latencia extremo a extremo = captura + detección de turno + ASR + traducción + TTS + ruteo de audio. El tiempo de compilación de Rust no mide esto.
- Comparar CPU y Vulkan usando idéntica frase, modelo, modo, batería/corriente y tres o más repeticiones.
- Evitar nuevas dependencias hasta establecer las métricas del motor original.
- No exportar conversaciones privadas, credenciales, perfiles ni grabaciones al repositorio.
- Nunca exponer un servicio local a Internet por defecto.
- Resolver rutas de audio antes de habilitar voz-a-voz. Controlar eco y doble escucha.

