import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: detInv
    property int numeroInvernadero: 3
    property bool modoManual: false
    property bool calefaccionOn: false
    property bool riegoOn: true

    signal volver()
    signal pedirConfirmacion(string descripcion)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        // Cabecera con botón volver y modo Automático/Manual
        RowLayout {
            Layout.fillWidth: true
            Button {
                text: "← Volver"
                onClicked: detInv.volver()
            }
            Text {
                text: "Invernadero " + detInv.numeroInvernadero + (detInv.numeroInvernadero === 3 ? " · Pimiento" : " · Tomate")
                font.pixelSize: 22
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            Button {
                text: detInv.modoManual ? "✋ Modo: MANUAL" : "⚙ Modo: AUTOMÁTICO"
                onClicked: {
                    detInv.modoManual = !detInv.modoManual
                    detInv.pedirConfirmacion("Cambiar Invernadero " + detInv.numeroInvernadero + " a modo " + (detInv.modoManual ? "MANUAL" : "AUTOMÁTICO"))
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Columna izquierda: sensores y sectores
            ColumnLayout {
                Layout.preferredWidth: 340
                Layout.fillHeight: true
                spacing: 12

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 70; radius: 10
                    color: "#FFFFFF"; border.color: "#D1D5DB"
                    RowLayout {
                        anchors.centerIn: parent; spacing: 24
                        Text { text: "🌡 18,4 °C"; font.pixelSize: 20; font.bold: true }
                        Text { text: "💧 72 %"; font.pixelSize: 20; font.bold: true }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; Layout.fillHeight: true; radius: 10
                    color: "#FFFFFF"; border.color: "#D1D5DB"
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 14
                        Text { text: "HUMEDAD DEL SUELO"; font.bold: true; color: "#6B7280" }
                        Text { text: "Sector A: 31 % (Normal)"; font.pixelSize: 16; font.bold: true }
                        Rectangle {
                            Layout.fillWidth: true; height: 42; radius: 8
                            color: "#FEF2F2"; border.color: "#DC2626"
                            Text {
                                anchors.centerIn: parent
                                text: "Sector B: Sin datos (sensor caído)"
                                color: "#DC2626"; font.bold: true
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                }
            }

            // Columna derecha: botones grandes de actuadores (RNF-02)
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 2
                rowSpacing: 12
                columnSpacing: 12

                Button {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    text: detInv.calefaccionOn ? "🔥 Calefacción\nENCENDIDA" : "🔥 Calefacción\nApagada"
                    onClicked: {
                        detInv.calefaccionOn = !detInv.calefaccionOn
                        detInv.modoManual = true
                        detInv.pedirConfirmacion((detInv.calefaccionOn ? "Encender" : "Apagar") + " calefacción en Invernadero " + detInv.numeroInvernadero)
                    }
                }

                Button {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    text: "🪟 Ventanas\n30 % abiertas"
                    onClicked: detInv.pedirConfirmacion("Modificar apertura de ventanas cenitales")
                }

                Button {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    text: detInv.riegoOn ? "💧 Riego Sector A\nREGANDO" : "💧 Riego Sector A\nParado"
                    onClicked: {
                        detInv.riegoOn = !detInv.riegoOn
                        detInv.modoManual = true
                        detInv.pedirConfirmacion((detInv.riegoOn ? "Activar" : "Detener") + " riego manual en Sector A")
                    }
                }

                Button {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    text: "⚠ Bomba 2\nAVERÍA (Conmutar)"
                    onClicked: detInv.pedirConfirmacion("Conmutar a Bomba Auxiliar en Invernadero " + detInv.numeroInvernadero)
                }
            }
        }
    }
}