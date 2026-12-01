# Lyd Atomic

A modular Fedora Atomic Linux project built with BlueBuild. Desktop editions, including HTPC, use Fedora Kinoite; Server uses Fedora bootc.

## Image architecture

### Base images

| Base image | Foundation | Responsibility |
|---|---|---|
| `lyd-atomic-base` | Fedora Kinoite | Core KDE workstation, Waterfox, printing/scanning, system Flatpaks, Git/GitHub CLI and Android tools |
| `lyd-atomic-server-base` | Fedora bootc | Headless server, firewalld, Cockpit and addons, Podman/Buildah/Skopeo, SSH, Samba/NFS and KVM/libvirt |

### Feature images

| Feature image | Parent | Contents |
|---|---|---|
| `lyd-atomic-general` | Workstation Base | Solaar, Distrobox, Podman, virt-manager/QEMU/KVM, Discover Flatpak-only / PackageKit fix and Distrobox mount fix |
| `lyd-atomic-additions` | General Additions | `lydsetup`, `lydmanage`, `lydhelp`, `lydm`, Lyd system configuration, bootc update integration and systemd daemon reload |
| `lyd-atomic-mystic` | Lyd Additions | Mystical KDE, SDDM, GRUB and Plymouth theme |
| `lyd-atomic-nvidia-feature` | BlueBuild Fedora Kinoite NVIDIA (580.x) base | Proprietary NVIDIA driver foundation with the shared workstation, general and Lyd modules |
| `lyd-atomic-nvidia-open-feature` | BlueBuild Fedora Kinoite NVIDIA Open base | Open kernel module driver foundation with the shared workstation, general and Lyd modules |
| `lyd-atomic-gaming-packages` | Proprietary NVIDIA Feature | Native Steam, steam-devices, GameMode, MangoHud, Gamescope, Proton tools, Heroic, Lutris and Sunshine |
| `lyd-atomic-steamdeck-feature` | Workstation Base | Gamescope Steam session, Steam Deck input, fan, power, audio and firmware support, Tailscale |
| `lyd-atomic-server-additions` | Server Base | Lyd commands, Tailscale, server storage initialization, rootless Podman linger and weekly update management |
| `lyd-atomic-htpc-additions` | Lyd Additions | Plasma Bigscreen, Wi-Fi/Bluetooth, controller/media support, hardware acceleration, media Flatpaks and HTPC services |
| `lyd-atomic-steamdeck-additions` | Steam Deck Feature | Shared Lyd commands, banner/version metadata and systemd integration, without workstation-only Intel configuration |

### Final images

| Final image | Composition |
|---|---|
| `lyd-atomic-workstation` | Workstation Base → General Additions → Lyd Additions → Mystical Theme |
| `lyd-atomic-nvidia` | NVIDIA Proprietary Feature → Mystical Theme |
| `lyd-atomic-nvidia-open` | NVIDIA Open Feature → Mystical Theme |
| `lyd-atomic-nvidia-gaming` | NVIDIA Proprietary Feature → Gaming Packages → Mystical Theme |
| `lyd-atomic-server` | Server Base → Server Lyd Additions |
| `lyd-atomic-htpc` | Workstation Base → General Additions → Lyd Additions → HTPC Additions |
| `lyd-atomic-steamdeck` | Workstation Base → Steam Deck Feature → Steam Deck Lyd Additions |

OCI images have one parent. The NVIDIA driver-specific feature images therefore start from BlueBuild's matching Fedora Kinoite driver bases and recompose the same shared workstation/general/Lyd modules. The standard workstation uses the shared Lyd Kinoite base chain, and HTPC adds its living-room packages to that same chain. Reusable BlueBuild module fragments remain in `recipes/` to avoid duplicating package and configuration definitions.

## Desktop defaults

- Waterfox is the default browser.
- Breeze Dark icons and cursor remain the baseline; the Mystical theme does not replace them.
- Printing and scanning support.
- System Flatpaks: Waterfox, Skanpage, Syncthingy, Haruna, Gwenview and Sticky.
- Discover is configured for Flatpak-only operation; PackageKit services are masked to avoid the known failed-unit issue.
- Distrobox bind mount propagation compatibility fix.
- One-time system Flatpak setup disables both setup timers only after a successful initial setup, preventing reruns after updates.
- Solaar and Android platform tools.
- Distrobox and virt-manager are included on workstation editions.

## Server

The Server remains headless and bootc-based. Cockpit and its addons are socket-activated; firewalld opens the Cockpit service. Rootless Podman restart support, user lingering and the standard `/var/lydsrv` storage layout are retained. Tailscale is installed but not automatically authenticated or enabled. The Lyd weekly update timer stages bootc updates and reloads systemd; it does not automatically reboot the server.

## HTPC

HTPC extends the shared Kinoite workstation and Lyd additions, then boots into Plasma Bigscreen with Wi-Fi/Bluetooth/controller support, hardware acceleration and Jellyfin Desktop, Finamp, Grayjay, Spotify and FCast Receiver. The FCast receiver integration and return-to-Bigscreen behavior remain configured by the existing Lyd services. Its weekly Sunday 3 AM maintenance timer performs the existing bootc/Flatpak update workflow and reboot. Tailscale is installed but remains disabled until configured.

## Installer and live ISO

The unified KDE live ISO remains separate from the installable images and continues to use the lightweight KDE Minimal live base. It provides the Anaconda edition selector, user creation, hostname configuration, Wi-Fi support and direct KDE live-session login without Plasma Initial Setup.

The proprietary NVIDIA feature uses BlueBuild's 580.x driver base for older supported GPUs; the NVIDIA Open feature uses the newer open-kernel-module base and is intended for compatible newer GPUs. The open kernel module does not support older Pascal-generation cards such as the GTX 1060.

The edition selector includes:
- KDE Workstation (Intel/AMD)
- KDE Workstation (NVIDIA Proprietary)
- KDE Workstation (NVIDIA Open)
- NVIDIA Gaming Workstation
- Server
- HTPC (Plasma Bigscreen)
- Steam Deck

The installer downloads the selected bootc image from GHCR; it does not embed the operating system images in the ISO. An internet connection is required.

## Build workflow

The GitHub Actions pipeline builds each base and feature layer in dependency order, then builds the seven final images. The Steam Deck branch starts from the shared Fedora Kinoite Workstation Base, adds the Terra Gamescope session and Steam Deck hardware support, then applies a Deck-specific Lyd additions layer. The successful version is recorded only after every final image succeeds. Pull requests run YAML, shell and workflow syntax validation; image publishing happens on main pushes and manual full builds.

Use **Build all images and KDE live ISO** to build the image pipeline and then produce the unified installer ISO.

## Management commands

- `lydmanage switch workstation|nvidia|nvidia-open|nvidia-gaming|server|htpc`
- `lydmanage update` — run bootc update and stage the new deployment.
- `lydmanage status` — show current, staged and rollback deployments.
- `lydmanage rollback` — stage the previous deployment.
- `lydmanage flatpak update` and `lydmanage firmware update`.
- `lydmanage updates auto enable|disable|status`.
- `lydsetup hostname [NAME]`.
- `lydsetup sunshine enable|disable`.
- `lydsetup networkshare enable|disable`.
- `lydm` — short alias for `lydmanage`.
- `lydhelp` — command reference.

See [docs/BUILDING.md](docs/BUILDING.md) for local builds and CI details.
