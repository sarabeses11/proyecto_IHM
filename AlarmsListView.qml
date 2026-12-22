import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C5. Lista priorizada de alarmas activas con filtros y opción de ver suprimidas por causa raíz
Item {
    id: root
    property string priorityFilter: "Todas" // Todas, CRÍTICA, ALTA, AVISO
    property int ghFilter: 0 // 0 = todos
    property bool showSuppressed: false

    function matches(al) {
        if (priorityFilter !== "Todas" && al.priority !== priorityFilter) return false
        if (ghFilter !== 0 && al.greenhouseId !== ghFilter) return false
        return true
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Text { text: "Alarmas activas"; font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: Theme.textPrimary }
            Item { Layout.fillWidth: true }

            // Filtros de prioridad
            Repeater {
                model: ["Todas", "CRÍTICA", "ALTA", "AVISO"]
                delegate: Rectangle {
                    height: Theme.controlHeight; width: pLbl.implicitWidth + 28; radius: height / 2
                    color: root.priorityFilter === modelData ? Theme.bgDark : Theme.bgSurface
                    border.color: Theme.borderStrong
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.priorityFilter = modelData }
                    Text { id: pLbl; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: root.priorityFilter === modelData ? "#FFF" : Theme.textPrimary }
                }
            }
        }

        // Subbarra de filtro por invernadero y suprimidas
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Repeater {
                model: [ { id: 0, label: "Todos" }, { id: 1, label: "Inv. 1" }, { id: 2, label: "Inv. 2" }, { id: 3, label: "Inv. 3" } ]
                delegate: Rectangle {
                    height: Theme.controlHeight; width: gLbl.implicitWidth + 28; radius: height / 2
                    color: root.ghFilter === modelData.id ? "#E5E7EB" : Theme.bgSurface
                    border.color: Theme.borderDefault
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.ghFilter = modelData.id }
                    Text { id: gLbl; anchors.centerIn: parent; text: modelData.label; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: root.ghFilter === modelData.id; color: Theme.textPrimary }
                }
            }
            Item { Layout.fillWidth: true }
            CheckBox {
                text: "Mostrar alarmas suprimidas por causa raíz (0)"
                checked: root.showSuppressed
                onToggled: root.showSuppressed = checked
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            clip: true
            model: PrototypeState.alarms

            delegate: Rectangle {
                visible: root.matches(modelData)
                width: ListView.view.width
                height: visible ? (PrototypeState.isPanel ? 110 : 96) : 0
                radius: Theme.radiusCard
                opacity: modelData.inhibited ? 0.65 : 1.0
                color: modelData.priority === "CRÍTICA" ? Theme.criticalBg : Theme.bgSurface
                border.color: modelData.priority === "CRÍTICA" ? Theme.criticalBorder : (modelData.priority === "ALTA" ? Theme.highBorder : Theme.warningBorder)
                border.width: modelData.priority === "CRÍTICA" ? 2.5 : 1.5

                // Franja lateral de severidad para distinguir prioridades sin llenar toda la pantalla de color
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 8
                    radius: 4
                    color: modelData.priority === "CRÍTICA" ? Theme.criticalBadgeBg : (modelData.priority === "ALTA" ? Theme.highBadgeBg : Theme.warningBadgeBg)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.leftMargin: 20
                    spacing: 14

                    StatusPill {
                        status: modelData.priority
                        compact: !PrototypeState.isPanel
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text {
                            text: modelData.title + " — " + modelData.greenhouseLabel
                            font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary
                            elide: Text.ElideRight; Layout.fillWidth: true
                        }
                        Text {
                            text: modelData.currentValue + " (" + modelData.threshold + ") · Desde " + modelData.since + " · Acción: " + modelData.recommendedAction
                            font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.textSecondary
                            elide: Text.ElideRight; Layout.fillWidth: true
                        }
                        Text {
                            text: modelData.inhibited
                                  ? ("INHIBIDA · " + modelData.inhibitReason)
                                  : (modelData.acknowledged ? ("Reconocida por " + modelData.acknowledgedBy + " · " + modelData.acknowledgedAt) : "Sin reconocer")
                            font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: !modelData.acknowledged || modelData.inhibited
                            color: Theme.textPrimary
                            elide: Text.ElideRight; Layout.fillWidth: true
                        }
                    }

                    Button {
                        visible: !modelData.acknowledged && !modelData.inhibited
                        text: "Silenciar y reconocer"
                        implicitHeight: PrototypeState.isPanel ? Theme.touchMinHeight : 38
                        onClicked: PrototypeState.acknowledgeAlarm(modelData.id)
                    }

                    Button {
                        text: "Ver detalle"
                        implicitHeight: PrototypeState.isPanel ? Theme.touchMinHeight : 38
                        onClicked: PrototypeState.openAlarmDetail(modelData.id)
                        background: Rectangle { radius: 8; color: Theme.bgDark }
                        contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                    }
                }
            }
        }
    }
}
