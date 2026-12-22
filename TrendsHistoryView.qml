import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C7 + C8. Tendencias climáticas (gráfica corregida CAM-07 y Q-09) e Histórico filtrable de alarmas y eventos (CAM-08, Q-16)
Item {
    id: root
    // El invernadero mostrado es siempre el seleccionado en el estado global: al llegar desde C2 de otro
    // invernadero la gráfica cambia con él (Q-09)
    readonly property int ghId: PrototypeState.selectedGreenhouseId
    property string variable: "T.ª interior" // T.ª interior, T.ª exterior, Humedad suelo, Riego
    property string sectorFilter: "Sector A"
    property string rangeFilter: "Últimas 24 h"
    property string eventTypeFilter: "Todos" // Todos, Alarma, Acción manual, Avería, Intervención, Propuesta, Configuración
    property string eventDateFilter: "Todas"  // Todas, Hoy, Ayer
    property int eventGhFilter: 0             // 0 = todos
    property string eventUserFilter: "Todos"

    readonly property bool panel: PrototypeState.isPanel
    readonly property bool restricted: !PrototypeState.canViewAllTrends()
    readonly property bool isTemp: variable.indexOf("T.ª") === 0

    // Repintado ante cualquier cambio que afecte a la gráfica (Q-09)
    onGhIdChanged: chartCanvas.requestPaint()
    onVariableChanged: chartCanvas.requestPaint()
    onSectorFilterChanged: chartCanvas.requestPaint()
    onRangeFilterChanged: chartCanvas.requestPaint()
    onVisibleChanged: if (visible) {
        if (restricted && ghId !== PrototypeState.agricultorGreenhouseId)
            PrototypeState.selectedGreenhouseId = PrototypeState.agricultorGreenhouseId
        chartCanvas.requestPaint()
    }
    Connections {
        target: PrototypeState
        function onFrostTempThresholdChanged() { chartCanvas.requestPaint() }
        function onGreenhousesChanged() { chartCanvas.requestPaint() }
        function onNowSecChanged() { if (root.visible && PrototypeState.nowSec % 30 === 0) chartCanvas.requestPaint() }
    }

    // ---- Datos de maqueta: puntos [horas respecto a ahora, valor] de las últimas 24 h ----
    readonly property var tempSeries: ({
        1: [[-24, 10.5], [-21, 15.5], [-18, 20.5], [-15, 22.4], [-12, 21.0], [-9, 16.8], [-6, 13.2], [-4, 11.4], [-2, 9.6], [-1, 8.6], [0, 7.8]],
        2: [[-24, 12.8], [-21, 16.8], [-18, 21.4], [-15, 22.8], [-12, 21.6], [-9, 17.9], [-6, 14.9], [-4, 13.4], [-2, 12.2], [-1, 11.7], [0, 11.2]],
        3: [[-24, 14.6], [-21, 18.0], [-18, 22.6], [-15, 23.6], [-12, 22.4], [-9, 19.2], [-6, 16.1], [-4, 14.6], [-2, 13.6], [-1, 13.2], [0, 12.9]]
    })
    readonly property var extSeries: [[-24, 6.0], [-21, 10.5], [-18, 14.5], [-15, 15.2], [-12, 13.0], [-9, 8.4], [-6, 5.2], [-4, 3.6], [-2, 2.2], [-1, 1.8], [0, 1.5]]
    readonly property var soilSeries: ({
        "1A": [[-24, 47], [-15, 51], [-14.5, 50], [-8, 47], [0, 44]],
        "1B": [[-24, 44], [-15, 48], [-14.5, 47], [-8, 44], [0, 41]],
        "2A": [[-24, 41], [-15, 45], [-14.5, 44], [-8, 41], [0, 38]],
        "2B": [[-24, 39], [-15, 42], [-14.5, 41], [-8, 38], [0, 36]],
        "3A": [[-24, 35], [-15, 39], [-14.5, 38], [-6, 33], [0, 31]],
        "3B": [[-24, 37], [-15, 40], [-14.5, 39], [-6, 35], [-0.48, 34]] // sin datos desde las 03:12
    })
    // Turnos de riego [inicio, fin] en horas respecto a ahora (13:00 y 13:25 de ayer)
    readonly property var irrigationBlocks: [[-14.68, -14.27]]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Barra superior de selectores (RF-11, RF-14). En el panel, objetivos táctiles de 48 px (Q-02)
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [1, 2, 3]
                delegate: Rectangle {
                    readonly property bool allowed: !root.restricted || modelData === PrototypeState.agricultorGreenhouseId
                    id: ghChip
                    height: Theme.controlHeight; width: ghLblRow.implicitWidth + 28; radius: height / 2
                    color: root.ghId === modelData ? Theme.bgDark : (allowed ? Theme.bgSurface : Theme.disabledBg)
                    border.color: allowed ? Theme.borderStrong : Theme.borderDefault
                    MouseArea {
                        anchors.fill: parent
                        enabled: ghChip.allowed
                        cursorShape: ghChip.allowed ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                        onClicked: PrototypeState.selectedGreenhouseId = modelData
                    }
                    RowLayout {
                        id: ghLblRow
                        anchors.centerIn: parent
                        spacing: 4
                        AppIcon { visible: !ghChip.allowed; name: "lock"; iconColor: Theme.disabledText; implicitWidth: 14; implicitHeight: 14 }
                        Text {
                            text: (root.panel ? "Inv. " : "Invernadero ") + modelData
                            font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                            color: root.ghId === modelData ? "#FFF" : (ghChip.allowed ? Theme.textPrimary : Theme.disabledText)
                        }
                    }
                }
            }

            Rectangle { width: 1; height: Theme.controlHeight; color: Theme.borderDefault }

            Repeater {
                model: ["T.ª interior", "T.ª exterior", "Humedad suelo", "Riego"]
                delegate: Rectangle {
                    height: Theme.controlHeight; width: varLbl.implicitWidth + 24; radius: height / 2
                    color: root.variable === modelData ? Theme.bgDark : Theme.bgSurface
                    border.color: Theme.borderStrong
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.variable = modelData }
                    Text { id: varLbl; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: root.variable === modelData ? "#FFF" : Theme.textPrimary }
                }
            }

            // Selector de sector para humedad del suelo y riego (CAM-08)
            Repeater {
                model: (root.variable === "Humedad suelo" || root.variable === "Riego") ? ["Sector A", "Sector B"] : []
                delegate: Rectangle {
                    height: Theme.controlHeight; width: secLbl.implicitWidth + 24; radius: 8
                    color: root.sectorFilter === modelData ? "#E5E7EB" : Theme.bgSurface
                    border.color: Theme.borderStrong
                    border.width: root.sectorFilter === modelData ? 2 : 1
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sectorFilter = modelData }
                    Text { id: secLbl; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: root.sectorFilter === modelData; color: Theme.textPrimary }
                }
            }

            // Rango: en el panel y para el agricultor solo 24 h (adaptación Tarea 3, Q-07)
            ComboBox {
                visible: !root.panel && !root.restricted
                implicitHeight: Theme.controlHeight
                model: ["Últimas 24 h", "Últimos 7 días", "Personalizado"]
                onCurrentTextChanged: root.rangeFilter = currentText
            }
        }

        Text {
            visible: root.restricted
            text: "Como agricultor ves las últimas 24 h de tu invernadero (Invernadero " + PrototypeState.agricultorGreenhouseId + ")."
            font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
        }

        // Zona central: Gráfica C7 + Histórico C8
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // C7. Gráfica de tendencia (Canvas de prototipo; en Entrega 5 se conectará a Qt Graphs/Charts)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radiusCard
                color: Theme.bgSurface
                border.color: Theme.borderStrong
                border.width: 1.5

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        text: root.variable + " · Invernadero " + root.ghId + ((root.variable === "Humedad suelo" || root.variable === "Riego") ? (" · " + root.sectorFilter) : "") + " (Últimas 24 h)"
                        font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.isTemp
                              ? ("Discontinua roja: umbral de helada (" + PrototypeState.frostTempThreshold + " °C) · franja roja: calefacción encendida · marcas: eventos")
                              : (root.variable === "Riego" ? "Bloques: riego en marcha" : "Marcas: eventos del sensor")
                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                        wrapMode: Text.WordWrap
                    }

                    Canvas {
                        id: chartCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width, h = height
                            var padL = 52, padR = 20, padT = 14, padB = 30
                            var gw = w - padL - padR
                            var gh = h - padT - padB
                            if (gw <= 20 || gh <= 20) return

                            var now = PrototypeState.nowSec
                            // Eje X proporcional al tiempo: de hace 24 h (x = 0) a ahora (x = gw)
                            function xOfH(hoursRel) { return padL + gw * (1 + hoursRel / 24) }

                            // Escala Y según variable
                            var yMin, yMax, unit, step
                            if (root.isTemp) { yMin = 0; yMax = 25; unit = " °C"; step = 5 }
                            else if (root.variable === "Humedad suelo") { yMin = 20; yMax = 60; unit = " %"; step = 10 }
                            else { yMin = 0; yMax = 1; unit = ""; step = 1 }
                            function yOf(v) { return padT + gh * (1 - (v - yMin) / (yMax - yMin)) }

                            ctx.font = Theme.canvasFont(13, false)
                            ctx.lineWidth = 1
                            ctx.strokeStyle = "#E5E7EB"
                            ctx.fillStyle = "#4B515C"
                            if (root.variable === "Riego") {
                                ctx.fillText("ON", 14, yOf(0.8) + 4)
                                ctx.fillText("OFF", 10, yOf(0.05) + 4)
                            } else {
                                for (var v = yMin; v <= yMax + 0.001; v += step) {
                                    var gy = yOf(v)
                                    ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(w - padR, gy); ctx.stroke()
                                    ctx.fillText(v + unit, 4, gy + 4)
                                }
                            }

                            // Marcas del eje X cada 4 h en horas de reloj (00, 04, 08, 12, 16, 20) + «Ahora»
                            ctx.fillStyle = "#4B515C"
                            ctx.strokeStyle = "#ECEFF3"
                            for (var hh = 0; hh < 24; hh += 4) {
                                var ago = ((now - hh * 3600) % 86400 + 86400) % 86400 / 3600.0
                                if (ago < 1.5 || ago > 23.6) continue // deja sitio a «Ahora»
                                var tx = xOfH(-ago)
                                ctx.beginPath(); ctx.moveTo(tx, padT); ctx.lineTo(tx, padT + gh); ctx.stroke()
                                ctx.fillText(PrototypeState.pad2(hh) + ":00", tx - 17, h - 10)
                            }
                            ctx.fillText("Ahora", w - padR - ctx.measureText("Ahora").width, h - 10)

                            var ghObj = PrototypeState.getGreenhouse(root.ghId)

                            // Franja de calefacción: solo si la calefacción de ESTE invernadero está encendida y en variables de temperatura
                            if (root.isTemp && ghObj.actuators.heatingOn && ghObj.actuators.heatingSince >= 0) {
                                var hs = -(now - ghObj.actuators.heatingSince) / 3600.0
                                var bx = xOfH(hs)
                                var bw = Math.max(4, xOfH(0) - bx)
                                ctx.fillStyle = "rgba(185, 28, 28, 0.14)"
                                ctx.fillRect(bx, padT, bw, gh)
                                ctx.fillStyle = Theme.criticalMain
                                ctx.font = Theme.canvasFont(13, true)
                                var heatLbl = "Calefacción ON desde " + PrototypeState.fmtHM(ghObj.actuators.heatingSince)
                                ctx.fillText(heatLbl, Math.min(bx, w - padR) - ctx.measureText(heatLbl).width - 6, padT + 14)
                                ctx.font = Theme.canvasFont(13, false)
                            }

                            // Umbral de helada
                            if (root.isTemp) {
                                var threshY = yOf(PrototypeState.frostTempThreshold)
                                ctx.strokeStyle = Theme.criticalMain
                                ctx.lineWidth = 1.8
                                ctx.setLineDash([6, 4])
                                ctx.beginPath(); ctx.moveTo(padL, threshY); ctx.lineTo(w - padR, threshY); ctx.stroke()
                                ctx.setLineDash([])
                                ctx.fillStyle = Theme.criticalMain
                                ctx.fillText("Umbral helada " + PrototypeState.frostTempThreshold + " °C", padL + 8, threshY + 16)
                            }

                            // Serie
                            var pts
                            if (root.variable === "T.ª interior") pts = root.tempSeries[root.ghId]
                            else if (root.variable === "T.ª exterior") pts = root.extSeries
                            else if (root.variable === "Humedad suelo") pts = root.soilSeries[root.ghId + root.sectorFilter.slice(-1)]

                            ctx.strokeStyle = Theme.textPrimary
                            ctx.lineWidth = 2.6
                            if (root.variable === "Riego") {
                                ctx.fillStyle = "#4B5563"
                                var sectorOk = !(root.ghId === 3 && root.sectorFilter === "Sector B")
                                for (var b = 0; b < root.irrigationBlocks.length; b++) {
                                    var x0 = xOfH(root.irrigationBlocks[b][0]), x1 = xOfH(root.irrigationBlocks[b][1])
                                    ctx.fillRect(x0, yOf(0.8), Math.max(4, x1 - x0), yOf(0) - yOf(0.8))
                                }
                                ctx.beginPath(); ctx.moveTo(padL, yOf(0)); ctx.lineTo(w - padR, yOf(0)); ctx.stroke()
                                if (root.ghId === 3) {
                                    ctx.fillStyle = Theme.highMain
                                    ctx.font = Theme.canvasFont(13, true)
                                    ctx.fillText("Bomba 2 averiada desde ayer 22:15: sin riego posible", padL + 8, padT + 14)
                                }
                            } else if (pts) {
                                ctx.beginPath()
                                for (var k = 0; k < pts.length; k++) {
                                    var px = xOfH(pts[k][0]), py = yOf(pts[k][1])
                                    if (k === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py)
                                }
                                ctx.stroke()
                                var last = pts[pts.length - 1]
                                ctx.fillStyle = Theme.textPrimary
                                ctx.beginPath(); ctx.arc(xOfH(last[0]), yOf(last[1]), 4, 0, Math.PI * 2); ctx.fill()
                            }

                            // Eventos sobre la curva (en su hora real)
                            function eventMark(hoursRel, label, color) {
                                var ex = xOfH(hoursRel)
                                ctx.strokeStyle = color
                                ctx.lineWidth = 1.5
                                ctx.setLineDash([3, 3])
                                ctx.beginPath(); ctx.moveTo(ex, padT); ctx.lineTo(ex, padT + gh); ctx.stroke()
                                ctx.setLineDash([])
                                ctx.fillStyle = color
                                ctx.font = Theme.canvasFont(13, true)
                                ctx.fillText(label, ex - ctx.measureText(label).width - 6, padT + gh - 8)
                                ctx.font = Theme.canvasFont(13, false)
                            }
                            var alarmAgo = (now - (3 * 3600 + 40 * 60)) / 3600.0
                            if (root.variable === "T.ª interior" && root.ghId === 1)
                                eventMark(-alarmAgo, "03:40 AL-01", Theme.criticalMain)
                            if (root.variable === "T.ª interior" && root.ghId === 2)
                                eventMark(-(now - (2 * 3600 + 55 * 60)) / 3600.0, "02:55 AL-02", Theme.warningMain)
                            if (root.variable === "Humedad suelo" && root.ghId === 3 && root.sectorFilter === "Sector B") {
                                var lostAgo = (now - (3 * 3600 + 12 * 60)) / 3600.0
                                eventMark(-lostAgo, "03:12 sin datos", Theme.criticalMain)
                                ctx.fillStyle = "rgba(185, 28, 28, 0.10)"
                                ctx.fillRect(xOfH(-lostAgo), padT, xOfH(0) - xOfH(-lostAgo), gh)
                            }
                        }
                    }
                }
            }

            // C8. Histórico de alarmas y eventos con filtros por tipo, fecha, invernadero y usuario (CAM-08, RF-10, Q-16)
            Rectangle {
                Layout.preferredWidth: root.panel ? 330 : 500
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

                    Text { text: "Histórico de alarmas y eventos"; font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary }

                    // Filtros por tipo de evento
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: ["Todos", "Alarma", "Acción manual", "Avería", "Intervención", "Propuesta", "Configuración"]
                            delegate: Rectangle {
                                height: root.panel ? 40 : 30; width: etLbl.implicitWidth + 18; radius: height / 2
                                color: root.eventTypeFilter === modelData ? Theme.bgDark : Theme.bgSurface
                                border.color: Theme.borderStrong
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eventTypeFilter = modelData }
                                Text { id: etLbl; anchors.centerIn: parent; text: modelData; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: root.eventTypeFilter === modelData; color: root.eventTypeFilter === modelData ? "#FFF" : Theme.textPrimary }
                            }
                        }
                    }

                    // Filtros por fecha, invernadero y usuario (PC; en el panel se mantiene la consulta rápida)
                    RowLayout {
                        visible: !root.panel
                        Layout.fillWidth: true
                        spacing: 6
                        ComboBox {
                            Layout.fillWidth: true
                            model: ["Todas las fechas", "Hoy", "Ayer"]
                            onCurrentIndexChanged: root.eventDateFilter = ["Todas", "Hoy", "Ayer"][currentIndex]
                        }
                        ComboBox {
                            Layout.fillWidth: true
                            enabled: !root.restricted
                            model: ["Todos los inv.", "Inv. 1", "Inv. 2", "Inv. 3"]
                            onCurrentIndexChanged: root.eventGhFilter = currentIndex
                        }
                        ComboBox {
                            Layout.fillWidth: true
                            model: ["Todos los usuarios", "Sistema", "Lucía", "Antonio", "Raúl"]
                            onCurrentIndexChanged: root.eventUserFilter = currentIndex === 0 ? "Todos" : currentText
                        }
                    }

                    // Cabecera de tabla
                    RowLayout {
                        Layout.fillWidth: true
                        Text { Layout.preferredWidth: 72; text: "HORA"; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textMuted }
                        Text { Layout.fillWidth: true; text: "EVENTO"; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textMuted }
                        Text { Layout.preferredWidth: 70; text: "USUARIO"; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textMuted; horizontalAlignment: Text.AlignRight }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1.5; color: Theme.borderStrong }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 4
                        model: PrototypeState.historyEvents

                        delegate: Rectangle {
                            readonly property bool matches:
                                (root.eventTypeFilter === "Todos" || modelData.type === root.eventTypeFilter)
                                && (root.eventDateFilter === "Todas" || modelData.date === root.eventDateFilter)
                                && (root.eventGhFilter === 0 || modelData.greenhouse === ("Inv. " + root.eventGhFilter) || modelData.greenhouse === ("Invernadero " + root.eventGhFilter))
                                && (root.eventUserFilter === "Todos" || modelData.user === root.eventUserFilter)
                                && (!root.restricted || modelData.greenhouse === ("Inv. " + PrototypeState.agricultorGreenhouseId) || modelData.greenhouse === ("Invernadero " + PrototypeState.agricultorGreenhouseId))
                            visible: matches
                            width: ListView.view.width
                            height: matches ? 48 : 0
                            color: "transparent"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8
                                Text {
                                    Layout.preferredWidth: 72
                                    text: (modelData.date === "Hoy" ? "" : modelData.date + " ") + modelData.time
                                    font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                                    wrapMode: Text.WordWrap
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    Text {
                                        Layout.fillWidth: true; elide: Text.ElideRight
                                        text: modelData.description
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 14
                                        font.bold: modelData.type === "Alarma" || modelData.type === "Avería"
                                        color: modelData.type === "Alarma" ? Theme.criticalMain : Theme.textPrimary
                                    }
                                    Text { text: modelData.greenhouse + " · " + modelData.type; font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textMuted }
                                }
                                Text { Layout.preferredWidth: 70; text: modelData.user; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.textSecondary; horizontalAlignment: Text.AlignRight }
                            }

                            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1; color: "#ECEFF3" }
                        }
                    }
                }
            }
        }
    }
}
