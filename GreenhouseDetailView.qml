import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C2 + C3. Detalle de invernadero (variables por sector) y Control de actuadores
Item {
    id: root
    readonly property var gh: PrototypeState.getGreenhouse(PrototypeState.selectedGreenhouseId)
    readonly property bool hasManualPerm: PrototypeState.canControlManually(gh.id)
    readonly property bool panel: PrototypeState.isPanel
    readonly property string ghStatus: PrototypeState.greenhouseStatus(gh.id)
    readonly property string alarmSummary: PrototypeState.greenhouseAlarmSummary(gh.id)

    function confirmActuatorToggle(title, body, field, isDanger) {
        if (!hasManualPerm) return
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
        if (!hasManualPerm) return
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

    // Mosaico de actuador (C3). Sin permiso se muestra deshabilitado, con candado y el motivo (Q-07)
    component ActuatorTile: Rectangle {
        id: tile
        property string iconName: ""
        property string title: ""
        property string stateText: ""
        property bool active: false
        property bool fault: false
        property bool allowed: root.hasManualPerm
        signal activated()

        radius: Theme.radiusCard
        color: !allowed ? Theme.disabledBg : (fault ? Theme.bgSurface : (active ? Theme.bgDark : Theme.bgSurface))
        border.color: !allowed ? Theme.borderDefault : (fault ? Theme.highBorder : Theme.borderStrong)
        border.width: fault ? 2.5 : 2
        implicitHeight: Theme.touchCriticalHeight

        readonly property color fg: !allowed ? Theme.disabledText : (fault ? Theme.highMain : (active ? "#FFFFFF" : Theme.textPrimary))
        readonly property color fg2: !allowed ? Theme.disabledText : (fault ? Theme.highMain : (active ? "#D1D5DB" : Theme.textSecondary))

        MouseArea {
            anchors.fill: parent
            enabled: tile.allowed
            cursorShape: tile.allowed ? Qt.PointingHandCursor : Qt.ForbiddenCursor
            onClicked: tile.activated()
        }

        AppIcon {
            visible: !tile.allowed
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 8
            name: "lock"; iconColor: Theme.disabledText
            implicitWidth: 18; implicitHeight: 18
        }

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width - 16
            spacing: 4
            AppIcon { Layout.alignment: Qt.AlignHCenter; name: tile.iconName; iconColor: tile.fg; implicitWidth: 30; implicitHeight: 30 }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: tile.title
                font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: tile.fg
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: tile.stateText
                font.family: Theme.fontFamily; font.pixelSize: 14; color: tile.fg2
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Cabecera: volver + nombre + cultivo + selector de modo destacado (CAM-04)
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                width: Theme.touchMinHeight; height: Theme.touchMinHeight; radius: 10
                color: Theme.bgSurface; border.color: Theme.borderStrong
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: PrototypeState.currentRoute = "overview" }
                AppIcon { anchors.centerIn: parent; name: "back"; iconColor: Theme.textPrimary; implicitWidth: 24; implicitHeight: 24 }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                RowLayout {
                    spacing: 10
                    Text {
                        text: gh.name + " · " + gh.crop
                        font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: Theme.textPrimary
                    }
                    Button {
                        visible: PrototypeState.canChangeCrop()
                        text: "Cambiar cultivo"
                        implicitHeight: root.panel ? 40 : 32
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        onClicked: PrototypeState.requestChangeCrop(gh)
                        background: Rectangle {
                            radius: 16
                            color: parent.pressed ? "#E5E7EB" : Theme.bgSurface
                            border.color: Theme.borderStrong
                            border.width: 1.5
                        }
                        contentItem: Text {
                            text: parent.text; font: parent.font; color: Theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                            leftPadding: 12; rightPadding: 12
                        }
                    }
                }
                RowLayout {
                    spacing: 8
                    StatusPill { compact: true; status: root.ghStatus; customText: PrototypeState.greenhouseStatusLabel(gh.id) }
                    Text {
                        Layout.fillWidth: true
                        visible: root.alarmSummary !== ""
                        text: root.alarmSummary
                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                        color: root.ghStatus === "ALARMA" ? Theme.criticalMain : (root.ghStatus === "ALTA" ? Theme.highMain : Theme.textPrimary)
                        elide: Text.ElideRight
                    }
                }
            }

            // Botón destacado de modo Automático / Manual (CAM-04, RF-08)
            Rectangle {
                height: Theme.touchMinHeight
                implicitWidth: modeRow.implicitWidth + 28
                radius: Theme.touchMinHeight / 2
                color: !root.hasManualPerm ? Theme.disabledBg : (gh.mode === "Manual" ? Theme.manualBg : Theme.bgSurface)
                border.color: gh.mode === "Manual" ? Theme.manualBorder : (root.hasManualPerm ? Theme.borderStrong : Theme.borderDefault)
                border.width: 2

                MouseArea {
                    anchors.fill: parent
                    enabled: root.hasManualPerm
                    cursorShape: root.hasManualPerm ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                    onClicked: root.confirmModeSwitch()
                }

                RowLayout {
                    id: modeRow
                    anchors.centerIn: parent
                    spacing: 8
                    AppIcon {
                        name: root.hasManualPerm ? (gh.mode === "Manual" ? "hand" : "auto") : "lock"
                        iconColor: gh.mode === "Manual" ? Theme.manualMain : Theme.textPrimary
                        implicitWidth: 20; implicitHeight: 20
                    }
                    ColumnLayout {
                        spacing: -2
                        Text {
                            text: "Modo " + gh.mode
                            font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                            color: gh.mode === "Manual" ? Theme.manualMain : Theme.textPrimary
                        }
                        Text {
                            text: root.hasManualPerm ? "Pulsar para cambiar" : "Solo operaria o instalador"
                            font.family: Theme.fontFamily; font.pixelSize: 13
                            color: Theme.textSecondary
                        }
                    }
                }
            }
        }

        // Aviso de confusión de modos tras la acción de emergencia del agricultor (RF-20, T8 d13)
        Rectangle {
            visible: gh.mode === "Manual" && !root.hasManualPerm
            Layout.fillWidth: true
            implicitHeight: manualTxt.implicitHeight + 16
            radius: 8
            color: Theme.manualBg
            border.color: Theme.manualBorder
            Text {
                id: manualTxt
                anchors.fill: parent; anchors.margins: 8
                text: "Invernadero en Manual tras la acción de emergencia. Ya se ha avisado a la operaria: ella lo devolverá a Automático cuando pase el riesgo."
                font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.manualMain
                wrapMode: Text.WordWrap
            }
        }

        // Contenido en dos columnas: izquierda sensores/sectores + propuesta separada; derecha actuadores
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Columna izquierda: Variables ambientales + Humedad por sector + Acción separada "Proponer ajuste" (CAM-05)
            // Q-01: ancho fijo (sin fillWidth) para que la cuadrícula de actuadores reciba el espacio restante
            ColumnLayout {
                Layout.preferredWidth: root.panel ? 330 : 440
                Layout.fillWidth: false
                Layout.fillHeight: true
                spacing: 12

                // Variables ambientales (T.ª, HR y Radiación añadida en CAM-03, también en el panel)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: Theme.radiusCard
                    color: Theme.bgSurface
                    border.color: Theme.borderStrong; border.width: 1.5

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12; anchors.rightMargin: 12
                        spacing: 12

                        RowLayout {
                            spacing: 4
                            AppIcon { name: "thermometer"; iconColor: Theme.textPrimary; implicitWidth: 20; implicitHeight: 20 }
                            Text { text: gh.temp.toFixed(1).replace(".", ",") + " °C"; font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary }
                        }
                        RowLayout {
                            spacing: 4
                            AppIcon { name: "droplet"; iconColor: Theme.textPrimary; implicitWidth: 20; implicitHeight: 20 }
                            Text { text: gh.humidity + " %"; font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary }
                        }
                        Item { Layout.fillWidth: true }
                        RowLayout {
                            spacing: 4
                            AppIcon { name: "sun"; iconColor: Theme.textSecondary; implicitWidth: 18; implicitHeight: 18 }
                            Text { text: gh.radiation + " W/m²"; font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: Theme.textSecondary }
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
                            font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary
                        }

                        Repeater {
                            model: gh.sectors
                            delegate: RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Text {
                                    Layout.preferredWidth: 74
                                    text: modelData.name
                                    font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary
                                }

                                // Barra de humedad o estado "Sin datos" en rojo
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
                                        color: "#6B7280"
                                    }
                                }

                                Text {
                                    Layout.preferredWidth: 82
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.sensorOk ? (modelData.soilMoisture + " %") : "Sin datos"
                                    font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                                    color: modelData.sensorOk ? Theme.textPrimary : Theme.criticalMain
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // Cambio tras evaluación CAM-05: "Proponer ajuste" separado del bloque de actuadores físicos
                // Q-07: solo el agricultor crea propuestas
                Rectangle {
                    visible: PrototypeState.canCreateProposal()
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchCriticalHeight + 6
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
                            Layout.fillWidth: true
                            spacing: 0
                            Text { text: "Proponer ajuste a la operaria"; font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.infoMain }
                            Text { Layout.fillWidth: true; text: "No modifica actuadores · queda registrado"; font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary; elide: Text.ElideRight }
                        }
                    }
                }

                Button {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.touchMinHeight
                    text: "Ver tendencias (últimas 24 h) →"
                    font.family: Theme.fontFamily; font.pixelSize: 14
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
                        text: "ACTUADORES"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary
                    }
                    Item { Layout.fillWidth: true }
                    RowLayout {
                        visible: !hasManualPerm
                        spacing: 4
                        AppIcon { name: "lock"; iconColor: Theme.manualMain; implicitWidth: 14; implicitHeight: 14 }
                        Text {
                            text: root.panel ? "Solo consulta (operaria o instalador)" : "Solo consulta: el control manual es de la operaria o el instalador"
                            font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.manualMain
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 3
                    rowSpacing: Theme.touchGap
                    columnSpacing: Theme.touchGap

                    ActuatorTile {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        iconName: "flame"; title: "Calefacción"
                        active: gh.actuators.heatingOn
                        stateText: gh.actuators.heatingOn ? "Encendida" : "Apagada"
                        onActivated: root.confirmActuatorToggle(
                            gh.actuators.heatingOn ? "Apagar calefacción" : "Encender calefacción",
                            "Vas a " + (gh.actuators.heatingOn ? "apagar" : "encender") + " la calefacción de " + gh.name + ".",
                            "heatingOn", true)
                    }

                    ActuatorTile {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        iconName: "window"; title: "Ventanas"
                        active: gh.actuators.windowsPct > 0
                        stateText: gh.actuators.windowsPct > 0 ? ("Abiertas " + gh.actuators.windowsPct + " %") : "Cerradas"
                        onActivated: root.confirmActuatorToggle(
                            gh.actuators.windowsPct > 0 ? "Cerrar ventanas cenitales" : "Abrir ventanas cenitales (30 %)",
                            "Se ajustará la apertura de las ventanas cenitales de " + gh.name + ".",
                            "windowsPct", true)
                    }

                    ActuatorTile {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        iconName: "grid"; title: "Mallas"
                        active: gh.actuators.shadesDeployed
                        stateText: gh.actuators.shadesDeployed ? "Desplegadas" : "Recogidas"
                        onActivated: root.confirmActuatorToggle(
                            gh.actuators.shadesDeployed ? "Recoger mallas" : "Desplegar mallas",
                            "Se cambiará el estado de las mallas de sombreo en " + gh.name + ".",
                            "shadesDeployed", false)
                    }

                    ActuatorTile {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        iconName: "droplet"; title: "Riego A"
                        active: gh.actuators.irrigationA
                        stateText: gh.actuators.irrigationA ? "Regando" : "Parado"
                        onActivated: root.confirmActuatorToggle(
                            gh.actuators.irrigationA ? "Detener riego Sector A" : "Iniciar riego manual Sector A",
                            "Se abrirá o cerrará la electroválvula de riego del Sector A en " + gh.name + ".",
                            "irrigationA", false)
                    }

                    ActuatorTile {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        iconName: "droplet"; title: "Riego B"
                        active: gh.actuators.irrigationB
                        stateText: gh.actuators.irrigationB ? "Regando" : "Parado"
                        onActivated: root.confirmActuatorToggle(
                            gh.actuators.irrigationB ? "Detener riego Sector B" : "Iniciar riego manual Sector B",
                            "Se abrirá o cerrará la electroválvula de riego del Sector B en " + gh.name + ".",
                            "irrigationB", false)
                    }

                    // Bomba: en avería abre el diagnóstico C12 (operaria e instalador; CAM-05). No es un mando.
                    ActuatorTile {
                        id: pumpTile
                        Layout.fillWidth: true; Layout.fillHeight: true
                        readonly property bool isFault: gh.actuators.pumpStatus === "Avería"
                        allowed: true
                        fault: isFault
                        iconName: "pump"
                        title: isFault ? "Bomba 2" : "Bomba"
                        stateText: isFault
                                   ? (PrototypeState.canAccessInfrastructure() ? "AVERÍA · pulsa para diagnóstico" : "AVERÍA · avisa a la operaria")
                                   : "Funcionamiento normal"
                        onActivated: {
                            if (isFault && PrototypeState.canAccessInfrastructure()) {
                                PrototypeState.selectedComponentId = "B2"
                                PrototypeState.currentRoute = "infrastructure"
                            } else {
                                PrototypeState.showToast("Estado de bomba: " + gh.actuators.pumpStatus)
                            }
                        }
                    }
                }
            }
        }
    }
}
