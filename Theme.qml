pragma Singleton
import QtQuick

QtObject {
    // Paleta de alto contraste pensada para luz solar directa (caseta) y daltonismo (RNF-03)
    // Todos los tonos usados como TEXTO cumplen contraste >= 4,5:1 sobre su fondo (UNE-EN 301549 / WCAG 2.1, Q-13)
    readonly property color bgPage: "#F4F5F7"
    readonly property color bgSurface: "#FFFFFF"
    readonly property color bgDark: "#1C1E21"
    readonly property color bgSidebarPc: "#FFFFFF"
    readonly property color bgSidebarActive: "#1C1E21"

    readonly property color textPrimary: "#181A1F"
    readonly property color textSecondary: "#4B515C"
    readonly property color textMuted: "#5F6570"
    readonly property color textOnDark: "#FFFFFF"

    readonly property color borderDefault: "#D0D5DD"
    readonly property color borderStrong: "#181A1F"

    // Estados semánticos (paleta reducida: neutros para la UI general, color reservado a alarmas y estado OK).
    // Siempre acompañados de forma de icono y texto (RNF-03) y con contraste WCAG >= 4,5:1 (Q-13).
    // Crítica (▲ rojo): fondo suave + insignia roja con texto blanco (6,47:1)
    readonly property color criticalMain: "#B91C1C"
    readonly property color criticalBg: "#FEE2E2"
    readonly property color criticalBorder: "#B91C1C"
    readonly property color criticalBadgeBg: "#B91C1C"
    readonly property color criticalBadgeText: "#FFFFFF"

    // Alta (◆ naranja vivo): separada claramente del amarillo de Aviso en tono y luminancia
    // Texto blanco sobre #C2410C (5,18:1); texto #C2410C sobre #FFEDD5 (4,52:1)
    readonly property color highMain: "#C2410C"
    readonly property color highBg: "#FFEDD5"
    readonly property color highBorder: "#C2410C"
    readonly property color highBadgeBg: "#C2410C"
    readonly property color highBadgeText: "#FFFFFF"

    // Aviso (● amarillo puro): insignia #FACC15 con texto oscuro #181A1F (11,37:1),
    // evitando el marrón/naranja oscuro que antes se confundía con Alta.
    // Para texto sobre fondo claro se usa #854D0E (6,62:1 sobre #FEFCE8) o textPrimary.
    readonly property color warningMain: "#854D0E"
    readonly property color warningBg: "#FEFCE8"
    readonly property color warningBorder: "#CA8A04"
    readonly property color warningBadgeBg: "#FACC15"
    readonly property color warningBadgeText: "#181A1F"

    // Verde reservado únicamente a indicadores explícitos Normal / OK / Aprobada
    readonly property color normalMain: "#2E7D32"
    readonly property color normalBg: "#E8F5E9"
    readonly property color normalBorder: "#2E7D32"

    // Informativo y selección en tonos neutros (pizarra) para no añadir más colores que compitan con las alarmas
    readonly property color infoMain: "#374151"
    readonly property color infoBg: "#F3F4F6"
    readonly property color infoBorder: "#6B7280"

    // Modo Manual en gris oscuro de alto contraste (antes naranja, chocaba con alarmas Alta/Aviso)
    readonly property color manualMain: "#181A1F"
    readonly property color manualBg: "#E5E7EB"
    readonly property color manualBorder: "#181A1F"

    readonly property color disabledBg: "#ECEEF1"
    readonly property color disabledText: "#6B7280"

    // Radios y espaciado
    readonly property int radiusCard: 14
    readonly property int radiusButton: 10
    readonly property int radiusPill: 18

    // Objetivos táctiles (RNF-02 en dos niveles, Q-02). Panel de 10,1" a 1024x600 ≈ 117 ppp ≈ 4,6 px/mm
    //  - Cualquier control del panel: >= 48 px (≈ 10 mm), separación >= 12 px
    //  - Acciones críticas (C6, CM, actuadores de C3): >= 64 px (≈ 14 mm), separación >= 20 px
    readonly property int touchMinHeight: 48
    readonly property int touchCriticalHeight: 64
    readonly property int touchGap: 12
    readonly property int touchCriticalGap: 20

    // Alto de control según plataforma: 48 px en panel, 36 px en PC (ratón)
    readonly property int controlHeight: PrototypeState.isPanel ? touchMinHeight : 36

    // Tipografía multiplataforma (Q-15): se usa la fuente por defecto del sistema, que existe
    // siempre (Segoe UI en Windows, la sans del escritorio en Linux, SF/Helvetica en macOS)
    readonly property string fontFamily: Qt.application.font.family

    // Cadena de fuente para Canvas (Context2D). Se usa la familia genérica sans-serif, válida en todas las
    // plataformas; "bold 13px Segoe UI" (sin comillas y con una fuente que no existe en Linux) daba el aviso
    // «The font families specified are invalid»
    function canvasFont(px, bold) {
        return (bold ? "bold " : "") + px + "px sans-serif"
    }
}
