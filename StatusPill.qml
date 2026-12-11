import QtQuick
import QtQuick.Layouts

// Insignia de estado con redundancia color + forma de icono + texto (RNF-03)
Rectangle {
    id: pill
    property string status: "NORMAL" // ALARMA, ALTA, AVISO, NORMAL, MANUAL, AUTOMATICO
    property string customText: ""
    property bool compact: false

    readonly property color fgColor: {
        if (status === "ALARMA" || status === "CRÍTICA") return Theme.criticalMain
        if (status === "ALTA") return Theme.highMain
        if (status === "AVISO") return Theme.warningMain
        if (status === "MANUAL") return Theme.manualMain
        if (status === "AUTOMATICO") return Theme.textPrimary
        return Theme.normalMain
    }

    readonly property color bgColor: {
        if (status === "ALARMA" || status === "CRÍTICA") return Theme.criticalBg
        if (status === "ALTA") return Theme.highBg
        if (status === "AVISO") return Theme.warningBg
        if (status === "MANUAL") return Theme.manualBg
        if (status === "AUTOMATICO") return Theme.bgSurface
        return Theme.normalBg
    }

    readonly property string iconName: {
        if (status === "ALARMA" || status === "CRÍTICA") return "alert-triangle"
        if (status === "ALTA") return "alert-diamond"
        if (status === "AVISO") return "info-circle"
        if (status === "MANUAL" || status === "AUTOMATICO") return "hand"
        return "check-circle"
    }

    implicitHeight: compact ? 26 : 34
    implicitWidth: row.implicitWidth + (compact ? 18 : 26)
    radius: implicitHeight / 2
    color: bgColor
    border.color: fgColor
    border.width: status === "MANUAL" ? 2 : 1.5

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        AppIcon {
            name: pill.iconName
            iconColor: pill.fgColor
            implicitWidth: pill.compact ? 14 : 16
            implicitHeight: pill.compact ? 14 : 16
        }

        Text {
            text: pill.customText !== "" ? pill.customText : pill.status
            color: pill.fgColor
            font.family: Theme.fontFamily
            font.pixelSize: pill.compact ? 12 : 14
            font.bold: true
        }
    }
}
