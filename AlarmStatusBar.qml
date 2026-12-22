import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Barra transversal de alarmas y estado de comunicación visible en todas las pantallas (RF-17, RF-21)
// En panel y en PC muestra: alarma más grave y si está reconocida, contadores por prioridad (▲ ◆ ●),
// hora del último dato y usuario con sesión (toque para cambiar de usuario) (Q-03)
Rectangle {
    id: bar
    height: PrototypeState.isPanel ? 60 : 52
    color: {
        if (!PrototypeState.controllerConnected) return Theme.criticalBg
        if (PrototypeState.criticalAlarmCount > 0) return Theme.criticalBg
        return Theme.bgSurface
    }

    readonly property var topAlarm: PrototypeState.getMostSevereAlarm()
    readonly property int ctrlH: PrototypeState.isPanel ? Theme.touchMinHeight : 32

    function prioBadgeBg(p) {
        if (p === "CRÍTICA") return Theme.criticalBadgeBg
        if (p === "ALTA") return Theme.highBadgeBg
        return Theme.warningBadgeBg
    }

    function prioBadgeText(p) {
        if (p === "CRÍTICA") return Theme.criticalBadgeText
        if (p === "ALTA") return Theme.highBadgeText
        return Theme.warningBadgeText
    }

    function prioTextColor(p) {
        if (p === "CRÍTICA") return Theme.criticalMain
        if (p === "ALTA") return Theme.highMain
        return Theme.textPrimary
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 2.5
        color: {
            if (!PrototypeState.controllerConnected || PrototypeState.criticalAlarmCount > 0) return Theme.criticalBorder
            if (PrototypeState.highAlarmCount > 0) return Theme.highBorder
            if (PrototypeState.warningAlarmCount > 0) return Theme.warningBorder
            return Theme.borderDefault
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: PrototypeState.isPanel ? 12 : 16
        anchors.rightMargin: PrototypeState.isPanel ? 8 : 16
        spacing: PrototypeState.isPanel ? 10 : 12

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

        // Zona pulsable de la alarma más grave -> abre C6 si es crítica, C5 en otro caso
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (bar.topAlarm && bar.topAlarm.priority === "CRÍTICA") {
                        PrototypeState.openAlarmDetail(bar.topAlarm.id)
                    } else {
                        PrototypeState.currentRoute = "alarms"
                    }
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
                        return bar.prioBadgeBg(bar.topAlarm.priority)
                    }
                    glyphColor: {
                        if (!PrototypeState.controllerConnected) return "#FFFFFF"
                        if (!bar.topAlarm) return "#FFFFFF"
                        return bar.prioBadgeText(bar.topAlarm.priority)
                    }
                    implicitWidth: 22
                    implicitHeight: 22
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: PrototypeState.isPanel ? 16 : 15
                        font.bold: true
                        color: {
                            if (!PrototypeState.controllerConnected) return Theme.criticalMain
                            if (!bar.topAlarm) return Theme.normalMain
                            return bar.prioTextColor(bar.topAlarm.priority)
                        }
                        text: {
                            if (!PrototypeState.controllerConnected)
                                return "Sin comunicación con el controlador · vigilar en persona"
                            if (!bar.topAlarm)
                                return "Sin alarmas activas"
                            return bar.topAlarm.title + " · Inv. " + bar.topAlarm.greenhouseId
                        }
                    }
                    // Estado de reconocimiento siempre explícito (una reconocida no se ve igual que una sin reconocer)
                    Text {
                        visible: PrototypeState.controllerConnected && bar.topAlarm !== null
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: bar.topAlarm !== null && !bar.topAlarm.acknowledged
                        color: Theme.textPrimary
                        text: bar.topAlarm
                              ? (bar.topAlarm.acknowledged
                                 ? ("Reconocida por " + bar.topAlarm.acknowledgedBy + " · " + bar.topAlarm.acknowledgedAt)
                                 : ("Sin reconocer · desde las " + bar.topAlarm.since))
                              : ""
                    }
                }

                // Contadores por prioridad con forma + número (visibles siempre que haya alarmas)
                RowLayout {
                    visible: PrototypeState.activeAlarmCount > 0
                    spacing: 6

                    Repeater {
                        model: [
                            { glyph: "▲", count: PrototypeState.criticalAlarmCount, prio: "CRÍTICA", tip: "críticas" },
                            { glyph: "◆", count: PrototypeState.highAlarmCount, prio: "ALTA", tip: "altas" },
                            { glyph: "●", count: PrototypeState.warningAlarmCount, prio: "AVISO", tip: "avisos" }
                        ]
                        delegate: Rectangle {
                            visible: modelData.count > 0
                            radius: 10
                            color: bar.prioBadgeBg(modelData.prio)
                            border.color: modelData.prio === "AVISO" ? Theme.warningBorder : "transparent"
                            border.width: modelData.prio === "AVISO" ? 1 : 0
                            implicitHeight: PrototypeState.isPanel ? 30 : 24
                            implicitWidth: cntTxt.implicitWidth + 16
                            Text {
                                id: cntTxt
                                anchors.centerIn: parent
                                text: modelData.glyph + " " + modelData.count
                                color: bar.prioBadgeText(modelData.prio)
                                font.family: Theme.fontFamily
                                font.pixelSize: PrototypeState.isPanel ? 15 : 13
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        // Estado del enlace con el controlador y hora del último dato (RF-17)
        Text {
            text: PrototypeState.controllerConnected
                  ? (PrototypeState.isPanel ? ("● " + PrototypeState.lastDataTime) : ("Conectado · último dato " + PrototypeState.lastDataTime))
                  : "DESCONECTADO"
            font.family: Theme.fontFamily
            font.pixelSize: PrototypeState.isPanel ? 14 : 13
            font.bold: !PrototypeState.controllerConnected
            color: PrototypeState.controllerConnected ? Theme.textSecondary : Theme.criticalMain
        }

        // Usuario y rol activo, visible también en el panel; un toque permite cambiar de usuario (Q-03)
        Rectangle {
            radius: 10
            color: userMa.pressed ? "#E5E7EB" : Theme.bgSurface
            border.color: Theme.borderStrong
            implicitHeight: bar.ctrlH
            implicitWidth: userRow.implicitWidth + 20

            MouseArea {
                id: userMa
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: PrototypeState.logout()
            }

            RowLayout {
                id: userRow
                anchors.centerIn: parent
                spacing: 6
                AppIcon { name: "user"; iconColor: Theme.textPrimary; implicitWidth: 18; implicitHeight: 18 }
                ColumnLayout {
                    spacing: -2
                    Text {
                        text: PrototypeState.currentUserName + " · " + (PrototypeState.currentUserRole === "operaria" ? "Operaria" : PrototypeState.currentUserRoleLabel)
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    Text {
                        visible: PrototypeState.isPanel
                        text: "Tocar para cambiar"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }
                }
            }
        }

        // Controles de demostración de la Entrega 4: en gris, sin el rojo de alarma (Q-14)
        // Panel: un único botón «Demo» con menú para ahorrar sitio; PC: dos botones discretos
        Button {
            id: demoBtn
            visible: PrototypeState.isPanel
            text: "Demo ▾"
            implicitHeight: bar.ctrlH
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.bold: true
            onClicked: demoMenu.open()
            background: Rectangle {
                radius: 10
                color: demoBtn.pressed ? "#E5E7EB" : "#F3F4F6"
                border.color: Theme.borderDefault
            }
            contentItem: Text {
                text: demoBtn.text; font: demoBtn.font; color: Theme.textSecondary
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                leftPadding: 6; rightPadding: 6
            }

            Menu {
                id: demoMenu
                y: demoBtn.height
                MenuItem {
                    text: "Ver como PC de oficina"
                    height: Theme.touchMinHeight
                    onTriggered: PrototypeState.platformMode = "pc"
                }
                MenuItem {
                    text: "Demo: simular helada (AL-01)"
                    height: Theme.touchMinHeight
                    onTriggered: PrototypeState.triggerSimulatedFrost()
                }
            }
        }

        Button {
            id: platBtn
            visible: !PrototypeState.isPanel
            text: "Ver como panel"
            implicitHeight: bar.ctrlH
            font.family: Theme.fontFamily
            font.pixelSize: 13
            ToolTip.visible: hovered
            ToolTip.text: "Alternar resolución de prototipo (Panel 1024×600 ↔ PC)"
            onClicked: PrototypeState.platformMode = "panel"
            background: Rectangle {
                radius: 8
                color: platBtn.hovered ? "#E5E7EB" : Theme.bgSurface
                border.color: Theme.borderDefault
            }
        }

        Button {
            id: frostBtn
            visible: !PrototypeState.isPanel
            text: "Demo: simular helada (AL-01)"
            implicitHeight: bar.ctrlH
            font.family: Theme.fontFamily
            font.pixelSize: 13
            ToolTip.visible: hovered
            ToolTip.text: "Simula la apertura automática de C6 ante AL-01 (Escenario 2)"
            onClicked: PrototypeState.triggerSimulatedFrost()
            background: Rectangle {
                radius: 8
                color: frostBtn.hovered ? "#E5E7EB" : "#F3F4F6"
                border.color: Theme.borderDefault
            }
            contentItem: Text {
                text: frostBtn.text
                color: Theme.textSecondary
                font: frostBtn.font
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                leftPadding: 8; rightPadding: 8
            }
        }
    }
}
