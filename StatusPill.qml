import QtQuick
import QtQuick.Layouts

// Insignia de estado con redundancia color + forma de icono + texto (RNF-03)
// Las alarmas usan relleno sólido de alto contraste para distinguir con claridad
// Crítica (rojo/blanco), Alta (naranja/blanco) y Aviso (amarillo/oscuro).
Rectangle {
    id: pill
    property string status: "NORMAL" // ALARMA, ALTA, AVISO, NORMAL, MANUAL, AUTOMATICO
    property string customText: ""
    property bool compact: false

    readonly property bool isCritical: status === "ALARMA" || status === "CRÍTICA"
    readonly property bool isHigh: status === "ALTA"
    readonly property bool isWarning: status === "AVISO"

    readonly property color fgColor: {
        if (isCritical) return Theme.criticalBadgeText
        if (isHigh) return Theme.highBadgeText
        if (isWarning) return Theme.warningBadgeText
        if (status === "MANUAL") return Theme.manualMain
        if (status === "AUTOMATICO") return Theme.textPrimary
        return Theme.normalMain
    }

    readonly property color bgColor: {
        if (isCritical) return Theme.criticalBadgeBg
        if (isHigh) return Theme.highBadgeBg
        if (isWarning) return Theme.warningBadgeBg
        if (status === "MANUAL") return Theme.manualBg
        if (status === "AUTOMATICO") return Theme.bgSurface
        return Theme.normalBg
    }

    readonly property color strokeColor: {
        if (isCritical) return Theme.criticalBorder
        if (isHigh) return Theme.highBorder
        if (isWarning) return Theme.warningBorder
        if (status === "MANUAL") return Theme.manualBorder
        if (status === "AUTOMATICO") return Theme.borderDefault
        return Theme.normalBorder
    }

    readonly property color iconFill: {
        if (isCritical || isHigh || isWarning) return fgColor
        return fgColor
    }

    readonly property color iconGlyph: {
        if (isCritical || isHigh || isWarning) return bgColor
        return "#FFFFFF"
    }

    readonly property string iconName: {
        if (isCritical) return "alert-triangle"
        if (isHigh) return "alert-diamond"
        if (isWarning) return "info-circle"
        if (status === "MANUAL") return "hand"
        if (status === "AUTOMATICO") return "auto"
        return "check-circle"
    }

    implicitHeight: compact ? 28 : 34
    implicitWidth: row.implicitWidth + (compact ? 18 : 26)
    radius: implicitHeight / 2
    color: bgColor
    border.color: strokeColor
    border.width: status === "MANUAL" ? 2 : 1.5

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        AppIcon {
            name: pill.iconName
            iconColor: pill.iconFill
            glyphColor: pill.iconGlyph
            implicitWidth: pill.compact ? 14 : 16
            implicitHeight: pill.compact ? 14 : 16
        }

        Text {
            text: pill.customText !== "" ? pill.customText : pill.status
            color: pill.fgColor
            font.family: Theme.fontFamily
            font.pixelSize: pill.compact ? 13 : 14
            font.bold: true
        }
    }
}
