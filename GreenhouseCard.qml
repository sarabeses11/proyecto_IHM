import QtQuick
import QtQuick.Layouts

// Tarjeta de invernadero para C1 Vista general (legible a 2 metros en Panel, compacta en PC)
// El estado se calcula a partir de la alarma activa más grave del invernadero (Q-04):
// Crítica (rojo + triángulo), Alta (naranja + rombo), Aviso (amarillo + círculo) o Normal (verde + check)
Rectangle {
    id: card
    property var greenhouse
    property bool compact: false

    readonly property string ghStatus: greenhouse ? PrototypeState.greenhouseStatus(greenhouse.id) : "NORMAL"
    readonly property string alarmSummary: greenhouse ? PrototypeState.greenhouseAlarmSummary(greenhouse.id) : ""

    radius: Theme.radiusCard
    color: {
        if (ghStatus === "ALARMA") return Theme.criticalBg
        if (ghStatus === "ALTA") return Theme.highBg
        if (ghStatus === "AVISO") return Theme.warningBg
        return Theme.bgSurface
    }
    border.color: {
        if (ghStatus === "ALARMA") return Theme.criticalBorder
        if (ghStatus === "ALTA") return Theme.highBorder
        if (ghStatus === "AVISO") return Theme.warningBorder
        return Theme.borderStrong
    }
    border.width: ghStatus !== "NORMAL" ? 2.5 : 1.5

    readonly property color summaryColor: {
        if (ghStatus === "ALARMA") return Theme.criticalMain
        if (ghStatus === "ALTA") return Theme.highMain
        return Theme.warningMain
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (greenhouse) PrototypeState.openGreenhouse(greenhouse.id)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: compact ? 14 : 16
        spacing: compact ? 6 : 8

        // Cabecera con icono, nombre y cultivo (PC)
        RowLayout {
            visible: compact
            Layout.fillWidth: true
            spacing: 10
            AppIcon { name: "greenhouse"; iconColor: Theme.textPrimary; implicitWidth: 34; implicitHeight: 34 }
            ColumnLayout {
                spacing: 0
                Text {
                    text: greenhouse ? greenhouse.name : ""
                    font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
                }
                Text {
                    text: greenhouse ? greenhouse.crop : ""
                    font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.textSecondary
                }
            }
            Item { Layout.fillWidth: true }
        }

        // Cabecera del panel: icono + nombre + cultivo en una fila para dejar sitio al resumen de alarmas
        RowLayout {
            visible: !compact
            Layout.alignment: Qt.AlignHCenter
            spacing: 10
            AppIcon { name: "greenhouse"; iconColor: Theme.textPrimary; implicitWidth: 40; implicitHeight: 40 }
            ColumnLayout {
                spacing: 0
                Text {
                    text: greenhouse ? greenhouse.name : ""
                    font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: Theme.textPrimary
                }
                Text {
                    text: greenhouse ? greenhouse.crop : ""
                    font.family: Theme.fontFamily; font.pixelSize: 15; color: Theme.textSecondary
                }
            }
        }

        // Estado global con color + icono + texto (RNF-03) y, en el PC, el modo al lado (CAM-02, RF-08)
        RowLayout {
            Layout.alignment: compact ? Qt.AlignLeft : Qt.AlignHCenter
            Layout.fillWidth: compact
            spacing: 8
            StatusPill {
                status: card.ghStatus
                compact: card.compact
            }
            Item { visible: compact; Layout.fillWidth: true }
            StatusPill {
                visible: compact
                compact: true
                status: greenhouse && greenhouse.mode === "Manual" ? "MANUAL" : "AUTOMATICO"
                customText: greenhouse ? greenhouse.mode : ""
            }
        }

        // Resumen de alarmas activas del invernadero: «Bomba 2 averiada · Sector B sin datos» (Q-04, CU-03)
        Text {
            visible: card.alarmSummary !== ""
            Layout.fillWidth: true
            horizontalAlignment: compact ? Text.AlignLeft : Text.AlignHCenter
            text: card.alarmSummary
            font.family: Theme.fontFamily
            font.pixelSize: compact ? 14 : 16
            font.bold: true
            color: card.summaryColor
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        // Temperatura principal (legible a 2 m)
        RowLayout {
            Layout.alignment: compact ? Qt.AlignLeft : Qt.AlignHCenter
            spacing: 8
            AppIcon { name: "thermometer"; iconColor: Theme.textPrimary; implicitWidth: compact ? 22 : 26; implicitHeight: compact ? 22 : 26 }
            Text {
                text: greenhouse ? greenhouse.temp.toFixed(1).replace(".", ",") + " °C" : "--"
                font.family: Theme.fontFamily
                font.pixelSize: compact ? 24 : 32
                font.bold: true
                color: Theme.textPrimary
            }
        }

        // Humedad y radiación (RF-02)
        RowLayout {
            Layout.alignment: compact ? Qt.AlignLeft : Qt.AlignHCenter
            spacing: 14
            RowLayout {
                spacing: 4
                AppIcon { name: "droplet"; iconColor: Theme.textSecondary; implicitWidth: 18; implicitHeight: 18 }
                Text {
                    text: greenhouse ? greenhouse.humidity + " %" : "--"
                    font.family: Theme.fontFamily; font.pixelSize: compact ? 15 : 18; color: Theme.textSecondary
                }
            }
            RowLayout {
                spacing: 4
                AppIcon { name: "sun"; iconColor: Theme.textSecondary; implicitWidth: 18; implicitHeight: 18 }
                Text {
                    text: greenhouse ? greenhouse.radiation + " W/m²" : "--"
                    font.family: Theme.fontFamily; font.pixelSize: 15; color: Theme.textSecondary
                }
            }
        }

        Item { Layout.fillHeight: true; visible: !compact }

        // Badge de modo visible en Panel (CAM-02)
        StatusPill {
            visible: !compact
            Layout.alignment: Qt.AlignHCenter
            compact: true
            status: greenhouse && greenhouse.mode === "Manual" ? "MANUAL" : "AUTOMATICO"
            customText: greenhouse ? "Modo " + greenhouse.mode : ""
        }
    }
}
