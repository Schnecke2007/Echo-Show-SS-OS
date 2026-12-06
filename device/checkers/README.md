# Strontium Linux – Echo Show 5 (1st generation)

Target device: Amazon Echo Show 5, model **H23K37**, board codename **checkers**.

This directory describes a device port of **Strontium Linux**, retaining the Fedora-based Strontium system design and the Strontianite shell. TECHO5 is used only as a source of hardware and boot-chain documentation; its Alpine userspace is not used.

## Architecture

The MT8163 contains four 64-bit ARM Cortex-A53 cores. The known community kernel for this Echo uses a 64-bit kernel, while the existing Android userspace is 32-bit. This project targets **AArch64 userspace** for the Fedora 45 root filesystem; this is a deliberate porting choice, not a claim that the generic image already boots on the device.

## What this build currently produces

The CI workflow creates a Fedora 45 AArch64 **generic raw staging image** from the Strontium Home package selection. It is a build artifact for root-filesystem and package validation only.

**It is not a flashable Echo Show image. Do not write it to the Echo's eMMC or boot/recovery partitions.** It does not contain the Echo-specific boot image, device tree, partition map, vendor firmware, or a tested installation/rollback path.

## Required porting stages

1. Build and validate the Fedora 45 AArch64 userspace with the Strontium Home package set.
2. Build Strontianite from its source for Linux AArch64. The x86_64 release archive referenced by the upstream desktop blueprint must not be reused.
3. Integrate the checkers kernel/DTB and required firmware/modules, based on the exact supported kernel build documented by the hardware project.
4. Implement a board-specific image assembly step matching the Echo's boot image format and partition layout.
5. Add read-only validation, backup, recovery and rollback checks before any installer can write to device storage.
6. Test display, touch, Wi-Fi, Bluetooth, audio, microphone mute and camera on real hardware.

## Hardware references

- [TECHO5 checkers hardware notes](https://github.com/HuskerMinion/techo5-checkers)
- [TECHO5 checkers porting notes](https://github.com/HuskerMinion/techo5-checkers/tree/main/docs)
- [Strontium Linux Core](https://github.com/strontium-linux/core)
- [Strontianite shell](https://github.com/strontium-linux/strontianite)

The references above are used for technical research only. This repository does not import TECHO5's Alpine root filesystem.

## Local build

On a Fedora 45 AArch64-capable build host with Image Builder installed, run:

```bash
chmod +x scripts/build-checkers-staging.sh
scripts/build-checkers-staging.sh
```

The GitHub Actions workflow runs the same script for branch pushes and pull requests.
