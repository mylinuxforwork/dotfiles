Version 2.18
--------------------------------------------------------
- New alias `start-ml4wos` for bash and zsh to start the ML4W OS (Hyprland) from the terminal
- New default file manager Luciole. Will be installed only during new installations. For updates install Luciole manually as described here: https://github.com/noctalia-dev/luciole
- Add "Statusbar Mode" selector to the Widgets section of the sidebar (replaces the "Statusbar Expanded" switch): Pill (expands on hover), Expanded (default) or Full Width, a new edge-to-edge bar across the top of the monitor without gap, border or rounded corners. Saved as "mode" in the "bar" section of ~/.config/ml4w-statusbar/config.json and can also be changed with "qs ipc call statusbar setMode pill|expanded|fullwidth". An existing "alwaysExpanded" setting is still respected while "mode" is not set
- Add "Link Status Bar", "Status Bar Opacity" and "Status Bar Blur" to the Widgets section of the sidebar. Linked (default), the status bar follows the Opacity and Blur settings of the Appearance section. Unlinked, the status bar and its calendar get their own opacity and blur. Saved to ~/.config/ml4w/settings/quickshell-statusbar-linked, quickshell-statusbar-opacity and quickshell-statusbar-blur. ~/.config/ml4w/scripts/ml4w-quickshell-blur has the new options "statusbar on|off|toggle|get" and "link on|off|get". The status bar now uses its own layer namespace "ml4w-statusbar" (custom Hyprland layer rules for the status bar must use it instead of "quickshell")
- The drop shadow of the status bar and calendar now fades with the background opacity, so a fully transparent status bar shows no grey background when blur is off
- Add reset buttons to the Appearance, Widgets and System sections of the sidebar (left of the collapse arrow) to set the values of the section back to the defaults. Click twice to confirm. Can also be run with ~/.config/ml4w/scripts/ml4w-sidebar-reset appearance|widgets|system
- New application launcher: the ML4W Launcher (https://github.com/mylinuxforwork/ml4w-launcher), built with Quickshell, replaces Walker. It has a search field, pinned apps (right click or CTRL + F to pin, drag to reorder) and a dmenu mode used by the ML4W menus (keybindings, screenshot, themes, wallpaper effects). It follows the Opacity, Blur and Transparent Border settings of the sidebar and has its own config in ~/.config/ml4w-launcher/config.json. The launcher setting (sidebar, ML4W Settings, ~/.config/ml4w/settings/launcher) is now "quickshell" or "rofi", an existing "walker" is converted. Walker is no longer supported, installed or started; if you do not need it anymore, remove it with "ml4w-walker uninstall". The clipboard manager and the clipboard module of the status bar now always use the history of cliphist, entries of the Walker history are not taken over. The option "--walker-args" of ~/.config/ml4w/scripts/ml4w-launcher was removed, and the themes glass-walker and modern-walker are now glass-quickshell and modern-quickshell

Version 2.17.1
--------------------------------------------------------
- The sidebar is now organized in collapsible sections: Sound (with the media players), Brightness (with the Blue Light Filter), Appearance, Widgets and System. Click a section title to collapse or expand it. Sound, Brightness and Appearance are expanded by default, Widgets and System are collapsed. The state is kept while Quickshell is running
- Add "Opacity" slider to the Appearance section of the sidebar to set the background opacity of the status bar, calendar, sidebar, wallpaper selector, dock and power menu. Only the backgrounds become transparent, the content stays fully visible. The value (0-100) is saved to ~/.config/ml4w/settings/quickshell-opacity. The default is 50%. In the status bar the slider sets the opacity of the expanded bar and the collapsed bar keeps its lighter ratio. Dock and power menu read the file with the new "opacityFile" option in the "theme" section of ~/.config/ml4w-dock/config.json and ~/.config/ml4w-powermenu/config.json. Set it to "" to keep their own "opacity" setting
- Add "Blur" switch below the Opacity slider in the Appearance section of the sidebar to blur the background behind the status bar, calendar, sidebar, wallpaper selector, dock and power menu (on by default). The strength follows the blur settings of the selected decoration variation. While blur is on, the drop shadows of these elements are hidden, because the blur would end in a hard edge around them. Dock and power menu read the state with the new "blurFile" option in the "theme" section of their config.json. The selection is saved to ~/.config/ml4w/settings/quickshell-blur and can also be changed with ~/.config/ml4w/scripts/ml4w-quickshell-blur (on, off, toggle, get)
- Add "Transparent Border" switch below the Blur switch in the Appearance section of the sidebar. On (default): the border of the status bar, calendar, sidebar, wallpaper selector, dock and power menu fades with the background opacity. Off: the border stays at 80% opacity. The selection is saved to ~/.config/ml4w/settings/quickshell-transparent-border. Dock and power menu read it with the new "transparentBorderFile" option in the "theme" section of their config.json
- Add "clipboard" module to the status bar, placed right of the workspaces. It shows the number of entries in the clipboard history of the selected launcher (walker or rofi) and opens the clipboard manager on click. Add "clipboard" to modules.left/center/right in ~/.config/ml4w-statusbar/config.json to place it elsewhere
- The walker clipboard history now shows the keybind hints like the app launcher: CTRL + D deletes the selected entry, CTRL + SHIFT + D clears the history (pinned entries are kept), CTRL + P pins an entry. "ml4w-cliphist w" now also clears the history when walker is the launcher

Version 2.17
--------------------------------------------------------
- Add wallpaper carousel as a modern alternative to the wallpaper selector. Open it with SUPER + W or with the new button to the left of the search field in the wallpaper selector. Move through the wallpapers with the left and right arrow keys or the mouse wheel, and select one with Return or a click. The wallpaper is set without transition and the carousel closes after one second. Can also be opened with "qs ipc call wallpaper-carousel toggle"
- Toggle floating for all windows of the workspace (SUPER + SHIFT + T) now arranges the floating windows in a grid with a 16px gap inside the free area of the monitor (respecting status bar and dock) instead of keeping their tiled or full screen size. A workspace with mixed tiled and floating windows is now switched completely to floating
- Add "Window Mode" switch to the sidebar to select the window mode: off uses Tiling (default), on uses Floating. In floating mode every new window opens floating, and switching the mode converts the open windows on all workspaces (floating windows are arranged in a grid). The selection is saved to ~/.config/ml4w/settings/window-mode and can also be changed with ~/.config/ml4w/scripts/ml4w-window-mode (floating, tiling, toggle, get)
- The packages listed in setup/packages/packages (default apps: kitty, neovim, nautilus, gnome-text-editor, firefox) are installed with the initial installation only and not with updates. This enables a safe replacement of selected default apps, e.g. after uninstalling Firefox and switching to another browser, an update will not install it again
- Add mute toggle to the volume icon of the sidebar. A click mutes the audio output, a second click unmutes it and restores the previous volume. The icon shows the current mute status, also when muted from somewhere else (e.g. status bar, keyboard or pavucontrol)
- Add audio output menu to the volume module of the status bar. A left click opens a list of the available output devices to switch the default output; currently playing audio moves to the selected device. The "More Settings" entry opens the audio control app set with "settingsCommand" in the "volume" section of ~/.config/ml4w-statusbar/config.json (default: pavucontrol). Leave it empty to hide the entry
- Add microphone slider below the loudness slider of the sidebar to set the volume of the default audio input. A click on the microphone icon mutes or unmutes the microphone, and the icon shows the current mute status
- Screenshot menu updated: the type of screenshot (Capture Everything, Capture Active Display, Capture Selection) is now selected first, followed by Immediate or Delayed. Three new options at the top take the screenshot immediately, copy it to the clipboard and save it without further steps.
- Add --transition option to ~/.config/ml4w/scripts/ml4w-wallpaper to override the transition effect setting for a single call (e.g. --transition none)
- Add Hypr App Switcher (https://github.com/anshifmonz/hypr-app-switcher) to switch between the applications on the active workspace. Open it with ALT + Tab (ALT + SHIFT + Tab to switch backwards). It is installed into ~/.local/share/hypr-app-switcher and started from ml4w-autostart

Version 2.16.1
--------------------------------------------------------
- The power menu has moved into its own repository: https://github.com/mylinuxforwork/ml4w-powermenu. It is installed into ~/.local/share/ml4w-powermenu and started from ml4w-autostart. Its installer adds the ml4w-powermenu command (~/.local/bin/ml4w-powermenu) to start, stop and control the power menu (toggle, open, close, reload, edit). Custom scripts or keybindings using "qs ipc call power toggle" must be changed to "ml4w-powermenu toggle"
- Add key board control for the power menu. Select the module with up and down arrow keys and confirm with Return.
- Add ~/.config/ml4w-powermenu/config.json to configure the power menu: the order of the buttons (buttons can also be hidden), the command of each button, and the size, spacing, shape, animation and colors of the menu
- The ML4W OS autostart log has moved from ~/.mydotfiles/ml4w-autostart.log to ~/.local/state/ml4w-os-hyprland. Each start writes a new log file named with the date and time (e.g. ml4w-autostart-2026-10-02_08-32-45.log), and only the last 10 logs are kept
- Add "Keybinds" button to the upper right of the sidebar to show all keybindings. The "All keybindings" button in the Welcome app has been renamed to "All Keybinds"
- Add "Launcher" switch to the sidebar to select the application launcher: on uses Walker, off uses Rofi. The selection is saved to ~/.config/ml4w/settings/launcher

Version 2.16
--------------------------------------------------------
- Add Blue Light Filter toggle switch to sidebar in addition to SUPER + SHIFT + H
- New quickshell windows installation script added. Using the latest version from GitHub
- Welcome app is now using the version information from ~/.config/ml4w/version.json
- The statusbar is now configured in one place only: ~/.config/ml4w-statusbar/config.json. The file is created on first start (migrated from the former ~/.config/ml4w-statusbar/statusbar.json or ~/.config/ml4w/settings/statusbar.json, which has been removed) and can be edited directly
- The dock is now configured in one place only: ~/.config/ml4w-dock/config.json. The file is created on first start (migrated from the former ~/.config/ml4w-dock/dock.json or ~/.config/ml4w/settings/dock.json, which has been removed) and can be edited directly
- Add new configuration for the status bar to define an alternative calendar app that can be launched with a right click on the clock module.
- Add new menu items "Open .mydotfiles Folder" and "Open Backup Folder" to the System menu of the Welcome app. Both open in your configured filemanager.
- Add launcher button to the left side of the dock. Left click opens the application launcher, right click opens the dock menu with Reload Dock, Settings and Edit configuration. The button can be hidden with the Launcher Icon switch in the dock settings or "launcherButton": false in ~/.config/ml4w-dock/config.json
- Add settings dialog to the dock. Open it from the dock menu, from Settings in the Dock menu of the sidebar or with ml4w-dock settings. The Dock Autohide switch has moved from the sidebar into the new dialog
- The dock has moved into its own repository: https://github.com/mylinuxforwork/ml4w-dock. It is installed into ~/.local/share/ml4w-dock and started from ml4w-autostart. Its installer adds the ml4w-dock command (~/.local/bin/ml4w-dock) to start, stop and control the dock (toggle, enable, disable, autohideToggle, reload, settings, edit)
- Add "editorCommand" to ~/.config/ml4w-dock/config.json to set the editor that opens the dock configuration. Falls back to xdg-open when it is empty or not found

Version 2.15.1
--------------------------------------------------------
- Add statusbar autohide switch to Sidebar. Can also be toggled with keybinding SUPER + ALT + B
- Add dock autohide switch to Sidebar. Can also be toggled with keybinding SUPER + ALT + D. Reload Dock moved to SUPER + SHIFT + D
- Add toggle switch to sidebar to temporarly disable hypridle (disable auto-lock)
- Add new workspace-split monitor variation to split workspaces between multiple monitors. Can be selected in the Settings App/System Settings. Copy the file for individual setups
- Removed all AUR packages from dependencies. AUR Helper must be installed separately if needed.

Version 2.15
--------------------------------------------------------
- nwg-dock-hyprland replaced with Quickshell based dock (nwg-dock-hyprland not supported on Fedora 44)
- Scratchpad feature updated: SUPER + SHIFT + S to move the current window into the scratchpad workspace.
  SUPER + S to toggle the scatchpad workspace.
- Fedora Copr updates
- Using Quickshell Status Bar as default (due to existing mouse click issue on Waybar stable). Waybar can be selected from the sidebar.
- Global ML4W Themes have been temporarily removed. They will be back soon.
- walker and nwg-dock-hyprland configs removed

Version 2.14.1
--------------------------------------------------------
- The Quickshell statusbar can be configured in ~/.config/ml4w-statusbar/statusbar.json The file must be created individually. The full list of configuration options are available here: https://ml4w.com/os/ml4w-apps/statusbar
- You can keep the status bar expanded with new setting "alwaysExpanded": true for the bar section. Also available as a toggle switch in the sidebar.
- Flexible width for the statusbar if the width of "expandedWidth": 680 is not enough.
- New status bar modules: Volume control, battery status, power profile plus submenu
- Status Bar (Waybar or Quickshell) can be reloaded with SUPER + SHIFT + B and toggled with SUPER + CTRL + B
- Added Network Manager Applet (nm-applet) to ml4w-autostart
- Rofi menues can be closed by clicking outside of Rofi.

Version 2.14.0
--------------------------------------------------------
- New optional Quickshell-based statusbar — activate in Sidebar, expand with hover or SUPER + SPACE
- Added Dock autohide toggle to Sidebar
- Multi-layout keyboard switching via ALT + SHIFT (configure layouts in input.lua, e.g. kb_layout = "de,us")
- Toggle special workspace with SUPER + SHIFT + S
- Navigate Powermenu options with arrow keys, confirm with Return
- New SVG icons for Powermenu and Sidebar
- Sidepad temporarily removed — will be replaced by a new scratchpad feature

Version 2.13.0
--------------------------------------------------------
- Hyprland Configuration converted into new lua format.
- hyprsysteminfo added to Welcome App
- hyprshutdown added to Power App
- Add .conf cleanup script ~/.config/ml4w/scripts/ml4w-remove-conf to remove all .conf files from ~/.config/hypr that has been replaced with .lua
- Wallpaper folder can be set directly in the wallpaper widget
- Prepared for HyprMod. Can be installed from the Welcome App. Shows additional launch buttons on Welcome App and Sidebar if installed.
- Drop Shadows added to Quickshell PanelWindows for UI consistance.

Version 2.12.3
--------------------------------------------------------
- Compatible with Hyprland 0.55.x (legacy conf). Change to Lua will follow soon with 2.13.
- Fastfetch can be deactivated and activated from the sidebar

Version 2.12.2
--------------------------------------------------------
- Update matugen to the latest version
- Using awww as default wallpaper engine
- Transition effects can be set in the Settings App and Appearance
- New Quickshell based wallpaper selector. Toggle with SUPER+CTRL+W
- Waypaper can be selected optionally in the Settings App and Default Apps but must be installed separately.

Version 2.12.1
--------------------------------------------------------
- Replaced swww with awww
- Installation of waypaper-git to support awww and latest hyprpaper
- Compatible with Hyprland 0.54.3
- Welcome App url fixes

Version 2.12.0
--------------------------------------------------------
- Flatpaks ML4W Welcome App, Settings App, Sidebar App and Calendar App replaced with Quickshell
- wlogout replaced with a Quickshell widget
- ML4W Hyprland Settings app can be installed optionally from the Welcome app or as described here: https://github.com/mylinuxforwork/hyprland-settings
- New snapshot script for timeshift and grub-btrfs ~/.config/ml4w/scripts/ml4w-snapshot supporting Arch, Fedora based distros and openSuse Tumbleweed
- New pacman update script for Arch to enable colors, parallel downloads and ILoveCandy ~/.config/ml4w/scripts/ml4w-pacman
- New keybinding to toggle the active window to floating and pin: SUPER+ALT+T
- New keybinding to toggle the calendar widget: SUPER+CTRL+C
- Quickshell Overview added. Can be toggled with CTRL+TAB

Version 2.11.1
--------------------------------------------------------
- Compatible with Hyprland 0.54.x
- Neovim configuration moved to own repository https://github.com/mylinuxforwork/ml4w-nvim 
- Install the ML4W nvim configuration from the Welcome App in Settings/Options or with ~/.config/ml4w/scripts/ml4w-install-nvim
- New default icon theme kora-pgrey
- Switched back to Bibata Cursor Theme
- New keybinding: SUPER+SHIFT+M to toggle between dark and light mode
- Hyprshade replaced with Hyprsunset. Configuration in ~./config/hypr/hyprsunset.conf (can be restored for updates)

Version 2.11.0
--------------------------------------------------------
- The SDDM script can copy the current wallpaper to SDDM and use it as a background image. Start the script with ~/.config/ml4w/scripts/ml4w-install-sddm or from the Welcome App/Settings/Display Manager
- New installation script based on the script based ML4W Dotfiles Installer
- New Default Wallpaper

Version 2.10.1
--------------------------------------------------------
- ML4W Logo added to fastfetch
- Hide fastfetch by adding a file to ~/.config/ml4w/settings/hide-fastfetch
- Add script to install sddm and the ml4w theme based on SilentSDDM ~/.config/ml4w/scripts/ml4w-install-sddm or from the Welcome App/Settings/Display Manager
- IMPORTANT: Started to cleanup and renaming scripts in ~/.config/ml4w/scripts/ Please make sure that all your customization target to the new file names.

Version 2.10.0
--------------------------------------------------------
- Project renamed to ML4W OS
- Live ISO and installation script available (BETA)
- btop is now using the matugen generated color theme
- New Calendar App with the possibility to add events. CREDITS TO https://github.com/defaltastra
- Cleaned up Welcome and Settings App

Version 2.9.9.6
--------------------------------------------------------
- Glass and Transparent theme updated for Blur decoration. Can be set in the settings app.
- Several fixes for Fedora 43 setup script
- Global font set in nwg-look
- Fix Quicklinks module in glass and transparent waybar theme

Version 2.9.9.5
--------------------------------------------------------
- New windowrule syntax required for Hyprland 0.53.x
- swww is the new default wallpaper engine. Please switch from hyprpaper to swww in waypaper in case of an Dotfiles update.
- New Global Theme "transparent"
- copr for Hyprland on Fedora replaced. Please run the setup script again with the Dotfiles Installer.
- New Glass Center Waybar Theme with workspace selector in the center.

Version 2.9.9.4
--------------------------------------------------------
- Global Theme support: CTRL+ALT+T to open the theme selector
- New global glass theme
- New Animation Smooth: You can select it in the Settings app.
- Dock Auto-hide can be activated by adding a file dock-autohide into .config/ml4w/settings (BETA)
- New Default Cursor Theme ArcAurora with two additional variants
- Terminal CLI: Enter 'apps' to launch the launcher script
- Terminal CLI: Enter 'screenshot' to launch the screenshot script
- Terminal CLI: Enter 'finder' to launch a fuzzy finder script
- Terminal CLI: Enter 'updates' to launch the update script
- Terminal CLI: Enter 'filemanager' to launch yazi (to be installed separately)
- Terminal CLI: Enter 'system' to launch btop
- Terminal CLI: Enter 'lock' to lock the screen with hyprlock
- Terminal CLI: Enter 'quick' to start the quicklinks script
- Terminal CLI: Enter 'wallpaper' to start the wallpaper selector CLI
- New screenshot configuration file names (without .sh) in ~/.config/ml4w/settings

Version 2.9.9.3
--------------------------------------------------------
- New Default icons Colloid
- Improved Waybar modern theme and new minimal version
- Reduced border size to 2px
- Border size of NWG Dock Hyprland can be modified in ~/.config/ml4w/settings/dock-border.css
- Walker can be optionally activated as system-wide launcher (except screenshot). https://mylinuxforwork.github.io/dotfiles/configuration/walker
- New default wallpaper
- Arch setup script checks for installed AUR helper (yay or paru)

Version 2.9.9.2
--------------------------------------------------------
- New ML4W Logo
- Compatible with Hyprland 0.51.x
- New default wallpaper
- New swaync layout with dark or light theme support

Version 2.9.9.1
--------------------------------------------------------
- Full dark and light theme support. Change preferred theme in nw-look. A listener script will reload waybar and nwg-dock-hyprland when the file ~/.config/gtk-4.0/settings.ini will be changed.
- Waybar Theme ML4W Modern Dark and Light consolidated into ML4W Modern Theme
- Wallust removed as color generator. Not needed anymore for kitty colors.
- Fish configuration added and shell selection script extended.
- New default wallpaper
- New sidepad feature to move windows to the right side of the screen. https://mylinuxforwork.github.io/dotfiles/usage/sidepad
- New focus script: Select window and switch to workspace with CTRL + Tab
- New Sidebar App layout with Light/Dark theme toggle button

Version 2.9.9
--------------------------------------------------------
- Legacy installer removed and folders restructured 
- Font Awesome 7 support added
- Optimized setup script to reduce the installation time of dependencies
- Waybar with blurred background as default (powered by Hyprland). Can be switched off in the Dotfiles Settings app/Appearance/Decoration Variations -> no blur
- ML4W blur theme removed. See above to toggle blur
- Add Display Zoom: Zoom in with SUPER+SHIFT+Mousewheel up, Zoom out with SUPER+SHIFT+Mousewheel down, Reset Zoom with SUPER+SHIFT+Z
- Link to ML4W Wallpaper Bank added to Welcome App main menu
- Specific variations for game mode added to start Hyprland in game mode: Settings app, Appearance: Decoration: gamemode.conf, Window: gamemode.conf, Animation: disabled.conf

Version 2.9.8.8
--------------------------------------------------------
- Optimized setup scripts for Arch, Fedora and openSuse
- eza, matugen and wallust now shipped with the dotfiles to speedup installation (cargo not needed anymore)

Version 2.9.8.7
--------------------------------------------------------
- New Wiki launched under https://mylinuxforwork.github.io/dotfiles/
- Configuration prepared for Dotfiles Installer https://mylinuxforwork.github.io/dotfiles-installer/ with setup scripts for Arch Linux, Fedora and openSuse Tumbleweed
- All ML4W apps are following now the GTK4 Theme. Please make sure that the ml4w-repo is added to your system and all ml4w flatpaks are installed system wide, not user
- Improved waybar modern theme
- Installation of Sequoia Theme removed from the installation script 
- You can restore the standard SDDM Theme and install your custom display manager individually.
- How to install Sequoia Theme guide on ML4W Dotfiles Wiki https://github.com/mylinuxforwork/dotfiles/wiki/Customize-sddm
- Wallust for terminal color generation
- New immediate screenshot keybindings: `SUPER+ALT+F` for fullscreen, `SUPER+ALT+S` for area screenshot
- AUR packages of ML4W Dotfiles removed. Please use the install script from https://mylinuxforwork.github.io/dotfiles/
- Default Wallpaper folder moved to `~/.config/ml4w/wallpapers` and new default wallpaper

Version 2.9.8.6
--------------------------------------------------------
- Matugen color theme improvements
- Wallust for terminal color generation

Version 2.9.8.5
--------------------------------------------------------
- Pywal has been replaced with matugen
- All color themes improved for matugen
- New kitty color theme based on matugen
- Colored, mixed and bottom waybar themes removed
- New default wallpaper
- eza will be installed with cargo

Version 2.9.8.4
--------------------------------------------------------
- New app icons for ML4W apps
- Optimizations for app positions
- Hypridle must be configured in ~/.config/hypr/hypridle.conf due to compatibility reasons (removed from ML4W Settings App)

Version 2.9.8.3
--------------------------------------------------------
- Compatible with Hyprland 0.48
- New keybinding: Switch between selected windows with ALT + Tab
- New default animation and animation-end4.conf (credits to end4)
- Add cursor trail to kitty (Can be disabled in .config/ml4w/settings/kitty-cursor-trail.conf)
- Window Rules compatible with Hyprland 0.48.x
- New Default Wallpaper

Version 2.9.8.2
--------------------------------------------------------
- ML4W Hyprland Settings App converted to Flatpak
- Add uwsm for Arch Linux distributions
- Now with nwg-displays support (https://github.com/mylinuxforwork/dotfiles/wiki/Monitor-Configuration)
- Tiled Windows can be swapped now with SUPER+ALT+Arrowkey
- Added floating class for Ghostty ml4w.dotfiles.floating (--class=ml4w.dotfiles.floating)
- Add power profiles daemon module to waybar

Version 2.9.8.1
--------------------------------------------------------
- Bug fixes
- Opacity for the light version of the dock optimized

Version 2.9.8
--------------------------------------------------------
- All ML4W Apps (except Hyprland Settings for now) are now flatpak apps.
- New ML4W Sidebar App gives quick access to selected configurations. It replaces the ags sidebar.
- All apps are supporting now light and dark theme. Change the color theme in nwg-look for GTK and/or QT6.
- SwayNC added as new notification center with additional features.
- Installation of kitty, nvim, .bashrc and .zshrc configurations require user confirmation for overwriting.
- Walcord support in wallpaper.sh script

Version 2.9.7.4
--------------------------------------------------------
- New default wallpaper
- New default waybar theme ML4W Modern
- Improved sidebar layout including power functions
- Kitty now with JetBrainsMono font
- Workspaces Variations added to ML4W Settings App

Version 2.9.7.3
--------------------------------------------------------
- Disabled wallpaper cache by default due to stability reasons. Can be enabled in the settings app again
- Performance improvements in wallpaper script
- New default wallpaper
- Add new oh-my-posh prompt to bash

Version 2.9.7.2
--------------------------------------------------------
- Wallpaper issues fixed
  Arch: Installer asked to rebuild waypaper to be compatible with Python 3.13
  You can also run yay -S --answerclean All --noconfirm --rebuildall waypaper python-screeninfo python-imageio
- All settings moved from waybar into sidebar due to stability reasons

Version 2.9.7.1
--------------------------------------------------------
- New horizontal wlogout layout
- Hibernate option removed. Requires individual system setup
- Timezone for waybar clock can be set individually in the ML4W Settings App
- Installation of nwg-hyprland-dock via installation options
- nwg-hyprland-dock can be toggled in settings app
- New Waybar Theme ml4w-modern (+ versions)
- New Rofi Layout for App Launcher
- New Terminal prompt theme

Version 2.9.7.0
--------------------------------------------------------
- Fedora support added. Please see the installation instruction on https://github.com/mylinuxforwork/dotfiles/wiki
- One command installation added for Fedora and Arch based distributions
- New default wallpaper added

Version 2.9.6.7
--------------------------------------------------------
- Add geenral ags v2 support to sidebar and calendar widget. More feature to come.

Version 2.9.6.6
--------------------------------------------------------
- Compatible with Hyprland 0.45.0. Replaced legacy variables for drop shadows with new ones in hypr/conf/decorations
- Zen Browser added to Installation Options browsers
- Suggested additional default apps added to section others in Installation Options script

Version 2.9.6.5
--------------------------------------------------------
- New SDDM login theme sequoia. Theme can be customized by renaming the file .config/ml4w/settings/sddm/theme.tpl to theme.conf
- NVIDIA driver installation script added. Start the installation with ml4w-hyprland-setup -m nvidia

Version 2.9.6.4
--------------------------------------------------------
- Kitty is the new default terminal (Replace alacritty with kitty in the ML4W Settings App/Default terminal)
- Kitty is supporting pywal colors
- New installation options script to install additional packages. Can be opened from the ML4W Welcome App.
- Added pywalfox support to color Firefox based on wallpaper colors
- Fixed eza icons on zsh terminal
- Subfolders in .config can be protected with an empty file PROTECTED
- OhMyPosh prompt replaces Starship prompt
- Networkmanager applet can be toggled with right click on waybar network module
- Three more blue light screen shaders with different intensities

Version 2.9.6.3
--------------------------------------------------------
- Updated ags sidebar layout
- Calendar widget shows always current date when opening
- Wallpaper, Effects and waybar theme switcher button moved into sidebar
- Settings group in waybar can be hidden in the ML4W Settings App
- Wallpaper cache covering also blurred images
- Added "Open in terminal" feature to Nautilus
- New default wallpaper.

Version 2.9.6.2
--------------------------------------------------------
- App Menu icon can be hidden from the ML4W Settings App
- Setup script optimize the keybindings if french keyboard layout (fr) is selected
- Add full waypaper features with waypaper 2.3. Brings back swww support including animations.
- ML4W apps will be now installed into the linux file system

Version 2.9.6.1
--------------------------------------------------------
- AGS calendar widget moved from sidebar into own widget. Opens with click on clock module in waybar
- settings.json removed and moved all settings into dedicated files in ~/.config/ml4w/settings/
- New standard animation configuration
- Quicklinks Module can be hidden from the ML4W Settings App

Version 2.9.6
--------------------------------------------------------
- ML4W Dotfiles now available as AUR: ml4w-hyprland (latest release) and ml4w-hyprland-git (rolling release with latest commits)
- ~/dotfiles-versions folder renamed to ~/.ml4w-hyprland
- Switch between bash and zsh from the ML4W Welcome App (Settings -> System -> Change shell)
- New modular and extendable bashrc structure in ~/.config/bashrc
- .bashrc_custom moved into folder ~/.config/bashrc/bashrc_custom
- New modular and extendable zshrc structure in ~/.config/zshrc
- Gnome Calculator (SUPER+CTRL+C) and Emoji Picker Smile (SUPER+CTRL+C) added (Can be changed in the ML4W Dotfiles Settings App)
- Add Swapsplit keybinding: SUPER + K
- Folder and filename format for screenshots can be defined in screenshot-filename.sh and screenshot-folder.sh in ~/.config/ml4w/settings/
- The installer detects the AUR Helper in use. You can use paru instead of yay by installing paru and add paru to ~/.config/ml4w/settings/aur.sh

Version 2.9.5
--------------------------------------------------------
- The folder name and location of the dotfiles folder can be now individual defined during the update and installation.
- You can copy the dotfiles folder to another location and rename it. The folder can the be activated with the ML4W Welcome App.
- The installation and update steps can be fully automated with the new automation.sh script.
- Backlight module to waybar for laptop users added.
- Post Installation Script added. Will be executed once after the first installation to install needed packages like xdg-desktop-portal-gtk
- New wallpaper effects added. Right click on waybar wallpaper icon

Version 2.9.4
https://github.com/mylinuxforwork/dotfiles/milestone/1?closed=1
--------------------------------------------------------
- EWW replaced with AGS. New ML4W Sidebar based on AGS
- New hook.sh and post.sh installation scripts. https://github.com/mylinuxforwork/dotfiles/wiki/Hook-and-Post-Installation-Scripts
- Add Flatpak installation option to the installation script https://github.com/mylinuxforwork/dotfiles/issues/43
- Position of dunst can be changed in the ML4W Dotfiles App
- Screenshot script based on grimblast.
- New screenshot editor pinta added to package list. Editor can be changed in the ML4W Dotfiles app and in dotfiles/.settings/screenshot-editor.sh

Version 2.9.3
https://github.com/mylinuxforwork/dotfiles/blob/main/CHANGELOG.md
--------------------------------------------------------
- ML4W .bashrc can be extended by adding a file .bashrc_custom in your home directory to create custom aliases and more
- Adding Missioncontrol as new systeminfo app
- New animation variation animations-dynamic.conf. Requires some resources and is therefore not recommended for installations on virtual machines or slower systems. Can be selected in the ML4W Dotfiles Settings app.
- New repository folder structure. All configuration dotfiles are now separated from the installer in the folder dotfiles

Version 2.9.2.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9.2.1
--------------------------------------------------------
- ML4W Sidebar performance optimized. Bug fixed of memory script.
- Alternatively to the ML4W Welcome App you can start the Update script from a terminal with the command ml4w-update (ML4W .bashrc must be used)
- Switched from Chromium to Firefox as default browser. Firefox performs much better on Wayland. Update script will offer the installation of Firefox in case that another browser is currently activated
- New key binding to move all windows to another workspace with SUPER+CTRL+"workspace"
- New key binding to start the automatic wallpaper change script with SUPER+ALT+W. The delay time can be set in ~/dotfiles/.settings/wallpaper-automation.sh https://gitlab.com/stephan-raabe/dotfiles/-/wikis/Home/Wallpapers#wallpaper-automation
- Screenshader will be deactivated during screenshot creation

Version 2.9.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9.2
--------------------------------------------------------
- Works with Hyprland 0.41.2
- Introducing waypaper as new wallpaper selector
- Wallpaper cache for generated wallpaper variants. Will speed up the change between wallpapers if cached files exists. https://gitlab.com/stephan-raabe/dotfiles/-/wikis/Home/Wallpapers#wallpaper-cache
- You can define custom quicklinks in waybar: https://gitlab.com/stephan-raabe/dotfiles/-/wikis/Home/Waybar#define-your-quicklinks
- New SVG icons in waybar for ML4W and ChatGPT
- Default waybar theme changed to ml4w-blur/white
- Alacritty: selected text will be copied to the primary clipboard
- General/standard Hyprland environment configuration moved to ml4w.conf (will be re-used in kvm.conf and nvidia.conf)
- The time format in hyprlock is now aligned with the waybar clock time format that is defined in the ML4W Settings App

Version 2.9.1.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9.1.2
--------------------------------------------------------
- Workspaces module in waybar updated to enable scroll to change the workspace https://gitlab.com/stephan-raabe/dotfiles/-/merge_requests/114
- More functions deactivated in Game Mode (SUPER+ALT+G)
- Keybindings rofi menu updated with keybinding description. Open with right mouse click on Apps waybar module
- Fixed bug of ML4W Hyprland Settings App with Hyprland 0.41.0

Version 2.9.1.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9.1.1
--------------------------------------------------------
- New installation method for sddm sugar candy theme. Instead of using yay, the installer will download the ZIP from the repository, extract it to the Downloads folder and copy the files to the destination folder.
- A gamemode can be toggled with SUPER+ALT+G. The gaming mode will disable the animations and blur.
- Added a black ML4W Icon for black waybar themes

Version 2.9.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9.1
--------------------------------------------------------
- Hyprpaper is the default wallpaper engine. swww will not be installed by the installer anymore. You can still switch to swww in the Dotfiles Settings App (System tab) but you need to install swww manually with yay -S swww
- pfetch has been replaced with fastfetch (requires an update of the .bashrc) https://gitlab.com/stephan-raabe/dotfiles/-/issues/315
- Directory for wallpapers can be customized with new .settings/wallpaper-folder.sh https://gitlab.com/stephan-raabe/dotfiles/-/issues/325
- Screen shading possible with hyprshade. SUPER+SHIFT+S to toggle hyprshade. The shader can be defined with the shader module in waybar or in ~/dotfiles/.settings/hyprshade.sh
For auto-activation at a dedicated time please set the filter to off and follow the instructions here https://github.com/loqusion/hyprshade. https://gitlab.com/stephan-raabe/dotfiles/-/issues/329
- Nautilus defined as the new default file manager. Thunar is still available.
- Waybar can be toggles with SUPER+CTRL+B https://gitlab.com/stephan-raabe/dotfiles/-/issues/299
- Installation script optimized for new gum
- During the installation of the keyboard, it can be selected between a desktop and laptop optimized configuration https://gitlab.com/stephan-raabe/dotfiles/-/issues/319.
- RDP launch script updated https://gitlab.com/stephan-raabe/dotfiles/-/issues/336
- Nvidia environment configuration updated https://gitlab.com/stephan-raabe/dotfiles/-/issues/327
- Pacman can be configured for parallel downloads, colors and more during the installation and with the ML4W Settings app https://gitlab.com/stephan-raabe/dotfiles/-/issues/316
- Image conversions with imagemagick can be enabled for wallpapers. Right click on wallpaper module in waybar. You can add more effects in ~/dotfiles/hypr/effects/wallpaper
- ChatGPT Window opens on the left screen side in floating mode
- New default wallpaper
- Added hypridle inhibitor waybar module to toggle screen locking with hyprlock
- Tooltips added to all waybar modules

Version 2.9
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.9
--------------------------------------------------------
- New Hyprland Settings App. Can be launched from the App Launcher, the ML4W Welcome App or the new ML4W logo context menu (right click)
- Added sidebar menu. Start with click on ML4W Logo in Waybar. Right click starts the welcome app
- Updated hyprlock screen showing the wallpaper in a circle. hyprlock 3 required
- Waybar Taskbar Module hidden by default. Can be enabled again in the ML4W Settings App
- Hyprpaper is now the default wallpaper engine. swww can be activated
- Animations can be disabled in the Dotfiles Settings app
- Animations can be toggled (enabled/disabled) temporarily with SUPER + SHIFT + A
- Keyboard layout is part of the system information module of waybar
- nm-applet can be started from the ML4W Welcome App menu Settings/System
- New diagnosis features checks that essential command are available. Enter ml4w-diagnosis in a terminal or from the ML4W Welcome App

Version 2.8.4
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.4
--------------------------------------------------------
- In the ML4W Dotfiles Settings App you can now switch between the wallpaper applications swww or hyprpaper. In case of issues with the default application swww you can select hyprpaper. The wallpaper application can also be disabled but background images for wlogout, hyprlock and rofi will be generated with the selected wallpaper.
PLEASE NOTE: Logout & Login is required after a change.
- New folder structure for backups: dotfiles-versions/backup holds the latest backup, dotfiles-versions/archive stores archived backups
- Installer can now backup configurations in .config before overwriting by dotfiles
- You can uninstall the ML4W dotfiles with the new uninstaller script starting from the ML4W dotfiles or by executing ~/dotfiles/uninstall.sh
- Using the hypridle.conf suggested by https://wiki.hyprland.org/Hypr-Ecosystem/hypridle/

Version 2.8.3.4
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.3.4
--------------------------------------------------------
- Fix swww gray background issue. New command on autostart.conf is
exec-once = swww init || swww-daemon --format xrgb
- Using blurred version of background image for wlogout
- Add progress bar to dunst notification for wallpaper change and processing

Version 2.8.3.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.3.2
--------------------------------------------------------
- Replace rofi with rofi-lbonn-wayland to get rofi wayland support
- Several modifications in the ML4W Welcome App
- ML4W Settings App allows to set between 1 and 10 Hyprland workspaces

Version 2.8.3.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.3.1
--------------------------------------------------------
- Add compatibility with Hyprland 0.37.1

Version 2.8.3
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.3
--------------------------------------------------------
- New ML4W Dotfiles Settings App based on GTK4 with many new customization options
- Hyprlock with blurred version of the current wallpaper as background. Blur strength can be adjusted in the ML4W Dotfiles Settings app
- Hyprlock now showing the current time and username

Version 2.8.2.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.2
--------------------------------------------------------
- ML4W Welcome app includes more settings for hypridle. Incl. recommendation from Hyprland Wiki

Version 2.8.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.2
--------------------------------------------------------
General:
- Force installation of sddm to fix theme issue with sddm-sugar-candy theme. sddm-git doesn't work with themes at the moment
- snapshot.sh script check now for required timeshift and (optional) grub-btrfs packages
- Waybar Bluetooth module now hides automatically if no bluetooth device is detected. Please check that "bluetooth" is not commented out in ~/dotfiles/waybar/modules.json
- Replace hypridle-git with hypridle and hyprlock-git with hyprlock
- Desktop file for ML4W Welcome App to be listed in application launcher + icon

Version 2.8.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8.1
--------------------------------------------------------
General:
- Swayidle replaced with hypridle (config in dotfiles/hypr/hypridle.conf)
- Swaylock replaced with hyprlock (config in dotfiles/hypr/hyprlock.conf)
- New default wallpaper in Hyprland style
- xarchiver and zip added for thunar
- Rofi border width can be adjusted in dotfiles/.settings/rofi-border.rasi
- emote added to select Emojis (SUPER+.)

ML4W Welcome App:
- Opens Hyprland systeminfo from the about menu
- Timeshift can be installed from the settings menu
- Terminal for Thunar can be set from the settings menu

Hyprland:
- Bugfix timeshift detection in installupdates.sh

Qtile:
- Polybar removed from the dotfiles

Version 2.8
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.8
--------------------------------------------------------
Hyprland:
- New Welcome app based on GTK4. Can be launched with the icon on waybar or with the command ml4w
- nwg-look-bin to define a custom GTK Theme
- Updated waybar starter theme
- New waybar idle-inhibator icon
- New waybar theme ml4w-minimal
- New window animation variation animation-moving.conf
- New AI icon to open ChatGPT
- Hyprland installation with hyprland package only. hyprland-git removed from the installer

Version 2.7.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.7.2
--------------------------------------------------------
Hyprland:
- New waybar icon to enable/disable swaylock. Left mouse click to toggle swaylock, right mouse click to start swaylock
- Show/Hide idle_inhibitor module (swaylock) in Settings script
- Start of swayidle can be deactivated in the settings script
- New animation variation animation-moving.conf

General:
- Installation script bug fixing
- Alias cleanup added to .bashrc for Arch Linux maintenance
- New Hyprland configuration variation script to roll back to default variations via tty

Version 2.7.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.7.1
--------------------------------------------------------
Hyprland:
- Add optional network-manager applet support. Can be activated in Settings script System/nm-applet
- Show/Hide network module in Settings script
- New Settings for keyboard (incl. natural_scroll for touchpads)
- Add ChatGPT Icon to Waybar. Can be disabled in settings

Qtile:
- Removed polybar from the installation for stability reasons.

Version 2.7
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.7
--------------------------------------------------------
Installation:
- Display Manager SDDM and sugar-candy theme will be installed.
- Optional display manager disablement possible
- Select between hyprland or hyprland-git
- Arco Linux is now supported. Please choose hyprland-git and reinstall/force the installation of all packages during the installation/update script.

General:
- Adding icons to eza. Adding ls, ll, lt
- New alacritty.toml configuration file

Hyprland:
- New Waybar Module Idle Inhibitor to deactivate the automatic start of swaylock e.g. to watch videos or for online meetings
- Create own customization of ML4W waybar themes: https://gitlab.com/stephan-raabe/dotfiles/-/tree/main/waybar?ref_type=heads#define-your-own-config-and-stylecss-for-a-ml4w-theme
- Wallpaper selector now with preview thumbnails
- Settings script reworked completely. Implementation of custom modules are now possible.
- Waybar settings module to edit some ML4W waybar themes settings on the fly
- Waybar with Systray (can be hidden in settings script)
- SDDM settings module to update the SDDM background with current wallpaper
- All image formats are now supported for setting a wallpaper (jpg,jpeg,png,...)

Qtile:
- Removed wayland support due to many limitations. Installation script will rename /usr/share/wayland-sessions/qtile-wayland.session to qtile-wayland.bak to hide in sddm


Version 2.6.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.6.1
--------------------------------------------------------
Installation:
- Add hook.sh to modify the installation files just before the copy procedure into ~/dotfiles. Please check the README.md for more information

Settings Script:
- Added custom.conf which is included at the bottom of the hyprland.conf and can hold you personal configurations. Editable in the section Custom

Hyprland:
- Add foldable module for hardware information
- Add keyboard layout to hardware information
- Add waybar starter theme to waybar

Version 2.6
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.6
--------------------------------------------------------
Installation:
- Script ensures with the start that rsync and gum is installed
- All dialogues implemented with gum to increase usability
- New .dev folder with sync scripts added to sync from dotfiles-version/* to ~/dotfiles (Please check before executing)
- exa replaced with eza (exa not maintained anymore)

Hyprland:
- New settings cli app to change configuration variations on the fly. SUPER+CTRL+S or wheel icon in waybar.
- New variations for decoration and window
- Variations for monitor settings introduced (can be used to define a custom multi-monitor setup. Please see the Hyprland Wiki)
- More keybindings for function keys added
- New ML4W black and white Waybar Theme (+ bottom and blur version)

Known issues Qtile Wayland:
- GTK dark theme not always working
- Screen recording issues with OBS Studio and other applications

Version 2.5.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.5.1
--------------------------------------------------------
Installation:
- Changed from cp to rsync to sync files between folders
- Stability improvements
- New default wallpapers

Version 2.5
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.5
--------------------------------------------------------
Installation:
- Completely reworked script
- Can install Hyprland and/or Qtile
- Backup of existing dotfiles possible
- New optimized download of wallpapers from the repository

General:
- Script folder cleaned up and window manager scripts moved to related wm scripts folder

Hyprland:
- Show key bindings defined in ~/dotfiles/hypr/conf/keybindings.conf rofi menu. Opens with SUPER+CTRL+H or right click on Apps
- Added keybinding to toggle all windows to float and back to tiling (Doesn't work with web apps)
- Add brightness control for FN Brightness keys
- swww loading wallpaper from last session
- New Waybar Theme with blurred background
- Latest Waybar supports now persistent workspaces (set to 5 by default)

Qtile:
- Add wayland support
- New Qtile status bar theme (Qtile status bar is default theme)
- Status bar can be switch on X11 with SUPER + SHIFT + S between Qtile bar and Polybar
- swww/wal loading wallpaper from last session
- Add brightness control for FN Brightness keys

Known issues Qtile Wayland:
- GTK dark theme is not always working
- Screen recording issues with OBS Studio and other applications

Version 2.4
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.4
--------------------------------------------------------
- Now using sddm as Display Manager
- sddm theme sddm-sugar-dark available
- Add Waybar theme switcher (SUPER + CTRL + T)
- Add Waybar theme engine ~/dotfiles/waybar/themes
- Switch to chromium as default browser (SUPER + B)
- Brave is alternative browser (SUPER + CTRL + B)
- Default animations back to standard ~/dotfiles/conf/animations-low.conf due to compatibility reasons. Enhanced animations available in ~/dotfiles/conf/animations-high.conf
- Thunar is default file manager now due to compatibility reasons
- Default icons set to Papirus icon theme
- GTK files updated and cleaned up. gtk-4.0 added (please check the ~/dotfiles/3-dotfile.sh for required symlinks)
- Default cursor set to Bibata Modern Ice
- 1-install.sh checks if base-devel is installed. Required to install and compile yay

Version 2.3
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.3
--------------------------------------------------------
- Add clipboard manager cliphist
- Waybar: Add numbers to workspaces
- Waybar: Add icon for wallpaper selection
- Waybar: Add cliphist icon (click = open, right-click = delete item, middle-click = clear data)
- Screenshots: Add swappy
- Icons: Changed to Kora Icon Theme
- Rofi: New Layout featuring current wallpaper as a background for launcher, cliphist and wallpaper selection
- Update Wallpaper: Add random transition effects
- Hyprland: Exclude configurations files into dedicated files in hypr/conf/ directory
- Hyprland: New window animations (in hypr/conf/)

Version 2.2
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.2
--------------------------------------------------------
- Bugfix: /gtk/gtk-3.0/bookmarks removed from repository
- Bugfix: Added cursor definition to hyprland.conf
- + more smaller fixes

- Login: Move issue into login directory
- Hyprland: Prefer dark theme for gtk3 applications e.g., nautilus
- Hyprland: Add keybinding for filemanager.sh SUPER, CTRL, F to start nautilus (if installed) or thunar
- Installation: Add nautilus package to become new default file manager
- Hyprland install script: Add swayidle to 2-install-hyprland.sh
- Waybar: Add quickstart icon for filemanager.sh
- Waybar: Style improvements
- Dunst: Add white border around notifications
- wlogout: Add new white icons and optimized style with pywal
- Hyprland: Add keybind to passthrough SUPERKEY to Virtual Machine
- Grim: Removed first option in the script for selected window

Version 2.1
https://gitlab.com/stephan-raabe/dotfiles/-/releases/2.1
--------------------------------------------------------
- Several bugfixes
- Updates custom waybar module to check available packages for updates (pacman and aur) plus color theme for number of available packages (waybar/modules.json)
- New installupdates script with Timeshift integration. Ask for name for the Timeshift before starting the updates (scripts/installupdates.sh)
- Waybar: Pywal colors for waybar now with relative link into ./cache/wal/ (waybar/style.css)
