import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C11 + C12. Esquema visual de infraestructura y diagnóstico de sensores/actuadores (Escenario 3 / CU-03)
Item {
    id: root
    readonly property var node: PrototypeState.getInfraNode(PrototypeState.selectedComponentId)
    readonly property bool isInstaller: PrototypeState.canDiagnoseAndInhibit()
    readonly property int btnH: PrototypeState.isPanel ? Theme.touchMinHeight : 44

    // Prioridad de la alarma asociada a un componente (para colorear su estado sin exagerarlo)
    function nodePriority(n) {
        for (var i = 0; i < PrototypeState.alarms.length; i++)
            if (PrototypeState.alarms[i].componentId === n.id) return PrototypeState.alarms[i].priority
        return n.status === "OK" ? "" : "ALTA"
    }
    function prioColor(p) {
        if (p === "CRÍTICA") return Theme.criticalMain
        if (p === "ALTA") return Theme.highMain
        if (p === "AVISO") return Theme.warningMain
        return Theme.textPrimary
    }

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
                        implicitHeight: root.btnH
                        text: PrototypeState.controllerConnected ? "Demo: simular corte de enlace" : "Demo: restaurar enlace"
                        onClicked: PrototypeState.controllerConnected = !PrototypeState.controllerConnected
                    }
                }

                // Bus de red visual (neutro cuando funciona para reducir variedad de color)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 8
                    color: PrototypeState.controllerConnected ? Theme.bgPage : Theme.criticalBg
                    border.color: PrototypeState.controllerConnected ? Theme.borderStrong : Theme.criticalBorder
                    RowLayout {
                        anchors.centerIn: parent; spacing: 10
                        AppIcon { name: "network"; iconColor: PrototypeState.controllerConnected ? Theme.textPrimary : Theme.criticalMain; implicitWidth: 20; implicitHeight: 20 }
                        Text {
                            text: (PrototypeState.isPanel ? "BUS DE CAMPO · último paquete " : "BUS DE CAMPO CONTROLADOR ↔ 3 INVERNADEROS · Último paquete: ") + PrototypeState.lastDataTime
                            font.pixelSize: 13; font.bold: true; color: Theme.textPrimary
                        }
                    }
                }

                // Cuadrícula de nodos (sensores y actuadores)
                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 3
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
                            readonly property string prio: root.nodePriority(modelData)
                            color: !nodeTile.fault ? Theme.bgSurface : (prio === "CRÍTICA" ? Theme.criticalBg : Theme.bgSurface)
                            border.color: nodeTile.selected ? Theme.bgDark : (!nodeTile.fault ? Theme.borderDefault : (prio === "CRÍTICA" ? Theme.criticalBorder : (prio === "AVISO" ? Theme.warningBorder : Theme.highBorder)))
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

                                Flow {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Text { height: 28; verticalAlignment: Text.AlignVCenter; text: modelData.id + " · " + modelData.kind; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary }
                                    StatusPill {
                                        compact: true
                                        status: modelData.status === "OK" ? "NORMAL" : (nodeTile.prio === "CRÍTICA" ? "ALARMA" : nodeTile.prio)
                                        customText: modelData.inhibited ? "INHIBIDA" : modelData.status
                                    }
                                }

                                Text { text: modelData.name; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: modelData.greenhouse + " · " + modelData.sector; font.pixelSize: 13; color: Theme.textSecondary }
                                Text {
                                    Layout.fillWidth: true; elide: Text.ElideRight
                                    text: modelData.lastValue
                                    font.pixelSize: 14; font.bold: true
                                    color: nodeTile.fault ? root.prioColor(nodeTile.prio) : Theme.textPrimary
                                }
                                Text {
                                    visible: nodeTile.fault
                                    text: modelData.errorCode
                                    font.pixelSize: 13; font.bold: true; color: root.prioColor(nodeTile.prio)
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
            Layout.preferredWidth: PrototypeState.isPanel ? 300 : 410
            Layout.fillWidth: false
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Diagnóstico de componente (C12)"; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }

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
                        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Estado actual: " + node.status + (node.inhibited ? (" · alarmas inhibidas (" + node.inhibitReason + ")") : ""); font.pixelSize: 13; font.bold: true; color: node.status === "OK" ? Theme.normalMain : root.prioColor(root.nodePriority(node)) }
                        Text { text: "Último dato válido: " + node.lastValue; font.pixelSize: 13; color: Theme.textPrimary }
                        Text { text: "Hora última lectura: " + node.lastTime; font.pixelSize: 13; color: Theme.textSecondary }
                        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Código de error hardware: " + node.errorCode; font.pixelSize: 13; font.bold: true; color: node.errorCode === "—" ? Theme.textSecondary : root.prioColor(root.nodePriority(node)) }
                    }
                }

                // Acciones técnicas (conmutar bomba auxiliar, inhibir mantenimiento, registrar resolución)
                Button {
                    id: auxBtn
                    visible: node.hasAux && !node.auxActive
                    enabled: PrototypeState.canSwitchAuxPump()
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight
                    text: enabled ? "Conmutar a bomba auxiliar" : "Bomba auxiliar · solo instalador"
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
                    background: Rectangle { radius: 8; color: auxBtn.enabled ? Theme.bgDark : Theme.disabledBg; border.color: auxBtn.enabled ? "transparent" : Theme.borderDefault }
                    contentItem: RowLayout {
                        spacing: 6
                        Item { Layout.fillWidth: true }
                        AppIcon { visible: !auxBtn.enabled; name: "lock"; iconColor: Theme.disabledText; implicitWidth: 16; implicitHeight: 16 }
                        Text { text: auxBtn.text; font: auxBtn.font; color: auxBtn.enabled ? "#FFF" : Theme.disabledText }
                        Item { Layout.fillWidth: true }
                    }
                }

                // Inhibir: solo instalador, solo alarmas Aviso/Alta, con motivo y duración (máx. 8 h) en CM (Q-07, Q-10)
                Button {
                    visible: root.isInstaller && (node.status !== "OK" || node.inhibited)
                    enabled: node.inhibited || PrototypeState.canInhibitNode(node.id)
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.btnH
                    text: node.inhibited ? "Retirar inhibición temporal"
                                         : (enabled ? "Inhibir alarmas en mantenimiento (máx. 8 h)" : "No se pueden inhibir alarmas críticas")
                    onClicked: {
                        if (node.inhibited) {
                            PrototypeState.requestConfirm(
                                "Retirar inhibición de " + node.id,
                                "Las alarmas de " + node.name + " volverán a mostrarse y a sonar.",
                                "", "Retirar inhibición", false,
                                function() { PrototypeState.removeInhibition(node.id) })
                        } else {
                            PrototypeState.requestConfirm(
                                "Inhibir alarmas de " + node.id,
                                "Las alarmas de prioridad Aviso y Alta de " + node.name + " dejarán de sonar y de contar en la barra mientras dure la inhibición. Seguirán en el histórico.",
                                "Usa la inhibición solo durante una intervención real; caduca automáticamente.",
                                "Inhibir alarmas",
                                false,
                                function(sel) { PrototypeState.inhibitNode(node.id, sel[0], parseInt(sel[1])) },
                                [ { label: "Motivo", options: ["Mantenimiento programado", "Sustitución de componente", "Calibración del sensor", "Otro"] },
                                  { label: "Duración", options: ["1 h", "4 h", "8 h"] } ])
                        }
                    }
                }

                Button {
                    visible: root.isInstaller
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.btnH
                    text: "Registrar resolución técnica en histórico"
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Registrar resolución técnica",
                            "Se anotará en el histórico que la avería de " + node.name + " está verificada y resuelta.",
                            "", "Registrar", false,
                            function() {
                                PrototypeState.appendEvent("Intervención", node.greenhouse, "Resolución técnica verificada en " + node.name)
                                PrototypeState.showToast("Intervención registrada en el histórico con usuario " + PrototypeState.currentUserName)
                            })
                    }
                }

                Text {
                    visible: !root.isInstaller
                    Layout.fillWidth: true
                    text: "Modo consulta (Operaria de planta). La conmutación a la bomba auxiliar, la inhibición de alarmas y el registro de intervenciones son del instalador (Raúl)."
                    font.pixelSize: 13; color: Theme.textSecondary; wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
