# Plan de desarrollo y criterios de aceptación

## Prioridad 0 — Traductor real para reuniones

- [ ] En Sokuji establecer Transcripción=Native, Traducción=Native, Voz=Native; verificar español/inglés en ambos sentidos.
- [ ] Reproducir una frase de cada interlocutor; documentar transcripción original, texto traducido y resultado audible.
- [ ] Comprobar funcionamiento sin conexión y ausencia de consumos por API.
- [ ] Teams: micrófono CABLE Output y salida a auriculares; realizar prueba sin eco y con consentimiento de participantes.
- [ ] Mantener intérprete humano como respaldo.

## Prioridad 1 — Inventario e instalador

- [x] Auditoría Windows sin mutaciones.
- [x] Instalador controlado de Sokuji con SHA256 y Authenticode.
- [ ] Integración verificada de descargas de modelos con licencias y hashes propios (sin forzar).
- [ ] Detección de driver duplicado y reparación manual documentada.
- [ ] Inventario opcional de motores de IA del usuario (Ollama, Whisper, Piper, modelos locales); sin recorridos arbitrarios de discos.

## Prioridad 2 — Rust e integración

- [x] Core Rust aislado: medición de latencia, RMS, pico, silencio y funciones de diagnóstico C ABI.
- [ ] Benchmarks de latencia reales con registros anonimizados, cinco repeticiones por combinación.
- [ ] Adaptador Node-API/subproceso con recuperación, pruebas y reversibilidad.
- [ ] Optimización que demuestre disminución estadísticamente consistente de latencia sin pérdida de calidad.
- [ ] Integrar icono, empaquetado Windows y Linux, firma y hashes de descarga.
- [ ] Revisión de licencias y avisos de autoría para distribución derivada de Sokuji.

## Regla de aceptación

Una opción solo se marca como completa después de prueba reproducible. "Instalado", "descargado", "compila" y "funciona en videollamada" son estados distintos.

