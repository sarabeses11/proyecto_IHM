import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C4. Propuestas: acciones predefinidas sin teclado en Panel (Antonio) y bandeja con filtros en PC (Lucía)
Item {
    id: root
    property int formGhId: PrototypeState.selectedGreenhouseId
    property string selectedPreset: "Abrir ventanas y ajustar consigna a 22 °C"
    property string statusFilter: "Todas" // Todas, Pendiente, Aprobada, Rechazada, Cancelada
    property string quickNote: ""
    readonly property bool panel: PrototypeState.isPanel

    // Notas rápidas predefinidas para el panel (sin teclado, Q-11)
    readonly property var quickNotes: [
        "Condensación",
        "Sustrato seco",
        "Hojas mustias"
    ]

    readonly property var presetActions: [
        "Abrir ventanas y ajustar consigna a 22 °C",
        "Subir calefacción +2 °C",
        "Regar sector A durante 15 min",
        "Desplegar mallas de sombreo"
    ]

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Panel izquierdo: Creación rápida de propuesta (sin teclado obligatorio - Tarea 3 adaptación Panel)
        Rectangle {
            visible: PrototypeState.canCreateProposal()
            Layout.preferredWidth: 420
            Layout.fillWidth: false
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: root.panel ? 8 : 12

                Text { text: "Nueva propuesta"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }

                // Selector de invernadero
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [1, 2, 3]
                        delegate: Rectangle {
                            Layout.fillWidth: true; height: Theme.controlHeight; radius: 8
                            color: root.formGhId === modelData ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.formGhId = modelData }
                            Text { anchors.centerIn: parent; text: "Inv. " + modelData; font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: root.formGhId === modelData ? "#FFF" : Theme.textPrimary }
                        }
                    }
                }

                Text { text: "Elige una acción predefinida:"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textSecondary }

                Repeater {
                    model: root.presetActions
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Theme.controlHeight
                        radius: 8
                        color: root.selectedPreset === modelData ? Theme.infoBg : Theme.bgSurface
                        border.color: root.selectedPreset === modelData ? Theme.infoBorder : Theme.borderDefault
                        border.width: root.selectedPreset === modelData ? 2 : 1
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectedPreset = modelData }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12
                            text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: root.selectedPreset === modelData
                            color: Theme.textPrimary; elide: Text.ElideRight
                        }
                    }
                }

                // Nota opcional: en el PC con teclado; en el panel, notas rápidas predefinidas sin teclado
                TextField {
                    id: noteInput
                    visible: !root.panel
                    Layout.fillWidth: true
                    placeholderText: "Nota breve opcional (sin tecnicismos)..."
                    font.pixelSize: 14
                }

                Text { visible: root.panel; text: "Nota opcional:"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textSecondary }
                Flow {
                    visible: root.panel
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: root.quickNotes
                        delegate: Rectangle {
                            readonly property bool chosen: root.quickNote === modelData
                            height: Theme.touchMinHeight; width: qnTxt.implicitWidth + 24; radius: 8
                            color: chosen ? Theme.infoBg : Theme.bgSurface
                            border.color: chosen ? Theme.infoBorder : Theme.borderDefault
                            border.width: chosen ? 2 : 1
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.quickNote = parent.chosen ? "" : modelData }
                            Text { id: qnTxt; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: parent.chosen; color: Theme.textPrimary }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.panel ? Theme.touchCriticalHeight : Theme.touchMinHeight
                    enabled: PrototypeState.canCreateProposal()
                    text: "Enviar propuesta a la operaria"
                    font.pixelSize: 16; font.bold: true
                    onClicked: {
                        PrototypeState.addProposal(root.formGhId, root.selectedPreset, root.panel ? root.quickNote : noteInput.text)
                        noteInput.text = ""
                        root.quickNote = ""
                    }
                    background: Rectangle { radius: Theme.radiusButton; color: parent.enabled ? Theme.bgDark : "#9CA3AF" }
                    contentItem: Text { text: parent.text; font: parent.font; color: "#FFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }
        }

        // Panel derecho: Bandeja de propuestas con filtros y resolución (Aprobar / Rechazar con motivo)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text { text: "Bandeja de propuestas"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: ["Todas", "Pendiente", "Aprobada", "Rechazada", "Cancelada"]
                        delegate: Rectangle {
                            height: Theme.controlHeight; width: sfLbl.implicitWidth + 22; radius: height / 2
                            color: root.statusFilter === modelData ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.statusFilter = modelData }
                            Text { id: sfLbl; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: root.statusFilter === modelData ? "#FFF" : Theme.textPrimary }
                        }
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10
                    clip: true
                    model: PrototypeState.proposals

                    delegate: Rectangle {
                        visible: root.statusFilter === "Todas" || modelData.status === root.statusFilter
                        width: ListView.view.width
                        height: visible ? (root.panel ? 104 : 96) : 0
                        radius: 10
                        color: modelData.status === "Pendiente" ? "#FAFAFB" : Theme.bgSurface
                        border.color: modelData.status === "Pendiente" ? Theme.borderStrong : Theme.borderDefault

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1 // ocupa solo el espacio que dejan los botones
                                spacing: 4
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    Text { Layout.fillWidth: true; elide: Text.ElideRight; text: modelData.id + " · " + modelData.author + " · " + modelData.greenhouseLabel; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textSecondary }
                                    Rectangle {
                                        radius: 10; implicitHeight: 24; implicitWidth: stTxt.implicitWidth + 16
                                        color: modelData.status === "Pendiente" ? Theme.infoBg : (modelData.status === "Aprobada" ? Theme.normalBg : (modelData.status === "Cancelada" ? Theme.disabledBg : Theme.criticalBg))
                                        Text {
                                            id: stTxt; anchors.centerIn: parent; text: modelData.status; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true
                                            color: modelData.status === "Pendiente" ? Theme.infoMain : (modelData.status === "Aprobada" ? Theme.normalMain : (modelData.status === "Cancelada" ? Theme.disabledText : Theme.criticalMain))
                                        }
                                    }
                                }
                                Text { text: modelData.action; font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary; elide: Text.ElideRight; Layout.fillWidth: true }
                                Text {
                                    text: modelData.status === "Pendiente"
                                          ? (modelData.note !== "" ? ("Nota: «" + modelData.note + "» · " + modelData.time) : ("Enviada a las " + modelData.time))
                                          : ("Resuelta por " + modelData.reviewer + " · " + modelData.resolutionNote)
                                    font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary; elide: Text.ElideRight; Layout.fillWidth: true
                                }
                            }

                            // El autor puede cancelar su propia propuesta pendiente (H3, Q-11)
                            Button {
                                visible: modelData.status === "Pendiente" && modelData.author === PrototypeState.currentUserName
                                text: root.panel ? "Cancelar" : "Cancelar propuesta"
                                Layout.minimumWidth: implicitWidth
                                implicitHeight: Theme.controlHeight
                                onClicked: PrototypeState.requestCancelProposal(modelData)
                            }

                            Button {
                                visible: modelData.status === "Pendiente" && PrototypeState.canApproveProposals()
                                text: "Rechazar"
                                Layout.minimumWidth: implicitWidth
                                implicitHeight: Theme.controlHeight
                                onClicked: PrototypeState.requestRejectProposal(modelData)
                            }

                            Button {
                                visible: modelData.status === "Pendiente" && PrototypeState.canApproveProposals()
                                text: "Aprobar"
                                Layout.minimumWidth: implicitWidth
                                implicitHeight: Theme.controlHeight
                                onClicked: PrototypeState.requestApproveProposal(modelData)
                                background: Rectangle { radius: 8; color: Theme.bgDark }
                                contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                            }
                        }
                    }
                }
            }
        }
    }
}
