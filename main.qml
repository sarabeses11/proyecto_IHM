import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: esModoPC ? 1366 : 1024
    height: esModoPC ? 768 : 600
    title: "Supervisión de Invernaderos - Prototipo Navegable"
    color: "#F5F5F5"

    property bool esModoPC: false
    property string pantallaActual: "general" // general, detalle, alarma, tendencias, programacion
    property int invernaderoSeleccionado: 1
    property bool alarmaReconocida: false

    // Barra superior transversal
    header: Rectangle {
        height: 48
        color: alarmaReconocida ? "#FFF3CD" : "#FDECEA"
        border.color: alarmaReconocida ? "#F59E0B" : "#DC2626"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 12

            MouseArea {
                Layout.fillWidth: true
                Layout.fillHeight: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.pantallaActual = "alarma"

                RowLayout {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Text {
                        text: "▲"
                        color: "#DC2626"
                        font.pixelSize: 18
                        font.bold: true
                    }
                    Text {
                        text: "Riesgo de helada · Invernadero 1 (Tomate) — Pulsa para atender"
                        color: "#991B1B"
                        font.pixelSize: 15
                        font.bold: true
                    }
                }
            }

            // Conmutador rápido para probar las 2 plataformas
            Button {
                text: root.esModoPC ? "Vista: PC Oficina (1920×1080)" : "Vista: Panel Caseta (1024×600)"
                onClicked: root.esModoPC = !root.esModoPC
            }

            Text {
                text: "Conectado · 03:41"
                color: "#4B5563"
                font.pixelSize: 13
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Menú lateral adaptado a plataforma
        Rectangle {
            Layout.preferredWidth: root.esModoPC ? 190 : 100
            Layout.fillHeight: true
            color: "#FFFFFF"
            border.color: "#E5E7EB"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                Repeater {
                    model: [
                        { id: "general", icono: "⌂", texto: "Inicio" },
                        { id: "alarma", icono: "🔔", texto: "Alarmas" },
                        { id: "detalle", icono: "⚙", texto: "Control" },
                        { id: "tendencias", icono: "📈", texto: "Histórico" },
                        { id: "programacion", icono: "📅", texto: "Programar" }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 68
                        radius: 8
                        color: root.pantallaActual === modelData.id ? "#1F2937" : "transparent"

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 2
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.icono
                                font.pixelSize: 20
                                color: root.pantallaActual === modelData.id ? "#FFFFFF" : "#374151"
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.texto
                                font.pixelSize: 12
                                font.bold: true
                                color: root.pantallaActual === modelData.id ? "#FFFFFF" : "#374151"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pantallaActual = modelData.id
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Contenedor dinámico de vistas
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            VistaGeneral {
                anchors.fill: parent
                visible: root.pantallaActual === "general"
                esModoPC: root.esModoPC
                onAbrirInvernadero: (num) => {
                    root.invernaderoSeleccionado = num
                    root.pantallaActual = "detalle"
                }
                onAbrirAlarma: root.pantallaActual = "alarma"
            }

            DetalleInvernadero {
                anchors.fill: parent
                visible: root.pantallaActual === "detalle"
                numeroInvernadero: root.invernaderoSeleccionado
                onVolver: root.pantallaActual = "general"
                onPedirConfirmacion: (accion) => dialogoConfirm.abrir(accion)
            }

            AlarmaHelada {
                anchors.fill: parent
                visible: root.pantallaActual === "alarma"
                reconocida: root.alarmaReconocida
                onReconocer: root.alarmaReconocida = true
                onEjecutarRecomendada: dialogoConfirm.abrir("Encender calefacción y cerrar ventanas en Invernadero 1")
            }

            TendenciasHistorico {
                anchors.fill: parent
                visible: root.pantallaActual === "tendencias"
            }

            ProgramacionUmbrales {
                anchors.fill: parent
                visible: root.pantallaActual === "programacion"
                onPedirConfirmacion: (accion) => dialogoConfirm.abrir(accion)
            }
        }
    }

    DialogoConfirmacion {
        id: dialogoConfirm
    }
}