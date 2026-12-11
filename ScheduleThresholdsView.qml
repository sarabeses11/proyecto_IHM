import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C9 + C10. Programación de riego y clima + Umbrales de alarma (edición en PC, solo consulta en Panel)
// Incorpora cambios tras evaluación CAM-09 y CAM-10: selector de invernadero, pausar/borrar, histéresis y restaurar por defecto
Item {
    id: root
    property int selectedGh: 3
    property int minNightTemp: 12
    property int maxDayTemp: 28
    property int maxHumidity: 85
    property int irrDurationMin: 25
    property int targetSoilMoisture: 35
    property bool schedulePaused: false
    property bool hasUnsavedThresholds: false

    readonly property bool editableSchedule: PrototypeState.canEditSchedule()
    readonly property bool editableThresholds: PrototypeState.canEditThresholds()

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

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                // Cabecera con selector de invernadero (añadido tras evaluación CAM-09)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text {
                        text: "Programación"
                        font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true; color: Theme.textPrimary
                    }
                    Repeater {
                        model: [ { id: 1, label: "Inv. 1 (Tomate)" }, { id: 2, label: "Inv. 2 (Tomate)" }, { id: 3, label: "Inv. 3 (Pimiento)" } ]
                        delegate: Rectangle {
                            height: 32; width: gSel.implicitWidth + 20; radius: 16
                            color: root.selectedGh === modelData.id ? Theme.bgDark : Theme.bgSurface
                            border.color: Theme.borderStrong
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectedGh = modelData.id }
                            Text { id: gSel; anchors.centerIn: parent; text: modelData.label; font.pixelSize: 12; font.bold: true; color: root.selectedGh === modelData.id ? "#FFF" : Theme.textPrimary }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        visible: root.editableSchedule
                        text: "+ Nueva"
                        onClicked: PrototypeState.showToast("Formulario de nueva franja de riego/clima abierto")
                        background: Rectangle { radius: 18; color: Theme.bgDark }
                        contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                    }
                }

                // Aviso de solo consulta en Panel táctil (adaptación Tarea 3)
                Rectangle {
                    visible: !root.editableSchedule
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: 8
                    color: Theme.infoBg
                    border.color: Theme.infoBorder
                    Text {
                        anchors.centerIn: parent
                        text: PrototypeState.isPanel
                              ? "Modo solo consulta en panel táctil · la edición se realiza en el PC de oficina"
                              : "Solo consulta en tu rol actual (solo Operaria de planta edita programación)"
                        font.pixelSize: 12; font.bold: true; color: Theme.infoMain
                    }
                }

                // Línea de tiempo 00:00 - 24:00
                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.preferredWidth: 120 }
                    Repeater {
                        model: ["00:00", "06:00", "12:00", "18:00", "24:00"]
                        delegate: Text { Layout.fillWidth: true; text: modelData; font.pixelSize: 11; color: Theme.textMuted }
                    }
                }

                Repeater {
                    model: [
                        { label: "Riego sector A", blocks: [ { s: 0.32, w: 0.04, c: "#4B5563" }, { s: 0.54, w: 0.03, c: "#4B5563" }, { s: 0.75, w: 0.04, c: "#4B5563" } ] },
                        { label: "Riego sector B", blocks: [ { s: 0.36, w: 0.04, c: "#4B5563" }, { s: 0.78, w: 0.04, c: "#4B5563" } ] },
                        { label: "Calefacción", blocks: [ { s: 0.0, w: 0.28, c: "#CBD5E1" }, { s: 0.84, w: 0.16, c: "#CBD5E1" } ] },
                        { label: "Ventilación", blocks: [ { s: 0.42, w: 0.28, c: "#94A3B8" } ] }
                    ]
                    delegate: RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Text { Layout.preferredWidth: 110; text: modelData.label; font.pixelSize: 13; font.bold: true; color: Theme.textPrimary }
                        Rectangle {
                            Layout.fillWidth: true; height: 28; radius: 6
                            color: "#FAFAFB"; border.color: Theme.borderDefault
                            opacity: root.schedulePaused ? 0.45 : 1.0
                            Repeater {
                                model: modelData.blocks
                                delegate: Rectangle {
                                    x: parent.width * modelData.s
                                    width: Math.max(8, parent.width * modelData.w)
                                    y: 4; height: parent.height - 8; radius: 4
                                    color: modelData.c
                                }
                            }
                        }
                    }
                }

                // Consignas de clima
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 82
                    radius: 10
                    color: "#FAFAFB"
                    border.color: Theme.borderDefault

                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 8
                        Text { text: "Consignas de clima · Invernadero " + root.selectedGh; font.pixelSize: 13; font.bold: true; color: Theme.textPrimary }
                        RowLayout {
                            Layout.fillWidth: true; spacing: 14
                            Text { text: "T.ª mín. noche: " + root.minNightTemp + " °C"; font.pixelSize: 13; color: Theme.textPrimary }
                            Button { visible: root.editableSchedule; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: root.minNightTemp-- }
                            Button { visible: root.editableSchedule; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: root.minNightTemp++ }

                            Text { text: "T.ª máx. día: " + root.maxDayTemp + " °C"; font.pixelSize: 13; color: Theme.textPrimary }
                            Button { visible: root.editableSchedule; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: root.maxDayTemp-- }
                            Button { visible: root.editableSchedule; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: root.maxDayTemp++ }

                            Text { text: "HR máx.: " + root.maxHumidity + " %"; font.pixelSize: 13; color: Theme.textPrimary }
                        }
                    }
                }

                // Editor de turno seleccionado con Pausar / Eliminar / Guardar (CAM-09)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 92
                    radius: 10
                    color: "#FAFAFB"
                    border.color: Theme.borderStrong

                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Turno seleccionado: Riego sector A · 13:00" + (root.schedulePaused ? " (PAUSADO)" : " (Activo · L-D)")
                                font.pixelSize: 13; font.bold: true; color: root.schedulePaused ? Theme.manualMain : Theme.textPrimary
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                visible: root.editableSchedule
                                text: root.schedulePaused ? "Reanudar" : "Pausar"
                                onClicked: root.schedulePaused = !root.schedulePaused
                            }
                            Button {
                                visible: root.editableSchedule
                                text: "Borrar"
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

                        RowLayout {
                            Layout.fillWidth: true; spacing: 12
                            Text { text: "Duración: " + root.irrDurationMin + " min"; font.pixelSize: 13 }
                            Button { visible: root.editableSchedule; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: if (root.irrDurationMin > 5) root.irrDurationMin -= 5 }
                            Button { visible: root.editableSchedule; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: root.irrDurationMin += 5 }

                            Text { text: "Humedad objetivo: " + root.targetSoilMoisture + " %"; font.pixelSize: 13 }
                            Item { Layout.fillWidth: true }

                            Button {
                                visible: root.editableSchedule
                                text: "Guardar"
                                onClicked: {
                                    PrototypeState.requestConfirm(
                                        "Guardar programación de riego y clima",
                                        "Se guardará la programación del Invernadero " + root.selectedGh + " (duración " + root.irrDurationMin + " min, consignas " + root.minNightTemp + "–" + root.maxDayTemp + " °C).",
                                        "", "Guardar cambios", false,
                                        function() {
                                            PrototypeState.appendEvent("Configuración", "Inv. " + root.selectedGh, "Programación de riego y clima actualizada")
                                            PrototypeState.showToast("Programación guardada y registrada en el histórico")
                                        }
                                    )
                                }
                                background: Rectangle { radius: 8; color: Theme.bgDark }
                                contentItem: Text { text: parent.text; color: "#FFF"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; leftPadding: 14; rightPadding: 14 }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ==================== C10. UMBRALES DE ALARMA ====================
        Rectangle {
            visible: !PrototypeState.isPanel || PrototypeState.currentUserRole !== "agricultor"
            Layout.preferredWidth: PrototypeState.isPanel ? 340 : 410
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: Theme.bgSurface
            border.color: Theme.borderStrong
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Umbrales de alarma"; font.family: Theme.fontFamily; font.pixelSize: 19; font.bold: true; color: Theme.textPrimary }
                    Item { Layout.fillWidth: true }
                    Text { visible: root.hasUnsavedThresholds; text: "Sin guardar"; font.pixelSize: 12; font.bold: true; color: Theme.manualMain }
                }

                // Riesgo de helada (AL-01)
                Text { text: "▲ Riesgo de helada (AL-01 · Crítica)"; font.pixelSize: 13; font.bold: true; color: Theme.criticalMain }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 46; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "T.ª interior menor que"; font.pixelSize: 13; Layout.fillWidth: true }
                        Button { visible: root.editableThresholds; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.frostTempThreshold--; root.hasUnsavedThresholds = true } }
                        Text { text: PrototypeState.frostTempThreshold + " °C"; font.pixelSize: 15; font.bold: true; Layout.preferredWidth: 44; horizontalAlignment: Text.AlignHCenter }
                        Button { visible: root.editableThresholds; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.frostTempThreshold++; root.hasUnsavedThresholds = true } }
                    }
                }

                // Histéresis añadida tras evaluación (CAM-10)
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 42; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "Histéresis de cierre (5 min)"; font.pixelSize: 12; color: Theme.textSecondary; Layout.fillWidth: true }
                        Button { visible: root.editableThresholds; text: "−"; implicitWidth: 28; implicitHeight: 26; onClicked: { if (PrototypeState.hysteresisDeg > 1) { PrototypeState.hysteresisDeg--; root.hasUnsavedThresholds = true } } }
                        Text { text: "+" + PrototypeState.hysteresisDeg + " °C"; font.pixelSize: 13; font.bold: true }
                        Button { visible: root.editableThresholds; text: "+"; implicitWidth: 28; implicitHeight: 26; onClicked: { PrototypeState.hysteresisDeg++; root.hasUnsavedThresholds = true } }
                    }
                }

                // Prealerta de frío (AL-02) y Temperatura alta (AL-08)
                Text { text: "● Prealerta de frío (AL-02) y T.ª alta (AL-08)"; font.pixelSize: 13; font.bold: true; color: Theme.warningMain }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 44; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "T.ª exterior menor que"; font.pixelSize: 13; Layout.fillWidth: true }
                        Button { visible: root.editableThresholds; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.preAlertExtTemp--; root.hasUnsavedThresholds = true } }
                        Text { text: PrototypeState.preAlertExtTemp + " °C"; font.pixelSize: 14; font.bold: true; Layout.preferredWidth: 44; horizontalAlignment: Text.AlignHCenter }
                        Button { visible: root.editableThresholds; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.preAlertExtTemp++; root.hasUnsavedThresholds = true } }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 44; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "T.ª interior alta mayor que"; font.pixelSize: 13; Layout.fillWidth: true }
                        Button { visible: root.editableThresholds; text: "−"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.highTempThreshold--; root.hasUnsavedThresholds = true } }
                        Text { text: PrototypeState.highTempThreshold + " °C"; font.pixelSize: 14; font.bold: true; Layout.preferredWidth: 44; horizontalAlignment: Text.AlignHCenter }
                        Button { visible: root.editableThresholds; text: "+"; implicitWidth: 30; implicitHeight: 28; onClicked: { PrototypeState.highTempThreshold++; root.hasUnsavedThresholds = true } }
                    }
                }

                // Escalado automático (RF-18, RF-19)
                Text { text: "Si nadie responde a alarma crítica"; font.pixelSize: 13; font.bold: true; color: Theme.textPrimary }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 44; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "Re-avisar a más usuarios"; font.pixelSize: 13; Layout.fillWidth: true }
                        Text { text: PrototypeState.escalationNotifyMin + " min"; font.pixelSize: 14; font.bold: true }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 44; radius: 8; color: "#FAFAFB"; border.color: Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10
                        Text { text: "Protección antihelada auto"; font.pixelSize: 13; Layout.fillWidth: true }
                        Text { text: PrototypeState.escalationAutoHeatMin + " min"; font.pixelSize: 14; font.bold: true }
                    }
                }

                Item { Layout.fillHeight: true }

                // Botón restaurar valores por defecto (solo Instalador - C10 Tarea 3 + CAM-10)
                Button {
                    visible: root.editableThresholds && PrototypeState.canDiagnoseAndInhibit()
                    Layout.fillWidth: true
                    text: "Restaurar valores por defecto (Instalador)"
                    onClicked: {
                        PrototypeState.frostTempThreshold = 8
                        PrototypeState.preAlertExtTemp = 3
                        PrototypeState.highTempThreshold = 32
                        PrototypeState.hysteresisDeg = 1
                        root.hasUnsavedThresholds = false
                        PrototypeState.showToast("Umbrales restaurados a valores de fábrica")
                    }
                }

                Button {
                    visible: root.editableThresholds
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    text: "Guardar umbrales"
                    font.pixelSize: 15; font.bold: true
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Confirmar cambio de umbrales de alarma",
                            "Helada crítica < " + PrototypeState.frostTempThreshold + " °C (histéresis +" + PrototypeState.hysteresisDeg + " °C), prealerta ext. < " + PrototypeState.preAlertExtTemp + " °C, alta > " + PrototypeState.highTempThreshold + " °C.",
                            "Se aplicará inmediatamente en la siguiente lectura del simulador.",
                            "Guardar umbrales",
                            false,
                            function() {
                                root.hasUnsavedThresholds = false
                                PrototypeState.appendEvent("Configuración", "Todos", "Umbrales actualizados (helada < " + PrototypeState.frostTempThreshold + " °C)")
                                PrototypeState.showToast("Umbrales guardados y aplicados")
                            }
                        )
                    }
                    background: Rectangle { radius: Theme.radiusButton; color: Theme.bgDark }
                    contentItem: Text { text: parent.text; font: parent.font; color: "#FFF"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }
        }
    }
}
