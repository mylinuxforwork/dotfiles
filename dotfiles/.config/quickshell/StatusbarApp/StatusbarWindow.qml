import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.CustomTheme

PanelWindow {
    id: root

    // --- WAYLAND CONFIGURATION ---
    WlrLayershell.layer: WlrLayer.Top
    // Own layer namespace so Hyprland can blur the status bar independently of
    // the other Quickshell surfaces (rule "ml4w-statusbar-blur" in
    // hypr/conf/ml4w.lua, switched by ml4w-quickshell-blur).
    WlrLayershell.namespace: "ml4w-statusbar"
    // Keyboard focus is owned by the HyprlandFocusGrab below (the same primitive
    // the Calendar/Power popups use), not by the layer-shell focus mode. A
    // WlrKeyboardFocus.Exclusive grab held the keyboard until Escape and left
    // running apps dead; OnDemand never grabbed from the keybinding at all. The
    // focus grab gives the bar the keyboard while expanded *and* fires onCleared
    // when the pointer/keyboard goes to another window, which is what hands focus
    // back to the app (and collapses the bar). Leave the layer-shell mode at its
    // default (None) so the two mechanisms don't fight.

    // Grabs the keyboard for the bar while it is expanded so SUPER + SPACE can
    // drive Left/Right/Return navigation, and releases it the moment the user
    // interacts with another window (clicking/entering an app) — which returns
    // the keyboard to that app and collapses the bar.
    //
    // The same grab also backs the calendar panel: it is held on this window (a
    // layer surface), so clicks on the bar and on the panel itself still arrive
    // normally, while a click in another window clears it and closes both.
    HyprlandFocusGrab {
        windows: [root]
        active: root.barExpanded || root.calendarOpen || root.audioMenuOpen
        onCleared: {
            root.calendarOpen = false
            if (root.volumeRef)
                root.volumeRef.closeOutputMenu()
            root.barExpanded = false
        }
    }

    // Escape closes the calendar. The pill's own Escape handler only runs while
    // the bar holds keyboard focus for navigation, and the panel can be open
    // without that, so it is handled at window scope as well. Closing the panel
    // takes precedence over collapsing the bar (see keyHandler below).
    Shortcut {
        sequence: "Escape"
        enabled: root.calendarOpen || root.audioMenuOpen
        onActivated: {
            if (root.audioMenuOpen)
                root.volumeRef.closeOutputMenu()
            else
                root.calendarOpen = false
        }
    }

    // --- USER SETTINGS ---
    // One settings file, the usual place for a Linux app's own config:
    //
    //   ~/.config/ml4w-statusbar/config.json
    //
    // It is created (empty) on first start if it does not exist yet, and is
    // seeded from one of its former locations —
    // ~/.config/ml4w-statusbar/statusbar.json, then
    // ~/.config/ml4w/settings/statusbar.json — when one is still around, so an
    // existing setup keeps its flags.
    //
    // The file is merged over the built-in defaults, so a partial or entirely
    // empty file still leaves every value defined — which is what lets the user
    // edit it by hand and only write down what they want to change. Everything
    // the bar writes itself (enabled, mode, autohide) goes into the
    // same file. StatusbarApp/config.json documents these defaults and must be
    // kept in sync with them.
    readonly property var defaultSettings: ({
        "bar":    { "height": 40, "reservedHeight": 72, "enabled": true,
                    "mode": "expanded", "alwaysExpanded": true,
                    "autohide": false, "hideDelay": 400 },
        "pill":   { "collapsedWidth": 0, "expandedWidth": 680, "radius": 12, "animationDuration": 350 },
        "modules":{ "left": ["terminal", "workspaces", "clipboard"],
                    "center": ["launcher", "clock", "swaync"],
                    "right": ["updates", "battery", "powerprofile", "volume", "systemtray", "logo", "power"] },
        "border": { "width": 2, "colorTop": "", "colorBottom": "" },
        "opacity":{ "collapsed": 0.6, "expanded": 0.8 },
        "clock":  { "format": "HH:mm", "dateFormat": "ddd, dd MMM", "fixedDate": "", "calendarCommand": "" },
        "volume": { "settingsCommand": "pavucontrol" },
        "workspaces": { "count": 5 },
        "systemtray": { "chip": true }
    })

    property var settings: defaultSettings

    // The settings file has reported back (loaded, or missing and created), so
    // `settings` holds the values from disk rather than the built-in defaults.
    //
    // The window stays invisible until then, so the layer surface is created
    // once with the values from disk. The file reports asynchronously, so
    // without the gate the bar is mapped from the defaults — autohide off, space
    // reserved — and only corrects itself a moment later. Hyprland does not
    // reliably pick up the exclusive zone dropping back to 0 that soon after the
    // layer surface is created, which would leave an autohiding bar holding a
    // 52px gap open at the top of the screen for the session.
    property bool ready: false

    // Guards the create/migrate pass below so a file that cannot be written
    // (read-only home, no permissions) does not retry on every reload.
    property bool seeded: false

    // The settings file. Changes made by hand are not picked up automatically;
    // trigger a re-read explicitly with
    //   qs ipc call statusbar reload
    // printErrors is off so a missing file does not log an error before it has
    // been created.
    FileView {
        id: settingsFile
        path: Quickshell.env("HOME") + "/.config/ml4w-statusbar/config.json"
        blockLoading: true
        printErrors: false
        watchChanges: true
        // `ready` is set last, after the values are in place: it releases the
        // gate below, and a binding fires the moment it is assigned.
        onLoaded: { root.applySettings(); root.ready = true }
        onLoadFailed: {
            // First miss: create the file, then come back through reload().
            // Qt.callLater because this can fire while the component is still
            // being built, before seedProc exists.
            if (!root.seeded) {
                root.seeded = true
                Qt.callLater(function() { seedProc.running = true })
                return
            }
            root.applySettings()
            root.ready = true
        }
        onFileChanged: { reload() } 
    }

    // Creates ~/.config/ml4w-statusbar/config.json when it is missing — FileView
    // only writes files, it does not create the directory holding them. The
    // file's former locations are migrated when present, so an existing
    // installation keeps its settings: the old name in the same directory is
    // renamed, the shipped ml4w/settings file is copied (that directory is not
    // ours to change). Failing both, an empty document is written for the user
    // to fill in.
    Process {
        id: seedProc
        command: ["bash", "-c",
            'd="$HOME/.config/ml4w-statusbar"; f="$d/config.json";'
            + ' mkdir -p "$d" || exit 1;'
            + ' [ -f "$f" ] && exit 0;'
            + ' [ -f "$d/statusbar.json" ] && exec mv "$d/statusbar.json" "$f";'
            + ' o="$HOME/.config/ml4w/settings/statusbar.json";'
            + ' if [ -f "$o" ]; then cp "$o" "$f";'
            + ' else printf "{\\n}\\n" > "$f"; fi']
        onExited: settingsFile.reload()
    }

    // Force a re-read of the settings file and re-apply it. reload() refreshes
    // the FileView from disk (re-firing onLoaded/onLoadFailed, which re-runs
    // applySettings).
    function reloadSettings(): void {
        settingsFile.reload()
        applySettings()
    }

    // Parse a settings JSON document that may contain a /* ... */ comment block
    // and — being hand-edited — trailing commas before a closing } or ], which
    // strict JSON.parse rejects. Returns the parsed object, or undefined when the
    // text is empty or cannot be parsed even after that cleanup. Never throws.
    function parseSettings(src) {
        if (!src)
            return undefined
        let raw = src.replace(/\/\*[\s\S]*?\*\//g, "")
        if (raw.trim() === "")
            return undefined
        try {
            return JSON.parse(raw)
        } catch (e) {
            try {
                // Tolerate trailing commas: ",}" / ",]" (optional whitespace).
                return JSON.parse(raw.replace(/,(\s*[}\]])/g, "$1"))
            } catch (e2) {
                console.warn("statusbar settings: could not parse the settings"
                    + " file,"
                    + " ignoring it:", e2)
                return undefined
            }
        }
    }

    // Merge one JSON document (given as text) over an already-built settings
    // object, key by key. Empty or unparseable text is ignored so a
    // missing/partial file never clears previously merged values.
    function mergeSettings(merged, src): void {
        let parsed = parseSettings(src)
        if (parsed === undefined)
            return
        for (let group in parsed)
            for (let key in parsed[group])
                if (merged[group] !== undefined)
                    merged[group][key] = parsed[group][key]
    }

    // Rebuild the settings object: the built-in defaults with the settings file
    // merged on top. An explicit text can be passed (e.g. right after a switch
    // writes the file) so the merge does not depend on the FileView buffer having
    // refreshed yet.
    function applySettings(text): void {
        let merged = JSON.parse(JSON.stringify(root.defaultSettings))
        let src = (text !== undefined) ? text : settingsFile.text()
        mergeSettings(merged, src)
        // bar.mode supersedes the older alwaysExpanded flag. A file written
        // before the mode existed only carries alwaysExpanded, so derive the
        // mode from it there instead of silently using the default.
        let parsed = parseSettings(src)
        let hasMode = parsed !== undefined && parsed.bar !== undefined
            && parsed.bar.mode !== undefined
        if (!hasMode)
            merged.bar.mode = merged.bar.alwaysExpanded ? "expanded" : "pill"
        if (["pill", "expanded", "fullwidth"].indexOf(merged.bar.mode) < 0) {
            console.warn("statusbar settings: unknown bar.mode \"" + merged.bar.mode
                + "\", falling back to \"expanded\"")
            merged.bar.mode = "expanded"
        }
        root.settings = merged
    }

    // Persist a bar.<key> boolean into the settings file and return the updated
    // text. A regex replace is used when the key is already present (so the
    // file's formatting/comments are kept); when the key is missing (e.g. a file
    // that did not list it) it falls back to a JSON rewrite of the parsed
    // document. If the file cannot be parsed at all the write is skipped rather
    // than replaced with an empty object, so a malformed hand-edited file is
    // never wiped — its current text is returned unchanged.
    function persistBarFlag(key, on): string {
        let src = settingsFile.text()
        let re = new RegExp('("' + key + '"\\s*:\\s*)(true|false)')
        let updated
        if (re.test(src)) {
            updated = src.replace(re, "$1" + (on ? "true" : "false"))
        } else {
            let obj = root.parseSettings(src)
            if (obj === undefined && src && src.trim() !== "") {
                // Unparseable and non-empty: don't destroy the user's file.
                console.warn("statusbar settings: the settings file is not"
                    + " valid"
                    + " JSON; leaving it untouched instead of overwriting.")
                return src
            }
            if (typeof obj !== "object" || obj === null)
                obj = {}
            if (obj.bar === undefined)
                obj.bar = {}
            obj.bar[key] = on
            updated = JSON.stringify(obj, null, 4) + "\n"
        }
        settingsFile.setText(updated)
        return updated
    }

    // Persist a bar.<key> string into the settings file and return the updated
    // text. Same strategy as persistBarFlag: regex replace when the key is
    // present, JSON rewrite otherwise, never overwrite an unparseable file.
    function persistBarString(key, value): string {
        let src = settingsFile.text()
        let re = new RegExp('("' + key + '"\\s*:\\s*)"[^"]*"')
        let updated
        if (re.test(src)) {
            updated = src.replace(re, "$1" + JSON.stringify(value))
        } else {
            let obj = root.parseSettings(src)
            if (obj === undefined && src && src.trim() !== "") {
                console.warn("statusbar settings: the settings file is not"
                    + " valid"
                    + " JSON; leaving it untouched instead of overwriting.")
                return src
            }
            if (typeof obj !== "object" || obj === null)
                obj = {}
            if (obj.bar === undefined)
                obj.bar = {}
            obj.bar[key] = value
            updated = JSON.stringify(obj, null, 4) + "\n"
        }
        settingsFile.setText(updated)
        return updated
    }

    property int barHeight: settings.bar.height
    // Constant vertical space reserved for the bar (windows tile below this).
    property int reservedHeight: settings.bar.reservedHeight

    // Whether the bar is shown. The "enabled" flag in config.json is the
    // single source of truth; it is toggled from the SidebarApp switch and via
    // "qs ipc call statusbar toggle", persisted back to the file, and survives
    // restarts. Kept as a binding so a settings reload updates it for free.
    property bool barEnabled: settings.bar.enabled

    // Hide completely and reserve no space when disabled. `ready` holds the
    // window back until the settings files have been read (see above).
    //
    // The window also stays mapped while the calendar is open, so the panel
    // remains reachable with the bar switched off — "qs ipc call calendar
    // toggle" is bound to a key and used by the waybar clock, neither of which
    // knows or cares whether this bar is the one on screen. The pill itself is
    // hidden in that case (see below).
    visible: (barEnabled || calendarPanel.showPanel) && ready
    // Reserve one window gap less than the band: Hyprland adds its own gaps_out
    // below the reserved zone, so windows end up level with the band's bottom
    // edge and the gap below the pill matches the one above it. An autohiding
    // bar reserves nothing: it floats over the windows and slides in on demand.
    readonly property int windowGap: 16
    //
    // The full-width bar sits flush at the top edge, so it reserves exactly its
    // own height; Hyprland's gaps_out then puts the usual gap below it.
    exclusiveZone: (barEnabled && !autohide)
        ? (fullWidth ? barHeight : reservedHeight - windowGap)
        : 0

    // Persist the enabled state into the settings file and apply it.
    // applySettings re-parses the
    // updated text, which updates settings.bar.enabled and therefore the
    // barEnabled binding above.
    function setEnabled(on: bool): void {
        applySettings(persistBarFlag("enabled", on))
    }

    // Keep the pill expanded regardless of hover. Set via IPC
    // ("qs ipc call statusbar focus") which is bound to SUPER + SPACE in
    // Hyprland, and cleared on Escape, after running a module, or when the
    // focus grab is released because the user interacted with another window.
    property bool barExpanded: false

    // --- BAR MODE ---
    // bar.mode in config.json selects the layout:
    //   "pill"      — centered pill, collapsed to the center modules and
    //                 expanded on hover / SUPER + SPACE
    //   "expanded"  — the same pill, permanently expanded
    //   "fullwidth" — an edge-to-edge strip across the top of the monitor,
    //                 no gap around it and no rounded corners
    // Switched from the SidebarApp and via "qs ipc call statusbar setMode <m>".
    readonly property var barModes: ["pill", "expanded", "fullwidth"]
    readonly property string barMode: settings.bar.mode
    readonly property bool fullWidth: barMode === "fullwidth"

    // The pill never collapses in the expanded and full-width modes: it stays
    // expanded independent of hover or the IPC toggle. This is purely visual —
    // unlike barExpanded it does not grab the keyboard — so the left/right
    // module areas remain permanently visible.
    readonly property bool alwaysExpanded: barMode !== "pill"

    // Tell the other windows of this config (sidebar, wallpaper selector) that
    // a full-width bar is on screen, so they leave room for it.
    Binding {
        target: Theme
        property: "statusbarFullWidth"
        value: root.fullWidth && root.barEnabled && root.ready
    }

    // Persist the mode into the settings file and apply it. Once bar.mode is
    // in the file a leftover alwaysExpanded flag is ignored.
    function setMode(mode: string): void {
        if (barModes.indexOf(mode) < 0) {
            console.warn("statusbar: unknown mode \"" + mode + "\"")
            return
        }
        applySettings(persistBarString("mode", mode))
    }

    // --- AUTOHIDE ---
    // When "autohide" is set in config.json the bar slides up out of the
    // screen and comes back only while the pointer is on it (or in the hot zone
    // at the very top of the screen), while it holds the keyboard for navigation
    // (SUPER + SPACE), and while a tray menu is open. A hiding bar reserves no
    // space, so windows tile up to the screen edge. Toggled from the SidebarApp
    // switch and via "qs ipc call statusbar autohideToggle".
    property bool autohide: settings.bar.autohide

    // Persist the autohide state into the settings file and apply it. Mirrors
    // setEnabled.
    function setAutohide(on: bool): void {
        applySettings(persistBarFlag("autohide", on))
    }

    // Slid into view when autohide is off, while the pointer is held on the bar,
    // while the bar is expanded for keyboard navigation, and while a tray menu is
    // open (the tray lives in the right area, which the reveal keeps on screen).
    readonly property bool revealed: !autohide || root.pointerHeld
        || root.barExpanded || root.trayMenuOpen || root.calendarOpen

    // The pointer's hover, held for bar.hideDelay ms after it leaves. Without the
    // grace period the bar snaps shut on every momentary gap in the hover:
    // crossing from the hot zone down to the still-sliding pill, slipping between
    // the pill and the screen edge, or brushing past the edge of the pill.
    property bool pointerHeld: false

    Timer {
        id: hideDelay
        interval: root.settings.bar.hideDelay
        onTriggered: root.pointerHeld = false
    }

    HoverHandler {
        id: barHover
        onHoveredChanged: {
            if (barHover.hovered) {
                hideDelay.stop()
                root.pointerHeld = true
            } else {
                hideDelay.restart()
            }
        }
    }

    // --- MODULE PLACEMENT ---
    // Each module name in the settings file maps to the component placed into
    // the left/center/right groups. Unknown names load nothing.
    Component { id: cTerminal;   TerminalModule {} }
    Component {
        id: cWorkspaces
        WorkspacesModule {
            minWorkspaces: root.settings.workspaces.count
        }
    }
    Component { id: cLauncher;   LauncherModule {} }
    Component { id: cClipboard;  ClipboardModule {} }
    // Whether the calendar panel is showing. The panel is an information layer
    // of the clock module, drawn inside this window (see CalendarPanel.qml), so
    // the bar carries it rather than depending on a separate calendar window.
    property bool calendarOpen: false
    property bool audioMenuOpen: false
    property var volumeRef: null
    property var audioSinkAvailability: ({})

    function audioSinkIsAvailable(name: string): bool {
        // Keep sinks visible until PipeWire/PulseAudio reports port availability.
        // This preserves virtual or unusual sinks that do not expose ports.
        return audioSinkAvailability[name] !== false
    }

    function audioSinkLabel(node): string {
        if (!node)
            return "Audio output"

        let nodeName = String(node.name || "")
        let hdmi = nodeName.match(/hifi__hdmi(\d+)__sink/i)
        if (hdmi)
            return "HDMI / DisplayPort " + hdmi[1]

        let description = String(node.description || "").trim()
        return description || nodeName.replace(/[._]+/g, " ") || "Audio output"
    }

    function refreshAudioSinkAvailability(): void {
        audioSinkAvailabilityProcess.running = false
        audioSinkAvailabilityProcess.running = true
    }

    function updateAudioSinkAvailability(raw: string): void {
        let next = {}
        let sinks = raw.split(/(?=^Sink #\d+)/m)
        for (let block of sinks) {
            let nameMatch = block.match(/^\s*Name:\s*(.+)$/m)
            if (!nameMatch)
                continue
            let name = nameMatch[1].trim()
            let portsMatch = block.match(/^\s*Ports:\s*\n([\s\S]*?)(?=^\s*Active Port:|^\s*Properties:|$)/m)
            if (!portsMatch) {
                next[name] = true
                continue
            }
            let statusLines = portsMatch[1].split("\n").filter(line =>
                /\b(?:not available|available|unknown)\b/i.test(line))
            let allUnavailable = statusLines.length > 0 && statusLines.every(line =>
                /\bnot available\b/i.test(line))
            next[name] = !allUnavailable
        }
        audioSinkAvailability = next
    }

    Process {
        id: audioSinkAvailabilityProcess
        command: ["pactl", "list", "sinks"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: root.updateAudioSinkAvailability(this.text)
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: root.audioMenuOpen
        onTriggered: root.refreshAudioSinkAvailability()
    }

    // The placed clock module, tracked so the panel can be centered under it.
    property var clockRef: null

    Component {
        id: cClock
        ClockModule {
            id: clockModule
            expanded: pill.expanded
            timeFormat: root.settings.clock.format
            dateFormat: root.settings.clock.dateFormat
            fixedDate: root.settings.clock.fixedDate ?? ""
            calendarCommand: root.settings.clock.calendarCommand
            onCalendarToggleRequested: root.calendarOpen = !root.calendarOpen
            Component.onCompleted: root.clockRef = clockModule
            Component.onDestruction: {
                if (root.clockRef === clockModule)
                    root.clockRef = null
            }
        }
    }
    Component { id: cSwaync;     SwayncModule {} }
    // True while a system-tray context menu is open. Kept at window scope so
    // the pill can pin itself expanded while a menu is up (the tray lives in
    // the right area, which only exists while expanded).
    property bool trayMenuOpen: false
    Component {
        id: cSystemTray
        SystemTrayModule {
            chip: root.settings.systemtray.chip
            // Rebuild keyboard navigation when the tray empties or repopulates
            // (it collapses out of the layout when it has no items).
            onCollapsedChanged: Qt.callLater(root.rebuildNavItems)
            // Surface the open-menu state up to the window so the pill stays
            // expanded for as long as a tray menu is showing.
            Binding {
                target: root
                property: "trayMenuOpen"
                value: menuOpen
            }
        }
    }
    Component { id: cLogo;       Ml4wLogoModule {} }
    Component { id: cPower;      PowerModule {} }
    Component {
        id: cVolume
        VolumeModule {
            id: volumeModule
            settingsCommand: root.settings.volume.settingsCommand
            Component.onCompleted: root.volumeRef = volumeModule
            Component.onDestruction: {
                if (root.volumeRef === volumeModule) {
                    root.volumeRef = null
                    root.audioMenuOpen = false
                }
            }
            Connections {
                target: volumeModule
                function onOutputMenuOpenChanged() {
                    root.audioMenuOpen = volumeModule.outputMenuOpen
                    if (root.audioMenuOpen)
                        root.refreshAudioSinkAvailability()
                }
            }
        }
    }
    Component {
        id: cUpdates
        UpdatesModule {
            // Rebuild the keyboard navigation list when the module hides or
            // reappears (its collapsed state tracks the available update count).
            onCollapsedChanged: Qt.callLater(root.rebuildNavItems)
        }
    }
    Component {
        id: cBattery
        BatteryModule {
            // Rebuild the keyboard navigation list when the module hides or
            // reappears (it only shows while running on battery power).
            onCollapsedChanged: Qt.callLater(root.rebuildNavItems)
        }
    }
    Component { id: cPowerProfile; PowerProfileModule {} }

    readonly property var moduleComponents: ({
        "terminal":   cTerminal,
        "workspaces": cWorkspaces,
        "clipboard":  cClipboard,
        "launcher":   cLauncher,
        "clock":      cClock,
        "swaync":     cSwaync,
        "systemtray": cSystemTray,
        "logo":       cLogo,
        "power":      cPower,
        "updates":      cUpdates,
        "volume":       cVolume,
        "battery":      cBattery,
        "powerprofile": cPowerProfile
    })

    // --- KEYBOARD NAVIGATION ---
    // Ordered left-to-right list of the navigable items, rebuilt from the
    // placed modules whenever the layout or the (dynamic) workspace buttons
    // change. The workspace buttons are spliced in at the workspaces module's
    // position; collection modules without a single action (the system tray)
    // are skipped.
    property var navItems: []
    // Index of the keyboard-selected item, or -1 when none is selected.
    property int focusIndex: -1

    // The placed workspaces module, tracked so navItems can be rebuilt when its
    // button list changes (workspaces appear/disappear asynchronously).
    property var workspacesRef: null
    Connections {
        target: root.workspacesRef
        ignoreUnknownSignals: true
        function onNavButtonsChanged(): void { root.rebuildNavItems() }
    }

    function rebuildNavItems(): void {
        let items = []
        let ws = null
        let groups = [leftRepeater, centerRepeater, rightRepeater]
        for (let g = 0; g < groups.length; g++) {
            let rep = groups[g]
            for (let i = 0; i < rep.count; i++) {
                let loader = rep.itemAt(i)
                let m = loader ? loader.item : null
                if (!m)
                    continue
                if (m.collapsed === true)                // hidden (e.g. updates)
                    continue
                if (m.navButtons !== undefined) {        // workspaces
                    ws = m
                    items = items.concat(m.navButtons)
                } else if (typeof m.activate === "function") {
                    items.push(m)
                }
            }
        }
        root.workspacesRef = ws
        root.navItems = items
    }

    Component.onCompleted: Qt.callLater(rebuildNavItems)
    onSettingsChanged: Qt.callLater(rebuildNavItems)

    // Highlight exactly the item at focusIndex and clear all others. Called
    // both when the selection moves and when navItems changes underneath it.
    function applyFocus(): void {
        let items = root.navItems
        for (let i = 0; i < items.length; i++)
            items[i].focused = (i === root.focusIndex)
    }

    onFocusIndexChanged: applyFocus()
    onNavItemsChanged: {
        // Keep the selection in range when the workspace count changes.
        if (root.focusIndex >= root.navItems.length)
            root.focusIndex = root.navItems.length - 1
        applyFocus()
    }

    onBarExpandedChanged: {
        if (barExpanded) {
            focusIndex = 0
            keyHandler.forceActiveFocus()
        } else {
            focusIndex = -1
        }
    }

    function moveFocus(dir: int): void {
        if (!barExpanded)
            return
        let n = root.navItems.length
        root.focusIndex = (root.focusIndex + dir + n) % n
    }

    // Forward an Up/Down press to the keyboard-selected module if it exposes a
    // step() function (e.g. the volume module), so the arrows adjust it in place
    // without leaving keyboard-navigation mode.
    function stepFocused(dir: int): void {
        if (root.focusIndex < 0 || root.focusIndex >= root.navItems.length)
            return
        let m = root.navItems[root.focusIndex]
        if (typeof m.step === "function")
            m.step(dir)
    }

    function activateFocused(): void {
        // Running any module other than the clock (which toggles the panel
        // itself) dismisses the calendar.
        let m = (root.focusIndex >= 0 && root.focusIndex < root.navItems.length)
            ? root.navItems[root.focusIndex] : null
        if (m && m !== root.clockRef)
            root.calendarOpen = false
        // Likewise any module other than the volume one closes its output menu.
        if (m && m !== root.volumeRef && root.volumeRef)
            root.volumeRef.closeOutputMenu()
        if (m)
            m.activate()
        // Collapse so the keyboard is handed back to the (possibly newly
        // launched) application instead of staying captured by the bar.
        root.barExpanded = false
    }

    // The calendar panel's IPC, kept on the same target and with the same
    // function names it had when the calendar was its own window, so the
    // existing callers keep working: the SUPER + CTRL + C keybinding, the
    // waybar clock's on-click and the ml4w-calendar shell alias.
    IpcHandler {
        target: "calendar"
        function toggle(): void { root.calendarOpen = !root.calendarOpen }
        function open(): void { root.calendarOpen = true }
        function close(): void { root.calendarOpen = false }
        function isOpen(): bool { return root.calendarOpen }
    }

    IpcHandler {
        target: "statusbar"
        function toggle(): void { root.setEnabled(!root.settings.bar.enabled) }
        // Named enable/disable rather than show/hide: "show" is a reserved
        // subcommand of "qs ipc" and would never reach the function.
        function enable(): void { root.setEnabled(true) }
        function disable(): void { root.setEnabled(false) }
        // Persist and apply the bar mode: pill, expanded or fullwidth.
        // Switched from the SidebarApp.
        function setMode(mode: string): void { root.setMode(mode) }
        function getMode(): string { return root.barMode }
        // Older names, kept for scripts/keybindings that still call them.
        function alwaysExpand(): void { root.setMode("expanded") }
        function autoCollapse(): void { root.setMode("pill") }
        // Persist and apply the autohide mode, toggled from the SidebarApp
        // switch and from the ml4w-toggle-statusbar-autohide script.
        function autohideOn(): void { root.setAutohide(true) }
        function autohideOff(): void { root.setAutohide(false) }
        function autohideToggle(): void {
            root.setAutohide(!root.settings.bar.autohide)
        }
        // Re-read config.json from disk (used by the SidebarApp switch).
        function refresh(): void { root.reloadSettings() }
        // Expand the bar (if needed) and grab the keyboard for navigation.
        // Bound to SUPER + SPACE. Idempotent: when the bar is already expanded
        // it only re-grabs keyboard focus instead of toggling back to collapsed,
        // so the keybinding always lands in keyboard-navigation mode.
        function focus(): void {
            root.barExpanded = true
            keyHandler.forceActiveFocus()
        }
        // Toggle between collapsed and expanded mode.
        function expand(): void { root.barExpanded = !root.barExpanded }
        function collapse(): void { root.barExpanded = false }
        // Re-read config.json and apply the changes.
        function reload(): void { root.reloadSettings() }
    }

    color: "transparent"

    // Full-width strip anchored to the top of the screen
    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: 0
    }

    // The band the bar itself occupies — what the window used to be as a whole,
    // before it grew to hold the calendar panel.
    readonly property int bandHeight: barHeight + 40

    // Room below the band for the calendar panel, which is drawn inside this
    // window. Like the dock's context menu it is reserved permanently rather
    // than added when the panel opens: resizing a layer surface while the panel
    // is sliding fights the animation. The area stays transparent and
    // click-through (see mask), and the reserved zone is computed from
    // reservedHeight, so the extra height costs nothing.
    readonly property int calendarReserve: calendarPanel.implicitHeight + 40
    implicitHeight: bandHeight + calendarReserve

    // With autohide off the strip the bar reserves takes pointer input (see
    // inputHeight).
    // While autohiding only the pill and a full-width strip at the top of the
    // screen do, so the rest of the band stays click-through and never swallows
    // clicks meant for the windows behind it: hidden the strip is the hot zone
    // that reveals the bar, revealed it bridges the gap above the pill. The strip
    // has to keep taking input after the reveal, or the pointer that triggered it
    // — still at the very top of the screen, and possibly nowhere near the pill
    // horizontally — would land outside the input region and hide the bar right
    // back again.
    readonly property int hotZoneHeight: root.revealed
        ? Math.max(3, Math.round(pill.y))
        : 3

    // Top edge of the pill, clamped to the window: while it is slid out its y is
    // negative, and a region may not start above the window.
    readonly property int pillTop: Math.max(0, Math.round(pill.y))

    // Top edge of the calendar panel, clamped the same way: it slides in from
    // above the window, so its y is negative for part of the animation.
    readonly property int calendarTop: Math.max(0, Math.round(calendarPanel.y))

    // The bar's regions are dropped entirely when the bar is switched off, so a
    // window kept mapped only to show the calendar does not swallow clicks
    // across the top of the screen.
    readonly property bool barTakesInput: root.barEnabled

    // How far down the bar takes input with autohide off. This must not reach
    // past the space the bar keeps clear of windows: bandHeight does (it includes
    // room for the shadow), and would swallow clicks on the top edge of the
    // windows below, such as their menu bars. The full-width bar ends at its own
    // height; the pill is always covered, even with a small reservedHeight.
    readonly property int inputHeight: root.fullWidth
        ? root.barHeight
        : Math.max(root.reservedHeight, Math.round(pill.y + pill.height))

    mask: Region {
        Region {
            x: 0
            y: 0
            width: (root.autohide || !root.barTakesInput) ? 0 : root.width
            height: (root.autohide || !root.barTakesInput) ? 0 : root.inputHeight
        }
        // The pill. While it is slid out this shrinks to nothing and the hot
        // zone below covers the sliver left at the screen edge.
        Region {
            x: Math.round(pill.x)
            y: root.pillTop
            width: (root.autohide && root.barTakesInput) ? Math.round(pill.width) : 0
            height: (root.autohide && root.barTakesInput)
                ? Math.max(0, Math.round(pill.y + pill.height) - root.pillTop)
                : 0
        }
        Region {
            x: 0
            y: 0
            width: (root.autohide && root.barTakesInput) ? root.width : 0
            height: (root.autohide && root.barTakesInput) ? root.hotZoneHeight : 0
        }
        // The calendar panel, so its buttons are clickable while it is showing.
        Region {
            x: Math.round(calendarPanel.x)
            y: root.calendarTop
            width: root.calendarOpen ? Math.round(calendarPanel.width) : 0
            height: root.calendarOpen
                ? Math.max(0, Math.round(calendarPanel.y + calendarPanel.height)
                    - root.calendarTop)
                : 0
        }
        // The output dropdown extends below the statusbar. Include it in the
        // layer surface input mask while open, or clicks pass through it.
        Region {
            x: root.audioMenuOpen ? Math.round(audioOutputPanel.x) : 0
            y: root.audioMenuOpen ? Math.round(audioOutputPanel.y) : 0
            width: root.audioMenuOpen ? Math.round(audioOutputPanel.width) : 0
            height: root.audioMenuOpen ? Math.round(audioOutputPanel.height) : 0
        }
    }

    // A click anywhere in this window that is not on a panel or on a module
    // closes the calendar and the audio output menu (the focus grab only covers
    // clicks in other windows). Declared before the pill and the panels so they
    // get the click first.
    MouseArea {
        anchors.fill: parent
        enabled: root.calendarOpen || root.audioMenuOpen
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: {
            root.calendarOpen = false
            if (root.volumeRef)
                root.volumeRef.closeOutputMenu()
        }
    }

    // ==========================================
    // CENTERED PILL
    // ==========================================
    Item {
        id: pill
        // Not shown when the bar is switched off and the window is mapped only
        // to carry the calendar panel.
        visible: root.barEnabled
        anchors.horizontalCenter: parent.horizontalCenter
        // Center the pill within the reserved band. The window is taller than
        // the band (to fit the shadow / expanded pill), so offset accordingly.
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: revealedOffset + revealShift

        // Offset that centers the pill within the reserved band; the window is
        // taller than the band (to fit the shadow / expanded pill).
        // The full-width bar is flush with the top edge instead.
        readonly property real revealedOffset: root.fullWidth
            ? (height / 2) - (root.implicitHeight / 2)
            : (root.reservedHeight / 2) - (root.implicitHeight / 2)
        // Offset that leaves only a 3px sliver of the pill at the top of the
        // screen, i.e. slid fully out of view.
        readonly property real hiddenOffset:
            3 - height - (root.implicitHeight - height) / 2

        // The slide itself is animated as an extra shift rather than the whole
        // offset, so a change of the bar/pill height still repositions the pill
        // instantly instead of sliding it.
        property real revealShift: root.revealed
            ? 0
            : (hiddenOffset - revealedOffset)

        Behavior on revealShift {
            NumberAnimation {
                duration: root.settings.pill.animationDuration
                easing.type: Easing.OutQuint
            }
        }

        // Collapsed = sized to content, Expanded = fixed width.
        // While autohiding, the hover that reveals the bar also expands it: the
        // pointer that triggers the reveal sits in the hot zone at the screen
        // edge, above the pill, so hoverHandler alone would leave the bar slid in
        // but collapsed until the pointer reached the pill itself.
        property bool expanded: hoverHandler.hovered || root.barExpanded
            || root.alwaysExpanded || root.trayMenuOpen
            || (root.autohide && root.pointerHeld)
        // 0 in the settings file means "hug the center content".
        property real collapsedWidth: root.settings.pill.collapsedWidth > 0
            ? root.settings.pill.collapsedWidth
            : centerArea.implicitWidth + 32

        // Minimum width the content needs so the centered center area never
        // overlaps the left/right areas. The center stays centered, so each
        // side must clear half of it: the bar has to be at least as wide as the
        // center plus twice the wider of the two side areas (whichever side
        // would collide first), plus the 16px edge margins and some breathing
        // room. Computed live so adding workspaces (or any module growing)
        // pushes the bar wider instead of clipping.
        property real contentWidth: centerArea.implicitWidth
            + 2 * Math.max(leftArea.implicitWidth, rightArea.implicitWidth)
            + 64
        // expandedWidth from the settings file is treated as a minimum: the
        // pill grows past it when the content needs more room.
        property real expandedWidth: Math.max(
            root.settings.pill.expandedWidth, contentWidth)

        width: root.fullWidth ? root.width
            : expanded ? expandedWidth : collapsedWidth
        height: root.fullWidth ? root.barHeight
            : expanded ? root.barHeight + 10 : root.barHeight

        Behavior on width {
            NumberAnimation {
                duration: root.settings.pill.animationDuration
                easing.type: Easing.OutQuint
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: root.settings.pill.animationDuration
                easing.type: Easing.OutQuint
            }
        }

        HoverHandler {
            id: hoverHandler
        }

        // Captures arrow keys (navigate), Return (execute) and Escape
        // (collapse) while the bar is in expanded mode.
        FocusScope {
            id: keyHandler
            anchors.fill: parent
            focus: root.barExpanded
            Keys.onLeftPressed: root.moveFocus(-1)
            Keys.onRightPressed: root.moveFocus(1)
            Keys.onUpPressed: root.stepFocused(1)
            Keys.onDownPressed: root.stepFocused(-1)
            Keys.onReturnPressed: root.activateFocused()
            Keys.onEnterPressed: root.activateFocused()
            Keys.onEscapePressed: {
                // Close the calendar first; a second Escape collapses the bar.
                if (root.calendarOpen)
                    root.calendarOpen = false
                else
                    root.barExpanded = false
            }
        }

        RectangularShadow {
            // Hidden while blur is on: the blur would end in a hard edge
            // around the panel (see Theme.blurEnabled).
            visible: !Theme.statusbarBlurEnabled && opacity > 0
            // The shadow is a filled, blurred rectangle under the whole bar, so
            // it shows through a translucent fill as a grey background. Fade it
            // with the fill: full strength at the configured expanded opacity,
            // gone at 0.
            opacity: Math.min(1, pillBg.fillOpacity
                / Math.max(0.01, root.settings.opacity.expanded))
            anchors.fill: pillBg
            radius: pillBg.radius
            blur: 15
            color: Qt.rgba(Theme.shadow.r, Theme.shadow.g, Theme.shadow.b, 0.4)
        }

        // Background: fill + gradient border, each with its own opacity
        // (PanelBackground). The Opacity slider (Theme.statusbarOpacity: the
        // global value, or the status bar's own when unlinked in sidebar >
        // Appearance) overrides opacity.expanded when it is set; the
        // collapsed pill keeps its configured ratio to the expanded one. The
        // border follows the fill or stays at 80% (Transparent Border switch).
        PanelBackground {
            id: pillBg
            anchors.fill: parent
            // The full-width bar has no border and no rounded corners.
            radius: root.fullWidth ? 0 : root.settings.pill.radius
            borderWidth: root.fullWidth ? 0 : root.settings.border.width
            fillOpacity: {
                let exp = root.settings.opacity.expanded
                let col = root.settings.opacity.collapsed
                if (Theme.statusbarOpacity < 0)
                    return pill.expanded ? exp : col
                let g = Theme.statusbarOpacity / 100
                return pill.expanded ? g : (exp > 0 ? g * col / exp : g)
            }
            Behavior on fillOpacity {
                NumberAnimation {
                    duration: root.settings.pill.animationDuration
                    easing.type: Easing.OutQuint
                }
            }

            // Border colors come from the settings file; empty strings fall
            // back to the dynamic wallpaper theme.
            colorTop: root.settings.border.colorTop !== ""
                ? root.settings.border.colorTop
                : (Theme.wallpaper_gradient_start || Theme.primary)
            colorBottom: root.settings.border.colorBottom !== ""
                ? root.settings.border.colorBottom
                : (Theme.wallpaper_gradient_end || Theme.on_primary)
        }

        // ==========================================
        // LEFT AREA (only visible when expanded)
        // ==========================================
        RowLayout {
            id: leftArea
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            opacity: pill.expanded ? 1 : 0
            visible: opacity > 0
            enabled: pill.expanded

            Behavior on opacity {
                NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
            }

            Repeater {
                id: leftRepeater
                model: root.settings.modules.left
                Loader {
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: root.moduleComponents[modelData] || null
                    onLoaded: Qt.callLater(root.rebuildNavItems)
                }
            }
        }

        // ==========================================
        // CENTER AREA (always visible)
        // ==========================================
        RowLayout {
            id: centerArea
            anchors.centerIn: parent
            spacing: 14

            Repeater {
                id: centerRepeater
                model: root.settings.modules.center
                Loader {
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: root.moduleComponents[modelData] || null
                    onLoaded: Qt.callLater(root.rebuildNavItems)
                }
            }
        }

        // ==========================================
        // RIGHT AREA (only visible when expanded)
        // ==========================================
        RowLayout {
            id: rightArea
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            opacity: pill.expanded ? 1 : 0
            visible: opacity > 0
            enabled: pill.expanded

            Behavior on opacity {
                NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
            }

            Repeater {
                id: rightRepeater
                model: root.settings.modules.right
                Loader {
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: root.moduleComponents[modelData] || null
                    // Collapse the layout slot when the module marks itself
                    // collapsed (e.g. the updates module with no pending
                    // updates). Reading the plain `collapsed` flag — rather than
                    // the module's effective `visible` — avoids a binding latch
                    // that would pin this Loader hidden once the right area
                    // collapses in the pill's collapsed state.
                    visible: (item && item.collapsed !== undefined) ? !item.collapsed : true
                    onLoaded: Qt.callLater(root.rebuildNavItems)
                }
            }
        }
    }

    // ==========================================
    // CALENDAR PANEL
    // ==========================================
    // Declared after the pill so it draws on top of it, hanging below the clock
    // module it belongs to and clamped to stay on screen.
    CalendarPanel {
        id: calendarPanel

        isOpen: root.calendarOpen

        x: {
            // Centered on the clock when one is placed, on the bar otherwise.
            // The clock is loaded into a Loader inside the center area, so its
            // own x is 0 — the Loader holding it is what moves.
            let holder = root.clockRef ? root.clockRef.parent : null
            if (!holder)
                return Math.round((root.width - width) / 2)
            let center = pill.x + centerArea.x + holder.x + holder.width / 2
            return Math.round(Math.max(8,
                Math.min(root.width - width - 8, center - width / 2)))
        }

        // Hangs calendarGap below the bottom of the pill. The card sits
        // cardInset inside the panel (the drop shadow's room), so that inset is
        // taken off the panel's own position.
        readonly property int calendarGap: 26
        openY: Math.round(pill.y + pill.height + calendarGap - cardInset)
    }

    // This dropdown lives in the statusbar layer surface itself so its rows
    // receive pointer input under the layer-shell mask, like the calendar panel.
    Item {
        id: audioOutputPanel
        z: 100
        visible: root.audioMenuOpen
        width: 260
        height: outputList.contentHeight + 12

        x: {
            if (!root.volumeRef)
                return 8
            // The audio module is loaded into a Loader in rightArea; sum those
            // parent offsets explicitly so the panel uses statusbar-window
            // coordinates (mapToItem on the layer-shell window can report 0,0).
            let host = root.volumeRef.parent
            let px = pill.x + rightArea.x + (host ? host.x : 0) + root.volumeRef.x
            return Math.round(Math.max(8, Math.min(root.width - width - 8, px)))
        }
        y: {
            if (!root.volumeRef)
                return 0
            let host = root.volumeRef.parent
            return Math.round(pill.y + rightArea.y + (host ? host.y : 0)
                + root.volumeRef.y + root.volumeRef.height + 6)
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.background
            radius: 10
            border.width: 1
            border.color: Theme.primary
        }

        // Swallow clicks on the card's padding so they don't reach the
        // window-wide dismiss area behind it and close the menu.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
        }

        ListView {
            id: outputList
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            spacing: 2

            // Only available output devices. Filtering here rather than
            // collapsing the other nodes' rows to zero height keeps the list
            // spacing from piling up as gaps between the entries.
            model: Pipewire.nodes.values.filter(node =>
                node.isSink && !node.isStream && node.audio !== null
                && root.audioSinkIsAvailable(node.name))
            delegate: Rectangle {
                required property var modelData
                width: outputList.width
                height: 36
                radius: 7
                color: modelData === Pipewire.defaultAudioSink
                    || rowMouse.containsMouse ? Theme.primary : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    text: root.audioSinkLabel(modelData)
                    color: modelData === Pipewire.defaultAudioSink || rowMouse.containsMouse
                        ? Theme.background
                        : Theme.primary
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.volumeRef)
                            root.volumeRef.selectSink(modelData)
                    }
                }
            }

            // Last entry, below a divider: opens the configured audio control
            // app (volume.settingsCommand, pavucontrol by default) for
            // everything the dropdown does not cover. Hidden, divider included,
            // when that setting is empty.
            footer: Item {
                readonly property bool shown: root.volumeRef !== null
                    && root.volumeRef.settingsCommand !== ""
                visible: shown
                width: outputList.width
                height: shown ? 47 : 0

                Rectangle {
                    x: 4
                    y: 5
                    width: parent.width - 8
                    height: 1
                    color: Theme.primary
                    opacity: 0.3
                }

                Rectangle {
                    y: 11
                    width: parent.width
                    height: 36
                    radius: 7
                    color: settingsMouse.containsMouse ? Theme.primary : "transparent"

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        text: "More Settings"
                        color: settingsMouse.containsMouse ? Theme.background : Theme.primary
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }

                    MouseArea {
                        id: settingsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.volumeRef)
                                root.volumeRef.openSettings()
                        }
                    }
                }
            }
        }
    }
}
