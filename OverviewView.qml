import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C1. Vista general adaptada a Panel (1024x600) y PC de oficina (1920x1080)
Item {
    id: root

    // Filtro por cultivo (RF-14, añadido tras evaluación CAM-01)
    function matchesFilter(gh) {
        if (PrototypeState.cropFilter === "Todos") return true
        return gh.crop === PrototypeState.cropFilter
    }

    // ==================== MODO PANEL TÁCTIL (1024 x 600) ====================
    ColumnLayout {
        visible: PrototypeState.isPanel
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        // Cabecera ligera con filtro de cultivo (RF-14)
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Vista general · 3 invernaderos"
                font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
            }
            Item { Layout.fillWidth: true }

            Repeater {
                model: PrototypeState.activeCropFilters()
                delegate: Rectangle {
                    height: Theme.touchMinHeight
                    width: lblF.implicitWidth + 32
                    radius: 24
                    color: PrototypeState.cropFilter === modelData ? Theme.bgDark : Theme.bgSurface
                    border.color: Theme.borderStrong
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PrototypeState.cropFilter = modelData
                    }
                    Text {
                        id: lblF
                        anchors.centerIn: parent
                        text: modelData
                        font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                        color: PrototypeState.cropFilter === modelData ? "#FFFFFF" : Theme.textPrimary
                    }
                }
            }
        }

        // Tarjetas grandes legibles a 2 m (RF-01, RNF-03)
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            Repeater {
                model: PrototypeState.greenhouses
                delegate: GreenhouseCard {
                    visible: root.matchesFilter(modelData)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    greenhouse: modelData
                    compact: false
                }
            }
        }

        // Barra inferior de condiciones exteriores (RF-02)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 12
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18; anchors.rightMargin: 18
                spacing: 24

                Text { text: "Exterior"; font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.textSecondary }

                RowLayout {
                    spacing: 6
                    AppIcon { name: "thermometer"; iconColor: Theme.textPrimary; implicitWidth: 18; implicitHeight: 18 }
                    Text {
                        text: PrototypeState.exteriorTemp.toFixed(1).replace(".", ",") + " °C"
                        font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: Theme.textPrimary
                    }
                }
                RowLayout {
                    spacing: 6
                    AppIcon { name: "droplet"; iconColor: Theme.textPrimary; implicitWidth: 18; implicitHeight: 18 }
                    Text {
                        text: PrototypeState.exteriorHumidity + " %"
                        font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: Theme.textPrimary
                    }
                }
                RowLayout {
                    spacing: 6
                    AppIcon { name: "sun"; iconColor: Theme.textPrimary; implicitWidth: 18; implicitHeight: 18 }
                    Text {
                        text: PrototypeState.exteriorRadiation + " W/m²"
                        font.family: Theme.fontFamily; font.pixelSize: 16; color: Theme.textSecondary
                    }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Pulsa un invernadero para ver sectores y actuadores"
                    font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.textMuted
                }
            }
        }
    }

    // ==================== MODO PC DE OFICINA (1920 x 1080) ====================
    RowLayout {
        visible: !PrototypeState.isPanel
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // Columna principal izquierda: filtro + exterior + 3 invernaderos + propuestas
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Cabecera con filtro de cultivo y condiciones exteriores (CAM-06)
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: PrototypeState.activeCropFilters()
                    delegate: Rectangle {
                        height: 36; width: fPc.implicitWidth + 28; radius: 18
                        color: PrototypeState.cropFilter === modelData ? Theme.bgDark : Theme.bgSurface
                        border.color: Theme.borderStrong
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: PrototypeState.cropFilter = modelData }
                        Text { id: fPc; anchors.centerIn: parent; text: modelData; font.pixelSize: 14; font.bold: true; color: PrototypeState.cropFilter === modelData ? "#FFF" : Theme.textPrimary }
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    height: 36; radius: 10; color: Theme.bgSurface; border.color: Theme.borderDefault
                    implicitWidth: extRowPc.implicitWidth + 24
                    RowLayout {
                        id: extRowPc
                        anchors.centerIn: parent
                        spacing: 14
                        Text { text: "Exterior:"; font.pixelSize: 14; font.bold: true; color: Theme.textSecondary }
                        Text { text: PrototypeState.exteriorTemp.toFixed(1).replace(".", ",") + " °C"; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary }
                        Text { text: PrototypeState.exteriorHumidity + " % HR"; font.pixelSize: 14; color: Theme.textSecondary }
                        Text { text: PrototypeState.exteriorRadiation + " W/m²"; font.pixelSize: 14; color: Theme.textSecondary }
                    }
                }
            }

            // 3 tarjetas de invernadero
            // Q-01: un RowLayout dentro de un ColumnLayout tiene fillHeight=true por defecto y se comía la bandeja
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: 210
                spacing: 14

                Repeater {
                    model: PrototypeState.greenhouses
                    delegate: GreenhouseCard {
                        visible: root.matchesFilter(modelData)
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        greenhouse: modelData
                        compact: true
                    }
                }
            }

            // Panel de propuestas pendientes y resueltas hoy (C4 integrado en C1 PC)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radiusCard
                color: Theme.bgSurface
                border.color: Theme.borderStrong
                border.width: 1.5

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Propuestas pendientes (" + PrototypeState.pendingProposalsCount + ")"
                            font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: Theme.textPrimary
                        }
                        Item { Layout.fillWidth: true }
                        Button {
                            text: "Ver bandeja completa →"
                            font.pixelSize: 14
                            onClicked: PrototypeState.currentRoute = "proposals"
                        }
                    }

                    // Lista de pendientes
                    Repeater {
                        model: PrototypeState.proposals
                        delegate: Rectangle {
                            visible: modelData.status === "Pendiente"
                            Layout.fillWidth: true
                            implicitHeight: 68
                            radius: 10
                            color: "#FAFAFB"
                            border.color: Theme.borderDefault

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12

                                AppIcon { name: "proposal"; iconColor: Theme.textPrimary; implicitWidth: 20; implicitHeight: 20 }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        text: modelData.author + " · " + modelData.greenhouseLabel + " · " + modelData.action
                                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                                        elide: Text.ElideRight; Layout.fillWidth: true
                                    }
                                    Text {
                                        visible: modelData.note !== ""
                                        text: "Nota: «" + modelData.note + "» (" + modelData.time + ")"
                                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                                    }
                                }

                                Button {
                                    visible: PrototypeState.canApproveProposals()
                                    text: "Rechazar"
                                    implicitHeight: 36
                                    onClicked: PrototypeState.requestRejectProposal(modelData)
                                    background: Rectangle { radius: 18; color: Theme.bgSurface; border.color: Theme.borderStrong; border.width: 1.5 }
                                }

                                Button {
                                    visible: PrototypeState.canApproveProposals()
                                    text: "Aprobar"
                                    implicitHeight: 36
                                    onClicked: PrototypeState.requestApproveProposal(modelData)
                                    background: Rectangle { radius: 18; color: Theme.bgDark }
                                    contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                                }
                            }
                        }
                    }

                    Text {
                        text: "RESUELTAS RECIENTEMENTE"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textMuted
                        Layout.topMargin: 6
                    }

                    Repeater {
                        model: PrototypeState.proposals
                        delegate: Rectangle {
                            visible: modelData.status !== "Pendiente"
                            Layout.fillWidth: true
                            implicitHeight: 46
                            radius: 8
                            color: Theme.bgSurface
                            border.color: Theme.borderDefault

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12; anchors.rightMargin: 12
                                spacing: 10
                                AppIcon { name: "proposal"; iconColor: Theme.textMuted; implicitWidth: 16; implicitHeight: 16 }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.author + " · " + modelData.greenhouseLabel + " · " + modelData.action
                                    font.pixelSize: 14; color: Theme.textSecondary; elide: Text.ElideRight
                                }
                                Text {
                                    text: modelData.status + " por " + modelData.reviewer + " · " + (modelData.status === "Rechazada" ? "«" + modelData.resolutionNote + "»" : modelData.time)
                                    font.pixelSize: 13; color: Theme.textMuted
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // Panel lateral derecho: C5 Alarmas activas junto a C1 (adaptación PC Tarea 3)
        Rectangle {
            Layout.preferredWidth: 360
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Alarmas activas (" + PrototypeState.activeAlarmCount + ")"
                        font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: Theme.textPrimary
                    }
                    Item { Layout.fillWidth: true }
                    Button { text: "Ver todas"; font.pixelSize: 14; onClicked: PrototypeState.currentRoute = "alarms" }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    clip: true
                    model: PrototypeState.alarms

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 82
                        radius: 10
                        opacity: modelData.inhibited ? 0.6 : 1.0
                        color: modelData.priority === "CRÍTICA" ? Theme.criticalBg : Theme.bgSurface
                        border.color: modelData.priority === "CRÍTICA" ? Theme.criticalBorder : (modelData.priority === "ALTA" ? Theme.highBorder : Theme.warningBorder)
                        border.width: modelData.priority === "CRÍTICA" ? 2 : 1.5

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: PrototypeState.openAlarmDetail(modelData.id)
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            AppIcon {
                                name: modelData.priority === "CRÍTICA" ? "alert-triangle" : (modelData.priority === "ALTA" ? "alert-diamond" : "info-circle")
                                iconColor: modelData.priority === "CRÍTICA" ? Theme.criticalBadgeBg : (modelData.priority === "ALTA" ? Theme.highBadgeBg : Theme.warningBadgeBg)
                                glyphColor: modelData.priority === "CRÍTICA" ? Theme.criticalBadgeText : (modelData.priority === "ALTA" ? Theme.highBadgeText : Theme.warningBadgeText)
                                implicitWidth: 22; implicitHeight: 22
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: modelData.title
                                    font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                                    elide: Text.ElideRight; Layout.fillWidth: true
                                }
                                Text {
                                    text: modelData.inhibited
                                          ? ("Inv. " + modelData.greenhouseId + " · INHIBIDA")
                                          : ("Inv. " + modelData.greenhouseId + " · " + modelData.since + (modelData.acknowledged ? " · reconocida" : " · sin reconocer"))
                                    font.pixelSize: 13; color: Theme.textSecondary
                                    font.bold: !modelData.acknowledged && !modelData.inhibited
                                }
                            }
                        }
                    }
                }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    readonly property var topAlarm: PrototypeState.getMostSevereAlarm()
                    visible: topAlarm !== null
                    text: topAlarm ? ("Abrir alarma más grave (" + topAlarm.id + ")") : ""
                    font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                    onClicked: PrototypeState.openAlarmDetail(topAlarm.id)
                    background: Rectangle { radius: Theme.radiusButton; color: parent.topAlarm && parent.topAlarm.priority === "CRÍTICA" ? Theme.criticalMain : Theme.bgDark }
                    contentItem: Text { text: parent.text; font: parent.font; color: "#FFFFFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }
        }
    }
}
