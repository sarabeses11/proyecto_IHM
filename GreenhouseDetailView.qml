import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C2 + C3. Detalle de invernadero (variables por sector) y Control de actuadores
Item {
    id: root
    readonly property var gh: PrototypeState.getGreenhouse(PrototypeState.selectedGreenhouseId)
    readonly property bool hasManualPerm: PrototypeState.canControlManually(gh.id)

    function confirmActuatorToggle(title, body, field, isDanger) {
        if (!hasManualPerm) {
            PrototypeState.showToast("Rol Agricultor: usa «Proponer ajuste» para solicitar cambios (RF-15)")
            return
        }
        PrototypeState.requestConfirm(
            title,
            body,
            gh.mode === "Automático" ? "El invernadero pasará a modo Manual hasta que lo devuelvas a Automático." : "",
            "Ejecutar acción",
            isDanger,
            function() { PrototypeState.toggleGreenhouseActuator(gh.id, field); }
        )
    }

    function confirmModeSwitch() {
        if (!hasManualPerm) {
            PrototypeState.showToast("Solo Operaria de planta o Instalador pueden cambiar el modo (RF-15)")
            return
        }
        var targetMode = gh.mode === "Automático" ? "Manual" : "Automático"
        var warn = ""
        if (targetMode === "Automático" && PrototypeState.hasActiveAlarmForGreenhouse(gh.id)) {
            warn = "Este invernadero todavía tiene una alarma activa. Volver a Automático reactivará las consignas normales (refinamiento RF-08/RF-09)."
        }
        PrototypeState.requestConfirm(
            "Cambiar a modo " + targetMode,
            "¿Deseas cambiar " + gh.name + " al modo " + targetMode + "?",
            warn,
            "Cambiar a " + targetMode,
            warn !== "",
            function() { PrototypeState.setGreenhouseMode(gh.id, targetMode); }
        )
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        // Cabecera: volver + nombre + cultivo + selector de modo destacado (CAM-04)
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                width: 44; height: 44; radius: 10
                color: Theme.bgSurface; border.color: Theme.borderDefault
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: PrototypeState.currentRoute = "overview" }
                AppIcon { anchors.centerIn: parent; name: "back"; iconColor: Theme.textPrimary; implicitWidth: 22; implicitHeight: 22 }
            }

            ColumnLayout {
                spacing: 0
                Text {
                    text: gh.name + " · " + gh.crop
                    font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: Theme.textPrimary
                }
                Text {
                    text: "Estado global: " + gh.status
                    font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                }
            }

            Item { Layout.fillWidth: true }

            // Botón destacado de modo Automático / Manual (CAM-04, RF-08)
            Rectangle {
                height: 44
                implicitWidth: modeRow.implicitWidth + 28
                radius: 22
                color: gh.mode === "Manual" ? Theme.manualBg : Theme.bgSurface
                border.color: gh.mode === "Manual" ? Theme.manualBorder : Theme.borderStrong
                border.width: 2

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.confirmModeSwitch()
                }

                RowLayout {
                    id: modeRow
                    anchors.centerIn: parent
                    spacing: 8
                    AppIcon {
                        name: "hand"
                        iconColor: gh.mode === "Manual" ? Theme.manualMain : Theme.textPrimary
                        implicitWidth: 18; implicitHeight: 18
                    }
                    Text {
                        text: "Modo: " + gh.mode + (hasManualPerm ? " (pulsar para cambiar)" : "")
                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                        color: gh.mode === "Manual" ? Theme.manualMain : Theme.textPrimary
                    }
                }
            }
        }

        // Contenido en dos columnas: izquierda sensores/sectores + propuesta separada; derecha actuadores
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Columna izquierda: Variables ambientales + Humedad por sector + Acción separada "Proponer ajuste" (CAM-05)
            ColumnLayout {
                Layout.preferredWidth: PrototypeState.isPanel ? 340 : 420
                Layout.fillHeight: true
                spacing: 12

                // Variables ambientales (T.ª, HR y Radiación añadida en CAM-03)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: Theme.radiusCard
                    color: Theme.bgSurface
                    border.color: Theme.borderStrong; border.width: 1.5

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 16

                        RowLayout {
                            spacing: 6
                            AppIcon { name: "thermometer"; iconColor: Theme.textPrimary; implicitWidth: 20; implicitHeight: 20 }
                            Text { text: gh.temp.toFixed(1).replace(".", ",") + " °C"; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary }
                        }
                        RowLayout {
                            spacing: 6
                            AppIcon { name: "droplet"; iconColor: Theme.textPrimary; implicitWidth: 20; implicitHeight: 20 }
                            Text { text: gh.humidity + " %"; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary }
                        }
                        RowLayout {
                            spacing: 6
                            AppIcon { name: "sun"; iconColor: Theme.textSecondary; implicitWidth: 20; implicitHeight: 20 }
                            Text { text: gh.radiation + " W/m²"; font.pixelSize: 15; font.bold: true; color: Theme.textSecondary }
                        }
                    }
                }

                // Humedad del suelo por sector (muestra "Sin datos" si falla sensor, nunca valor antiguo - RF-16)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: secCol.implicitHeight + 28
                    radius: Theme.radiusCard
                    color: Theme.bgSurface
                    border.color: Theme.borderStrong; border.width: 1.5

                    ColumnLayout {
                        id: secCol
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 12

                        Text {
                            text: "HUMEDAD DEL SUELO POR SECTOR"
                            font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary
                        }

                        Repeater {
                            model: gh.sectors
                            delegate: RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Text {
                                    Layout.preferredWidth: 74
                                    text: modelData.name
                                    font.pixelSize: 15; font.bold: true; color: Theme.textPrimary
                                }

                                // Barra de humedad o estado "Sin datos" en rojo discontinuo
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 18
                                    radius: 9
                                    color: modelData.sensorOk ? Theme.bgSurface : Theme.criticalBg
                                    border.color: modelData.sensorOk ? Theme.borderStrong : Theme.criticalMain
                                    border.width: 1.5

                                    Rectangle {
                                        visible: modelData.sensorOk
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        anchors.margins: 2
                                        width: Math.max(8, (parent.width - 4) * (modelData.soilMoisture / 100.0))
                                        radius: 7
                                        color: "#9CA3AF"
                                    }
                                }

                                Text {
                                    Layout.preferredWidth: 82
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.sensorOk ? (modelData.soilMoisture + " %") : "Sin datos"
                                    font.pixelSize: 15; font.bold: true
                                    color: modelData.sensorOk ? Theme.textPrimary : Theme.criticalMain
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // Cambio tras evaluación CAM-05: "Proponer ajuste" separado del bloque de actuadores físicos
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight + 10
                    radius: Theme.radiusCard
                    color: Theme.infoBg
                    border.color: Theme.infoBorder
                    border.width: 2

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PrototypeState.currentRoute = "proposals"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16; anchors.rightMargin: 16
                        spacing: 12
                        AppIcon { name: "proposal"; iconColor: Theme.infoMain; implicitWidth: 24; implicitHeight: 24 }
                        ColumnLayout {
                            spacing: 0
                            Text { text: "Proponer ajuste a la operaria"; font.pixelSize: 16; font.bold: true; color: Theme.infoMain }
                            Text { text: "No modifica actuadores directamente · queda registrado"; font.pixelSize: 12; color: Theme.textSecondary }
                        }
                    }
                }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    text: "Ver tendencias (últimas 24 h) →"
                    onClicked: PrototypeState.currentRoute = "trends"
                }
            }

            // Columna derecha: Cuadrícula exclusiva de actuadores físicos (C3)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "ACTUADORES DEL INVERNADERO"
                        font.pixelSize: 12; font.bold: true; color: Theme.textSecondary
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: !hasManualPerm
                        text: "Solo consulta (Agricultor) · acciones críticas en emergencia"
                        font.pixelSize: 12; font.bold: true; color: Theme.manualMain
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 3
                    rowSpacing: Theme.touchGap
                    columnSpacing: Theme.touchGap

                    // 1. Calefacción
                    Rectangle {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        radius: Theme.radiusCard
                        color: gh.actuators.heatingOn ? Theme.bgDark : Theme.bgSurface
                        border.color: Theme.borderStrong; border.width: 2
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: root.confirmActuatorToggle(
                                gh.actuators.heatingOn ? "Apagar calefacción" : "Encender calefacción",
                                "Vas a " + (gh.actuators.heatingOn ? "apagar" : "encender") + " la calefacción de " + gh.name + ".",
                                "heatingOn", true
                            )
                        }
                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 8
                            AppIcon { Layout.alignment: Qt.AlignHCenter; name: "flame"; iconColor: gh.actuators.heatingOn ? "#FFF" : Theme.textPrimary; implicitWidth: 30; implicitHeight: 30 }
                            Text { Layout.alignment: Qt.AlignHCenter; text: "Calefacción"; font.pixelSize: 17; font.bold: true; color: gh.actuators.heatingOn ? "#FFF" : Theme.textPrimary }
                            Text { Layout.alignment: Qt.AlignHCenter; text: gh.actuators.heatingOn ? "Encendida" : "Apagada"; font.pixelSize: 14; color: gh.actuators.heatingOn ? "#D1D5DB" : Theme.textSecondary }
                        }
                    }

                    // 2. Ventanas cenitales
                    Rectangle {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        radius: Theme.radiusCard
                        color: gh.actuators.windowsPct > 0 ? Theme.bgDark : Theme.bgSurface
                        border.color: Theme.borderStrong; border.width: 2
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: root.confirmActuatorToggle(
                                gh.actuators.windowsPct > 0 ? "Cerrar ventanas cenitales" : "Abrir ventanas cenitales (30 %)",
                                "Se ajustará la apertura de las ventanas cenitales de " + gh.name + ".",
                                "windowsPct", true
                            )
                        }
                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 8
                            AppIcon { Layout.alignment: Qt.AlignHCenter; name: "window"; iconColor: gh.actuators.windowsPct > 0 ? "#FFF" : Theme.textPrimary; implicitWidth: 30; implicitHeight: 30 }
                            Text { Layout.alignment: Qt.AlignHCenter; text: "Ventanas"; font.pixelSize: 17; font.bold: true; color: gh.actuators.windowsPct > 0 ? "#FFF" : Theme.textPrimary }
                            Text { Layout.alignment: Qt.AlignHCenter; text: gh.actuators.windowsPct > 0 ? (gh.actuators.windowsPct + " %") : "Cerradas"; font.pixelSize: 14; color: gh.actuators.windowsPct > 0 ? "#D1D5DB" : Theme.textSecondary }
                        }
                    }

                    // 3. Mallas de sombreo
                    Rectangle {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        radius: Theme.radiusCard
                        color: gh.actuators.shadesDeployed ? Theme.bgDark : Theme.bgSurface
                        border.color: Theme.borderStrong; border.width: 2
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: root.confirmActuatorToggle(
                                gh.actuators.shadesDeployed ? "Recoger mallas" : "Desplegar mallas",
                                "Se cambiará el estado de las mallas de sombreo en " + gh.name + ".",
                                "shadesDeployed", false
                            )
                        }
                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 8
                            AppIcon { Layout.alignment: Qt.AlignHCenter; name: "grid"; iconColor: gh.actuators.shadesDeployed ? "#FFF" : Theme.textPrimary; implicitWidth: 30; implicitHeight: 30 }
                            Text { Layout.alignment: Qt.AlignHCenter; text: "Mallas"; font.pixelSize: 17; font.bold: true; color: gh.actuators.shadesDeployed ? "#FFF" : Theme.textPrimary }
                            Text { Layout.alignment: Qt.AlignHCenter; text: gh.actuators.shadesDeployed ? "Desplegadas" : "Recogidas"; font.pixelSize: 14; color: gh.actuators.shadesDeployed ? "#D1D5DB" : Theme.textSecondary }
                        }
                    }

                    // 4. Riego Sector A
                    Rectangle {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        radius: Theme.radiusCard
                        color: gh.actuators.irrigationA ? Theme.bgDark : Theme.bgSurface
                        border.color: Theme.borderStrong; border.width: 2
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: root.confirmActuatorToggle(
                                gh.actuators.irrigationA ? "Detener riego Sector A" : "Iniciar riego manual Sector A",
                                "Se abrirá/cerrará la electroválvula de riego del Sector A en " + gh.name + ".",
                                "irrigationA", false
                            )
                        }
                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 8
                            AppIcon { Layout.alignment: Qt.AlignHCenter; name: "droplet"; iconColor: gh.actuators.irrigationA ? "#FFF" : Theme.textPrimary; implicitWidth: 30; implicitHeight: 30 }
                            Text { Layout.alignment: Qt.AlignHCenter; text: "Riego A"; font.pixelSize: 17; font.bold: true; color: gh.actuators.irrigationA ? "#FFF" : Theme.textPrimary }
                            Text { Layout.alignment: Qt.AlignHCenter; text: gh.actuators.irrigationA ? "Regando" : "Parado"; font.pixelSize: 14; color: gh.actuators.irrigationA ? "#D1D5DB" : Theme.textSecondary }
                        }
                    }

                    // 5. Bomba (con acceso directo a diagnóstico C12 si está en avería - CAM-05)
                    Rectangle {
                        id: pumpTile
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Layout.columnSpan: 2
                        radius: Theme.radiusCard
                        readonly property bool isFault: gh.actuators.pumpStatus === "Avería"
                        color: pumpTile.isFault ? Theme.highBg : Theme.bgSurface
                        border.color: pumpTile.isFault ? Theme.highBorder : Theme.borderStrong
                        border.width: pumpTile.isFault ? 2.5 : 2

                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (pumpTile.isFault && PrototypeState.canAccessInfrastructure()) {
                                    PrototypeState.selectedComponentId = "B2"
                                    PrototypeState.currentRoute = "infrastructure"
                                } else {
                                    PrototypeState.showToast("Estado de bomba: " + gh.actuators.pumpStatus)
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent; spacing: 6
                            AppIcon { Layout.alignment: Qt.AlignHCenter; name: "pump"; iconColor: pumpTile.isFault ? Theme.highMain : Theme.textPrimary; implicitWidth: 32; implicitHeight: 32 }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: pumpTile.isFault ? "Bomba 2 · AVERÍA" : "Bomba de riego"
                                font.pixelSize: 18; font.bold: true
                                color: pumpTile.isFault ? Theme.highMain : Theme.textPrimary
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: pumpTile.isFault ? "Pulsa para abrir diagnóstico / conmutar a bomba auxiliar" : "Funcionamiento normal"
                                font.pixelSize: 13
                                color: pumpTile.isFault ? Theme.highMain : Theme.textSecondary
                            }
                        }
                    }
                }
            }
        }
    }
}
