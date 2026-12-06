# Echo Show 5 port of Strontium Linux

> **Port status:** Experimental AArch64 staging work for the first-generation Echo Show 5 (H23K37 / checkers). The current output is not flashable. See [device/checkers/README.md](device/checkers/README.md) for the exact scope and remaining hardware work.

This repository is a downstream device-porting workspace based on Strontium Linux Core. It aims to retain the Fedora-based Strontium Linux system and the Strontianite shell. TECHO5 is consulted only for device hardware and boot-chain research; Alpine Linux is not the target operating system.

---

# Strontium Linux Core

Get started with Strontium Linux. This repository contains the resources to build your own Strontium Linux ISO. It contains the minimal, LXQt, and home versions of Strontium Linux.

## Distro Versions

There are currently 3 variants of Strontium Linux.

### 1. Strontium Linux Minimal

Strontium Linux Minimal contains the base Fedora 44 environment with nothing additional installed.

The blueprint can be found in `blueprint-minimal.toml`.

### 2. Strontium Linux LXQt

Strontium Linux LXQt contains the base Fedora 44 envrionment, as well as the LXQt packages group. Packages such as Falkon browser are also included as part of this group, provding a function desktop environment.

The blueprint can be found in `blueprint-lxqt.toml`.

## Contributing

Strontium Linux welcomes contributions! Before you contribute, do note that **AI generated code is completely banned** to ensure quality and consistency.

Please ensure that your contributions are meaningful and do not add extra dependencies or files if it does not serve a specific purpose.

## Dependencies

You need to install the dependencies for `composer-cli` before getting started. It is recommended that you use a Fedora system.

```bash
# Install dependencies
sudo dnf install osbuild-composer composer-cli -y

# Enable the osbuild-composer socket
sudo systemctl enable --now osbuild-composer.socket

# Add your user to the weldr group
sudo usermod -aG weldr $USER

# Create the weldr group
newgrp weldr
```

## How To Build

1. Push the blueprint

```bash
composer-cli blueprints push blueprint-[version].toml # e.g. composer-cli blueprints push blueprint-minimal.toml
```

2. Build the image

```bash
composer-cli compose start [blueprint-name] image-installer # e.g. composer-cli compose start strontium-minimal image-installer
```

3. Retrieve the ISO

```bash
composer-cli compose image [blueprint-commit-hash] # e.g. composer-cli compose image c8cf5e8a-54a0-4361-9def-edea81742d9b
```

4. Run the ISO

You can use your preferred virtual machine like QEMU to run the live ISO or boot it from a USB stick.

## License

Strontium Linux is licensed under the [Apache 2.0 License](/LICENSE).

© 2026 (ing) Studios, Strontium Linux contributors, and Ethan Lee
