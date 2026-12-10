import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: progPage
    property int duracionRiego: 25
    property int umbralHelada: 8
    property int prealertaFrio: 3

    signal pedirConfirmacion(string descripcion)

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Programación de riego y clima
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            color: "#FFFFFF"
            border.color: "#D1D5DB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                RowLayout {
                    Text { text: "Programación · Invernadero 3 (Pimiento)"; font.pixelSize: 20; font.bold: true }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "+ Nueva programación"
                        onClicked: progPage.pedirConfirmacion("Crear nueva franja horaria de riego")
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; height: 110; radius: 8
                    color: "#F9FAFB"; border.color: "#D1D5DB"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 8
                        Text { text: "Franjas activas (00:00 — 24:00)"; font.bold: true; color: "#4B5563" }
                        Text { text: "• Riego Sector A: 07:00, 13:00, 19:00" }
                        Text { text: "• Riego Sector B: 07:30, 19:30" }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; height: 90; radius: 8
                    color: "#FFFFFF"; border.color: "#9CA3AF"
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 12
                        Text { text: "Riego Sector A · 13:00 — Duración:"; font.bold: true }
                        Button { text: "−"; onClicked: if (progPage.duracionRiego > 5) progPage.duracionRiego -= 5 }
                        Text { text: progPage.duracionRiego + " min"; font.pixelSize: 16; font.bold: true }
                        Button { text: "+"; onClicked: progPage.duracionRiego += 5 }
                        Item { Layout.fillWidth: true }
                        Button {
                            text: "Guardar"
                            onClicked: progPage.pedirConfirmacion("Guardar programación de riego (" + progPage.duracionRiego + " min)")
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Umbrales de alarma
        Rectangle {
            Layout.preferredWidth: 260
            Layout.fillHeight: true
            radius: 12
            color: "#FFFFFF"
            border.color: "#D1D5DB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                Text { text: "Umbrales de alarma"; font.pixelSize: 20; font.bold: true }

                Text { text: "▲ Riesgo de helada (T.ª interior <)"; font.bold: true; color: "#DC2626" }
                RowLayout {
                    Button { text: "−"; onClicked: progPage.umbralHelada -= 1 }
                    Text { text: progPage.umbralHelada + " °C"; font.pixelSize: 18; font.bold: true }
                    Button { text: "+"; onClicked: progPage.umbralHelada += 1 }
                }

                Text { text: "ⓘ Prealerta de frío (T.ª exterior <)"; font.bold: true; color: "#D97706" }
                RowLayout {
                    Button { text: "−"; onClicked: progPage.prealertaFrio -= 1 }
                    Text { text: progPage.prealertaFrio + " °C"; font.pixelSize: 18; font.bold: true }
                    Button { text: "+"; onClicked: progPage.prealertaFrio += 1 }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    text: "Guardar umbrales"
                    onClicked: progPage.pedirConfirmacion("Actualizar umbral de helada a " + progPage.umbralHelada + " °C")
                }
            }
        }
    }
}