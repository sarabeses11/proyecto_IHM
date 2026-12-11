import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Barra transversal de alarmas y estado de comunicación visible en todas las pantallas (RF-17, RF-21)
Rectangle {
    id: bar
    height: PrototypeState.isPanel ? 54 : 52
    color: {
        if (!PrototypeState.controllerConnected) return Theme.criticalBg
        if (PrototypeState.criticalAlarmCount > 0) return Theme.criticalBg
        if (PrototypeState.highAlarmCount > 0) return Theme.highBg
        if (PrototypeState.warningAlarmCount > 0) return Theme.warningBg
        return Theme.bgSurface
    }

    readonly property var topAlarm: PrototypeState.getMostSevereAlarm()

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 2
        color: {
            if (!PrototypeState.controllerConnected || PrototypeState.criticalAlarmCount > 0) return Theme.criticalBorder
            if (PrototypeState.highAlarmCount > 0) return Theme.highBorder
            if (PrototypeState.warningAlarmCount > 0) return Theme.warningBorder
            return Theme.borderDefault
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        // Identidad en modo PC
        RowLayout {
            visible: !PrototypeState.isPanel
            spacing: 8
            AppIcon { name: "greenhouse"; iconColor: Theme.textPrimary; implicitWidth: 22; implicitHeight: 22 }
            Text {
                text: "Invernaderos"
                font.family: Theme.fontFamily
                font.pixelSize: 16
                font.bold: true
                color: Theme.textPrimary
            }
            Rectangle { width: 1; height: 24; color: Theme.borderDefault }
        }

        // Zona clicable de la alarma más grave -> abre C5 (o C6 si crítica)
        MouseArea {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (bar.topAlarm && bar.topAlarm.priority === "CRÍTICA") {
                    PrototypeState.openAlarmDetail(bar.topAlarm.id)
                } else {
                    PrototypeState.currentRoute = "alarms"
                }
            }

            RowLayout {
                anchors.fill: parent
                spacing: 10

                AppIcon {
                    name: {
                        if (!PrototypeState.controllerConnected) return "alert-triangle"
                        if (!bar.topAlarm) return "check-circle"
                        if (bar.topAlarm.priority === "CRÍTICA") return "alert-triangle"
                        if (bar.topAlarm.priority === "ALTA") return "alert-diamond"
                        return "info-circle"
                    }
                    iconColor: {
                        if (!PrototypeState.controllerConnected) return Theme.criticalMain
                        if (!bar.topAlarm) return Theme.normalMain
                        if (bar.topAlarm.priority === "CRÍTICA") return Theme.criticalMain
                        if (bar.topAlarm.priority === "ALTA") return Theme.highMain
                        return Theme.warningMain
                    }
                    implicitWidth: 22
                    implicitHeight: 22
                }

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.family: Theme.fontFamily
                    font.pixelSize: PrototypeState.isPanel ? 16 : 15
                    font.bold: true
                    color: {
                        if (!PrototypeState.controllerConnected) return Theme.criticalMain
                        if (!bar.topAlarm) return Theme.normalMain
                        if (bar.topAlarm.priority === "CRÍTICA") return Theme.criticalMain
                        if (bar.topAlarm.priority === "ALTA") return Theme.highMain
                        return Theme.warningMain
                    }
                    text: {
                        if (!PrototypeState.controllerConnected)
                            return "Sin comunicación con el controlador · vigilar en persona"
                        if (!bar.topAlarm)
                            return "Sin alarmas activas"
                        var ackTxt = bar.topAlarm.acknowledged ? " (Reconocida)" : " · Sin reconocer"
                        return bar.topAlarm.title + " · Inv. " + bar.topAlarm.greenhouseId + ackTxt
                    }
                }

                // Contadores por prioridad (visibles siempre que haya alarmas)
                RowLayout {
                    visible: PrototypeState.criticalAlarmCount + PrototypeState.highAlarmCount + PrototypeState.warningAlarmCount > 0
                    spacing: 6

                    Rectangle {
                        visible: PrototypeState.criticalAlarmCount > 0
                        radius: 10; color: Theme.criticalMain
                        implicitHeight: 22; implicitWidth: 36
                        Text { anchors.centerIn: parent; text: "▲ " + PrototypeState.criticalAlarmCount; color: "#FFF"; font.pixelSize: 12; font.bold: true }
                    }
                    Rectangle {
                        visible: PrototypeState.highAlarmCount > 0
                        radius: 10; color: Theme.highMain
                        implicitHeight: 22; implicitWidth: 36
                        Text { anchors.centerIn: parent; text: "◆ " + PrototypeState.highAlarmCount; color: "#FFF"; font.pixelSize: 12; font.bold: true }
                    }
                    Rectangle {
                        visible: PrototypeState.warningAlarmCount > 0
                        radius: 10; color: Theme.warningMain
                        implicitHeight: 22; implicitWidth: 36
                        Text { anchors.centerIn: parent; text: "● " + PrototypeState.warningAlarmCount; color: "#FFF"; font.pixelSize: 12; font.bold: true }
                    }
                }
            }
        }

        // Estado del enlace con el controlador (RF-17)
        Text {
            text: PrototypeState.controllerConnected
                  ? (PrototypeState.isPanel ? "Conectado · 03:41" : "Conectado · último dato " + PrototypeState.lastDataTime)
                  : "DESCONECTADO"
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.bold: !PrototypeState.controllerConnected
            color: PrototypeState.controllerConnected ? Theme.textSecondary : Theme.criticalMain
        }

        // Usuario y rol activo (cambio tras evaluación CAM-01: visible también en Panel)
        Rectangle {
            radius: 14
            color: Theme.bgSurface
            border.color: Theme.borderDefault
            implicitHeight: 32
            implicitWidth: userRow.implicitWidth + 18

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: PrototypeState.logout()
            }

            RowLayout {
                id: userRow
                anchors.centerIn: parent
                spacing: 6
                AppIcon { name: "user"; iconColor: Theme.textPrimary; implicitWidth: 16; implicitHeight: 16 }
                Text {
                    text: PrototypeState.currentUserName + " · " + (PrototypeState.currentUserRole === "operaria" ? "Operaria" : PrototypeState.currentUserRoleLabel)
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.bold: true
                    color: Theme.textPrimary
                }
            }
        }

        // Botón discreto de demo para la Entrega 4 (alternar Panel/PC y simular helada C6)
        Button {
            text: PrototypeState.isPanel ? "PC" : "Panel"
            implicitHeight: 32
            font.pixelSize: 12
            font.bold: true
            ToolTip.visible: hovered
            ToolTip.text: "Alternar resolución de prototipo (Panel 1024×600 ↔ PC 1920×1080)"
            onClicked: PrototypeState.platformMode = PrototypeState.isPanel ? "pc" : "panel"
            background: Rectangle {
                radius: 8
                color: parent.hovered ? "#E5E7EB" : Theme.bgSurface
                border.color: Theme.borderDefault
            }
        }

        Button {
            text: "Simular helada"
            implicitHeight: 32
            font.pixelSize: 12
            font.bold: true
            ToolTip.visible: hovered
            ToolTip.text: "Simula la apertura automática de C6 ante AL-01 (Escenario 2)"
            onClicked: PrototypeState.triggerSimulatedFrost()
            background: Rectangle {
                radius: 8
                color: parent.hovered ? "#B71C1C" : Theme.criticalMain
            }
            contentItem: Text {
                text: parent.text
                color: "#FFFFFF"
                font: parent.font
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                leftPadding: 8; rightPadding: 8
            }
        }
    }
}
