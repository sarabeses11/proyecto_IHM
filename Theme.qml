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

    // Estados semánticos (siempre acompañados de forma de icono y texto)
    readonly property color criticalMain: "#C62828"
    readonly property color criticalBg: "#FCE8E8"
    readonly property color criticalBorder: "#C62828"

    // Alta: texto #B45309 sobre #FEF3C7 (antes #D97706, 2,9:1)
    readonly property color highMain: "#B45309"
    readonly property color highBg: "#FEF3C7"
    readonly property color highBorder: "#D97706"

    // Aviso: texto #8A5A00 sobre #FFF8E1 (antes #B47B00, 3,4:1)
    readonly property color warningMain: "#8A5A00"
    readonly property color warningBg: "#FFF8E1"
    readonly property color warningBorder: "#D99B00"

    readonly property color normalMain: "#2E7D32"
    readonly property color normalBg: "#E8F5E9"
    readonly property color normalBorder: "#2E7D32"

    readonly property color infoMain: "#1D4ED8"
    readonly property color infoBg: "#EFF6FF"
    readonly property color infoBorder: "#3B82F6"

    readonly property color manualMain: "#9A3412"
    readonly property color manualBg: "#FFEDD5"
    readonly property color manualBorder: "#EA580C"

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
