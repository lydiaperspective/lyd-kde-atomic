# Lyd Atomic

A modular Fedora bootc / KDE Plasma operating system built with BlueBuild. Desktop editions use Fedora Kinoite foundations; the headless server uses Fedora bootc.

## Published final images

| Image | Purpose |
|---|---|
| `ghcr.io/lydiaperspective/lyd-atomic-workstation:latest` | Standard Fedora Kinoite workstation |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia:latest` | Proprietary NVIDIA workstation |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia-open:latest` | NVIDIA open kernel module workstation |
| `ghcr.io/lydiaperspective/lyd-atomic-nvidia-gaming:latest` | Proprietary NVIDIA gaming workstation with native Steam |
| `ghcr.io/lydiaperspective/lyd-atomic-server:latest` | Headless Fedora bootc server |
| `ghcr.io/lydiaperspective/lyd-atomic-htpc:latest` | KDE Plasma Bigscreen HTPC |

The Steam Deck recipe and installer option are retained, but automatic Steam Deck image builds are paused.

## Image architecture

Recipes are split into independently published foundations, feature layers and final editions. OCI images have one parent image, so each published layer extends one foundation. Reusable BlueBuild module fragments keep package and configuration definitions consistent where different upstream foundations are required.

### Base images

- **Workstation Base — `lyd-atomic-base`:** Fedora Kinoite, core KDE applications, printing/scanning, Flatpak, Waterfox and the common desktop utilities.
- **Server Base — `lyd-atomic-server-base`:** Fedora bootc, Podman/Buildah/Skopeo, Cockpit and its addons, SSH, firewalld, Samba/NFS and KVM/libvirt. It is headless and does not include Plasma.

### Feature layers

- **General Additions — `lyd-atomic-general`:** Solaar, Distrobox, Podman, virt-manager/QEMU/KVM, libvirt, required firmware and networking packages, Discover Flatpak-only configuration, PackageKit masking and the Distrobox mount-propagation compatibility patch.
- **Lyd Additions — `lyd-atomic-additions`:** `lydsetup`, `lydmanage`, `lydhelp`, `lydm`, systemd integration, bootc update scheduling, shared system files and one-time default Flatpak setup.
- **Mystical Theme — `lyd-atomic-mystic`:** Pinned Mystical KDE theme, SDDM wallpaper, GRUB/Plymouth assets and first-login wallpaper setup.
- **NVIDIA Proprietary Feature — `lyd-atomic-nvidia-feature`:** Fedora Kinoite proprietary NVIDIA base plus the shared workstation/general/Lyd modules and LACT.
- **NVIDIA Open Feature — `lyd-atomic-nvidia-open-feature`:** Fedora Kinoite open NVIDIA base plus the shared workstation/general/Lyd modules and LACT.
- **Gaming Packages — `lyd-atomic-gaming-packages`:** Native Steam, steam-devices, GameMode, MangoHud, Gamescope, Protontricks, ProtonPlus, Lutris, Heroic and Sunshine.
- **Server Lyd Additions — `lyd-atomic-server-additions`:** Server-compatible Lyd management commands, storage initialization, rootless Podman linger and Lyd bootc update integration. This is a server-specific published layer because OCI images cannot have two different parent images.
- **HTPC Additions — `lyd-atomic-htpc-additions`:** Plasma Bigscreen, Wi-Fi/Bluetooth/controller support, media playback, hardware acceleration and HTPC Flatpaks.

The NVIDIA driver feature images use their corresponding Fedora Kinoite NVIDIA parent to retain the driver/kernel lifecycle that was selected for stability. They apply the same workstation, general and Lyd module fragments rather than inheriting the Intel/AMD workstation image.

### Final image composition

| Final edition | Parent / additions |
|---|---|
| Workstation | Workstation Base → General Additions → Lyd Additions → Mystical Theme |
| NVIDIA | Fedora Kinoite NVIDIA feature foundation + shared modules → Mystical Theme |
| NVIDIA Open | Fedora Kinoite NVIDIA Open feature foundation + shared modules → Mystical Theme |
| NVIDIA Gaming | NVIDIA Proprietary Feature → Gaming Packages → Mystical Theme |
| Server | Server Base → Server Lyd Additions |
| HTPC | Workstation Lyd Additions → HTPC Additions |

## Preserved functionality

- Unified Anaconda installer ISO with edition selection for Workstation, NVIDIA Workstation (proprietary and open), NVIDIA Gaming, Server, HTPC and Steam Deck.
- Minimal KDE live ISO foundation, live Wi-Fi support and direct KDE login.
- Live ISO does not run Plasma Initial Setup or configure the installed hostname.
- Installer hostname prompt, Btrfs default and existing installation flow.
- Discover Flatpak-only launcher and PackageKit service/socket/offline-update masking.
- Default Flatpak installation is disabled after the first successful setup, preventing it from rerunning on every update/reboot.
- Lyd bootc update/status/rollback and scheduled update management.
- Server Cockpit socket, rootless Podman restart/linger, standard `/var/lydsrv` storage tree and headless configuration.
- HTPC autologin, remote-control services and update timer.
- Breeze Dark icons remain the default; the custom Mystical icon theme remains disabled.

## Build pipeline

GitHub Actions builds the image dependency graph in order, publishes the intermediate layers to GHCR, then publishes all final editions. The successful version is recorded only after every required layer and final image succeeds. The Steam Deck image is excluded from the workflow and successful-version gate while its recipe and installer entry remain available.

Use **Actions → Build all images and KDE live ISO** to rebuild every image and then generate/release the unified installer ISO.

See [docs/BUILDING.md](docs/BUILDING.md) for the build graph and local validation.

## Management commands

- `lydmanage switch workstation`, `nvidia`, `nvidia-open`, `nvidia-gaming`, `server`, or `htpc` — switch image.
- `lydmanage update` — stage the latest bootc image.
- `lydmanage status` and `lydmanage rollback` — inspect or stage the previous deployment.
- `lydmanage flatpak update` and `lydmanage firmware update` — update applications and supported firmware.
- `lydmanage updates auto enable|disable|status` — manage scheduled updates.
- `lydsetup hostname` — configure the installed system hostname.
- `lydsetup sunshine enable|disable` — manage Sunshine.
- `lydsetup networkshare enable|disable` — configure Samba/NFS sharing.
- `lydm` — short alias for `lydmanage`.
- `lydhelp` — topic-based Lyd Atomic command reference.

This is an actively developed operating system. Validate updates, image switching, rollback, installation and hardware support before relying on the system; keep independent backups.
