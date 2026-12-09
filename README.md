# Power Control - KDE Plasma 6 Widget

A minimal KDE Plasma 6 plasmoid that provides quick access to **Restart** and **Shutdown** actions directly from your panel.

## Screenshot

![Power Control Preview](docs/screenshot.png)

## Installation

### Install with Nix

The package flake supports `x86_64-linux` and `aarch64-linux`. You need a Plasma 6 session and Nix with flakes enabled.

**Home Manager (declarative):** Add the widget to the `inputs` in your `flake.nix`:

```nix
inputs.power-control = {
  url = "github:DocBrown101/org.kde.plasma.power.control";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

In your flake's `outputs` function, take `power-control` as an argument and append this module to the `modules` list passed to `home-manager.lib.homeManagerConfiguration`:

```nix
({ pkgs, ... }: {
  home.packages = [
    power-control.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
})
```

If you use Home Manager as a NixOS module, you can instead add the package to `home-manager.users.<username>.home.packages` in a NixOS module that has access to the flake input. Apply your configuration as usual. To update the widget, run `nix flake update power-control` in your configuration directory and apply it again.

**Without Home Manager:** Install it into your user profile:

```bash
nix profile install github:DocBrown101/org.kde.plasma.power.control
```

If the widget does not appear in Plasma's **Add Widgets…** menu, log out and back in so Plasma can pick up the profile's data paths.

### Build from source

```bash
git clone https://github.com/DocBrown101/org.kde.plasma.power.control.git
cd org.kde.plasma.power.control
kpackagetool6 -t Plasma/Applet -i src/
```

To update an existing installation:

```bash
kpackagetool6 -t Plasma/Applet -u src/
```

## Usage

1. Add **Power Control** via _Add Widgets_ in your panel or on the desktop. The widget shows both action buttons directly.
2. Click **Neu starten** (Restart) or **Herunterfahren** (Shut down) once to reveal its confirmation. Click the same button again within about two seconds after the flip, or double-click it to confirm without waiting for the animation.
3. Both buttons are replaced by a message showing which action you confirmed. Depending on your Plasma settings, a system confirmation dialog may open before the action is carried out. The message stays until the popup closes or the widget is hidden.

The button resets without taking action if the confirmation expires or you select the other button. Actions unavailable in the current session are disabled.

## Development & Testing

The Plasma SDK provides `plasmoidviewer` for testing the widget without a system-wide installation:

```bash
plasmoidviewer -a src/
```

Run the confirmation tests without triggering any power actions:

```bash
qmltestrunner -input tests
```

## Requirements

- KDE Plasma **6.0** or later
- Qt **6**

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is licensed under the [MIT License](LICENSE).
