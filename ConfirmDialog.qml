import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// CM. Diálogo modal único compartido para confirmación explícita de acciones críticas (RF-09)
// Admite grupos de opciones predefinidas (p. ej. motivo de rechazo, duración de una inhibición) que se
// eligen con botones grandes, sin teclado en el panel; en el PC la opción «Otro» permite escribir el texto (Q-11)
Rectangle {
    id: overlay
    visible: PrototypeState.confirmOpen
    anchors.fill: parent
    color: "#80000000"
    z: 200

    // Selección actual de cada grupo y texto libre de «Otro»
    property var selections: []
    property string otherText: ""

    readonly property var groups: PrototypeState.confirmGroups

    function selectionFor(gi) {
        return gi < selections.length ? selections[gi] : ""
    }

    function select(gi, value) {
        var s = selections.slice()
        while (s.length < groups.length) s.push("")
        s[gi] = value
        selections = s
    }

    readonly property bool usesOtherText: {
        for (var i = 0; i < selections.length; i++)
            if (selections[i] === "Otro" && !PrototypeState.isPanel) return true
        return false
    }

    readonly property bool complete: {
        for (var i = 0; i < groups.length; i++) {
            var v = selectionFor(i)
            if (v === "") return false
            if (v === "Otro" && !PrototypeState.isPanel && otherText.trim() === "") return false
        }
        return true
    }

    function finalSelections() {
        var out = []
        for (var i = 0; i < groups.length; i++) {
            var v = selectionFor(i)
            if (v === "Otro" && !PrototypeState.isPanel) v = otherText.trim()
            out.push(v)
        }
        return out
    }

    onVisibleChanged: {
        if (visible) {
            selections = []
            otherText = ""
            otherField.text = ""
        }
    }

    MouseArea {
        anchors.fill: parent
        // Bloquea pulsaciones fuera del modal
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 600)
        height: Math.min(parent.height - 24, contentCol.implicitHeight + 48)
        radius: 16
        color: Theme.bgSurface
        border.color: PrototypeState.confirmIsDanger ? Theme.criticalMain : Theme.borderStrong
        border.width: 2

        ColumnLayout {
            id: contentCol
            anchors.fill: parent
            anchors.margins: 24
            spacing: PrototypeState.isPanel ? 12 : 16

            RowLayout {
                spacing: 12
                AppIcon {
                    name: PrototypeState.confirmIsDanger ? "alert-triangle" : "info-circle"
                    iconColor: PrototypeState.confirmIsDanger ? Theme.criticalMain : Theme.infoMain
                    implicitWidth: 32; implicitHeight: 32
                }
                Text {
                    Layout.fillWidth: true
                    text: PrototypeState.confirmTitle
                    font.family: Theme.fontFamily
                    font.pixelSize: 22
                    font.bold: true
                    color: Theme.textPrimary
                    wrapMode: Text.WordWrap
                }
            }

            Text {
                Layout.fillWidth: true
                text: PrototypeState.confirmBody
                font.family: Theme.fontFamily
                font.pixelSize: 16
                color: Theme.textSecondary
                wrapMode: Text.WordWrap
            }

            // Advertencia de consecuencia (p. ej. el invernadero pasa a Manual)
            Rectangle {
                visible: PrototypeState.confirmWarning !== ""
                Layout.fillWidth: true
                implicitHeight: warnTxt.implicitHeight + 20
                radius: 10
                color: PrototypeState.confirmIsDanger ? Theme.criticalBg : Theme.warningBg
                border.color: PrototypeState.confirmIsDanger ? Theme.criticalBorder : Theme.warningBorder
                border.width: 1.5

                Text {
                    id: warnTxt
                    anchors.fill: parent
                    anchors.margins: 10
                    text: "⚠ " + PrototypeState.confirmWarning
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.bold: true
                    color: PrototypeState.confirmIsDanger ? Theme.criticalMain : Theme.textPrimary
                    wrapMode: Text.WordWrap
                }
            }

            // Grupos de opciones predefinidas (botones de opción grandes)
            Repeater {
                model: overlay.groups
                delegate: ColumnLayout {
                    id: grp
                    readonly property int gi: index
                    Layout.fillWidth: true
                    spacing: 6
                    Text {
                        text: modelData.label
                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: modelData.options
                            delegate: Rectangle {
                                readonly property bool chosen: overlay.selectionFor(grp.gi) === modelData
                                height: Theme.controlHeight
                                width: optRow.implicitWidth + 28
                                radius: 8
                                color: chosen ? Theme.bgDark : Theme.bgSurface
                                border.color: Theme.borderStrong
                                border.width: chosen ? 2 : 1.5
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: overlay.select(grp.gi, modelData)
                                }
                                RowLayout {
                                    id: optRow
                                    anchors.centerIn: parent
                                    spacing: 8
                                    // Indicador de botón de opción (radio)
                                    Rectangle {
                                        width: 14; height: 14; radius: 7
                                        color: "transparent"
                                        border.color: chosen ? "#FFFFFF" : Theme.borderStrong
                                        border.width: 2
                                        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: "#FFFFFF"; visible: chosen }
                                    }
                                    Text {
                                        text: modelData
                                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: chosen
                                        color: chosen ? "#FFFFFF" : Theme.textPrimary
                                    }
                                }
                            }
                        }
                    }
                }
            }

            TextField {
                id: otherField
                visible: overlay.usesOtherText
                Layout.fillWidth: true
                placeholderText: "Escribe el motivo..."
                font.pixelSize: 14
                onTextChanged: overlay.otherText = text
            }

            Text {
                text: "Esta acción quedará registrada en el histórico con tu usuario (" + PrototypeState.currentUserName + ") y la hora."
                font.family: Theme.fontFamily
                font.pixelSize: 13
                color: Theme.textMuted
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            // Botones grandes y separados para uso seguro con guantes (RNF-02: acción crítica >= 64 px, separación >= 20 px)
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: Theme.touchCriticalGap

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchCriticalHeight
                    text: "Cancelar"
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.bold: true
                    onClicked: PrototypeState.cancelConfirm()
                    background: Rectangle {
                        radius: Theme.radiusButton
                        color: parent.pressed ? "#E5E7EB" : Theme.bgSurface
                        border.color: Theme.borderStrong
                        border.width: 2
                    }
                    contentItem: Text {
                        text: parent.text; font: parent.font; color: Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: okBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchCriticalHeight
                    enabled: overlay.complete
                    text: PrototypeState.confirmButtonText
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.bold: true
                    onClicked: PrototypeState.acceptConfirm(overlay.finalSelections())
                    background: Rectangle {
                        radius: Theme.radiusButton
                        color: !okBtn.enabled ? "#9CA3AF"
                               : PrototypeState.confirmIsDanger
                                 ? (okBtn.pressed ? "#991B1B" : Theme.criticalMain)
                                 : (okBtn.pressed ? "#111827" : Theme.bgDark)
                    }
                    contentItem: Text {
                        text: parent.text; font: parent.font; color: "#FFFFFF"
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
