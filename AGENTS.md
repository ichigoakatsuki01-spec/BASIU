# BASIU (Proyecto Necrophalt 8) — Guía Maestra para Agentes

## 1. Visión del Juego
Juego de carreras arcade de horror en **3D horizontal** (inspirado en Asphalt 8), optimizado para **60 FPS** en hardware de gama media (Intel Core i5, 8 GB RAM).

## 2. Motor y Reglas Técnicas
- **Motor:** Godot 4 (GDScript).
- **Orientación:** 100% horizontal (landscape).
- **Rendimiento:** Sin shaders pesados innecesarios; mantener 60 FPS, geometría optimizada y pool de partículas.
- **Idioma:** Nombres de código/archivos en `snake_case` (inglés o español consistente); textos visibles al jugador en **español**.
- **Control de versiones:** Ningún agente hace push directo a `main`. Cada agente trabaja en su propia rama (`feat/<modulo>`) y entrega cambios en sus carpetas asignadas.

## 3. Mecánicas Core Obligatorias
1. **Conducción sin asistencias:** Manejo ajustado (*tighter handling*), curvas cerradas y saltos en carreteras rotas (*broken-road jumps*).
2. **Arcade Nitro:** Drift para cargar nitro, trucos aéreos y *takedowns*.
3. **Horror & Monstruo Devorador:** Un monstruo fuera de pista que solo devora autos que se salen del trazado (con diálogos/burlas al devorar), sin asistencias de conducción.
4. **Duelos y Jefes:** Jefes como **Malakor**, modo **Posesión** y portales al Inframundo (*Underworld portals*).
5. **Atmósfera:** Espejo retrovisor embrujado, efectos **VHS** sutiles y audio procedural.
6. **Lobby / Menús:** Lobby con meteoritos cayendo, jefes frente a frente, auto girando en el centro, menús organizados, pistas distintas y un **toggle para desactivar el screen-shake**.

## 4. Estructura de Carpetas y Dueños (Sin Conflictos)
```text
BASIU/
├── project.godot
├── AGENTS.md
├── .gitignore
├── scenes/
│   ├── lobby/          -> Agente 3 (UI & Lobby)
│   ├── tracks/         -> Agente 2 (Pistas & Entorno)
│   ├── vehicles/       -> Agente 1 (Físicas & Autos)
│   └── ui/             -> Agente 3 (HUD, Espejo, Menús)
├── scripts/
│   ├── vehicle/        -> Agente 1 (Conducción, Drift, Nitro, Trucos)
│   ├── ai_horror/      -> Agente 4 (Malakor, Monstruo Devorador, Posesión)
│   ├── track/          -> Agente 2 (Saltos, Portales, Límites fuera de pista)
│   ├── ui/             -> Agente 3 (Menús, Toggle Screen-Shake, VHS)
│   └── audio/          -> Agente 4 (Audio procedural)
└── assets/
    ├── models/
    ├── textures/
    └── shaders/        -> Agente 3 (Efecto VHS ligero)
---

### 2. Reparto de Agentes (Fase 1 — Base Jugable)
Cuando pongas a trabajar a tus agentes, dales exactamente estas tareas en paralelo para que ninguno se pise el código:

* **Agente 1 — Físicas y Auto (`feat/vehicle-core`):** Crear el controlador de auto en 3D con manejo ajustado, curvas cerradas, drift para cargar nitro, saltos/trucos aéreos y detección de *takedowns* (sin asistencias de conducción).
* **Agente 2 — Pistas y Límites (`feat/tracks-core`):** Armar la primera pista modular con tramos largos, curvas cerradas, carreteras rotas para saltos, zonas marcadas de fuera de pista y disparadores de portales al Inframundo.
* **Agente 3 — Lobby, HUD y VHS (`feat/ui-lobby`):** Diseñar el lobby horizontal (auto girando al centro, caída de meteoritos, jefes de frente), menú organizado con *toggle* de screen-shake, HUD con medidor de nitro, espejo retrovisor embrujado y shader VHS ligero.
* **Agente 4 — Horror, Jefes y Audio (`feat/horror-ai`):** Programar la lógica del monstruo devorador (solo ataca fuera de pista y lanza burlas), la IA base del duelo contra **Malakor**, el modo Posesión y el generador de audio procedural.

---

### 3. Sube esta base a GitHub para que los agentes la vean
Guarda el archivo `AGENTS.md` en `C:\Users\Usuario\BASIU` y ejecuta esto en tu CMD dentro de esa carpeta:

```cmd
git add AGENTS.md
git commit -m "chore: agregar AGENTS.md base para Necrophalt 8"
git push -u origin main