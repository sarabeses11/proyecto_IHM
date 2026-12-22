import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C6. Detalle de alarma (se abre automáticamente ante alarma crítica AL-01)
// Cambios tras evaluación CAM-03: mini-tendencia, cuenta atrás de escalado y etiqueta clara "Silenciar y reconocer"
// Q-08: icono, valor, aviso de consecuencia y destino propios de cada alarma; cuenta atrás que avanza cada segundo
Item {
    id: root
    readonly property var al: PrototypeState.getAlarm(PrototypeState.selectedAlarmId)
    readonly property bool isCritical: al !== null && al.priority === "CRÍTICA"
    readonly property bool isHigh: al !== null && al.priority === "ALTA"
    readonly property color prioBadgeBg: isCritical ? Theme.criticalBadgeBg : (isHigh ? Theme.highBadgeBg : Theme.warningBadgeBg)
    readonly property color prioBadgeText: isCritical ? Theme.criticalBadgeText : (isHigh ? Theme.highBadgeText : Theme.warningBadgeText)
    readonly property color prioBorder: isCritical ? Theme.criticalBorder : (isHigh ? Theme.highBorder : Theme.warningBorder)
    readonly property color prioColor: isCritical ? Theme.criticalMain : (isHigh ? Theme.highMain : Theme.warningMain)
    readonly property bool panel: PrototypeState.isPanel

    // Texto de escalado (RF-18, RF-19) con hora absoluta y tiempo restante, recalculado con el reloj
    readonly property string escalationText: {
        if (!al) return ""
        if (al.inhibited) return "Alarma inhibida: " + al.inhibitReason
        if (al.escalateAtSec < 0) return al.escalationNote
        var at = PrototypeState.fmtHM(al.escalateAtSec)
        if (al.autoProtectionDone) return "Protección automática activada a las " + at + " (RF-19): calefacción ON y ventanas cerradas"
        if (al.acknowledged) return "Reconocida: la protección automática de las " + at + " ya no se activará · vigila la evolución"
        var rem = Math.max(0, al.escalateAtSec - PrototypeState.nowSec)
        var m = Math.floor(rem / 60), s = rem % 60
        return "Protección automática a las " + at + " · quedan " + m + " min " + PrototypeState.pad2(s) + " s"
    }
    readonly property bool escalationRunning: al !== null && al.escalateAtSec >= 0 && !al.acknowledged && !al.autoProtectionDone && !al.inhibited

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 18

        // Tarjeta izquierda: plantilla completa de alarma (RF-07) + mini-tendencia (C6 Tarea 3)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 300
            radius: Theme.radiusCard
            color: isCritical ? Theme.criticalBg : Theme.bgSurface
            border.color: root.prioBorder
            border.width: isCritical ? 2.5 : 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.panel ? 16 : 22
                spacing: root.panel ? 8 : 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    AppIcon {
                        name: isCritical ? "alert-triangle" : (isHigh ? "alert-diamond" : "info-circle")
                        iconColor: root.prioBadgeBg
                        glyphColor: root.prioBadgeText
                        implicitWidth: 40; implicitHeight: 40
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            text: al ? (al.priority + " · " + al.id) : ""
                            font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                            color: isCritical ? Theme.criticalMain : (isHigh ? Theme.highMain : Theme.textPrimary)
                        }
                        Text {
                            Layout.fillWidth: true
                            text: al ? al.title : ""
                            font.family: Theme.fontFamily; font.pixelSize: root.panel ? 24 : 28; font.bold: true; color: Theme.textPrimary
                            elide: Text.ElideRight
                        }
                    }
                    Button {
                        text: "Lista de alarmas"
                        implicitHeight: Theme.controlHeight
                        font.pixelSize: 14
                        onClicked: PrototypeState.currentRoute = "alarms"
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: al ? (al.greenhouseLabel + " · " + al.sectorOrDevice) : ""
                    font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
                    elide: Text.ElideRight
                }

                // Valor actual + umbral + tendencia (CAM-03), con el icono de la magnitud de cada alarma
                Flow {
                    Layout.fillWidth: true
                    spacing: 12
                    RowLayout {
                        spacing: 8
                        AppIcon { name: al ? al.valueIcon : "thermometer"; iconColor: Theme.textPrimary; implicitWidth: 28; implicitHeight: 28 }
                        Text {
                            text: al ? al.currentValue : ""
                            font.family: Theme.fontFamily; font.pixelSize: root.panel ? 30 : 34; font.bold: true; color: Theme.textPrimary
                        }
                        Text {
                            text: al ? ("(" + al.threshold + ")") : ""
                            font.family: Theme.fontFamily; font.pixelSize: 16; color: Theme.textSecondary
                        }
                    }
                    Rectangle {
                        radius: 12; color: Theme.bgSurface; border.color: Theme.borderDefault
                        height: 30; width: trTxt.implicitWidth + 18
                        Text { id: trTxt; anchors.centerIn: parent; text: al ? al.trend : ""; font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: isCritical ? Theme.criticalMain : (isHigh ? Theme.highMain : Theme.textPrimary) }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: al ? ("Activa desde las " + al.since + (al.acknowledged ? (" · Reconocida por " + al.acknowledgedBy + " a las " + al.acknowledgedAt) : " · Sin reconocer")) : ""
                    font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: al !== null && !al.acknowledged
                    color: Theme.textPrimary
                    wrapMode: Text.WordWrap
                }

                // Mini-tendencia de la última hora (C6 Tarea 3 + CAM-03): solo para alarmas de temperatura
                Rectangle {
                    visible: al !== null && al.hasTrend
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.panel ? 78 : 100
                    radius: 10
                    color: Theme.bgSurface
                    border.color: Theme.borderDefault

                    Text {
                        id: miniTitle
                        anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 6
                        text: "Última hora · línea roja: umbral " + miniCanvas.thresholdValue + " °C"
                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                    }

                    Canvas {
                        id: miniCanvas
                        anchors.fill: parent
                        anchors.topMargin: 24
                        anchors.leftMargin: 10; anchors.rightMargin: 10; anchors.bottomMargin: 6

                        readonly property int thresholdValue: al && al.id === "AL-02" ? PrototypeState.preAlertIntTemp : PrototypeState.frostTempThreshold
                        readonly property var series: al && al.id === "AL-02" ? [12.4, 12.1, 11.9, 11.7, 11.5, 11.3, 11.2] : [9.6, 9.3, 9.0, 8.7, 8.4, 8.1, 7.8]

                        onThresholdValueChanged: requestPaint()
                        onSeriesChanged: requestPaint()
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onVisibleChanged: if (visible) requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width, h = height
                            if (w < 20 || h < 20) return
                            var vals = series.concat([thresholdValue])
                            var lo = Math.min.apply(null, vals) - 1, hi = Math.max.apply(null, vals) + 1
                            function yOf(v) { return h - (v - lo) / (hi - lo) * h }
                            // Umbral
                            ctx.strokeStyle = Theme.criticalMain
                            ctx.lineWidth = 1.5
                            ctx.setLineDash([5, 4])
                            ctx.beginPath()
                            ctx.moveTo(0, yOf(thresholdValue)); ctx.lineTo(w, yOf(thresholdValue))
                            ctx.stroke()
                            ctx.setLineDash([])
                            // Serie (cada 10 min)
                            ctx.strokeStyle = Theme.textPrimary
                            ctx.lineWidth = 2.5
                            ctx.beginPath()
                            for (var i = 0; i < series.length; i++) {
                                var x = (w - 8) * i / (series.length - 1)
                                if (i === 0) ctx.moveTo(x, yOf(series[i])); else ctx.lineTo(x, yOf(series[i]))
                            }
                            ctx.stroke()
                            // Punto actual
                            ctx.fillStyle = Theme.criticalMain
                            ctx.beginPath()
                            ctx.arc(w - 8, yOf(series[series.length - 1]), 5, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 2; color: root.prioColor; opacity: 0.4 }

                // Acción recomendada en lenguaje agrícola (RF-07)
                Text {
                    Layout.fillWidth: true
                    text: "Qué hacer: " + (al ? al.recommendedAction : "")
                    font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
                    wrapMode: Text.WordWrap
                }

                // Escalado y protección automática (RF-18, RF-19): hora absoluta + tiempo restante (Endsley nivel 3)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: escTxt.implicitHeight + 16
                    radius: 8
                    color: root.escalationRunning ? Theme.bgDark : Theme.bgSurface
                    border.color: root.escalationRunning ? Theme.bgDark : Theme.borderDefault
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 8
                        spacing: 8
                        AppIcon {
                            name: "alert-triangle"
                            visible: root.escalationRunning
                            iconColor: "#FFFFFF"
                            implicitWidth: 18; implicitHeight: 18
                        }
                        Text {
                            id: escTxt
                            Layout.fillWidth: true
                            text: root.escalationText
                            font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                            color: root.escalationRunning ? "#FFFFFF" : Theme.textSecondary
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Columna derecha: dos botones gigantes y separados para uso con guantes (RNF-02, HTA 1 error 4.1)
        // Q-01: un ColumnLayout hijo de un RowLayout tiene fillWidth=true por defecto y dejaba la tarjeta con 0 px
        ColumnLayout {
            Layout.preferredWidth: root.panel ? 300 : 380
            Layout.fillWidth: false
            Layout.fillHeight: true
            spacing: Theme.touchCriticalGap

            // Botón 1: Ejecutar acción recomendada (pasa siempre por CM Confirmación - RF-09)
            Rectangle {
                id: execBtn
                Layout.fillWidth: true
                Layout.preferredHeight: root.panel ? 176 : 190
                radius: Theme.radiusCard
                readonly property bool allowed: PrototypeState.canExecuteEmergencyAction(al)
                color: allowed ? (isCritical ? Theme.criticalMain : Theme.bgDark) : Theme.disabledBg
                border.color: allowed ? "transparent" : Theme.borderDefault
                border.width: allowed ? 0 : 1.5

                MouseArea {
                    anchors.fill: parent
                    enabled: execBtn.allowed
                    cursorShape: execBtn.allowed ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Confirmar acción recomendada (" + al.id + ")",
                            al.recommendedAction + "\nInvernadero afectado: " + al.greenhouseLabel + ".",
                            al.actionWarning,
                            "Ejecutar acción",
                            root.isCritical,
                            function() { PrototypeState.executeRecommendedForAlarm(al.id); }
                        )
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 32
                    spacing: 10
                    AppIcon {
                        Layout.alignment: Qt.AlignHCenter
                        name: execBtn.allowed ? (al ? al.actionIcon : "flame") : "lock"
                        iconColor: execBtn.allowed ? "#FFFFFF" : Theme.disabledText
                        implicitWidth: 44; implicitHeight: 44
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: "Ejecutar acción\nrecomendada"
                        font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true
                        color: execBtn.allowed ? "#FFFFFF" : Theme.disabledText
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: execBtn.allowed ? "Pedirá confirmación antes de actuar" : "Solo la operaria o el instalador (no es una alarma crítica)"
                        font.family: Theme.fontFamily; font.pixelSize: 13
                        color: execBtn.allowed ? "#F3F4F6" : Theme.disabledText
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Enlace secundario al invernadero o al componente (instalador)
            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.touchMinHeight
                text: PrototypeState.canDiagnoseAndInhibit() ? "Ir al diagnóstico de infraestructura (C12)" : "Abrir detalle del invernadero (C2)"
                font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                onClicked: {
                    if (PrototypeState.canDiagnoseAndInhibit()) {
                        PrototypeState.selectedComponentId = al.componentId
                        PrototypeState.currentRoute = "infrastructure"
                    } else {
                        PrototypeState.openGreenhouse(al.greenhouseId)
                    }
                }
            }

            Item { Layout.fillHeight: true }

            // Botón 2: Silenciar y reconocer (clarificado tras evaluación CAM-03)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: root.panel ? 124 : 135
                radius: Theme.radiusCard
                color: al && al.acknowledged ? Theme.normalBg : Theme.bgSurface
                border.color: al && al.acknowledged ? Theme.normalMain : Theme.borderStrong
                border.width: 2.5

                MouseArea {
                    anchors.fill: parent
                    enabled: al !== null && !al.acknowledged
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: PrototypeState.acknowledgeAlarm(al.id)
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 24
                    spacing: 6
                    AppIcon {
                        Layout.alignment: Qt.AlignHCenter
                        name: al && al.acknowledged ? "check-circle" : "bell"
                        iconColor: al && al.acknowledged ? Theme.normalMain : Theme.textPrimary
                        implicitWidth: 30; implicitHeight: 30
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: al && al.acknowledged ? "Alarma reconocida" : "Silenciar y reconocer"
                        font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true
                        color: al && al.acknowledged ? Theme.normalMain : Theme.textPrimary
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: al && al.acknowledged
                              ? ("Por " + al.acknowledgedBy + " · sigue visible mientras dure la condición")
                              : (al ? al.ackSubtitle : "")
                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
