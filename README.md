# Echo Show 5 port of Strontium Linux

> **Status:** Experimental ARM64 root-filesystem build; not yet a complete or flashable Echo Show image.

This repository adapts the official Strontium Linux Home configuration for the first-generation Amazon Echo Show 5 (H23K37 / `checkers`). It retains Fedora-based Strontium userspace and the upstream Strontianite shell. TECHO5 is consulted only for hardware/boot research; its Alpine userspace is not used.

The published Strontium ISO is a generic desktop/install medium and cannot be flashed directly to the Echo's ARM64 device. This port rebuilds the official Home package selection for AArch64 and compiles the original Strontianite app for AArch64. The Echo-specific kernel, boot image, device tree, firmware, partition-aware installer and recovery path remain separate work.

The current GitHub Actions workflow produces an ARM64 Strontianite bundle and an ext4 root-filesystem component (`strontium-checkers-rootfs.ext4.xz`). **Do not flash this component as a full-disk image or write it to an unknown partition.**

See [device/checkers/README.md](device/checkers/README.md) for build scope and remaining hardware work.

Upstream: [Strontium Core](https://github.com/strontium-linux/core) · [Strontianite](https://github.com/strontium-linux/strontianite) · [official ISO](https://sourceforge.net/projects/strontium-linux/files/v1.0.0/)
