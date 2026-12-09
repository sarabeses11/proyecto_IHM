import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: vistaGen
    property bool esModoPC: false
    signal abrirInvernadero(int num)
    signal abrirAlarma()

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // Columna principal: 3 invernaderos + exterior
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                Repeater {
                    model: [
                        { num: 1, cultivo: "Tomate", estado: "ALARMA", icono: "▲", temp: "7,8 °C", hum: "91 %", borde: "#DC2626", fondo: "#FEF2F2", textoColor: "#991B1B" },
                        { num: 2, cultivo: "Tomate", estado: "AVISO", icono: "ⓘ", temp: "11,2 °C", hum: "86 %", borde: "#D97706", fondo: "#FFFBEB", textoColor: "#92400E" },
                        { num: 3, cultivo: "Pimiento", estado: "NORMAL", icono: "✓", temp: "12,9 °C", hum: "80 %", borde: "#16A34A", fondo: "#FFFFFF", textoColor: "#166534" }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: modelData.fondo
                        border.color: modelData.borde
                        border.width: 2

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 10

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "Invernadero " + modelData.num
                                font.pixelSize: 22
                                font.bold: true
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.cultivo
                                font.pixelSize: 15
                                color: "#4B5563"
                            }
                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                width: 130; height: 32; radius: 16
                                color: "#FFFFFF"
                                border.color: modelData.borde
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icono + " " + modelData.estado
                                    color: modelData.textoColor
                                    font.bold: true
                                }
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "🌡 " + modelData.temp
                                font.pixelSize: 26
                                font.bold: true
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "💧 " + modelData.hum
                                font.pixelSize: 18
                                color: "#374151"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: vistaGen.abrirInvernadero(modelData.num)
                        }
                    }
                }
            }

            // Franja condiciones exteriores
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                radius: 10
                color: "#FFFFFF"
                border.color: "#9CA3AF"

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 24
                    Text { text: "Exterior"; font.bold: true; color: "#4B5563"; font.pixelSize: 16 }
                    Text { text: "🌡 1,5 °C"; font.bold: true; font.pixelSize: 17 }
                    Text { text: "💧 93 %"; font.bold: true; font.pixelSize: 17 }
                    Item { Layout.fillWidth: true }
                }
            }
        }

        // Panel derecho extra solo en PC oficina (1920x1080)
        Rectangle {
            visible: vistaGen.esModoPC
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            radius: 12
            color: "#FFFFFF"
            border.color: "#D1D5DB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Text { text: "Alarmas activas (3)"; font.pixelSize: 18; font.bold: true }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 74; radius: 8
                    color: "#FEF2F2"; border.color: "#DC2626"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "▲ Riesgo de helada"; font.bold: true; color: "#991B1B" }
                        Text { text: "Invernadero 1 · 03:40 · sin reconocer"; font.pixelSize: 12; color: "#4B5563" }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 74; radius: 8
                    color: "#FFFBEB"; border.color: "#D97706"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "◆ Sensor sin datos"; font.bold: true; color: "#92400E" }
                        Text { text: "Inv. 3 · Sector B · 03:12"; font.pixelSize: 12; color: "#4B5563" }
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    text: "Abrir alarma de helada"
                    background: Rectangle { color: "#DC2626"; radius: 8 }
                    contentItem: Text {
                        text: parent.text; color: "#FFFFFF"; font.bold: true
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: vistaGen.abrirAlarma()
                }
            }
        }
    }
}