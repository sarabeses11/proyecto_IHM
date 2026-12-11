import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C4. Propuestas: acciones predefinidas sin teclado en Panel (Antonio) y bandeja con filtros en PC (Lucía)
Item {
    id: root
    property int formGhId: PrototypeState.selectedGreenhouseId
    property string selectedPreset: "Abrir ventanas y ajustar consigna a 22 °C"
    property string statusFilter: "Todas" // Todas, Pendiente, Aprobada, Rechazada
    property string rejectReason: "Condiciones meteorológicas no recomendables"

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
            visible: PrototypeState.canCreateProposal() || PrototypeState.isPanel
            Layout.preferredWidth: PrototypeState.isPanel ? 420 : 380
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text { text: "Nueva propuesta operacional"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }
                Text {
                    visible: !PrototypeState.canCreateProposal()
                    text: "Solo el rol Agricultor envía propuestas (inicia sesión como Antonio para probar la creación)."
                    font.pixelSize: 12; color: Theme.manualMain; wrapMode: Text.WordWrap; Layout.fillWidth: true
                }

                // Selector de invernadero
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: [1, 2, 3]
                        delegate: Rectangle {
                            Layout.fillWidth: true; height: 42; radius: 8
                            color: root.formGhId === modelData ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.formGhId = modelData }
                            Text { anchors.centerIn: parent; text: "Inv. " + modelData; font.bold: true; color: root.formGhId === modelData ? "#FFF" : Theme.textPrimary }
                        }
                    }
                }

                Text { text: "Elige una acción predefinida:"; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary }

                Repeater {
                    model: root.presetActions
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        radius: 8
                        color: root.selectedPreset === modelData ? Theme.infoBg : Theme.bgSurface
                        border.color: root.selectedPreset === modelData ? Theme.infoBorder : Theme.borderDefault
                        border.width: root.selectedPreset === modelData ? 2 : 1
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectedPreset = modelData }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12
                            text: modelData; font.pixelSize: 13; font.bold: root.selectedPreset === modelData
                            color: Theme.textPrimary; elide: Text.ElideRight
                        }
                    }
                }

                TextField {
                    id: noteInput
                    Layout.fillWidth: true
                    placeholderText: "Nota breve opcional (sin tecnicismos)..."
                    font.pixelSize: 14
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight - 8
                    enabled: PrototypeState.canCreateProposal()
                    text: "Enviar propuesta a Operaria"
                    font.pixelSize: 16; font.bold: true
                    onClicked: {
                        PrototypeState.addProposal(root.formGhId, root.selectedPreset, noteInput.text)
                        noteInput.text = ""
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

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Bandeja de propuestas"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }
                    Item { Layout.fillWidth: true }
                    Repeater {
                        model: ["Todas", "Pendiente", "Aprobada", "Rechazada"]
                        delegate: Rectangle {
                            height: 32; width: sfLbl.implicitWidth + 20; radius: 16
                            color: root.statusFilter === modelData ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.statusFilter = modelData }
                            Text { id: sfLbl; anchors.centerIn: parent; text: modelData; font.pixelSize: 12; font.bold: true; color: root.statusFilter === modelData ? "#FFF" : Theme.textPrimary }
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
                        height: visible ? 96 : 0
                        radius: 10
                        color: modelData.status === "Pendiente" ? "#FAFAFB" : Theme.bgSurface
                        border.color: modelData.status === "Pendiente" ? Theme.borderStrong : Theme.borderDefault

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                RowLayout {
                                    spacing: 8
                                    Text { text: modelData.id + " · " + modelData.author + " · " + modelData.greenhouseLabel; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary }
                                    Rectangle {
                                        radius: 10; implicitHeight: 22; implicitWidth: stTxt.implicitWidth + 16
                                        color: modelData.status === "Pendiente" ? Theme.infoBg : (modelData.status === "Aprobada" ? Theme.normalBg : Theme.criticalBg)
                                        Text {
                                            id: stTxt; anchors.centerIn: parent; text: modelData.status; font.pixelSize: 11; font.bold: true
                                            color: modelData.status === "Pendiente" ? Theme.infoMain : (modelData.status === "Aprobada" ? Theme.normalMain : Theme.criticalMain)
                                        }
                                    }
                                }
                                Text { text: modelData.action; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary; elide: Text.ElideRight; Layout.fillWidth: true }
                                Text {
                                    text: modelData.status === "Pendiente"
                                          ? (modelData.note !== "" ? ("Nota: «" + modelData.note + "» · " + modelData.time) : ("Enviada a las " + modelData.time))
                                          : ("Resuelta por " + modelData.reviewer + " · " + modelData.resolutionNote)
                                    font.pixelSize: 12; color: Theme.textSecondary; elide: Text.ElideRight; Layout.fillWidth: true
                                }
                            }

                            Button {
                                visible: modelData.status === "Pendiente" && PrototypeState.canApproveProposals()
                                text: "Rechazar"
                                onClicked: {
                                    PrototypeState.requestConfirm(
                                        "Rechazar propuesta " + modelData.id,
                                        "Motivo registrado: «" + root.rejectReason + "».\nSe notificará automáticamente a " + modelData.author + ".",
                                        "",
                                        "Rechazar con motivo",
                                        false,
                                        function() { PrototypeState.resolveProposal(modelData.id, false, root.rejectReason); }
                                    )
                                }
                            }

                            Button {
                                visible: modelData.status === "Pendiente" && PrototypeState.canApproveProposals()
                                text: "Aprobar"
                                onClicked: {
                                    PrototypeState.requestConfirm(
                                        "Aprobar propuesta " + modelData.id,
                                        "Al aprobar se ejecutará en " + modelData.greenhouseLabel + ": " + modelData.action + ".",
                                        "",
                                        "Aprobar y ejecutar",
                                        false,
                                        function() { PrototypeState.resolveProposal(modelData.id, true, ""); }
                                    )
                                }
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
