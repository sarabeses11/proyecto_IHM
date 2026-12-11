import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C6. Detalle de alarma (se abre automáticamente ante alarma crítica AL-01)
// Incorpora cambios tras evaluación CAM-03: mini-tendencia, cuenta atrás de escalado y etiqueta clara "Silenciar y reconocer"
Item {
    id: root
    readonly property var al: PrototypeState.getAlarm(PrototypeState.selectedAlarmId)
    readonly property bool isCritical: al && al.priority === "CRÍTICA"
    readonly property bool isHigh: al && al.priority === "ALTA"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 18

        // Tarjeta izquierda: plantilla completa de alarma (RF-07) + mini-tendencia (C6 Tarea 3)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radiusCard
            color: isCritical ? Theme.criticalBg : (isHigh ? Theme.highBg : Theme.warningBg)
            border.color: isCritical ? Theme.criticalBorder : (isHigh ? Theme.highBorder : Theme.warningBorder)
            border.width: 2.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12

                RowLayout {
                    spacing: 12
                    AppIcon {
                        name: isCritical ? "alert-triangle" : (isHigh ? "alert-diamond" : "info-circle")
                        iconColor: isCritical ? Theme.criticalMain : (isHigh ? Theme.highMain : Theme.warningMain)
                        implicitWidth: 42; implicitHeight: 42
                    }
                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: al ? (al.priority + " · " + al.id) : ""
                            font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                            color: isCritical ? Theme.criticalMain : (isHigh ? Theme.highMain : Theme.warningMain)
                        }
                        Text {
                            text: al ? al.title : ""
                            font.family: Theme.fontFamily; font.pixelSize: 28; font.bold: true; color: Theme.textPrimary
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "Lista de alarmas"
                        onClicked: PrototypeState.currentRoute = "alarms"
                    }
                }

                Text {
                    text: al ? (al.greenhouseLabel + " · " + al.sectorOrDevice) : ""
                    font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
                }

                // Valor actual + umbral + tendencia (CAM-03)
                RowLayout {
                    spacing: 14
                    AppIcon { name: "thermometer"; iconColor: Theme.textPrimary; implicitWidth: 26; implicitHeight: 26 }
                    Text {
                        text: al ? al.currentValue : ""
                        font.family: Theme.fontFamily; font.pixelSize: 34; font.bold: true; color: Theme.textPrimary
                    }
                    Text {
                        text: al ? ("(" + al.threshold + ")") : ""
                        font.family: Theme.fontFamily; font.pixelSize: 17; color: Theme.textSecondary
                    }
                    Rectangle {
                        radius: 12; color: Theme.bgSurface; border.color: Theme.borderDefault
                        implicitHeight: 28; implicitWidth: trTxt.implicitWidth + 18
                        Text { id: trTxt; anchors.centerIn: parent; text: al ? al.trend : ""; font.pixelSize: 13; font.bold: true; color: Theme.criticalMain }
                    }
                }

                Text {
                    text: al ? ("Activa desde las " + al.since + (al.acknowledged ? (" · Reconocida por " + al.acknowledgedBy + " a las " + al.acknowledgedAt) : " · Sin reconocer")) : ""
                    font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: al && al.acknowledged
                    color: Theme.textSecondary
                }

                // Mini-tendencia de la última hora (C6 Tarea 3 + CAM-03)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 92
                    radius: 10
                    color: Theme.bgSurface
                    border.color: Theme.borderDefault

                    Canvas {
                        anchors.fill: parent
                        anchors.margins: 10
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width, h = height
                            // Umbral 8 C
                            ctx.strokeStyle = "#C62828"
                            ctx.lineWidth = 1.5
                            ctx.setLineDash([5, 4])
                            ctx.beginPath()
                            ctx.moveTo(0, h * 0.62)
                            ctx.lineTo(w, h * 0.62)
                            ctx.stroke()
                            ctx.setLineDash([])
                            // Curva descendente ultima hora
                            ctx.strokeStyle = "#181A1F"
                            ctx.lineWidth = 2.5
                            ctx.beginPath()
                            ctx.moveTo(0, h * 0.22)
                            ctx.bezierCurveTo(w * 0.35, h * 0.28, w * 0.70, h * 0.50, w - 8, h * 0.74)
                            ctx.stroke()
                            // Punto actual
                            ctx.fillStyle = "#C62828"
                            ctx.beginPath()
                            ctx.arc(w - 8, h * 0.74, 5, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }

                    Text {
                        anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 8
                        text: "Mini-tendencia última hora · Umbral 8 °C (línea roja)"
                        font.pixelSize: 11; color: Theme.textSecondary
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 2; color: isCritical ? Theme.criticalBorder : Theme.borderDefault; opacity: 0.5 }

                // Acción recomendada en lenguaje agrícola (RF-07)
                Text {
                    Layout.fillWidth: true
                    text: "Qué hacer: " + (al ? al.recommendedAction : "")
                    font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary
                    wrapMode: Text.WordWrap
                }

                // Información de escalado y protección automática (RF-18, RF-19)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: escTxt.implicitHeight + 14
                    radius: 8
                    color: Theme.bgSurface
                    border.color: Theme.borderDefault
                    Text {
                        id: escTxt
                        anchors.fill: parent; anchors.margins: 8
                        text: al ? ("Escalado: " + al.escalationText) : ""
                        font.pixelSize: 13; font.bold: true; color: Theme.textSecondary
                        wrapMode: Text.WordWrap
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Columna derecha: dos botones gigantes y separados para uso con guantes (RNF-02, HTA 1 error 4.1)
        ColumnLayout {
            Layout.preferredWidth: PrototypeState.isPanel ? 310 : 380
            Layout.fillHeight: true
            spacing: 24

            // Botón 1: Ejecutar acción recomendada (pasa siempre por CM Confirmación - RF-09)
            Rectangle {
                id: execBtn
                Layout.fillWidth: true
                Layout.preferredHeight: 190
                radius: Theme.radiusCard
                readonly property bool allowed: PrototypeState.canExecuteEmergencyAction(al)
                color: allowed ? (isCritical ? Theme.criticalMain : Theme.bgDark) : "#9CA3AF"

                MouseArea {
                    anchors.fill: parent
                    enabled: execBtn.allowed
                    cursorShape: execBtn.allowed ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                    onClicked: {
                        PrototypeState.requestConfirm(
                            "Confirmar acción recomendada (" + al.id + ")",
                            al.recommendedAction + "\nInvernadero afectado: " + al.greenhouseLabel + ".",
                            "El invernadero pasará a modo Manual y la alarma quedará reconocida.",
                            "Ejecutar ahora",
                            true,
                            function() { PrototypeState.executeRecommendedForAlarm(al.id); }
                        )
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 32
                    spacing: 12
                    AppIcon { Layout.alignment: Qt.AlignHCenter; name: "flame"; iconColor: "#FFFFFF"; implicitWidth: 44; implicitHeight: 44 }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: "Ejecutar acción\nrecomendada"
                        font.family: Theme.fontFamily; font.pixelSize: 22; font.bold: true; color: "#FFFFFF"
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: execBtn.allowed ? "Pedirá confirmación antes de actuar" : "Sin permiso en este rol"
                        font.pixelSize: 12; color: "#F3F4F6"
                    }
                }
            }

            // Enlace secundario al invernadero o al componente (instalador)
            Button {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                text: PrototypeState.canDiagnoseAndInhibit() ? "Ir al diagnóstico de infraestructura (C12)" : "Abrir detalle del invernadero (C2)"
                font.pixelSize: 14; font.bold: true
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
                Layout.preferredHeight: 135
                radius: Theme.radiusCard
                color: al && al.acknowledged ? Theme.normalBg : Theme.bgSurface
                border.color: al && al.acknowledged ? Theme.normalMain : Theme.borderStrong
                border.width: 2.5

                MouseArea {
                    anchors.fill: parent
                    enabled: al && !al.acknowledged
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: PrototypeState.acknowledgeAlarm(al.id)
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    AppIcon {
                        Layout.alignment: Qt.AlignHCenter
                        name: al && al.acknowledged ? "check-circle" : "bell"
                        iconColor: al && al.acknowledged ? Theme.normalMain : Theme.textPrimary
                        implicitWidth: 32; implicitHeight: 32
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: al && al.acknowledged ? "Alarma reconocida" : "Silenciar y reconocer"
                        font.family: Theme.fontFamily; font.pixelSize: 20; font.bold: true
                        color: al && al.acknowledged ? Theme.normalMain : Theme.textPrimary
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: al && al.acknowledged
                              ? ("Por " + al.acknowledgedBy + " · sigue visible mientras dure la condición")
                              : "Detiene el sonido · NO activa la calefacción"
                        font.pixelSize: 12; color: Theme.textSecondary
                    }
                }
            }
        }
    }
}
