import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Ventana principal del prototipo navegable (Entrega 4 · Sin lógica de simulador)
// Soporta conmutación en caliente entre Panel táctil (1024 x 600) y PC de oficina (1920 x 1080)
ApplicationWindow {
    id: win
    visible: true
    title: PrototypeState.isPanel
           ? "Invernaderos IHM — Panel táctil caseta (1024 × 600)"
           : "Invernaderos IHM — Ordenador de oficina (1920 × 1080)"

    width: PrototypeState.isPanel ? 1024 : 1440
    height: PrototypeState.isPanel ? 600 : 860
    minimumWidth: 1024
    minimumHeight: 600
    color: Theme.bgPage

    // C0. Inicio de sesión cuando no hay usuario activo
    LoginView {
        anchors.fill: parent
        visible: !PrototypeState.loggedIn
    }

    // Estructura principal tras iniciar sesión: Barra transversal + Menú lateral + Contenedor activo
    ColumnLayout {
        anchors.fill: parent
        visible: PrototypeState.loggedIn
        spacing: 0

        AlarmStatusBar {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // Q-01: dentro de un RowLayout hay que fijar el ancho preferido; si no, el menú se queda estrecho
            SideNav {
                Layout.fillHeight: true
                Layout.fillWidth: false
                Layout.preferredWidth: PrototypeState.isPanel ? 114 : 236
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                OverviewView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "overview"
                }

                GreenhouseDetailView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "detail"
                }

                ProposalsView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "proposals"
                }

                AlarmsListView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "alarms"
                }

                AlarmDetailView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "alarmDetail"
                }

                TrendsHistoryView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "trends"
                }

                ScheduleThresholdsView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "schedule"
                }

                InfrastructureView {
                    anchors.fill: parent
                    visible: PrototypeState.currentRoute === "infrastructure"
                }
            }
        }
    }

    // CM. Diálogo modal único compartido para acciones críticas (RF-09)
    ConfirmDialog {}

    // Aviso temporal no intrusivo (realimentación visual inmediata < 1 s · RNF-04)
    Rectangle {
        visible: PrototypeState.toastVisible
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        z: 300
        radius: 22
        color: Theme.bgDark
        implicitHeight: 40
        implicitWidth: Math.min(parent.width - 40, toastTxt.implicitWidth + 36)

        Text {
            id: toastTxt
            anchors.centerIn: parent
            text: PrototypeState.toastMessage
            color: "#FFFFFF"
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.bold: true
            elide: Text.ElideRight
        }

        Timer {
            interval: 3500
            running: PrototypeState.toastVisible
            onTriggered: PrototypeState.toastVisible = false
        }
    }
}
