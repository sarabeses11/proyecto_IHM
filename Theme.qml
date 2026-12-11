pragma Singleton
import QtQuick

QtObject {
    // Paleta de alto contraste pensada para luz solar directa (caseta) y daltonismo (RNF-03)
    readonly property color bgPage: "#F4F5F7"
    readonly property color bgSurface: "#FFFFFF"
    readonly property color bgDark: "#1C1E21"
    readonly property color bgSidebarPc: "#FFFFFF"
    readonly property color bgSidebarActive: "#1C1E21"

    readonly property color textPrimary: "#181A1F"
    readonly property color textSecondary: "#5A606B"
    readonly property color textMuted: "#7C828E"
    readonly property color textOnDark: "#FFFFFF"

    readonly property color borderDefault: "#D0D5DD"
    readonly property color borderStrong: "#181A1F"

    // Estados semánticos (siempre acompañados de forma de icono y texto)
    readonly property color criticalMain: "#C62828"
    readonly property color criticalBg: "#FCE8E8"
    readonly property color criticalBorder: "#C62828"

    readonly property color highMain: "#D97706"
    readonly property color highBg: "#FEF3C7"
    readonly property color highBorder: "#D97706"

    readonly property color warningMain: "#B47B00"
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

    // Radios y espaciado
    readonly property int radiusCard: 14
    readonly property int radiusButton: 10
    readonly property int radiusPill: 18

    // Dimensiones mínimas táctiles (RNF-02: >= 10 mm en panel 1024x600 => >= 64 px)
    readonly property int touchMinHeight: 64
    readonly property int touchGap: 12

    readonly property string fontFamily: "Segoe UI"
}
