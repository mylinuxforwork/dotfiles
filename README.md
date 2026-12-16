# ML4W OS - Dotfiles for Hyprland

An advanced configuration of Hyprland for Arch Linux based distributions (CachyOS), Fedora, Ubuntu and openSuse Tumbleweed. 

Full featured desktop environment based on the dynamic tiling window manager Hyprland with adaptive material color themes based on the selected wallpaper for all components. Including a comprehensive selection of apps with the ability to customize the configuration to your personal needs.

<img width="2560" height="1440" alt="image" src="https://ml4w.com/os/screen-2171.jpg" />

## Installation and Documentation

You can find all installation options in the documentation of the ML4W OS for Hyprland here:<br><b>https://ml4w.com/os/</b>

### Quick Installation

Copy one of the following commands into your terminal:

```sh
bash <(curl -s https://ml4w.com/os/stable) # Stable Release
```

```sh
bash <(curl -s https://ml4w.com/os/rolling) # Rolling Release
```
Arch, Fedora, Ubuntu and openSuse Tumbleweed are directly supported.

### Start the ML4W OS

After the installation, you can start the ML4W OS from the terminal (e.g. after logging in on a TTY) with:

```sh
start-ml4wos
```

The alias is available in bash and zsh and runs `start-hyprland`.

### Test and install with the ML4W OS Live ISO

Test the ML4W OS without risk on your computer or in a Virtual Machine with the ML4W Live ISO.

<a href="https://ml4w.com/iso/ml4w-os/ml4w-os-2.17.1-x86_64.iso">Download the ML4W ISO</a>

You can install the ML4W OS on your hard drive with the command `sudo install-ml4w-os` (BETA).

## Special Thanks

I want to say thank you to all contributors of the ML4W OS and all other Developers who are creating awesome configurations for our favorite Tiling Window Manager Hyprland. Your support, the testing of every version and all your valuable Pull Requests with improvements and bug fixes have repeatedly improved the overall project and increased its relevance and quality.

Special Thanks do to...

https://github.com/Affanmm for the great and professional ML4W Logo Design and much more.
https://github.com/harilvfs for supporting me in creating the new Wiki https://ml4w.com/os/
https://github.com/dwilliam62 for all your support and testings since the start of the Project
and so many more...

<img width="2560" height="1440" alt="image" src="https://ml4w.com/os/screen-217-2.jpg" />

## Inspirations

The following projects have inspired me:

- https://github.com/JaKooLit/Hyprland-Dots
- https://github.com/prasanthrangan/hyprdots
- https://github.com/sudo-harun/dotfiles
- https://github.com/dianaw353/hyprland-configuration-rootfs
- https://www.youtube.com/@saneAspect

and many more...

## Optional per-wallpaper accents

The **Wallpaper Palette** switch below **Fastfetch** in the ML4W sidebar
switches between **Classic** (the default) and **Two-color**. Two-color can
promote a vivid wallpaper accent and adds a supporting color when there is a
suitable match. To override the choice for a specific file in Two-color mode,
create `~/.config/ml4w/settings/wallpaper-palettes.json` with the
wallpaper's filename as the key.

```json
{
  "sunset.jpg": {
    "source_index": 1,
    "gradient": ["#e33233", "#678ba0"]
  }
}
```

Matugen numbers source colors from zero. Run
`matugen image "/path/to/wallpaper.jpg" --dry-run --show-source-colors` to list
the choices. Omit `source_index` to use the automatic pick, or omit `gradient`
to use the standard border colors. The pair colors the QuickShell panel borders
and the focused window border in the Default and Glass window variants.
Light and dark mode continue to use Matugen's appropriate text colors.
