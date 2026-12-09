# proyecto_IHM
# Supervisión de Invernadero Automatizado (Tema A) — Prototipo Navegable (Entrega 4)

Prototipo navegable en **Qt Quick (QML)** sin lógica de negocio ni conexión al simulador, correspondiente a la **Entrega 4** de la asignatura *Interfaz Humano-Máquina* (Grado en Informática Industrial y Robótica, UPV).

## Integrantes del grupo
- Sara Beses Martínez
- Marcos Osa Escribano
- Mar Real Osca

## Vistas incluidas
- **Barra transversal superior:** aviso de alarma activa, estado de enlace y conmutador entre vista de **Panel táctil (1024×600)** y **PC de oficina (1920×1080)**.
- **Vista general (`VistaGeneral.qml`):** estado global de los 3 invernaderos (Tomate y Pimiento), condiciones exteriores y panel lateral de alarmas en modo PC.
- **Detalle y control (`DetalleInvernadero.qml`):** variables por sector (incluyendo estado *Sin datos*), modo *Automático / Manual* y controles táctiles de actuadores.
- **Alarma crítica (`AlarmaHelada.qml`):** información de riesgo de helada, acción recomendada y botones táctiles separados para *Ejecutar acción recomendada* y *Reconocer*.
- **Tendencias e histórico (`TendenciasHistorico.qml`):** evolución térmica y registro de eventos.
- **Programación y umbrales (`ProgramacionUmbrales.qml`):** horarios/duración de riego por sector y ajuste de umbrales de alarma con diálogo de confirmación (`DialogoConfirmacion.qml`).

## Compilación y ejecución (Qt 6)

Desde una terminal en la carpeta del proyecto:

```bash
qmake6 && make && ./proyecto
