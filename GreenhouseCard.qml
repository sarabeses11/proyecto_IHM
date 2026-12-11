import QtQuick
import QtQuick.Layouts

// Tarjeta de invernadero para C1 Vista general (legible a 2 metros en Panel, compacta en PC)
Rectangle {
    id: card
    property var greenhouse
    property bool compact: false

    radius: Theme.radiusCard
    color: {
        if (!greenhouse) return Theme.bgSurface
        if (greenhouse.status === "ALARMA") return Theme.criticalBg
        if (greenhouse.status === "AVISO") return Theme.warningBg
        return Theme.bgSurface
    }
    border.color: {
        if (!greenhouse) return Theme.borderDefault
        if (greenhouse.status === "ALARMA") return Theme.criticalBorder
        if (greenhouse.status === "AVISO") return Theme.warningBorder
        return Theme.borderStrong
    }
    border.width: greenhouse && greenhouse.status !== "NORMAL" ? 2.5 : 1.5

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (greenhouse) PrototypeState.openGreenhouse(greenhouse.id)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: compact ? 14 : 18
        spacing: compact ? 8 : 12

        // Cabecera con icono, nombre y cultivo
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
                    font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                }
            }
            Item { Layout.fillWidth: true }
            // Cambio tras evaluación CAM-02: modo siempre visible también en C1 (RF-08)
            StatusPill {
                compact: true
                status: greenhouse && greenhouse.mode === "Manual" ? "MANUAL" : "AUTOMATICO"
                customText: greenhouse ? greenhouse.mode : ""
            }
        }

        AppIcon {
            visible: !compact
            Layout.alignment: Qt.AlignHCenter
            name: "greenhouse"
            iconColor: Theme.textPrimary
            implicitWidth: 50; implicitHeight: 50
        }

        ColumnLayout {
            visible: !compact
            Layout.alignment: Qt.AlignHCenter
            spacing: 2
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: greenhouse ? greenhouse.name : ""
                font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: Theme.textPrimary
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: greenhouse ? greenhouse.crop : ""
                font.family: Theme.fontFamily; font.pixelSize: 15; color: Theme.textSecondary
            }
        }

        // Estado global con color + icono + texto (RNF-03)
        StatusPill {
            Layout.alignment: compact ? Qt.AlignLeft : Qt.AlignHCenter
            status: greenhouse ? greenhouse.status : "NORMAL"
            compact: card.compact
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
                    font.family: Theme.fontFamily; font.pixelSize: compact ? 14 : 15; color: Theme.textSecondary
                }
            }
        }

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
