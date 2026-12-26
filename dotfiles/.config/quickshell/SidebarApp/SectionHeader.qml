import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.CustomTheme

// Clickable section title with a chevron that collapses/expands the section.
// The owner binds its content's `visible` to `expanded`.
//
// With `resettable` set, a reset button sits left of the chevron. It asks for
// confirmation: the first click arms it (the icon turns red for 3 seconds),
// a second click within that time emits resetRequested().
Item {
    id: root

    property string title: ""
    property bool expanded: true
    property bool resettable: false
    // Set by the owner while a reset is running: the button shows it is busy
    // and ignores clicks.
    property bool resetting: false

    signal resetRequested()

    Layout.fillWidth: true
    implicitHeight: row.implicitHeight

    // Declared before the row so the reset button inside the row gets its own
    // clicks instead of toggling the section.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded
    }

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 10

        Text {
            text: root.title
            color: Theme.primary
            font.family: "Fira Sans"
            font.weight: Font.DemiBold
            font.pixelSize: 18
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        Text {
            text: root.resetting ? "Resetting…" : "Click again to reset"
            visible: resetButton.armed || root.resetting
            color: root.resetting ? Theme.primary : Theme.error
            font.family: Theme.fontFamily
            font.pixelSize: 12
            Layout.alignment: Qt.AlignVCenter
        }

        Item {
            id: resetButton
            visible: root.resettable
            property bool armed: false
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18

            Timer {
                id: disarmTimer
                interval: 3000
                onTriggered: resetButton.armed = false
            }

            Image {
                anchors.fill: parent
                source: "../shared/icons/reset.svg"
                sourceSize.width: 18
                sourceSize.height: 18
                fillMode: Image.PreserveAspectFit
                opacity: root.resetting ? 0.4 : (resetMouse.containsMouse || resetButton.armed ? 1 : 0.7)
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: resetButton.armed ? Theme.error : Theme.primary
                }
            }

            MouseArea {
                id: resetMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: root.resetting ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: {
                    if (root.resetting)
                        return
                    if (!resetButton.armed) {
                        resetButton.armed = true
                        disarmTimer.restart()
                        return
                    }
                    resetButton.armed = false
                    disarmTimer.stop()
                    root.resetRequested()
                }
            }
        }

        Image {
            source: "../shared/icons/chevron-right.svg"
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            Layout.rightMargin: 6
            sourceSize.width: 18
            sourceSize.height: 18
            fillMode: Image.PreserveAspectFit
            rotation: root.expanded ? 90 : 0
            Behavior on rotation { NumberAnimation { duration: 150 } }
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: Theme.primary
            }
        }
    }
}
