import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Panel gráfica (simulada visualmente sin lógica para Entrega 4)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            color: "#FFFFFF"
            border.color: "#D1D5DB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Button { text: "Invernadero 1"; highlighted: true }
                    Button { text: "Invernadero 2" }
                    Button { text: "Invernadero 3" }
                    Item { Layout.fillWidth: true }
                    Text { text: "Rango: Últimas 24 h"; font.bold: true }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#F9FAFB"
                    border.color: "#E5E7EB"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "📈 Gráfica de Tendencia (T.ª interior vs Umbral 8 °C)"
                            font.pixelSize: 18; font.bold: true
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Franja de calefacción activa: 03:42 - 05:10"
                            color: "#DC2626"
                        }
                    }
                }
            }
        }

        // Histórico persistente
        Rectangle {
            Layout.preferredWidth: 360
            Layout.fillHeight: true
            radius: 12
            color: "#FFFFFF"
            border.color: "#D1D5DB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text { text: "Histórico de la noche"; font.pixelSize: 18; font.bold: true }

                Repeater {
                    model: [
                        "02:55 · Prealerta de frío · Inv. 2 (Sistema)",
                        "03:40 · Riesgo de helada · Inv. 1 (Sistema)",
                        "03:41 · Alarma reconocida (Lucía)",
                        "03:42 · Calefacción encendida (Lucía)",
                        "05:10 · Vuelta a Automático (Lucía)"
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true; height: 42; radius: 6; color: "#F3F4F6"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.leftMargin: 10
                            text: modelData; font.pixelSize: 13
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}