import Quickshell
import Quickshell.Io
import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import QtQuick.Effects
import qs.CustomTheme

ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: 20

    property bool isOpen: false
    property int screenCount: 1
    property var brightnessValues: ({})
    property bool expanded: true

    function parseStatus(text: string): void {
        let count = 1;
        let values = {};
        if (text.length > 0) {
            for (let line of text.split("\n")) {
                if (line.startsWith("displays=")) {
                    let c = parseInt(line.slice(9));
                    if (!isNaN(c))
                        count = c;
                } else if (line.startsWith("display")) {
                    let eq = line.indexOf("=");
                    let idx = parseInt(line.slice(7, eq));
                    let val = parseInt(line.slice(eq + 1));
                    if (!isNaN(idx) && !isNaN(val))
                        values[idx] = val;
                }
            }
        }
        root.brightnessValues = values;
        root.screenCount = count;
    }

    Process {
        id: brightnessStatus
        command: ["bash", "-c", "~/.config/hypr/scripts/brightness.sh status"]
        // DDC/CI reads hold the NVIDIA driver's RM lock and can stall every GPU
        // client. Only read while the panel is open, never on a timer. The
        // brightness.sh cache (15-30s TTL) makes reopening instant.
        running: root.isOpen

        stdout: StdioCollector {
            onStreamFinished: {
                root.parseStatus(this.text.trim());
            }
        }
    }

    SectionHeader {
        title: "Brightness"
        expanded: root.expanded
        onExpandedChanged: root.expanded = expanded
    }

    Repeater {
        model: root.screenCount

        delegate: RowLayout {
            Layout.fillWidth: true
            visible: root.expanded
            spacing: 15

            RowLayout {
                spacing: 6
                Layout.alignment: Qt.AlignVCenter

                Image {
                    source: "../shared/icons/brightness.svg"
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                    sourceSize.width: 20
                    sourceSize.height: 20
                    fillMode: Image.PreserveAspectFit
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1.0
                        colorizationColor: Theme.primary
                    }
                }

                Text {
                    text: "" + (index + 1)
                    color: Theme.primary
                    font.family: "monospace"
                    font.pixelSize: 14
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            Slider {
                id: brightnessSlider
                Layout.fillWidth: true
                from: 0
                to: 100
                value: 50 // Default

                function applyCached(): void {
                    if (brightnessSlider.pressed)
                        return;
                    let v = root.brightnessValues[index + 1];
                    if (v !== undefined)
                        brightnessSlider.value = v;
                }

                // Show the cached value as soon as the row appears or a new
                // snapshot arrives; applyCached skips updates while dragging.
                Component.onCompleted: brightnessSlider.applyCached()

                Connections {
                    target: root
                    function onBrightnessValuesChanged() {
                        brightnessSlider.applyCached()
                    }
                }

                // Reflect the drag immediately so the slider never snaps back,
                // and commit to hardware + cache only on release.
                onMoved: {
                    root.brightnessValues[index + 1] = Math.round(value);
                }
                onPressedChanged: {
                    if (!pressed) {
                        Quickshell.execDetached(["bash", "-c",
                            "~/.config/hypr/scripts/brightness.sh set-display " + (index + 1) + " " + Math.round(value)]);
                    }
                }

                background: Rectangle {
                    x: brightnessSlider.leftPadding
                    y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                    implicitWidth: 200
                    implicitHeight: 6
                    width: brightnessSlider.availableWidth
                    height: implicitHeight
                    radius: 3
                    color: Theme.background
                    border.color: Theme.primary
                    border.width: 1

                    Rectangle {
                        width: brightnessSlider.visualPosition * parent.width
                        height: parent.height
                        color: Theme.primary
                        radius: 3
                    }
                }

                handle: Rectangle {
                    x: brightnessSlider.leftPadding + brightnessSlider.visualPosition * (brightnessSlider.availableWidth - width)
                    y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                    implicitWidth: 16
                    implicitHeight: 16
                    radius: 8
                    color: brightnessSlider.pressed ? Theme.background : Theme.primary
                    border.color: Theme.primary
                    border.width: 1
                }
            }
        }
    }
}