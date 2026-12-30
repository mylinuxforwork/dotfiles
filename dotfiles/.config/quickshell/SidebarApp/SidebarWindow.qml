import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import qs.CustomTheme

PanelWindow {
    id: root

    // --- WAYLAND CONFIGURATION ---
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: WlrLayershell.Ignore

    implicitWidth: 420 // 380 + 40
    color: "transparent"

    property bool isHyprlandSettingsInstalled: false
    property bool isHyprsunsetInstalled: false

    // Collapsible sidebar sections (state kept while Quickshell runs).
    property bool widgetsExpanded: false
    property bool systemExpanded: false
    property bool appearanceExpanded: true

    anchors {
        right: true
        top: true
        bottom: true
    }

    margins {
        top: 0
        bottom: 0
    }

    // --- CLICK OUTSIDE TO CLOSE (Native Hyprland) ---
    HyprlandFocusGrab {
        windows: [root]
        active: root.isOpen
        onCleared: {
            if (root.isOpen) {
                root.isOpen = false
            }
        }
    }

    // --- ESCAPE KEY LISTENER ---
    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (root.isOpen) {
                root.isOpen = false
            }
        }
    }

    // --- ANIMATION LOGIC ---
    property bool isOpen: false

    // --- SECTION RESET ---
    // The reset buttons in the Appearance / Widgets / System headers run
    // ml4w-sidebar-reset <section>. The switches read their state through
    // Processes and Timers bound to `isOpen && !resetting`, so pulsing
    // `resetting` while the script runs makes them all re-read the reset
    // values when it finishes.
    property bool resetting: false
    property string resetSection: ""

    function runSectionReset(section) {
        if (root.resetting)
            return
        root.resetSection = section
        root.resetting = true
        resetProc.command = ["bash", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-sidebar-reset", section]
        resetProc.running = true
    }

    Process {
        id: resetProc
        onExited: (code) => {
            console.log("Sidebar reset " + root.resetSection + " finished: " + code)
            root.resetting = false
            root.resetSection = ""
        }
    }
    visible: isOpen || slideAnim.running

    margins { right: root.currentMargin }
    property real currentMargin: isOpen ? 0 : -470

    Behavior on currentMargin {
        NumberAnimation {
            id: slideAnim
            duration: 350
            easing.type: Easing.OutQuint
        }
    }

    IpcHandler {
        target: "sidebar"
        function toggle(): void { root.isOpen = !root.isOpen }
        function open(): void { root.isOpen = true }
        function close(): void { root.isOpen = false }
        function isOpen(): bool { return root.isOpen }
    }

    Process {
        command: ["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-command-exists hyprmod"]
        running: root.visible

        stdout: StdioCollector {
            onStreamFinished: {
                console.log(this.text.trim())
                root.isHyprlandSettingsInstalled = (this.text.trim() === "0")
            }
        }
    }

    Process {
        command: ["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-command-exists hyprsunset"]
        running: root.visible

        stdout: StdioCollector {
            onStreamFinished: {
                root.isHyprsunsetInstalled = (this.text.trim() === "0")
            }
        }
    }

    // --- REUSABLE COMPONENTS ---
    component ML4WMenuItem: MenuItem {
        id: control
        contentItem: Text {
            text: control.text
            font.family: Theme.fontFamily
            font.pixelSize: 14
            color: control.highlighted ? Theme.background : Theme.primary
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            implicitWidth: 200
            implicitHeight: 36
            color: control.highlighted ? Theme.primary : "transparent"
            radius: 4
        }
    }

    component ML4WButton: Button {
        Layout.fillWidth: true
        background: Rectangle {
            color: "transparent"
            border.color: Theme.primary
            border.width: 1
            radius: 10
        }
        contentItem: Text {
            text: parent.text
            font.family: Theme.fontFamily
            font.pixelSize: 16
            color: Theme.primary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            padding: 8
        }
    }

    component ML4WSwitch: Switch {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 48
        implicitHeight: 26
        indicator: Rectangle {
            implicitWidth: 48
            implicitHeight: 26
            radius: 13
            color: parent.checked ? Theme.primary : Theme.background
            border.color: Theme.primary
            border.width: 1
            Rectangle {
                x: parent.parent.checked ? parent.width - width - 2 : 2
                y: 2
                implicitWidth: 22
                implicitHeight: 22
                radius: 11
                color: parent.parent.checked ? Theme.background : Theme.on_primary
                Behavior on x { NumberAnimation { duration: 150 } }
            }
        }
    }

    component SettingsWheel: Button {
        implicitWidth: 28
        implicitHeight: 28
        background: Rectangle { color: "transparent" }
        contentItem: Item {
            Image {
                anchors.centerIn: parent
                source: "../shared/icons/settings.svg"
                width: 18
                height: 18
                sourceSize.width: 18
                sourceSize.height: 18
                fillMode: Image.PreserveAspectFit
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: Theme.primary
                }
            }
        }
    }

    // Supports text glyphs (iconTxt) for MPRIS controls and SVG files (iconSrc) for sidebar icons
    component ActionIcon: Button {
        property string iconTxt: ""
        property string iconSrc: ""
        implicitWidth: 28
        implicitHeight: 28
        background: Rectangle { color: "transparent" }
        contentItem: Item {
            Text {
                anchors.centerIn: parent
                text: iconTxt
                visible: iconSrc === ""
                color: Theme.primary
                font.family: "monospace"
                font.pixelSize: 18
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
            Image {
                anchors.centerIn: parent
                source: iconSrc
                width: 18
                height: 18
                sourceSize.width: 18
                sourceSize.height: 18
                visible: iconSrc !== ""
                fillMode: Image.PreserveAspectFit
                layer.enabled: iconSrc !== ""
                layer.effect: MultiEffect {
                    colorization: 1.0
                    colorizationColor: Theme.primary
                }
            }
        }
    }

    // ==========================================
    // MAIN PANEL BACKGROUND
    // ==========================================
    Item {
        anchors.fill: parent
        anchors.margins: 20
        // Below a full-width status bar instead of over it.
        anchors.topMargin: 20 + (Theme.statusbarFullWidth ? Theme.statusbarFullWidthOffset : 0)

        RectangularShadow {
            // Hidden while blur is on: the blur would end in a hard edge
            // around the panel (see Theme.blurEnabled).
            visible: !Theme.blurEnabled
            id: shadow
            anchors.fill: mainBgRect
            radius: mainBgRect.radius
            blur: 15
            color: Qt.rgba(Theme.shadow.r, Theme.shadow.g, Theme.shadow.b, 0.4)
        }

        // Only the background is transparent; the global Opacity slider
        // (Theme.backgroundOpacity) overrides the 0.95 default. The border
        // follows it or stays at 80% (Transparent Border switch).
        PanelBackground {
            id: mainBgRect
            anchors.fill: parent
            radius: 10
            borderWidth: 2
            fillOpacity: Theme.surfaceOpacity(0.95)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // --- TOP BAR (Light/Dark, Screenshot, Color Picker & Keybinds) ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ActionIcon {
                    iconSrc: "../shared/icons/darklight.svg"
                    onClicked: {
                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-toggle-theme"])
                    }
                }

                ActionIcon {
                    iconSrc: "../shared/icons/picker.svg"
                    onClicked: {
                        root.isOpen = false
                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/settings/hyprpicker.sh"])
                    }
                }

                ActionIcon {
                    iconSrc: "../shared/icons/screenshot.svg"
                    onClicked: {
                        root.isOpen = false
                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/hypr/scripts/screenshot.sh"])
                    }
                }

                Item { Layout.fillWidth: true }

                ML4WButton {
                    text: "Keybinds"
                    Layout.fillWidth: false
                    onClicked: {
                        root.isOpen = false
                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/hypr/scripts/keybindings.sh"])
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.primary; opacity: 0.3 }

            // --- THREE BUTTONS ROW ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ML4WButton {
                    text: "Welcome"
                    onClicked: {
                        root.isOpen = false
                        Quickshell.execDetached(["bash", "-c", "qs ipc call welcome toggle"])
                    }
                }
                ML4WButton {
                    text: "Settings"
                    onClicked: {
                        root.isOpen = false
                        // Quickshell.execDetached(["kitty", "--class", "dotfiles-floating", "-e", "ml4w-dotfiles-settings", "com.ml4w.dotfiles"])
                        Quickshell.execDetached(["bash", "-c", "qs -p " + Quickshell.env("HOME") + "/.local/share/ml4w-dotfiles-settings/quickshell ipc call settings toggle"])
                    }
                }
                ML4WButton {
                    text: "HyprMod"
                    visible: root.isHyprlandSettingsInstalled
                    onClicked: {
                        root.isOpen = false
                        Quickshell.execDetached(["hyprmod"])
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.primary; opacity: 0.3 }

            // --- SCROLLABLE CONTENT ---
            ScrollView {
                id: scrollView
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: mainContentColumn.implicitHeight // Tells ScrollView how tall the inner content truly is
                clip: true

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    interactive: true
                    contentItem: Rectangle {
                        implicitWidth: 6; radius: 3; color: Theme.primary
                        opacity: parent.pressed ? 1.0 : (parent.active ? 0.8 : 0.4)
                    }
                }

                ColumnLayout {
                    id: mainContentColumn
                    width: scrollView.width
                    spacing: 20

                    // --- SLIDERS (Loudness & Brightness) ---
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 20

                        // LOUDNESS SLIDER
                        SoundControls {
                            id: soundControls
                            isOpen: root.isOpen
                        }

                        // --- MPRIS PLAYERS (part of the Sound section) ---
                        ListView {
                            id: mprisListView
                            Layout.fillWidth: true

                            // Dynamically scale based on players, up to 210px (max 2 players)
                            Layout.preferredHeight: contentHeight
                            Layout.maximumHeight: 210

                            spacing: 10
                            clip: true

                            model: Mpris.players.values
                            visible: soundControls.expanded && Mpris.players.values.length > 0

                            // Force disable scrolling entirely unless there are 3+ players
                            interactive: mprisListView.count > 2

                            ScrollBar.vertical: ScrollBar {
                                // Explicitly hide the scrollbar unless there are 3+ players
                                policy: mprisListView.count > 2 ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                                interactive: true
                                contentItem: Rectangle {
                                    implicitWidth: 6; radius: 3; color: Theme.primary
                                    opacity: parent.pressed ? 1.0 : (parent.active ? 0.8 : 0.4)
                                }
                            }

                            delegate: Rectangle {
                                id: playerCard
                                property var player: modelData

                                // Full width like the sliders; only leave room for
                                // the scrollbar when it is shown (3+ players).
                                width: mprisListView.width - (mprisListView.count > 2 ? 16 : 0)
                                implicitHeight: 100

                                radius: 10
                                color: Theme.background
                                border.color: Theme.primary
                                border.width: 1
                                clip: true

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 15

                                    // Cover Art Block
                                    Rectangle {
                                        implicitWidth: 80
                                        implicitHeight: 80
                                        radius: 8
                                        color: "transparent"
                                        border.color: Theme.primary
                                        border.width: 1
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            source: player.trackArtUrl ? player.trackArtUrl : ""
                                            fillMode: Image.PreserveAspectCrop
                                            visible: player.trackArtUrl !== ""
                                        }
                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰝚" // Music note icon (fallback)
                                            font.family: "monospace"
                                            font.pixelSize: 32
                                            color: Theme.primary
                                            visible: !player.trackArtUrl || player.trackArtUrl === ""
                                        }
                                    }

                                    // Track Info & Controls
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        spacing: 5

                                        Text {
                                            Layout.fillWidth: true
                                            text: player.trackTitle ? player.trackTitle : (player.identity ? player.identity : "No Media Playing")
                                            color: Theme.primary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 16
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: {
                                                if (player.trackArtist) return player.trackArtist;
                                                if (player.trackArtists && player.trackArtists.length > 0) return player.trackArtists[0];
                                                return "Unknown Artist";
                                            }
                                            color: Theme.on_background
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 13
                                            elide: Text.ElideRight
                                            opacity: 0.8
                                        }

                                        Item { Layout.fillHeight: true }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 15

                                            Item { Layout.fillWidth: true }

                                            ActionIcon {
                                                iconTxt: "󰒮"
                                                implicitWidth: 32
                                                implicitHeight: 32
                                                onClicked: player.previous()
                                            }

                                            ActionIcon {
                                                iconTxt: player.isPlaying ? "󰏤" : "󰐊"
                                                implicitWidth: 32
                                                implicitHeight: 32
                                                onClicked: player.isPlaying = !player.isPlaying
                                            }

                                            ActionIcon {
                                                iconTxt: "󰒭"
                                                implicitWidth: 32
                                                implicitHeight: 32
                                                onClicked: player.next()
                                            }

                                            Item { Layout.fillWidth: true }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 1
                            color: Theme.primary
                            opacity: 0.3
                            visible: brightnessControls.visible
                        }

                        // BRIGHTNESS SLIDER
                        BrightnessControls {
                            id: brightnessControls
                            isOpen: root.isOpen
                        }

                        // BLUE LIGHT FILTER (HYPRSUNSET) TOGGLE
                        // Temporary status switch mirroring the SUPER+SHIFT+H
                        // keybinding: it just starts/kills hyprsunset, nothing
                        // is persisted, so the state is gone after a restart.
                        RowLayout {
                            Layout.fillWidth: true
                            visible: root.isHyprsunsetInstalled && brightnessControls.expanded

                            Text {
                                text: "Blue Light Filter"
                                color: Theme.primary
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                            }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: hyprsunsetSwitch
                                property bool ready: false
                                // The running process is the only state there is.
                                Process {
                                    id: hyprsunsetStateProc
                                    command: ["bash", "-c", "pgrep -x hyprsunset > /dev/null && echo 1 || echo 0"]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            hyprsunsetSwitch.checked = (this.text.trim() === "1")
                                            hyprsunsetSwitch.ready = true
                                        }
                                    }
                                }
                                // Re-read while the sidebar is open so the switch
                                // tracks external toggles (the keybinding) live.
                                Timer {
                                    interval: 1000
                                    repeat: true
                                    running: root.isOpen && !root.resetting
                                    triggeredOnStart: true
                                    onTriggered: hyprsunsetStateProc.running = true
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // Absolute command matching the switch's
                                    // post-click position instead of a blind
                                    // toggle, so it can't get out of sync.
                                    let cmd = checked
                                        ? "pgrep -x hyprsunset > /dev/null || setsid -f hyprsunset > /dev/null 2>&1"
                                        : "pkill -x hyprsunset"
                                    Quickshell.execDetached(["bash", "-c", cmd])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 1
                            color: Theme.primary
                            opacity: 0.3
                        }

                        // --- APPEARANCE ---
                        SectionHeader {
                            title: "Appearance"
                            resettable: true
                            resetting: root.resetSection === "appearance"
                            onResetRequested: root.runSectionReset("appearance")
                            expanded: root.appearanceExpanded
                            onExpandedChanged: root.appearanceExpanded = expanded
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 20
                            visible: root.appearanceExpanded

                            // --- WALLPAPER ---
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Wallpaper"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                                Item { Layout.fillWidth: true }
                                ActionIcon {
                                    iconSrc: "../shared/icons/carousel.svg"
                                    onClicked: {
                                        root.isOpen = false
                                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-wallpaper-app --carousel"])
                                    }
                                }
                                ActionIcon {
                                    iconSrc: "../shared/icons/wallpaper.svg"
                                    onClicked: {
                                        root.isOpen = false
                                        Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-wallpaper-app"])
                                    }
                                }
                            }

                            // --- THEME ---
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Theme"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                                Item { Layout.fillWidth: true }
                                SettingsWheel {
                                    onClicked: themeMenu.open()
                                    Menu {
                                        id: themeMenu
                                        y: parent.height

                                        implicitWidth: 220
                                        padding: 8

                                        background: Rectangle { color: Theme.background; border.color: Theme.primary; border.width: 1; radius: 8 }
                                        ML4WMenuItem { text: "Set GTK Theme"; onClicked: {
                                                root.isOpen = false
                                                Quickshell.execDetached(["nwg-look"])
                                            }
                                        }
                                        ML4WMenuItem { text: "Set QT Theme"; onClicked: {
                                                root.isOpen = false
                                                Quickshell.execDetached(["qt6ct"])
                                            }
                                        }
                                        ML4WMenuItem { text: "Refresh GTK Theme"; onClicked: {
                                                root.isOpen = false
                                                Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/hypr/scripts/gtk.sh"])
                                            }
                                        }
                                    }
                                }
                            }

                            // --- OPACITY ---
                            // Global background opacity of the Quickshell
                            // surfaces (statusbar, sidebar, wallpaper window,
                            // dock). Dragging previews live through
                            // Theme.backgroundOpacity; the value is written to
                            // disk on release, which is when the dock (a
                            // separate config watching the file) follows.
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 15
                                Text { text: "Opacity"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                                Slider {
                                    id: opacitySlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 100
                                    stepSize: 1
                                    // 80 = the statusbar's built-in expanded opacity.
                                    value: Theme.backgroundOpacity >= 0 ? Theme.backgroundOpacity : 50
                                    onMoved: Theme.backgroundOpacity = Math.round(value)
                                    onPressedChanged: {
                                        if (!pressed) {
                                            Theme.saveBackgroundOpacity(value)
                                            // Dragging replaces the binding; restore it so
                                            // the slider follows the linked Status Bar slider.
                                            value = Qt.binding(() => Theme.backgroundOpacity >= 0 ? Theme.backgroundOpacity : 50)
                                        }
                                    }

                                    background: Rectangle {
                                        x: opacitySlider.leftPadding
                                        y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                                        implicitWidth: 200
                                        implicitHeight: 6
                                        width: opacitySlider.availableWidth
                                        height: implicitHeight
                                        radius: 3
                                        color: Theme.background
                                        border.color: Theme.primary
                                        border.width: 1

                                        Rectangle {
                                            width: opacitySlider.visualPosition * parent.width
                                            height: parent.height
                                            color: Theme.primary
                                            radius: 3
                                        }
                                    }

                                    handle: Rectangle {
                                        x: opacitySlider.leftPadding + opacitySlider.visualPosition * (opacitySlider.availableWidth - width)
                                        y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                                        implicitWidth: 16
                                        implicitHeight: 16
                                        radius: 8
                                        color: opacitySlider.pressed ? Theme.background : Theme.primary
                                        border.color: Theme.primary
                                        border.width: 1
                                    }
                                }
                                Text {
                                    text: Math.round(opacitySlider.value) + "%"
                                    color: Theme.primary
                                    font.family: "monospace"
                                    font.pixelSize: 14
                                    Layout.preferredWidth: 40
                                    horizontalAlignment: Text.AlignRight
                                }
                            }

                            // --- BLUR ---
                            // Blur behind the Quickshell surfaces (Hyprland
                            // layer rule in hypr/conf/ml4w.lua), persisted to
                            // ~/.config/ml4w/settings/quickshell-blur by
                            // ml4w-quickshell-blur (missing = on).
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Blur"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                                Item { Layout.fillWidth: true }
                                ML4WSwitch {
                                    id: blurSwitch
                                    // Theme watches the same file, so the switch also
                                    // follows the linked Status Bar Blur switch.
                                    checked: Theme.blurEnabled
                                    onClicked: {
                                        Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-quickshell-blur", checked ? "on" : "off"])
                                        // Shown at once; the file watcher confirms it.
                                        Theme.blurEnabled = checked
                                        checked = Qt.binding(() => Theme.blurEnabled)
                                    }
                                }
                                Item { implicitWidth: 28 }
                            }

                            // --- TRANSPARENT BORDER ---
                            // On: the border of the Quickshell surfaces follows
                            // the Opacity slider. Off: it stays at 80%. Stored
                            // in ~/.config/ml4w/settings/quickshell-transparent-border
                            // (missing = on) through Theme.
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Transparent Border"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                                Item { Layout.fillWidth: true }
                                ML4WSwitch {
                                    checked: Theme.transparentBorder
                                    onClicked: Theme.saveTransparentBorder(checked)
                                }
                                Item { implicitWidth: 28 }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.primary; opacity: 0.3; Layout.topMargin: 5; Layout.bottomMargin: 5 }

                    SectionHeader {
                        title: "Widgets"
                        resettable: true
                        resetting: root.resetSection === "widgets"
                        onResetRequested: root.runSectionReset("widgets")
                        expanded: root.widgetsExpanded
                        onExpandedChanged: root.widgetsExpanded = expanded
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 20
                        visible: root.widgetsExpanded

                        // --- STATUS BAR ENGINE ---
                        // Select which bar ML4W OS uses. The choice is persisted to
                        // ~/.config/ml4w/settings/statusbar (read by everything else
                        // here and by the toggle/reload scripts). On = Quickshell,
                        // Off = Waybar. Flipping it also applies the change live:
                        // it shows the selected bar and hides the other.
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Status Bar Engine"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: engineSwitch.checked ? "Quickshell" : "Waybar"
                                color: Theme.primary
                                opacity: 0.7
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                Layout.rightMargin: 8
                            }
                            ML4WSwitch {
                                id: engineSwitch
                                property bool ready: false
                                // Read the configured engine (defaults to waybar).
                                Process {
                                    command: ["bash", "-c", "sb=$(tr -d '[:space:]' < ~/.config/ml4w/settings/statusbar 2>/dev/null); [ \"$sb\" = quickshell ] && echo 1 || echo 0"]
                                    running: root.isOpen && !root.resetting
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            engineSwitch.checked = (this.text.trim() === "1")
                                            engineSwitch.ready = true
                                        }
                                    }
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // Persist the selection, then apply it live:
                                    // enable the chosen bar and disable the other.
                                    let cmd = checked
                                        ? "echo quickshell > ~/.config/ml4w/settings/statusbar; qs ipc call statusbar enable; touch ~/.config/ml4w/settings/waybar-disabled; " + Quickshell.env("HOME") + "/.config/waybar/launch.sh"
                                        : "echo waybar > ~/.config/ml4w/settings/statusbar; rm -f ~/.config/ml4w/settings/waybar-disabled; " + Quickshell.env("HOME") + "/.config/waybar/launch.sh; qs ipc call statusbar disable"
                                    console.log("Status Bar Engine cmd: " + cmd)
                                    Quickshell.execDetached(["bash", "-c", cmd])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- STATUS BAR ---
                        // Single toggle for whichever bar ML4W OS is configured to
                        // use (read from ~/.config/ml4w/settings/statusbar): either
                        // waybar or the quickshell statusbar. The scripts handle the
                        // per-bar specifics; this row only reflects/flips the state.
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Status Bar"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: statusbarSwitch
                                property bool ready: false
                                property string activeBar: "waybar"
                                // Read the active bar and its current on/off state in
                                // one shot ("<bar> <0|1>"): for quickshell the
                                // "enabled" flag in its config.json, for
                                // waybar the presence of the waybar-disabled marker.
                                Process {
                                    id: statusbarStateProc
                                    command: ["bash", "-c", "sb=$(tr -d '[:space:]' < ~/.config/ml4w/settings/statusbar 2>/dev/null); [ -n \"$sb\" ] || sb=waybar; if [ \"$sb\" = quickshell ]; then grep -q '\"enabled\"[[:space:]]*:[[:space:]]*false' ~/.config/ml4w-statusbar/config.json 2>/dev/null && s=0 || s=1; else test -f ~/.config/ml4w/settings/waybar-disabled && s=0 || s=1; fi; echo \"$sb $s\""]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            let parts = this.text.trim().split(" ")
                                            statusbarSwitch.activeBar = parts[0]
                                            statusbarSwitch.checked = (parts[1] === "1")
                                            statusbarSwitch.ready = true
                                        }
                                    }
                                }
                                // Re-read the state periodically while the sidebar is
                                // open so the switch tracks external toggles (e.g. the
                                // SUPER+CTRL+B keybinding) live, not just on reopen.
                                // triggeredOnStart gives the initial read on open.
                                Timer {
                                    interval: 1000
                                    repeat: true
                                    running: root.isOpen && !root.resetting
                                    triggeredOnStart: true
                                    onTriggered: statusbarStateProc.running = true
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // Send an absolute command matching the switch's
                                    // post-click position (rather than a blind toggle)
                                    // so the switch always reflects the real bar state,
                                    // even if the bar was toggled elsewhere meanwhile.
                                    let cmd = activeBar === "quickshell"
                                        ? (checked ? "qs ipc call statusbar enable"
                                                   : "qs ipc call statusbar disable")
                                        : (checked ? "rm -f ~/.config/ml4w/settings/waybar-disabled; " + Quickshell.env("HOME") + "/.config/waybar/launch.sh"
                                                   : "touch ~/.config/ml4w/settings/waybar-disabled; " + Quickshell.env("HOME") + "/.config/waybar/launch.sh")
                                    console.log("Status Bar cmd: " + cmd)
                                    Quickshell.execDetached(["bash", "-c", cmd])
                                }
                            }

                            SettingsWheel {
                                onClicked: statusbarMenu.open()
                                Menu {
                                    id: statusbarMenu
                                    y: parent.height
                                    implicitWidth: 220
                                    padding: 8

                                    background: Rectangle { color: Theme.background; border.color: Theme.primary; border.width: 1; radius: 8 }
                                    ML4WMenuItem { text: "Reload Status Bar"; onClicked: {
                                            // Reads the settings file and reloads the
                                            // matching bar.
                                            Quickshell.execDetached(["bash", "-c", "~/.config/ml4w/scripts/ml4w-reload-statusbar"])
                                        }
                                    }
                                    ML4WMenuItem {
                                        text: "Select Waybar Theme"
                                        visible: statusbarSwitch.activeBar === "waybar"
                                        height: visible ? implicitHeight : 0
                                        onClicked: {
                                            Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/waybar/themeswitcher.sh"])
                                        }
                                    }
                                    ML4WMenuItem {
                                        text: "Edit Quicklinks"
                                        visible: statusbarSwitch.activeBar === "waybar"
                                        height: visible ? implicitHeight : 0
                                        onClicked: {
                                            root.isOpen = false
                                            Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/settings/editor.sh " + Quickshell.env("HOME") + "/.config/ml4w/settings/waybar-quicklinks.json"])
                                        }
                                    }
                                    ML4WMenuItem {
                                        text: "Edit configuration"
                                        // The statusbar's own settings file, created
                                        // on its first start, is meant to be edited
                                        // directly.
                                        visible: statusbarSwitch.activeBar === "quickshell"
                                        height: visible ? implicitHeight : 0
                                        onClicked: {
                                            root.isOpen = false
                                            Quickshell.execDetached(["bash", "-c", "~/.config/ml4w/settings/editor.sh ~/.config/ml4w-statusbar/config.json"])
                                        }
                                    }
                                }
                            }
                        }

                        // --- STATUSBAR MODE (Quickshell) ---
                        // Pill / Expanded / Full Width, stored as bar.mode in the
                        // statusbar's settings file. Built from plain items rather
                        // than a new inline component: adding one breaks
                        // Quickshell's hot reload until a full restart.
                        RowLayout {
                            id: statusbarModeRow
                            Layout.fillWidth: true
                            property string mode: "expanded"
                            property bool ready: false
                            // Read bar.mode from the settings file. When it is
                            // absent fall back the way the statusbar does: the
                            // older alwaysExpanded flag, where only an explicit
                            // false means pill (the file starts out empty).
                            Process {
                                command: ["bash", "-c", "f=~/.config/ml4w-statusbar/config.json; m=$(grep -o '\"mode\"[[:space:]]*:[[:space:]]*\"[a-z]*\"' \"$f\" 2>/dev/null | head -n1 | sed 's/.*\"\\([a-z]*\\)\"$/\\1/'); if [ -z \"$m\" ]; then grep -q '\"alwaysExpanded\"[[:space:]]*:[[:space:]]*false' \"$f\" 2>/dev/null && m=pill || m=expanded; fi; echo \"$m\""]
                                running: root.isOpen && !root.resetting
                                stdout: StdioCollector {
                                    onStreamFinished: {
                                        console.log("Test for Statusbar Mode: " + this.text.trim())
                                        statusbarModeRow.mode = this.text.trim()
                                        statusbarModeRow.ready = true
                                    }
                                }
                            }
                            Text { text: "Statusbar Mode"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: modeButtons.implicitWidth + 4
                                implicitHeight: 26
                                radius: 13
                                color: "transparent"
                                border.color: Theme.primary
                                border.width: 1
                                Row {
                                    id: modeButtons
                                    anchors.centerIn: parent
                                    spacing: 0
                                    Repeater {
                                        model: [
                                            { "mode": "pill", "label": "Pill" },
                                            { "mode": "expanded", "label": "Expanded" },
                                            { "mode": "fullwidth", "label": "Full" }
                                        ]
                                        Rectangle {
                                            required property var modelData
                                            readonly property bool active: statusbarModeRow.mode === modelData.mode
                                            width: modeLabel.implicitWidth + 16
                                            height: 22
                                            radius: 11
                                            color: active ? Theme.primary : "transparent"
                                            Behavior on color { ColorAnimation { duration: 150 } }
                                            Text {
                                                id: modeLabel
                                                anchors.centerIn: parent
                                                text: modelData.label
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 12
                                                color: parent.active ? Theme.background : Theme.primary
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (!statusbarModeRow.ready || parent.active) return;
                                                    statusbarModeRow.mode = modelData.mode
                                                    // The statusbar owns the file write.
                                                    let ipcCmd = "qs ipc call statusbar setMode " + modelData.mode
                                                    console.log("Statusbar Mode cmd: " + ipcCmd)
                                                    Quickshell.execDetached(["bash", "-c", ipcCmd])
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- STATUSBAR AUTOHIDE (Quickshell) ---
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Statusbar Autohide"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: statusbarAutohideSwitch
                                property bool ready: false
                                // Read the current state from the "autohide" flag in
                                // the statusbar's settings file. A missing file or flag
                                // counts as off, matching the statusbar's own default.
                                Process {
                                    id: statusbarAutohideProc
                                    command: ["bash", "-c", "grep -q '\"autohide\"[[:space:]]*:[[:space:]]*true' ~/.config/ml4w-statusbar/config.json 2>/dev/null && echo 1 || echo 0"]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            console.log("Test for Statusbar Autohide: " + this.text.trim())
                                            statusbarAutohideSwitch.checked = (this.text.trim() === "1")
                                            statusbarAutohideSwitch.ready = true
                                        }
                                    }
                                }
                                // Polled like the Dock switch below, so the
                                // state tracks changes made outside the sidebar (the
                                // SUPER + ALT + B keybinding).
                                Timer {
                                    interval: 1000
                                    repeat: true
                                    running: root.isOpen && !root.resetting
                                    triggeredOnStart: true
                                    onTriggered: statusbarAutohideProc.running = true
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // The statusbar owns the file write; just tell it
                                    // the new state via IPC. `checked` already
                                    // reflects the post-click position.
                                    let ipcCmd = checked
                                    ? "qs ipc call statusbar autohideOn"
                                    : "qs ipc call statusbar autohideOff"
                                    console.log("Statusbar Autohide cmd: " + ipcCmd)
                                    Quickshell.execDetached(["bash", "-c", ipcCmd])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- STATUS BAR OPACITY / BLUR ---
                        // Linked (default): the Status Bar slider and switch
                        // mirror Opacity and Blur in Appearance, and moving them moves
                        // the global values. Unlinked: the status bar (with its
                        // calendar panel) keeps its own opacity and blur. See
                        // the STATUS BAR section in CustomTheme/Theme.qml.
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Link Status Bar"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                checked: Theme.statusbarLinked
                                onClicked: {
                                    Theme.saveStatusbarLinked(checked)
                                    checked = Qt.binding(() => Theme.statusbarLinked)
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 15
                            Text { text: "Status Bar Opacity"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Slider {
                                id: statusbarOpacitySlider
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                stepSize: 1
                                value: Theme.statusbarOpacity >= 0 ? Theme.statusbarOpacity : 50
                                onMoved: {
                                    if (Theme.statusbarLinked)
                                        Theme.backgroundOpacity = Math.round(value)
                                    else
                                        Theme.statusbarOwnOpacity = Math.round(value)
                                }
                                onPressedChanged: {
                                    if (pressed)
                                        return
                                    if (Theme.statusbarLinked)
                                        Theme.saveBackgroundOpacity(value)
                                    else
                                        Theme.saveStatusbarOpacity(value)
                                    value = Qt.binding(() => Theme.statusbarOpacity >= 0 ? Theme.statusbarOpacity : 50)
                                }

                                background: Rectangle {
                                    x: statusbarOpacitySlider.leftPadding
                                    y: statusbarOpacitySlider.topPadding + statusbarOpacitySlider.availableHeight / 2 - height / 2
                                    implicitWidth: 120
                                    implicitHeight: 6
                                    width: statusbarOpacitySlider.availableWidth
                                    height: implicitHeight
                                    radius: 3
                                    color: Theme.background
                                    border.color: Theme.primary
                                    border.width: 1

                                    Rectangle {
                                        width: statusbarOpacitySlider.visualPosition * parent.width
                                        height: parent.height
                                        color: Theme.primary
                                        radius: 3
                                    }
                                }

                                handle: Rectangle {
                                    x: statusbarOpacitySlider.leftPadding + statusbarOpacitySlider.visualPosition * (statusbarOpacitySlider.availableWidth - width)
                                    y: statusbarOpacitySlider.topPadding + statusbarOpacitySlider.availableHeight / 2 - height / 2
                                    implicitWidth: 16
                                    implicitHeight: 16
                                    radius: 8
                                    color: statusbarOpacitySlider.pressed ? Theme.background : Theme.primary
                                    border.color: Theme.primary
                                    border.width: 1
                                }
                            }
                            Text {
                                text: Math.round(statusbarOpacitySlider.value) + "%"
                                color: Theme.primary
                                font.family: "monospace"
                                font.pixelSize: 14
                                Layout.preferredWidth: 40
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Status Bar Blur"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                checked: Theme.statusbarBlurEnabled
                                onClicked: {
                                    // Linked: switch the global blur (the status bar
                                    // follows it). Unlinked: only the status bar's.
                                    let args = Theme.statusbarLinked
                                        ? [checked ? "on" : "off"]
                                        : ["statusbar", checked ? "on" : "off"]
                                    // Shown at once; the file watchers confirm it.
                                    if (Theme.statusbarLinked)
                                        Theme.blurEnabled = checked
                                    else
                                        Theme.statusbarOwnBlur = checked
                                    Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-quickshell-blur"].concat(args))
                                    checked = Qt.binding(() => Theme.statusbarBlurEnabled)
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- DOCK ---
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Dock"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: dockSwitch
                                property bool ready: false
                                // Read the current state from the "enabled" flag in
                                // the dock's settings file. A missing file or flag
                                // counts as on, matching the dock's own default.
                                Process {
                                    id: dockStateProc
                                    command: ["bash", "-c", "grep -q '\"enabled\"[[:space:]]*:[[:space:]]*false' ~/.config/ml4w-dock/config.json 2>/dev/null && echo 0 || echo 1"]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            console.log("Test for Dock: " + this.text.trim())
                                            dockSwitch.checked = (this.text.trim() === "1")
                                            dockSwitch.ready = true
                                        }
                                    }
                                }
                                // Re-read the state periodically while the sidebar is
                                // open so the switch tracks external toggles (e.g. the
                                // SUPER+CTRL+D keybinding) live, not just on reopen.
                                // triggeredOnStart gives the initial read on open.
                                Timer {
                                    interval: 1000
                                    repeat: true
                                    running: root.isOpen && !root.resetting
                                    triggeredOnStart: true
                                    onTriggered: dockStateProc.running = true
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // The dock owns the file write; just tell it the
                                    // new state via IPC. `checked` already reflects
                                    // the post-click position.
                                    let ipcCmd = checked
                                    ? "ml4w-dock enable"
                                    : "ml4w-dock disable"
                                    console.log("Dock cmd: " + ipcCmd)
                                    Quickshell.execDetached(["bash", "-c", ipcCmd])
                                }
                            }

                            SettingsWheel {
                                onClicked: dockMenu.open()
                                Menu {
                                    id: dockMenu
                                    y: parent.height
                                    implicitWidth: 220
                                    padding: 8

                                    background: Rectangle { color: Theme.background; border.color: Theme.primary; border.width: 1; radius: 8 }
                                    ML4WMenuItem { text: "Reload Dock"; onClicked: {
                                            // Tells the running dock to re-read its
                                            // settings files and apply them live.
                                            Quickshell.execDetached(["bash", "-c", "~/.config/ml4w/scripts/ml4w-reload-dock"])
                                        }
                                    }
                                    ML4WMenuItem {
                                        text: "Settings"
                                        // Opens the dock's own settings dialog
                                        // (autohide lives there now).
                                        onClicked: {
                                            root.isOpen = false
                                            Quickshell.execDetached(["bash", "-c", "ml4w-dock settings"])
                                        }
                                    }
                                    ML4WMenuItem {
                                        text: "Edit configuration"
                                        // The dock opens its own settings file in
                                        // dock.editorCommand (xdg-open without one),
                                        // the same as its menu's entry.
                                        onClicked: {
                                            root.isOpen = false
                                            Quickshell.execDetached(["bash", "-c", "ml4w-dock edit"])
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.primary; opacity: 0.3; Layout.topMargin: 5; Layout.bottomMargin: 5 }

                    SectionHeader {
                        title: "System"
                        resettable: true
                        resetting: root.resetSection === "system"
                        onResetRequested: root.runSectionReset("system")
                        expanded: root.systemExpanded
                        onExpandedChanged: root.systemExpanded = expanded
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 20
                        visible: root.systemExpanded

                        // --- LAUNCHER ---
                        // Select which launcher ML4W OS uses. The choice is persisted
                        // to ~/.config/ml4w/settings/launcher (read by ml4w-launcher).
                        // On = Quickshell (ML4W Launcher), Off = Rofi.
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Launcher"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: launcherSwitch.checked ? "Quickshell" : "Rofi"
                                color: Theme.primary
                                opacity: 0.7
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                Layout.rightMargin: 8
                            }
                            ML4WSwitch {
                                id: launcherSwitch
                                property bool ready: false
                                // Read the configured launcher (defaults to rofi).
                                Process {
                                    command: ["bash", "-c", "l=$(tr -d '[:space:]' < ~/.config/ml4w/settings/launcher 2>/dev/null); [ \"$l\" = quickshell ] && echo 1 || echo 0"]
                                    running: root.isOpen && !root.resetting
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            launcherSwitch.checked = (this.text.trim() === "1")
                                            launcherSwitch.ready = true
                                        }
                                    }
                                }
                                onClicked: {
                                    if (!ready) return;
                                    let cmd = checked
                                        ? "echo quickshell > ~/.config/ml4w/settings/launcher"
                                        : "echo rofi > ~/.config/ml4w/settings/launcher"
                                    console.log("Launcher cmd: " + cmd)
                                    Quickshell.execDetached(["bash", "-c", cmd])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- WINDOW MODE ---
                        // Global window mode, persisted to
                        // ~/.config/ml4w/settings/window-mode by ml4w-window-mode
                        // (missing = tiling). On = Floating, Off = Tiling.
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Window Mode"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: windowModeSwitch.checked ? "Floating" : "Tiling"
                                color: Theme.primary
                                opacity: 0.7
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                Layout.rightMargin: 8
                            }
                            ML4WSwitch {
                                id: windowModeSwitch
                                property bool ready: false
                                Process {
                                    command: ["bash", "-c", "m=$(tr -d '[:space:]' < ~/.config/ml4w/settings/window-mode 2>/dev/null); [ \"$m\" = floating ] && echo 1 || echo 0"]
                                    running: root.isOpen && !root.resetting
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            windowModeSwitch.checked = (this.text.trim() === "1")
                                            windowModeSwitch.ready = true
                                        }
                                    }
                                }
                                onClicked: {
                                    if (!ready) return;
                                    Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-window-mode " + (checked ? "floating" : "tiling")])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- GAMEMODE ---
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Gamemode"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: gamemodeSwitch
                                property bool ready: false
                                Process {
                                    command: ["bash", "-c", "test -f ~/.config/ml4w/settings/gamemode-enabled && echo 0 || echo 1"]
                                    running: root.isOpen && !root.resetting
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            console.log("Test for Gamemode: " + this.text.trim())
                                            gamemodeSwitch.checked = (this.text.trim() === "0")
                                            gamemodeSwitch.ready = true
                                        }
                                    }
                                }
                                onClicked: {
                                    if (!ready) return;
                                    Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/hypr/scripts/gamemode.sh"])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- HYPRIDLE ---
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Hypridle"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: hypridleSwitch
                                property bool ready: false
                                // Purely a runtime toggle: hypridle is started by
                                // Hyprland's autostart, so a reboot always brings it
                                // back. Nothing is persisted here.
                                Process {
                                    id: hypridleStateProc
                                    command: ["bash", "-c", "pgrep -x hypridle >/dev/null && echo 1 || echo 0"]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            console.log("Test for Hypridle: " + this.text.trim())
                                            hypridleSwitch.checked = (this.text.trim() === "1")
                                            hypridleSwitch.ready = true
                                        }
                                    }
                                }
                                // Re-read while the sidebar is open so the switch
                                // tracks external toggles (waybar hypridle module)
                                // live. triggeredOnStart gives the initial read.
                                Timer {
                                    interval: 1000
                                    repeat: true
                                    running: root.isOpen && !root.resetting
                                    triggeredOnStart: true
                                    onTriggered: hypridleStateProc.running = true
                                }
                                onClicked: {
                                    if (!ready) return;
                                    // Same script waybar uses, so both stay in sync.
                                    Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/hypr/scripts/hypridle.sh toggle"])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        // --- FASTFETCH ---
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Fastfetch"; color: Theme.primary; font.family: Theme.fontFamily; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            ML4WSwitch {
                                id: fastfetchSwitch
                                property bool ready: false
                                Process {
                                    command: ["bash", "-c", "test -f ~/.config/ml4w/settings/hide-fastfetch && echo 1 || echo 0"]
                                    running: root.isOpen && !root.resetting
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            console.log("Test for Fastfetch: " + this.text.trim())
                                            fastfetchSwitch.checked = (this.text.trim() === "0")
                                            fastfetchSwitch.ready = true
                                        }
                                    }
                                }
                                onClicked: {
                                    if (!ready) return;
                                    Quickshell.execDetached(["bash", "-c", Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-toggle-fastfetch"])
                                }
                            }
                            Item { implicitWidth: 28 }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Wallpaper Palette"
                                color: Theme.primary
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: paletteChange.running ? "Applying…" : paletteSwitch.statusText ||
                                      (paletteSwitch.checked ? "Two-color" : "Classic")
                                color: Theme.primary
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                Layout.rightMargin: 8
                            }
                            ML4WSwitch {
                                id: paletteSwitch
                                property bool ready: false
                                property string statusText: ""
                                enabled: ready && !paletteChange.running
                                Accessible.name: "Two-color wallpaper palette"
                                ToolTip.visible: hovered
                                ToolTip.text: "Use two wallpaper colors when they complement each other"
                                onClicked: {
                                    statusText = ""
                                    paletteChange.command = [
                                        Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-wallpaper",
                                        "--palette-style", checked ? "faithful" : "classic"
                                    ]
                                    paletteChange.running = true
                                }

                                Process {
                                    id: paletteStatus
                                    command: [Quickshell.env("HOME") + "/.config/ml4w/scripts/ml4w-wallpaper-theme", "--style"]
                                    stdout: StdioCollector {
                                        onStreamFinished: {
                                            paletteSwitch.checked = this.text.trim() === "faithful"
                                            paletteSwitch.ready = true
                                        }
                                    }
                                }
                                Process {
                                    id: paletteChange
                                    onExited: function(exitCode) {
                                        if (exitCode !== 0)
                                            paletteSwitch.statusText = "Could not apply"
                                        paletteStatus.running = true
                                    }
                                }
                                Connections {
                                    target: root
                                    function onIsOpenChanged() {
                                        if (root.isOpen) paletteStatus.running = true
                                    }
                                }
                            }
                            Item { implicitWidth: 28 }
                        }
                    }
                }
            }
        }
    }
}
