import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: dlg
    modal: true
    anchors.centerIn: parent
    width: 440
    title: "Confirmar acción"

    property string mensajeAccion: ""

    function abrir(texto) {
        mensajeAccion = texto
        open()
    }

    contentItem: ColumnLayout {
        spacing: 16
        Text {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: "¿Confirmas que deseas ejecutar esta acción?\n\n" + dlg.mensajeAccion
            font.pixelSize: 15
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Button {
                Layout.fillWidth: true
                text: "Cancelar"
                onClicked: dlg.close()
            }
            Button {
                Layout.fillWidth: true
                text: "Confirmar"
                highlighted: true
                onClicked: dlg.close()
            }
        }
    }
}