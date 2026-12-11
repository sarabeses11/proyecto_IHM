import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C11 + C12. Esquema visual de infraestructura y diagnóstico de sensores/actuadores (Escenario 3 / CU-03)
Item {
    id: root
    readonly property var node: PrototypeState.getInfraNode(PrototypeState.selectedComponentId)
    readonly property bool isInstaller: PrototypeState.canDiagnoseAndInhibit()

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // C11. Esquema de red de sensores y actuadores con fallos resaltados en rojo/naranja
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        spacing: 2
                        Text { text: "Esquema de infraestructura y red (C11)"; font.family: Theme.fontFamily; font.pixelSize: 19; font.bold: true; color: Theme.textPrimary }
                        Text { text: "Controlador PLC principal · Estado: " + (PrototypeState.controllerConnected ? "Enlace activo (< 2 s)" : "SIN COMUNICACIÓN"); font.pixelSize: 13; color: PrototypeState.controllerConnected ? Theme.normalMain : Theme.criticalMain }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        visible: root.isInstaller
                        text: PrototypeState.controllerConnected ? "Simular corte enlace" : "Restaurar enlace"
                        onClicked: PrototypeState.controllerConnected = !PrototypeState.controllerConnected
                    }
                }

                // Bus de red visual
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 8
                    color: PrototypeState.controllerConnected ? Theme.normalBg : Theme.criticalBg
                    border.color: PrototypeState.controllerConnected ? Theme.normalBorder : Theme.criticalBorder
                    RowLayout {
                        anchors.centerIn: parent; spacing: 10
                        AppIcon { name: "network"; iconColor: PrototypeState.controllerConnected ? Theme.normalMain : Theme.criticalMain; implicitWidth: 20; implicitHeight: 20 }
                        Text {
                            text: "BUS DE CAMPO CONTROLADOR ↔ 3 INVERNADEROS · Último paquete: " + PrototypeState.lastDataTime
                            font.pixelSize: 13; font.bold: true; color: Theme.textPrimary
                        }
                    }
                }

                // Cuadrícula de nodos (sensores y actuadores)
                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: PrototypeState.isPanel ? 2 : 3
                    rowSpacing: 12
                    columnSpacing: 12

                    Repeater {
                        model: PrototypeState.infraNodes
                        delegate: Rectangle {
                            id: nodeTile
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 12
                            readonly property bool fault: modelData.status !== "OK"
                            readonly property bool selected: PrototypeState.selectedComponentId === modelData.id
                            color: nodeTile.fault ? (modelData.status === "Sin datos" ? Theme.criticalBg : Theme.highBg) : Theme.bgSurface
                            border.color: nodeTile.selected ? Theme.bgDark : (nodeTile.fault ? Theme.criticalBorder : Theme.borderDefault)
                            border.width: nodeTile.selected ? 3 : (nodeTile.fault ? 2 : 1)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: PrototypeState.selectedComponentId = modelData.id
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: modelData.id + " · " + modelData.kind; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary }
                                    Item { Layout.fillWidth: true }
                                    StatusPill {
                                        compact: true
                                        status: modelData.status === "OK" ? "NORMAL" : (modelData.status === "Sin datos" ? "ALARMA" : "ALTA")
                                        customText: modelData.inhibited ? "INHIBIDA" : modelData.status
                                    }
                                }

                                Text { text: modelData.name; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                Text { text: modelData.greenhouse + " · " + modelData.sector; font.pixelSize: 12; color: Theme.textSecondary }
                                Text {
                                    text: modelData.lastValue
                                    font.pixelSize: 13; font.bold: true
                                    color: nodeTile.fault ? Theme.criticalMain : Theme.textPrimary
                                }
                                Text {
                                    visible: nodeTile.fault
                                    text: modelData.errorCode
                                    font.pixelSize: 11; font.bold: true; color: Theme.criticalMain
                                    elide: Text.ElideRight; Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }
            }
        }

        // C12. Detalle de componente y diagnóstico técnico
        Rectangle {
            Layout.preferredWidth: PrototypeState.isPanel ? 330 : 410
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Text { text: "Diagnóstico de componente (C12)"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: detCol.implicitHeight + 24
                    radius: 10
                    color: "#FAFAFB"
                    border.color: Theme.borderDefault

                    ColumnLayout {
                        id: detCol
                        anchors.fill: parent; anchors.margins: 12; spacing: 8
                        Text { text: node.name + " (" + node.id + ")"; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary }
                        Text { text: "Ubicación: " + node.greenhouse + " · " + node.sector; font.pixelSize: 13; color: Theme.textSecondary }
                        Text { text: "Estado actual: " + node.status + (node.inhibited ? " (Alarma inhibida máx. 8 h)" : ""); font.pixelSize: 13; font.bold: true; color: node.status === "OK" ? Theme.normalMain : Theme.criticalMain }
                        Text { text: "Último dato válido: " + node.lastValue; font.pixelSize: 13; color: Theme.textPrimary }
                        Text { text: "Hora última lectura: " + node.lastTime; font.pixelSize: 13; color: Theme.textSecondary }
                        Text { text: "Código de error hardware: " + node.errorCode; font.pixelSize: 13; font.bold: true; color: node.errorCode === "—" ? Theme.textSecondary : Theme.criticalMain }
                    }
                }

                // Acciones técnicas (conmutar bomba auxiliar, inhibir mantenimiento, registrar resolución)
                Button {
                    visible: node.hasAux && !node.auxActive
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    text: "Conmutar a bomba auxiliar"
                    font.pixelSize: 14; font.bold: true
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Conmutar a bomba auxiliar",
                            "Se derivará el riego del Invernadero 3 a la bomba auxiliar mientras se repara " + node.name + ".",
                            "Verifica que no haya una intervención física abierta en la bomba auxiliar.",
                            "Conmutar ahora",
                            false,
                            function() { PrototypeState.switchToAuxPump(node.id); }
                        )
                    }
                    background: Rectangle { radius: 8; color: Theme.bgDark }
                    contentItem: Text { text: parent.text; font: parent.font; color: "#FFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    visible: root.isInstaller && node.status !== "OK"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    text: node.inhibited ? "Retirar inhibición temporal" : "Inhibir alarmas en mantenimiento (máx. 8 h)"
                    onClicked: PrototypeState.toggleInhibitNode(node.id)
                }

                Button {
                    visible: root.isInstaller
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    text: "Registrar resolución técnica en histórico"
                    onClicked: {
                        PrototypeState.appendEvent("Intervención", node.greenhouse, "Resolución técnica verificada en " + node.name)
                        PrototypeState.showToast("Intervención registrada en el histórico con usuario " + PrototypeState.currentUserName)
                    }
                }

                Text {
                    visible: !root.isInstaller
                    Layout.fillWidth: true
                    text: "Modo consulta (Operaria de planta). Inicia sesión como Raúl (Instalador) para inhibir alarmas de mantenimiento o registrar intervenciones técnicas."
                    font.pixelSize: 12; color: Theme.textSecondary; wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
