# proyecto_IHM

**Supervisión de Invernadero Automatizado (Tema A) — Prototipo navegable (Entrega 4)**

Prototipo navegable en Qt Quick (QML) para la Entrega 4 de la asignatura *Interfaz Humano-Máquina* (Grado en Informática Industrial y Robótica, UPV). Es un prototipo **sin lógica de negocio y sin conexión al simulador**: todos los datos (invernaderos, alarmas, propuestas, histórico) son de maqueta y están en `PrototypeState.qml`. La conexión con el simulador y la lógica en C++ se harán en la Entrega 5.

## Integrantes del grupo

- Sara Beses Martínez
- Marcos Osa Escribano
- Mar Real Osca

## Qué hace el prototipo

La aplicación se adapta a las dos plataformas del encargo y se puede cambiar de una a otra al iniciar sesión:

- **Panel táctil** de la caseta de riego (1024×600): botones grandes, pensado para uso con guantes y consulta rápida.
- **Ordenador de oficina** (1920×1080): diseño más denso con edición, filtros y bandejas.

### Inicio de sesión y roles (RF-15)

Al abrir la aplicación se elige la plataforma y un usuario de demostración. Cada rol tiene permisos distintos:

| Usuario | Rol | Permisos |
|---|---|---|
| Antonio | Agricultor | Supervisar, proponer, reconocer alarmas y ejecutar la emergencia AL-01 |
| Lucía | Operaria de planta | Control manual, aprobar propuestas, programar y editar umbrales |
| Raúl | Instalador | Infraestructura, diagnóstico, conmutar a bomba auxiliar e inhibir |

### Contenedores y vistas

| ID | Archivo | Contenido |
|---|---|---|
| C0 | `LoginView.qml` | Selección de plataforma, usuario y rol |
| — | `AlarmStatusBar.qml` | Barra superior fija: alarma más grave, contadores por prioridad, estado del enlace con el controlador y usuario activo |
| — | `SideNav.qml` | Menú de navegación (vertical en Panel, horizontal en PC); algunas entradas dependen del rol |
| C1 | `OverviewView.qml`, `GreenhouseCard.qml` | Vista general de los 3 invernaderos (Tomate y Pimiento), filtro por cultivo y condiciones exteriores |
| C2 / C3 | `GreenhouseDetailView.qml` | Variables por sector (incluye "Sin datos"), modo Automático/Manual y control de actuadores |
| C4 | `ProposalsView.qml` | Propuestas de ajuste: creación rápida y bandeja para aprobar o rechazar |
| C5 | `AlarmsListView.qml` | Lista priorizada de alarmas, con filtros y alarmas suprimidas |
| C6 | `AlarmDetailView.qml` | Detalle de alarma (p. ej. helada crítica): valor, umbral, mini-tendencia, escalado y reconocimiento |
| C7 / C8 | `TrendsHistoryView.qml` | Gráficas de tendencia e histórico filtrable de alarmas y eventos |
| C9 / C10 | `ScheduleThresholdsView.qml` | Programación de riego y clima, y umbrales de alarma (edición en PC, solo consulta en Panel) |
| C11 / C12 | `InfrastructureView.qml` | Esquema de sensores y actuadores y diagnóstico técnico (solo instalador) |
| CM | `ConfirmDialog.qml` | Diálogo de confirmación compartido para acciones críticas (RF-09) |

### Archivos de apoyo

- `main.qml`: ventana principal; enlaza barra, menú y vista activa según la ruta.
- `PrototypeState.qml` (singleton): estado global del prototipo, datos de maqueta, permisos por rol y navegación.
- `Theme.qml` (singleton): paleta de alto contraste (luz solar y daltonismo), tamaños táctiles y tipografía.
- `StatusPill.qml`: insignia de estado con color, icono y texto (RNF-03).
- `AppIcon.qml`: iconos vectoriales propios, dibujados en Canvas; no hay iconos ni código de terceros.
- `qmldir`: registra `PrototypeState` y `Theme` como singletons. **Es imprescindible**: sin él, los valores aparecen como `undefined`.

## Cómo probar el prototipo

Escenario de demostración con el valor de maqueta cargado:

1. Inicia sesión como **Antonio** en Panel, o como **Lucía** en PC.
2. En la vista general, el **Invernadero 1** está en alarma por riesgo de helada (AL-01). Pulsa la alarma de la barra superior para abrir su detalle.
3. Reconoce la alarma o ejecuta la acción recomendada, y confirma en el diálogo.
4. Entra en **Invernadero 3** para ver un sector sin datos y una bomba averiada (AL-03, AL-05). Inicia sesión como **Raúl** para diagnosticarlo en *Infraestructura*.

## Compilación y ejecución

Requisitos: **Qt 6** (probado con Qt 6.11.2, MinGW 64-bit) y Qt Creator.

1. Abre `proyecto_mar.pro` en Qt Creator y selecciona el kit *Desktop Qt 6.x MinGW 64-bit*.
2. Comprueba que `qml.qrc` incluye todos los `.qml` y el archivo `qmldir`.
3. *Build → Run qmake*, *Clean All* y *Rebuild All*.
4. Ejecuta con el botón Run (Ctrl+R).

Desde terminal:

```
qmake6 && make && ./proyecto_mar
```

(En Windows con MinGW, `mingw32-make` en lugar de `make`, y el ejecutable queda en `build/.../debug/proyecto_mar.exe`).
