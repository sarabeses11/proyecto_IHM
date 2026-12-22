import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Menú principal de navegación global adaptado a Panel (botones grandes) y PC (lista con etiquetas)
Rectangle {
    id: nav
    implicitWidth: PrototypeState.isPanel ? 114 : 236
    color: Theme.bgSurface

    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: Theme.borderDefault
    }

    readonly property color alarmBadgeBg: {
        if (PrototypeState.criticalAlarmCount > 0) return Theme.criticalBadgeBg
        if (PrototypeState.highAlarmCount > 0) return Theme.highBadgeBg
        return Theme.warningBadgeBg
    }
    readonly property color alarmBadgeText: {
        if (PrototypeState.criticalAlarmCount > 0) return Theme.criticalBadgeText
        if (PrototypeState.highAlarmCount > 0) return Theme.highBadgeText
        return Theme.warningBadgeText
    }

    readonly property var panelItems: [
        { route: "overview", label: "Inicio", icon: "home", badge: 0, visible: true },
        { route: "alarms", label: "Alarmas", icon: "bell", badge: PrototypeState.criticalAlarmCount + PrototypeState.highAlarmCount + PrototypeState.warningAlarmCount, visible: true },
        { route: "proposals", label: "Propuestas", icon: "proposal", badge: PrototypeState.pendingProposalsCount, visible: true },
        { route: "trends", label: "Tendencias", icon: "chart", badge: 0, visible: true },
        { route: "infrastructure", label: "Red / Diag.", icon: "network", badge: 0, visible: PrototypeState.canAccessInfrastructure() }
    ]

    readonly property var pcItems: [
        { route: "overview", label: "Vista general", icon: "home", badge: 0, visible: true },
        { route: "alarms", label: "Alarmas", icon: "bell", badge: PrototypeState.criticalAlarmCount + PrototypeState.highAlarmCount + PrototypeState.warningAlarmCount, visible: true },
        { route: "proposals", label: "Propuestas", icon: "proposal", badge: PrototypeState.pendingProposalsCount, visible: true },
        { route: "trends", label: "Tendencias e histórico", icon: "chart", badge: 0, visible: true },
        { route: "schedule", label: "Programación y umbrales", icon: "calendar", badge: 0, visible: true },
        { route: "infrastructure", label: "Infraestructura", icon: "network", badge: 0, visible: PrototypeState.canAccessInfrastructure() }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: PrototypeState.isPanel ? 8 : 12
        spacing: PrototypeState.isPanel ? 10 : 6

        Repeater {
            model: PrototypeState.isPanel ? nav.panelItems : nav.pcItems

            delegate: Rectangle {
                id: navBtn
                visible: modelData.visible
                Layout.fillWidth: true
                Layout.preferredHeight: PrototypeState.isPanel ? 82 : 46
                radius: Theme.radiusButton
                readonly property bool active: PrototypeState.currentRoute === modelData.route ||
                                               (modelData.route === "overview" && PrototypeState.currentRoute === "detail") ||
                                               (modelData.route === "alarms" && PrototypeState.currentRoute === "alarmDetail")

                color: navBtn.active ? (PrototypeState.isPanel ? "#ECEFF3" : Theme.bgSidebarActive) : (ma.containsMouse ? "#F3F4F6" : "transparent")
                border.color: (navBtn.active && PrototypeState.isPanel) ? Theme.borderStrong : "transparent"
                border.width: (navBtn.active && PrototypeState.isPanel) ? 2 : 0

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PrototypeState.currentRoute = modelData.route
                }

                // Diseño vertical para Panel táctil (guantes)
                ColumnLayout {
                    visible: PrototypeState.isPanel
                    anchors.centerIn: parent
                    spacing: 4

                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        width: 28; height: 28
                        AppIcon {
                            anchors.centerIn: parent
                            name: modelData.icon
                            iconColor: navBtn.active ? Theme.textPrimary : Theme.textSecondary
                            implicitWidth: 26; implicitHeight: 26
                        }
                        Rectangle {
                            visible: modelData.badge > 0
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: -4
                            anchors.rightMargin: -10
                            width: 20; height: 20; radius: 10
                            color: modelData.route === "alarms" ? nav.alarmBadgeBg : Theme.infoMain
                            Text {
                                anchors.centerIn: parent
                                text: modelData.badge
                                color: modelData.route === "alarms" ? nav.alarmBadgeText : "#FFF"
                                font.pixelSize: 12
                                font.bold: true
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: modelData.label
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: navBtn.active
                        color: navBtn.active ? Theme.textPrimary : Theme.textSecondary
                    }
                }

                // Diseño horizontal para PC de oficina
                RowLayout {
                    visible: !PrototypeState.isPanel
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 10
                    spacing: 10

                    AppIcon {
                        name: modelData.icon
                        iconColor: navBtn.active ? Theme.textOnDark : Theme.textSecondary
                        implicitWidth: 20; implicitHeight: 20
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.label
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.bold: navBtn.active
                        color: navBtn.active ? Theme.textOnDark : Theme.textPrimary
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        visible: modelData.badge > 0
                        width: 22; height: 22; radius: 11
                        color: modelData.route === "alarms" ? nav.alarmBadgeBg : Theme.infoMain
                        Text {
                            anchors.centerIn: parent
                            text: modelData.badge
                            color: modelData.route === "alarms" ? nav.alarmBadgeText : "#FFF"
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Acceso rápido a Programación (solo consulta) desde Panel
        Rectangle {
            visible: PrototypeState.isPanel
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            radius: Theme.radiusButton
            color: PrototypeState.currentRoute === "schedule" ? "#ECEFF3" : "transparent"
            border.color: Theme.borderDefault
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: PrototypeState.currentRoute = "schedule"
            }
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 2
                AppIcon { Layout.alignment: Qt.AlignHCenter; name: "calendar"; iconColor: Theme.textSecondary; implicitWidth: 18; implicitHeight: 18 }
                Text { Layout.alignment: Qt.AlignHCenter; text: "Programación"; font.pixelSize: 13; color: Theme.textSecondary }
            }
        }
    }
}
