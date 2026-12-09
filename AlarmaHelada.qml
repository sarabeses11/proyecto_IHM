import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: alHelada
    property bool reconocida: false
    signal reconocer()
    signal ejecutarRecomendada()

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // Tarjeta de información completa (RF-07)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#FEF2F2"
            border.color: "#DC2626"
            border.width: 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Text { text: "▲ CRÍTICA"; color: "#DC2626"; font.pixelSize: 18; font.bold: true }
                Text { text: "Riesgo de helada"; font.pixelSize: 32; font.bold: true }
                Text { text: "Invernadero 1 · Tomate"; font.pixelSize: 20; color: "#374151" }
                Text { text: "🌡 7,8 °C  (umbral 8,0 °C)"; font.pixelSize: 28; font.bold: true }
                Text { text: "Desde las 03:40 · Estado: " + (alHelada.reconocida ? "Reconocida (silenciada)" : "Sin reconocer"); color: "#6B7280" }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#FCA5A5" }
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: "Qué hacer: encender la calefacción y cerrar las ventanas cenitales."
                    font.pixelSize: 18
                    font.bold: true
                }
                Item { Layout.fillHeight: true }
            }
        }

        // Dos botones grandes separados para uso con guantes
        ColumnLayout {
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            spacing: 24

            Button {
                Layout.fillWidth: true
                Layout.fillHeight: true
                background: Rectangle { color: "#DC2626"; radius: 14 }
                contentItem: Text {
                    text: "🔥\nEjecutar acción\nrecomendada"
                    color: "#FFFFFF"; font.pixelSize: 20; font.bold: true
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                }
                onClicked: alHelada.ejecutarRecomendada()
            }

            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 140
                background: Rectangle {
                    color: alHelada.reconocida ? "#E5E7EB" : "#FFFFFF"
                    radius: 14; border.color: "#111827"; border.width: 2
                }
                contentItem: Text {
                    text: alHelada.reconocida ? "✓ Alarma reconocida" : "🔔 Reconocer"
                    color: "#111827"; font.pixelSize: 20; font.bold: true
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                }
                onClicked: alHelada.reconocer()
            }
        }
    }
}