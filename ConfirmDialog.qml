import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// CM. Diálogo modal único compartido para confirmación explícita de acciones críticas (RF-09)
Rectangle {
    id: overlay
    visible: PrototypeState.confirmOpen
    anchors.fill: parent
    color: "#80000000"
    z: 200

    MouseArea {
        anchors.fill: parent
        // Bloquea pulsaciones fuera del modal
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 560)
        implicitHeight: contentCol.implicitHeight + 48
        radius: 16
        color: Theme.bgSurface
        border.color: PrototypeState.confirmIsDanger ? Theme.criticalMain : Theme.borderStrong
        border.width: 2

        ColumnLayout {
            id: contentCol
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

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

            // Advertencia adicional (p. ej. volver a Automático con alarma activa - refinamiento Tarea 2)
            Rectangle {
                visible: PrototypeState.confirmWarning !== ""
                Layout.fillWidth: true
                implicitHeight: warnTxt.implicitHeight + 20
                radius: 10
                color: Theme.criticalBg
                border.color: Theme.criticalBorder
                border.width: 1.5

                Text {
                    id: warnTxt
                    anchors.fill: parent
                    anchors.margins: 10
                    text: "⚠ " + PrototypeState.confirmWarning
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.bold: true
                    color: Theme.criticalMain
                    wrapMode: Text.WordWrap
                }
            }

            Text {
                text: "Esta acción quedará registrada en el histórico con tu usuario (" + PrototypeState.currentUserName + ") y hora."
                font.family: Theme.fontFamily
                font.pixelSize: 13
                color: Theme.textMuted
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            // Botones grandes y separados para uso seguro con guantes (RNF-02, HTA 1 error 4.1)
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                spacing: 20

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight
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
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight
                    text: PrototypeState.confirmButtonText
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.bold: true
                    onClicked: PrototypeState.acceptConfirm()
                    background: Rectangle {
                        radius: Theme.radiusButton
                        color: PrototypeState.confirmIsDanger
                               ? (parent.pressed ? "#991B1B" : Theme.criticalMain)
                               : (parent.pressed ? "#111827" : Theme.bgDark)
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
