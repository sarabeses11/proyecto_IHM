import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C9 + C10. Programación de riego y clima + Umbrales de alarma (edición en PC, solo consulta en Panel)
// Cambios tras evaluación CAM-09 y CAM-10: selector de invernadero, pausar/borrar, histéresis y restaurar por defecto
// Q-12: se edita una copia (borrador) que solo se aplica al confirmar en CM; rangos válidos visibles; Guardar solo con cambios
// Q-10: restaurar, pausar/reanudar e inhibir pasan por CM y quedan en el histórico
Item {
    id: root
    property int selectedGh: 3
    readonly property bool panel: PrototypeState.isPanel

    // ---------- C9: valores guardados y borrador ----------
    property var schedSaved: ({ minNightTemp: 12, maxDayTemp: 28, irrDurationMin: 25 })
    property var schedDraft: ({ minNightTemp: 12, maxDayTemp: 28, irrDurationMin: 25 })
    readonly property var schedRanges: ({
        minNightTemp: { min: 5, max: 18, step: 1, unit: "°C" },
        maxDayTemp: { min: 20, max: 35, step: 1, unit: "°C" },
        irrDurationMin: { min: 5, max: 60, step: 5, unit: "min" }
    })
    readonly property int maxHumidity: 85
    readonly property int targetSoilMoisture: 35
    property bool turnPaused: false
    readonly property bool schedDirty: JSON.stringify(schedSaved) !== JSON.stringify(schedDraft)

    readonly property bool editableSchedule: PrototypeState.canEditSchedule()
    readonly property bool editableThresholds: PrototypeState.canEditThresholds()

    // ---------- C10: borrador de umbrales (los aplicados viven en PrototypeState) ----------
    readonly property var thresholdKeys: ["frostTempThreshold", "preAlertExtTemp", "preAlertIntTemp", "highTempThreshold",
                                          "hysteresisDeg", "hysteresisMin", "escalationNotifyMin", "escalationAutoHeatMin"]
    property var thrDraft: currentThresholds()
    readonly property bool thrDirty: JSON.stringify(thrDraft) !== JSON.stringify(currentThresholds())

    function currentThresholds() {
        var o = {}
        for (var i = 0; i < thresholdKeys.length; i++) o[thresholdKeys[i]] = PrototypeState[thresholdKeys[i]]
        return o
    }

    // Rango efectivo de un umbral teniendo en cuenta las relaciones entre ellos
    function thrMin(key) {
        var r = PrototypeState.thresholdRanges[key].min
        if (key === "preAlertIntTemp") r = Math.max(r, thrDraft.frostTempThreshold + 1)
        if (key === "escalationAutoHeatMin") r = Math.max(r, thrDraft.escalationNotifyMin + 1)
        return r
    }
    function thrMax(key) {
        var r = PrototypeState.thresholdRanges[key].max
        if (key === "frostTempThreshold") r = Math.min(r, thrDraft.preAlertIntTemp - 1) // helada siempre < prealerta
        if (key === "escalationNotifyMin") r = Math.min(r, thrDraft.escalationAutoHeatMin - 1)
        return r
    }
    function setThr(key, value) {
        var d = Object.assign({}, thrDraft)
        d[key] = Math.round(value * 10) / 10
        thrDraft = d
    }
    function setSched(key, value) {
        var d = Object.assign({}, schedDraft)
        d[key] = value
        schedDraft = d
    }
    function fmtNum(v) { return (Math.round(v * 10) / 10).toString().replace(".", ",") }

    onVisibleChanged: if (visible && !thrDirty) thrDraft = currentThresholds()

    // Control numérico con − / +, límites y rango visible (T6 d56, H5)
    component Stepper: Rectangle {
        id: st
        property string label: ""
        property real value: 0
        property real minValue: 0
        property real maxValue: 100
        property real step: 1
        property string unit: ""
        property bool editable: false
        property bool changed: false
        property string prefix: ""
        signal requestValue(real v)

        Layout.fillWidth: true
        implicitHeight: root.panel ? 48 : 46
        radius: 8
        color: changed ? Theme.infoBg : "#FAFAFB"
        border.color: changed ? Theme.infoBorder : Theme.borderDefault

        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 8
            spacing: 6
            ColumnLayout {
                Layout.fillWidth: true
                spacing: -1
                Text { Layout.fillWidth: true; text: st.label; font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.textPrimary; elide: Text.ElideRight }
                Text {
                    visible: st.editable
                    text: "Rango " + root.fmtNum(st.minValue) + "–" + root.fmtNum(st.maxValue) + " " + st.unit
                    font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textMuted
                }
            }
            Button {
                visible: st.editable
                enabled: st.value - st.step >= st.minValue - 0.001
                text: "−"; font.pixelSize: 16; font.bold: true
                implicitWidth: 36; implicitHeight: 34
                onClicked: st.requestValue(st.value - st.step)
            }
            Text {
                text: st.prefix + root.fmtNum(st.value) + " " + st.unit
                font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary
                Layout.preferredWidth: 66; horizontalAlignment: Text.AlignHCenter
            }
            Button {
                visible: st.editable
                enabled: st.value + st.step <= st.maxValue + 0.001
                text: "+"; font.pixelSize: 16; font.bold: true
                implicitWidth: 36; implicitHeight: 34
                onClicked: st.requestValue(st.value + st.step)
            }
        }
    }

    component ThrStepper: Stepper {
        property string key: ""
        label: ""
        value: root.thrDraft[key]
        minValue: root.thrMin(key)
        maxValue: root.thrMax(key)
        step: PrototypeState.thresholdRanges[key].step
        unit: PrototypeState.thresholdRanges[key].unit
        editable: root.editableThresholds
        changed: root.thrDraft[key] !== PrototypeState[key]
        onRequestValue: function(v) { root.setThr(key, v) }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        // ==================== C9. PROGRAMACIÓN DE RIEGO Y CLIMA ====================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            // Contenido desplazable: en el panel (1024x600) no cabe entero en vertical
            Flickable {
                id: c9Flick
                anchors.fill: parent
                anchors.margins: 16
                clip: true
                contentHeight: c9Col.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: c9Col
                width: c9Flick.width - 12
                spacing: 12

                // Cabecera con selector de invernadero (CAM-09)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "Programación"
                        font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary
                    }
                    Text {
                        visible: root.schedDirty
                        text: "Sin guardar"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.manualMain
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        visible: root.editableSchedule
                        text: "+ Nueva franja"
                        implicitHeight: 36
                        onClicked: PrototypeState.showToast("Formulario de nueva franja de riego/clima abierto")
                        background: Rectangle { radius: 18; color: Theme.bgDark }
                        contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 8
                    Repeater {
                        model: PrototypeState.greenhouses
                        delegate: Rectangle {
                            height: Theme.controlHeight; width: gSel.implicitWidth + 24; radius: height / 2
                            color: root.selectedGh === modelData.id ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectedGh = modelData.id }
                            Text { id: gSel; anchors.centerIn: parent; text: "Inv. " + modelData.id + " (" + modelData.crop + ")"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: root.selectedGh === modelData.id ? "#FFF" : Theme.textPrimary }
                        }
                    }
                }

                // Aviso de solo consulta
                Rectangle {
                    visible: !root.editableSchedule
                    Layout.fillWidth: true
                    implicitHeight: roTxt.implicitHeight + 14
                    radius: 8
                    color: Theme.infoBg
                    border.color: Theme.infoBorder
                    Text {
                        id: roTxt
                        anchors.fill: parent; anchors.margins: 7
                        text: root.panel
                              ? "Solo consulta en el panel táctil · la edición se hace en el PC de oficina"
                              : "Solo consulta en tu rol actual (la programación la edita la operaria de planta)"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.infoMain
                        wrapMode: Text.WordWrap
                    }
                }

                // Línea de tiempo 00:00 - 24:00
                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.preferredWidth: 120 }
                    Repeater {
                        model: ["00:00", "06:00", "12:00", "18:00", "24:00"]
                        delegate: Text { Layout.fillWidth: true; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textMuted }
                    }
                }

                // Franjas; la franja seleccionada (Riego sector A · 13:00) se marca y es la única que se pausa
                Repeater {
                    model: [
                        { label: "Riego sector A", blocks: [ { s: 0.32, w: 0.04, c: "#4B5563", sel: false }, { s: 0.54, w: 0.03, c: "#4B5563", sel: true }, { s: 0.75, w: 0.04, c: "#4B5563", sel: false } ] },
                        { label: "Riego sector B", blocks: [ { s: 0.36, w: 0.04, c: "#4B5563", sel: false }, { s: 0.78, w: 0.04, c: "#4B5563", sel: false } ] },
                        { label: "Calefacción", blocks: [ { s: 0.0, w: 0.28, c: "#CBD5E1", sel: false }, { s: 0.84, w: 0.16, c: "#CBD5E1", sel: false } ] },
                        { label: "Ventilación", blocks: [ { s: 0.42, w: 0.28, c: "#94A3B8", sel: false } ] }
                    ]
                    delegate: RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Text { Layout.preferredWidth: 110; text: modelData.label; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary }
                        Rectangle {
                            Layout.fillWidth: true; height: 30; radius: 6
                            color: "#FAFAFB"; border.color: Theme.borderDefault
                            Repeater {
                                model: modelData.blocks
                                delegate: Rectangle {
                                    x: parent.width * modelData.s
                                    width: Math.max(10, parent.width * modelData.w)
                                    y: 3; height: parent.height - 6; radius: 4
                                    color: modelData.c
                                    opacity: modelData.sel && root.turnPaused ? 0.3 : 1.0
                                    border.color: modelData.sel ? Theme.infoMain : "transparent"
                                    border.width: modelData.sel ? 3 : 0
                                }
                            }
                        }
                    }
                }

                // Consignas de clima (con rangos) y acceso directo a cambiar cultivo
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text {
                        Layout.fillWidth: true
                        text: "Consignas de clima · Invernadero " + root.selectedGh + " (" + PrototypeState.getGreenhouse(root.selectedGh).crop + ")"
                        font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                        elide: Text.ElideRight
                    }
                    Button {
                        visible: PrototypeState.canChangeCrop()
                        text: "Cambiar cultivo"
                        implicitHeight: 32
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true
                        onClicked: PrototypeState.requestChangeCrop(PrototypeState.getGreenhouse(root.selectedGh))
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
                    Layout.fillWidth: true
                    spacing: 10
                    Stepper {
                        label: "T.ª mín. noche"
                        value: root.schedDraft.minNightTemp
                        minValue: root.schedRanges.minNightTemp.min
                        maxValue: Math.min(root.schedRanges.minNightTemp.max, root.schedDraft.maxDayTemp - 4)
                        step: 1; unit: "°C"
                        editable: root.editableSchedule
                        changed: root.schedDraft.minNightTemp !== root.schedSaved.minNightTemp
                        onRequestValue: function(v) { root.setSched("minNightTemp", v) }
                    }
                    Stepper {
                        label: "T.ª máx. día"
                        value: root.schedDraft.maxDayTemp
                        minValue: Math.max(root.schedRanges.maxDayTemp.min, root.schedDraft.minNightTemp + 4)
                        maxValue: root.schedRanges.maxDayTemp.max
                        step: 1; unit: "°C"
                        editable: root.editableSchedule
                        changed: root.schedDraft.maxDayTemp !== root.schedSaved.maxDayTemp
                        onRequestValue: function(v) { root.setSched("maxDayTemp", v) }
                    }
                }
                Text { text: "HR máx.: " + root.maxHumidity + " % · Humedad objetivo del suelo: " + root.targetSoilMoisture + " %"; font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.textSecondary }

                // Editor del turno seleccionado con Pausar / Borrar (CAM-09)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: turnCol.implicitHeight + 20
                    radius: 10
                    color: "#FAFAFB"
                    border.color: Theme.infoBorder
                    border.width: 1.5

                    ColumnLayout {
                        id: turnCol
                        anchors.fill: parent; anchors.margins: 10; spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                Layout.fillWidth: true
                                text: "Turno seleccionado: Riego sector A · 13:00" + (root.turnPaused ? " (PAUSADO)" : " (Activo · L-D)")
                                font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: root.turnPaused ? Theme.manualMain : Theme.textPrimary
                                wrapMode: Text.WordWrap
                            }
                            Button {
                                visible: root.editableSchedule
                                text: root.turnPaused ? "Reanudar turno" : "Pausar turno"
                                implicitHeight: 36
                                onClicked: {
                                    var pausing = !root.turnPaused
                                    PrototypeState.requestConfirm(
                                        pausing ? "Pausar turno de riego" : "Reanudar turno de riego",
                                        (pausing ? "Se pausará" : "Se reanudará") + " solo el turno Riego sector A · 13:00 del Invernadero " + root.selectedGh + ". El resto de franjas no cambian.",
                                        pausing ? "Mientras esté pausado, el sector A no se regará a las 13:00." : "",
                                        pausing ? "Pausar turno" : "Reanudar turno",
                                        false,
                                        function() {
                                            root.turnPaused = pausing
                                            PrototypeState.appendEvent("Configuración", "Inv. " + root.selectedGh, "Turno de riego Sector A 13:00 " + (pausing ? "pausado" : "reanudado"))
                                            PrototypeState.showToast("Turno " + (pausing ? "pausado" : "reanudado") + " y registrado en el histórico")
                                        }
                                    )
                                }
                            }
                            Button {
                                visible: root.editableSchedule
                                text: "Borrar turno"
                                implicitHeight: 36
                                onClicked: {
                                    PrototypeState.requestConfirm(
                                        "Borrar turno de riego",
                                        "Se eliminará el turno Riego sector A · 13:00 del Invernadero " + root.selectedGh + ".",
                                        "", "Borrar turno", true,
                                        function() { PrototypeState.appendEvent("Configuración", "Inv. " + root.selectedGh, "Turno de riego 13:00 borrado"); PrototypeState.showToast("Turno borrado y registrado"); }
                                    )
                                }
                            }
                        }
                        Stepper {
                            label: "Duración del turno"
                            value: root.schedDraft.irrDurationMin
                            minValue: root.schedRanges.irrDurationMin.min
                            maxValue: root.schedRanges.irrDurationMin.max
                            step: 5; unit: "min"
                            editable: root.editableSchedule
                            changed: root.schedDraft.irrDurationMin !== root.schedSaved.irrDurationMin
                            onRequestValue: function(v) { root.setSched("irrDurationMin", v) }
                        }
                    }
                }

                RowLayout {
                    visible: root.editableSchedule
                    Layout.fillWidth: true
                    spacing: 12
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "Descartar cambios"
                        enabled: root.schedDirty
                        implicitHeight: 40
                        onClicked: root.schedDraft = Object.assign({}, root.schedSaved)
                    }
                    Button {
                        id: saveSchedBtn
                        text: "Guardar programación"
                        enabled: root.schedDirty
                        implicitHeight: 40
                        onClicked: {
                            PrototypeState.requestConfirm(
                                "Guardar programación de riego y clima",
                                "Invernadero " + root.selectedGh + ": duración del turno " + root.schedDraft.irrDurationMin + " min, consignas " + root.schedDraft.minNightTemp + "–" + root.schedDraft.maxDayTemp + " °C.",
                                "", "Guardar programación", false,
                                function() {
                                    root.schedSaved = Object.assign({}, root.schedDraft)
                                    PrototypeState.appendEvent("Configuración", "Inv. " + root.selectedGh, "Programación de riego y clima actualizada")
                                    PrototypeState.showToast("Programación guardada y registrada en el histórico")
                                }
                            )
                        }
                        background: Rectangle { radius: 8; color: saveSchedBtn.enabled ? Theme.bgDark : "#9CA3AF" }
                        contentItem: Text { text: saveSchedBtn.text; color: "#FFF"; font.bold: true; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                    }
                }
            }
            }
        }

        // ==================== C10. UMBRALES DE ALARMA ====================
        // Q-07: el agricultor no tiene acceso a C10 (matriz de permisos Tarea 3)
        Rectangle {
            visible: PrototypeState.canViewThresholds()
            Layout.preferredWidth: root.panel ? 360 : 440
            Layout.fillWidth: false
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Umbrales de alarma"; font.family: Theme.fontFamily; font.pixelSize: 19; font.bold: true; color: Theme.textPrimary }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: root.thrDirty
                        text: "Sin guardar · aún no se aplican"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.manualMain
                    }
                    Text {
                        visible: !root.editableThresholds
                        text: "Solo consulta"
                        font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.infoMain
                    }
                }

                Flickable {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentHeight: thrCol.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    ColumnLayout {
                        id: thrCol
                        width: parent.width - 10
                        spacing: 6

                        Text { text: "▲ Riesgo de helada (AL-01 · Crítica)"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.criticalMain }
                        ThrStepper { key: "frostTempThreshold"; label: "T.ª interior menor que" }
                        ThrStepper { key: "hysteresisDeg"; label: "Cierre: superar el umbral en"; prefix: "+" }
                        ThrStepper { key: "hysteresisMin"; label: "…durante al menos" }

                        Text { text: "● Prealerta de frío (AL-02) y T.ª alta (AL-08)"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.warningMain; Layout.topMargin: 4 }
                        ThrStepper { key: "preAlertExtTemp"; label: "T.ª exterior menor que" }
                        ThrStepper { key: "preAlertIntTemp"; label: "T.ª interior menor que" }
                        ThrStepper { key: "highTempThreshold"; label: "T.ª interior mayor que" }

                        Text { text: "Si nadie responde a una alarma crítica"; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary; Layout.topMargin: 4 }
                        ThrStepper { key: "escalationNotifyMin"; label: "Re-avisar a más usuarios tras" }
                        ThrStepper { key: "escalationAutoHeatMin"; label: "Protección antihelada automática tras" }
                    }
                }

                // Restaurar valores de fábrica (solo Instalador) — con confirmación y registro (Q-10)
                Button {
                    visible: root.editableThresholds && PrototypeState.canDiagnoseAndInhibit()
                    Layout.fillWidth: true
                    implicitHeight: 40
                    text: "Restaurar valores por defecto (Instalador)"
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Restaurar umbrales de fábrica",
                            "Helada < 8 °C (cierre +1 °C durante 5 min), prealerta ext. < 3 °C e int. < 10 °C, alta > 32 °C, re-aviso a los 5 min y protección automática a los 10 min.",
                            "Se perderán los umbrales actuales y se aplicarán en la siguiente lectura del simulador.",
                            "Restaurar y aplicar",
                            true,
                            function() {
                                PrototypeState.applyThresholds(PrototypeState.thresholdDefaults)
                                root.thrDraft = root.currentThresholds()
                                PrototypeState.appendEvent("Configuración", "Todos", "Umbrales de alarma restaurados a valores de fábrica")
                                PrototypeState.showToast("Umbrales restaurados a valores de fábrica y registrados")
                            }
                        )
                    }
                }

                RowLayout {
                    visible: root.editableThresholds
                    Layout.fillWidth: true
                    spacing: 10
                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 44
                        text: "Descartar cambios"
                        enabled: root.thrDirty
                        onClicked: root.thrDraft = root.currentThresholds()
                    }
                    Button {
                        id: saveThrBtn
                        Layout.fillWidth: true
                        implicitHeight: 44
                        enabled: root.thrDirty
                        text: "Guardar umbrales"
                        font.pixelSize: 15; font.bold: true
                        onClicked: {
                            var d = root.thrDraft
                            PrototypeState.requestConfirm(
                                "Confirmar cambio de umbrales de alarma",
                                "Helada crítica < " + d.frostTempThreshold + " °C (cierre +" + root.fmtNum(d.hysteresisDeg) + " °C durante " + d.hysteresisMin + " min), prealerta ext. < " + d.preAlertExtTemp + " °C e int. < " + d.preAlertIntTemp + " °C, alta > " + d.highTempThreshold + " °C. Re-aviso a los " + d.escalationNotifyMin + " min y protección automática a los " + d.escalationAutoHeatMin + " min.",
                                "Se aplicará en la siguiente lectura del simulador.",
                                "Guardar umbrales",
                                false,
                                function() {
                                    PrototypeState.applyThresholds(d)
                                    root.thrDraft = root.currentThresholds()
                                    PrototypeState.appendEvent("Configuración", "Todos", "Umbrales actualizados (helada < " + d.frostTempThreshold + " °C)")
                                    PrototypeState.showToast("Umbrales guardados, aplicados y registrados")
                                }
                            )
                        }
                        background: Rectangle { radius: Theme.radiusButton; color: saveThrBtn.enabled ? Theme.bgDark : "#9CA3AF" }
                        contentItem: Text { text: saveThrBtn.text; font: saveThrBtn.font; color: "#FFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                }
            }
        }
    }
}
