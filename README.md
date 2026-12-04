# Power Control - KDE Plasma 6 Widget

A minimal KDE Plasma 6 plasmoid that provides quick access to **Restart** and **Shutdown** actions directly from your panel.

## Screenshot

![Preview](https://github.com/DocBrown101/org.kde.plasma.power.control/blob/main/docs/screenshot.png)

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

1. Add the **Power Control** widget to your panel via *Right-click panel → Add Widgets*
2. Click the power icon in the panel to open the popup
3. **Double-click** either button to execute the action

## Development & Testing

The Plasma SDK provides `plasmoidviewer` for testing the widget without a system-wide installation:

```bash
plasmoidviewer -a src/
```

## Requirements

- KDE Plasma **6.0** or later
- Qt **6**

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is licensed under the [MIT License](LICENSE).
