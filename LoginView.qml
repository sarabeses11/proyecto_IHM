import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C0. Inicio de sesión: identifica usuario, rol (RF-15) y plataforma de demostración (RNF-01)
Rectangle {
    color: Theme.bgPage

    property string chosenPlatform: PrototypeState.platformMode

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width - 40, 760)
        implicitHeight: col.implicitHeight + 48
        radius: 18
        color: Theme.bgSurface
        border.color: Theme.borderDefault
        border.width: 1.5

        ColumnLayout {
            id: col
            anchors.fill: parent
            anchors.margins: 28
            spacing: 20

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12
                AppIcon { name: "greenhouse"; iconColor: Theme.textPrimary; implicitWidth: 40; implicitHeight: 40 }
                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "Supervisión de Invernaderos"
                        font.family: Theme.fontFamily; font.pixelSize: 24; font.bold: true; color: Theme.textPrimary
                    }
                    Text {
                        text: "Prototipo navegable QML (Entrega 4 · Sin lógica de simulador)"
                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary
                    }
                }
            }

            // Selector de plataforma (Panel 1024x600 vs PC 1920x1080)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "1. Selecciona la plataforma de prueba (RNF-01)"
                    font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Repeater {
                        model: [
                            { id: "panel", title: "Panel táctil de caseta", subtitle: "1024 × 600 · Botones grandes para guantes" },
                            { id: "pc", title: "Ordenador de oficina", subtitle: "1920 × 1080 · Vista compuesta, gráficas y edición" }
                        ]
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 66
                            radius: Theme.radiusButton
                            color: chosenPlatform === modelData.id ? Theme.bgDark : Theme.bgSurface
                            border.color: chosenPlatform === modelData.id ? Theme.bgDark : Theme.borderDefault
                            border.width: 2
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    chosenPlatform = modelData.id
                                    PrototypeState.platformMode = modelData.id
                                }
                            }
                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.title
                                    font.family: Theme.fontFamily; font.pixelSize: 15; font.bold: true
                                    color: chosenPlatform === modelData.id ? "#FFFFFF" : Theme.textPrimary
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.subtitle
                                    font.family: Theme.fontFamily; font.pixelSize: 12
                                    color: chosenPlatform === modelData.id ? "#D1D5DB" : Theme.textSecondary
                                }
                            }
                        }
                    }
                }
            }

            // Selector de usuario y rol (RF-15)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "2. Inicia sesión con un perfil de usuario (RF-15)"
                    font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true; color: Theme.textPrimary
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Repeater {
                        model: [
                            { role: "agricultor", name: "Antonio", desc: "Agricultor", perms: "Supervisar, proponer, reconocer y emergencia AL-01" },
                            { role: "operaria", name: "Lucía", desc: "Operaria de planta", perms: "Control manual, aprobar propuestas, programar y umbrales" },
                            { role: "instalador", name: "Raúl", desc: "Instalador", perms: "Infraestructura, diagnóstico, conmutar auxiliar e inhibir" }
                        ]
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 132
                            radius: Theme.radiusCard
                            color: maRole.containsMouse ? "#F3F4F6" : Theme.bgSurface
                            border.color: Theme.borderStrong
                            border.width: 1.5

                            MouseArea {
                                id: maRole
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: PrototypeState.loginAs(modelData.role, chosenPlatform)
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 6
                                RowLayout {
                                    spacing: 8
                                    AppIcon { name: "user"; iconColor: Theme.textPrimary; implicitWidth: 22; implicitHeight: 22 }
                                    Text { text: modelData.name; font.family: Theme.fontFamily; font.pixelSize: 18; font.bold: true; color: Theme.textPrimary }
                                }
                                Text { text: modelData.desc; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.infoMain }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.perms
                                    font.family: Theme.fontFamily; font.pixelSize: 12; color: Theme.textSecondary
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
