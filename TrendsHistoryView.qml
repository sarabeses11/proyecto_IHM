import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C7 + C8. Tendencias climáticas (gráfica corregida CAM-07) e Histórico filtrable de alarmas y eventos (CAM-08)
Item {
    id: root
    property int ghId: PrototypeState.selectedGreenhouseId
    property string variable: "T.ª interior" // T.ª interior, T.ª exterior, Humedad suelo, Riego
    property string sectorFilter: "Sector A"
    property string rangeFilter: "Últimas 24 h"
    property string eventTypeFilter: "Todos" // Todos, Alarma, Acción manual, Avería, Propuesta, Configuración

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Barra superior de selectores (RF-11, RF-14)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [1, 2, 3]
                delegate: Rectangle {
                    height: 36; width: ghLbl.implicitWidth + 24; radius: 18
                    color: root.ghId === modelData ? Theme.bgDark : Theme.bgSurface
                    border.color: Theme.borderStrong
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.ghId = modelData; chartCanvas.requestPaint() } }
                    Text { id: ghLbl; anchors.centerIn: parent; text: "Invernadero " + modelData; font.pixelSize: 13; font.bold: true; color: root.ghId === modelData ? "#FFF" : Theme.textPrimary }
                }
            }

            Rectangle { width: 1; height: 24; color: Theme.borderDefault }

            Repeater {
                model: ["T.ª interior", "T.ª exterior", "Humedad suelo", "Riego"]
                delegate: Rectangle {
                    height: 36; width: varLbl.implicitWidth + 20; radius: 18
                    color: root.variable === modelData ? Theme.bgDark : Theme.bgSurface
                    border.color: Theme.borderStrong
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.variable = modelData; chartCanvas.requestPaint() } }
                    Text { id: varLbl; anchors.centerIn: parent; text: modelData; font.pixelSize: 12; font.bold: true; color: root.variable === modelData ? "#FFF" : Theme.textPrimary }
                }
            }

            // Selector de sector para humedad del suelo (añadido tras evaluación CAM-08)
            ComboBox {
                visible: root.variable === "Humedad suelo" || root.variable === "Riego"
                model: ["Sector A", "Sector B"]
                onCurrentTextChanged: { root.sectorFilter = currentText; chartCanvas.requestPaint() }
            }

            Item { Layout.fillWidth: true }

            // En Panel se limita a consulta rápida de 24 h (adaptación Tarea 3)
            ComboBox {
                model: PrototypeState.isPanel ? ["Últimas 24 h"] : ["Últimas 24 h", "Últimos 7 días", "Personalizado"]
                onCurrentTextChanged: { root.rangeFilter = currentText; chartCanvas.requestPaint() }
            }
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
                    anchors.margins: 16
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: root.variable + " · Invernadero " + root.ghId + (root.variable === "Humedad suelo" ? (" · " + root.sectorFilter) : "") + " (" + root.rangeFilter + ")"
                            font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true; color: Theme.textPrimary
                        }
                        Item { Layout.fillWidth: true }
                        Text { text: "Franja roja: calefacción activa · Línea discontinua: umbral helada (" + PrototypeState.frostTempThreshold + " °C)"; font.pixelSize: 11; color: Theme.textSecondary }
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
                            var padL = 52, padR = 24, padT = 26, padB = 38
                            var gw = w - padL - padR
                            var gh = h - padT - padB
                            if (gw <= 20 || gh <= 20) return

                            // Rejilla horizontal y etiquetas Y
                            var labelsY = root.variable === "Humedad suelo" ? ["60 %", "45 %", "30 %", "15 %"] : ["25 °C", "20 °C", "15 °C", "10 °C", "5 °C"]
                            ctx.font = "12px Segoe UI"
                            ctx.fillStyle = "#5A606B"
                            ctx.strokeStyle = "#E5E7EB"
                            ctx.lineWidth = 1

                            for (var i = 0; i < labelsY.length; i++) {
                                var y = padT + (gh * i) / (labelsY.length - 1)
                                ctx.beginPath(); ctx.moveTo(padL, y); ctx.lineTo(w - padR, y); ctx.stroke()
                                ctx.fillText(labelsY[i], 6, y + 4)
                            }

                            // Franja de calefacción activa (03:42 - 05:10) coherente con histórico (CAM-07)
                            var heatStart = padL + gw * 0.72
                            var heatEnd = padL + gw * 0.88
                            ctx.fillStyle = "rgba(198, 40, 40, 0.14)"
                            ctx.fillRect(heatStart, padT, heatEnd - heatStart, gh)
                            ctx.fillStyle = "#C62828"
                            ctx.font = "bold 11px Segoe UI"
                            ctx.fillText("Calefacción ON", heatStart + 4, padT + 14)

                            // Línea de umbral de helada (8 °C)
                            if (root.variable.indexOf("T.ª") === 0) {
                                var threshY = padT + gh * (1.0 - (PrototypeState.frostTempThreshold - 5.0) / 20.0)
                                ctx.strokeStyle = "#C62828"
                                ctx.lineWidth = 1.8
                                ctx.setLineDash([6, 4])
                                ctx.beginPath(); ctx.moveTo(padL, threshY); ctx.lineTo(w - padR, threshY); ctx.stroke()
                                ctx.setLineDash([])
                                ctx.fillStyle = "#C62828"
                                ctx.fillText("Umbral helada " + PrototypeState.frostTempThreshold + " °C", padL + 8, threshY - 6)
                            }

                            // Serie de datos con recuperación tras calefacción (corrige solapamiento con eje X de baja fidelidad - CAM-07)
                            var pts = root.ghId === 1
                                      ? [0.42, 0.35, 0.25, 0.18, 0.22, 0.34, 0.56, 0.86, 0.76, 0.62, 0.58]
                                      : [0.38, 0.32, 0.20, 0.15, 0.20, 0.30, 0.44, 0.54, 0.52, 0.48, 0.45]

                            ctx.strokeStyle = "#181A1F"
                            ctx.lineWidth = 2.6
                            ctx.beginPath()
                            for (var k = 0; k < pts.length; k++) {
                                var px = padL + (gw * k) / (pts.length - 1)
                                var py = padT + gh * pts[k]
                                if (k === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                            ctx.stroke()

                            // Punto de alarma 03:40 y punto actual separado del eje X
                            var alarmX = padL + (gw * 7) / (pts.length - 1)
                            var alarmY = padT + gh * pts[7]
                            ctx.fillStyle = "#C62828"
                            ctx.beginPath(); ctx.arc(alarmX, alarmY, 5, 0, Math.PI * 2); ctx.fill()

                            // Etiquetas del eje X bien espaciadas
                            var labelsX = ["08:00", "12:00", "16:00", "20:00", "00:00", "03:40", "05:10", "Ahora"]
                            ctx.fillStyle = "#5A606B"
                            ctx.font = "12px Segoe UI"
                            for (var j = 0; j < labelsX.length; j++) {
                                var lx = padL + (gw * j) / (labelsX.length - 1)
                                ctx.fillText(labelsX[j], lx - 16, h - 12)
                            }
                        }
                    }
                }
            }

            // C8. Histórico de alarmas y eventos con filtros por tipo (CAM-08, RF-10)
            Rectangle {
                Layout.preferredWidth: PrototypeState.isPanel ? 330 : 480
                Layout.fillHeight: true
                radius: Theme.radiusCard
                color: Theme.bgSurface
                border.color: Theme.borderStrong
                border.width: 1.5

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text { text: "Histórico de alarmas y eventos (SQLite)"; font.family: Theme.fontFamily; font.pixelSize: 16; font.bold: true; color: Theme.textPrimary }

                    // Filtros por tipo de evento (CAM-08)
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: ["Todos", "Alarma", "Acción manual", "Avería", "Propuesta", "Configuración"]
                            delegate: Rectangle {
                                height: 28; width: etLbl.implicitWidth + 16; radius: 14
                                color: root.eventTypeFilter === modelData ? Theme.bgDark : Theme.bgSurface
                                border.color: Theme.borderDefault
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eventTypeFilter = modelData }
                                Text { id: etLbl; anchors.centerIn: parent; text: modelData; font.pixelSize: 11; font.bold: root.eventTypeFilter === modelData; color: root.eventTypeFilter === modelData ? "#FFF" : Theme.textPrimary }
                            }
                        }
                    }

                    // Cabecera de tabla
                    RowLayout {
                        Layout.fillWidth: true
                        Text { Layout.preferredWidth: 68; text: "HORA"; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                        Text { Layout.fillWidth: true; text: "EVENTO"; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                        Text { Layout.preferredWidth: 70; text: "USUARIO"; font.pixelSize: 11; font.bold: true; color: Theme.textMuted; horizontalAlignment: Text.AlignRight }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1.5; color: Theme.borderStrong }

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 6
                        model: PrototypeState.historyEvents

                        delegate: Rectangle {
                            visible: root.eventTypeFilter === "Todos" || modelData.type === root.eventTypeFilter
                            width: ListView.view.width
                            height: visible ? 44 : 0
                            color: "transparent"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8
                                Text { Layout.preferredWidth: 68; text: modelData.time; font.pixelSize: 12; color: Theme.textSecondary }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 0
                                    Text {
                                        Layout.fillWidth: true; elide: Text.ElideRight
                                        text: modelData.description
                                        font.pixelSize: 13
                                        font.bold: modelData.type === "Alarma" || modelData.type === "Avería"
                                        color: modelData.type === "Alarma" ? Theme.criticalMain : Theme.textPrimary
                                    }
                                    Text { text: modelData.greenhouse + " · " + modelData.type; font.pixelSize: 11; color: Theme.textMuted }
                                }
                                Text { Layout.preferredWidth: 70; text: modelData.user; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; horizontalAlignment: Text.AlignRight }
                            }

                            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1; color: "#ECEFF3" }
                        }
                    }
                }
            }
        }
    }
}
