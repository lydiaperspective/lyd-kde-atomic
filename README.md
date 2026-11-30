# Lyd Atomic

A modular Fedora bootc / KDE Plasma operating system built with BlueBuild. Desktop images use Lyd's own Fedora Kinoite base and driver-specific Fedora Kinoite NVIDIA bases.

## Published images

| Image | Upstream base | Purpose |
|---|---|---|
| `ghcr.io/lydiaperspective/lyd-atomic-base:latest` | Fedora Kinoite | Shared KDE workstation base with Lyd tools, Waterfox, Flatpaks and printing/scanning |
| `ghcr.io/lydiaperspective/lyd-atomic-workstation:latest` | Lyd Atomic Base | Intel/AMD workstation with virtualization, development tools and Mystical theme |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia:latest` | Fedora Kinoite NVIDIA | Proprietary NVIDIA workstation base with Lyd customizations |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia-open:latest` | Fedora Kinoite NVIDIA Open | NVIDIA open kernel module workstation base with Lyd customizations |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia-gaming:latest` | Lyd NVIDIA proprietary | Gaming workstation with native Steam, Sunshine, gaming launchers, virtualization and development tools |
| `ghcr.io/lydiaperspective/lyd-atomic-steamdeck:latest` | Bazzite Deck | Steam Deck Gaming Mode and Desktop Mode with Lyd tools, theme and integrations |
| `ghcr.io/lydiaperspective/lyd-atomic-server:latest` | Fedora bootc | Headless server with Podman, Cockpit, KVM/libvirt and firewalld |
| `ghcr.io/lydiaperspective/lyd-atomic-htpc:latest` | Fedora bootc | KDE Plasma Bigscreen living-room system |

The regular workstation builds on `lyd-atomic-base`, which is based on Fedora Kinoite. The proprietary and open NVIDIA editions build on the matching Fedora Kinoite NVIDIA base images. The NVIDIA gaming image builds on the Lyd proprietary NVIDIA image and adds native Steam, gaming launchers, Sunshine, virtualization and development features. The Steam Deck remains a separate Bazzite Deck-based edition.

The server image remains its own Fedora bootc build and does not inherit Bazzite or KDE components. The HTPC also remains on its existing Fedora bootc foundation.

`lyd-atomic-base` is the shared workstation foundation. `lyd-atomic-minimal` remains a separate minimal KDE live-ISO foundation.

## Modular build layout

BlueBuild recipes use reusable files under `recipes/`:

- `workstation-base.yml` — Lyd's common desktop packages, terminal utilities, Flatpaks, Waterfox, printing/scanning and shared system files.
- `feature-virtualization.yml` — QEMU/KVM, libvirt, virt-manager and libvirt service.
- `feature-development.yml` — Distrobox, Podman and Podman Compose.
- `feature-steam.yml` — native Steam, Steam device support, GameMode, MangoHud, Gamescope and the Lyd Gamescope session.
- `feature-gaming.yml` — Protontricks, ProtonPlus, Lutris, Heroic and Sunshine Flatpaks.
- `feature-mystic.yml` — pinned Mystical KDE theme and coordinated boot assets.

These are reusable BlueBuild module fragments, not independently merged OCI images. Each final image has one parent image; its Lyd additions are composed during the build.

## Desktop contents

The shared Lyd desktop layer adds Git, GitHub CLI, Android platform tools, Tailscale, terminal utilities, Distrobox/Podman, Waterfox and the existing system Flatpaks. Waterfox is configured as the default web browser. Tailscale is installed but remains disabled by default.

The Mystical theme is applied to the standard, proprietary NVIDIA and NVIDIA open desktop images. The NVIDIA gaming image inherits the theme from its Lyd NVIDIA parent.

The desktop images use Fedora Kinoite foundations rather than inheriting Bazzite's desktop application and gaming stack. Steam is installed natively only in the NVIDIA Gaming edition; the regular workstation does not include Steam or Lutris.

## Server

The server image is independent of the KDE desktop chain. Its Fedora bootc recipe remains unchanged and includes rootless-container tooling, Cockpit, SSH, firewalld and KVM/libvirt. Cockpit is enabled on TCP 9090; SSH is enabled on TCP 22. Container-published ports are not opened automatically.

## Build and installer

The regular GitHub Actions workflow builds the shared Lyd workstation base first, then the NVIDIA, NVIDIA open, server and HTPC images. It builds the workstation and NVIDIA Gaming final images after their parent images are available, and builds the separate Steam Deck image from Bazzite Deck. All images share one version number and the successful version is recorded only after every image build completes.

The unified Anaconda installer offers KDE Workstation, NVIDIA Gaming Workstation, Server, HTPC (Plasma Bigscreen) and Steam Deck. It downloads the selected bootc image from GHCR during installation, so an internet connection is required. The installer defaults to the workstation image and uses Btrfs as its default filesystem selection.

See [docs/BUILDING.md](docs/BUILDING.md) for build commands and CI details.

## Management commands

- `lydmanage switch workstation` — switch to the standard workstation image.
- `lydmanage switch nvidia-gaming` — switch to the NVIDIA gaming workstation.
- `lydmanage switch server` — switch to the headless server.
- `lydmanage switch steamdeck` — switch to the Steam Deck image.
- `lydmanage switch <newImage>` — switch to any supported bootc OCI image reference.
- `lydmanage update` — run `bootc update` and stage the latest image.
- `lydmanage status` — show current, staged and rollback deployments.
- `lydmanage rollback` — stage the previous deployment.
- `lydmanage flatpak update` and `lydmanage firmware update` — update applications and supported firmware.
- `lydmanage updates auto enable|disable|status` — manage the weekly update timer.
- `lydsetup sunshine enable|disable` — start Sunshine now and enable or disable its user service.
- `lydsetup networkshare enable|disable` — guided Samba or NFS share setup and service control.
- `lydm` — short alias for `lydmanage`.
- `lydhelp` — topic-based Linux and Lyd Atomic command reference.
- `lydhelp manage` — built-in reference for the management commands.

## Project status

This is an actively developed project. Image builds, installer paths, driver operation, updates, rollback and hardware support must be validated in virtual machines and on physical hardware before relying on the system. Keep independent backups of important data.
