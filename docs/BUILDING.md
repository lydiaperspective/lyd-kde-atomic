# Building Lyd Atomic

## Image architecture

The workstation editions use Fedora Kinoite foundations. The regular workstation layers on the Lyd shared base; the NVIDIA variants use Fedora Kinoite's driver-specific base images:

| Lyd image | Upstream foundation | Purpose |
|---|---|---|
| `lyd-atomic-base` | `quay.io/fedora-ostree-desktops/kinoite:45` | Shared KDE desktop foundation |
| `lyd-atomic-workstation` | `ghcr.io/lydiaperspective/lyd-atomic-base:latest` | Intel/AMD desktop |
| `lyd-atomic-nvidia` | `ghcr.io/blue-build/base-images/fedora-kinoite-nvidia:45` | Proprietary NVIDIA driver branch |
| `lyd-atomic-nvidia-open` | `ghcr.io/blue-build/base-images/fedora-kinoite-nvidia-open:45` | NVIDIA open kernel module branch |
| `lyd-atomic-steamdeck` | `ghcr.io/ublue-os/bazzite-deck:stable` | Steam Deck Gaming Mode and Desktop Mode |

The NVIDIA gaming edition derives from the Lyd NVIDIA image and adds native Steam, gaming launchers, Sunshine, virtualization and development features. The Steam Deck remains a separate image built directly from Bazzite Deck.

The server is deliberately separate: `recipes/lyd-server.yml` continues to build from `quay.io/fedora/fedora-bootc:45` with its existing packages, configuration and services. The HTPC also remains on its existing Fedora bootc foundation.

## Shared Lyd desktop layer

`recipes/workstation-base.yml` is the common Lyd desktop layer used by the shared base and NVIDIA driver images. It adds:

- Lyd terminal commands and system integration from `files/system`.
- Git, GitHub CLI (`gh`), Android platform tools, Tailscale and terminal utilities.
- Distrobox, Podman and Podman Compose.
- Waterfox, SyncThingy, Skanpage, Haruna, Gwenview and Sticky as system Flatpaks.
- Printing, scanning, network discovery, hardware utilities and the existing Lyd defaults.
- Breeze components and dependencies used by the Mystical theme.

Tailscale is installed but is not enabled automatically. Waterfox is configured as the default browser. The Mystical theme is applied to the workstation and both NVIDIA desktop images; the NVIDIA gaming image inherits it from its Lyd NVIDIA parent.

The desktop editions do not inherit Bazzite's desktop application or gaming stack. Steam and the additional gaming launchers are installed only in the NVIDIA Gaming edition; the regular workstation intentionally excludes Steam and Lutris.

Reusable feature definitions:

- `recipes/feature-virtualization.yml` — QEMU/KVM and libvirt.
- `recipes/feature-development.yml` — Distrobox, Podman and Podman Compose.
- `recipes/feature-steam.yml` — native Steam, Steam device support, GameMode, MangoHud, Gamescope and the Lyd Gamescope session.
- `recipes/feature-gaming.yml` — Protontricks, ProtonPlus, Lutris, Heroic and Sunshine Flatpaks.
- `recipes/feature-mystic.yml` — pinned Mystical KDE theme and boot artwork.

These are BlueBuild module fragments, not separate images merged together. Each final image has one upstream parent and composes its Lyd additions during the build.

## Build desktop editions

Install Podman and the BlueBuild CLI, then run from the repository root.

### Intel/AMD workstation

```bash
bluebuild generate recipes/lyd-atomic-workstation.yml -o Containerfile
bluebuild build recipes/lyd-atomic-workstation.yml
```

### Proprietary NVIDIA workstation

```bash
bluebuild generate recipes/lyd-atomic-nvidia.yml -o Containerfile
bluebuild build recipes/lyd-atomic-nvidia.yml
```

### NVIDIA open kernel module workstation

```bash
bluebuild generate recipes/lyd-atomic-nvidia-open.yml -o Containerfile
bluebuild build recipes/lyd-atomic-nvidia-open.yml
```

The driver selection is inherited from the corresponding Fedora Kinoite NVIDIA base image. Confirm that your GPU is supported by the selected proprietary or open kernel-module driver branch.

### NVIDIA gaming workstation

Build and publish `lyd-atomic-nvidia` first, then:

```bash
bluebuild generate recipes/lyd-atomic-nvidia-gaming.yml -o Containerfile
bluebuild build recipes/lyd-atomic-nvidia-gaming.yml
```

Published desktop images:

- `ghcr.io/lydiaperspective/lyd-atomic-workstation:latest`
- `ghcr.io/lydiaperspective/lyd-atomic-nvidia:latest`
- `ghcr.io/lydiaperspective/lyd-atomic-nvidia-open:latest`
- `ghcr.io/lydiaperspective/lyd-atomic-nvidia-gaming:latest`

## Steam Deck

The Steam Deck image remains based on `ghcr.io/ublue-os/bazzite-deck:stable`. Bazzite supplies Gamescope Gaming Mode, KDE Desktop Mode, Steam and the Deck hardware stack. Lyd adds its terminal tools, GitHub CLI, Tailscale package (disabled by default), Mystical theme, version banner and Decky helper. The recipe deliberately avoids replacing Bazzite's session, login, controller, power or firmware configuration.

```bash
bluebuild generate recipes/lyd-atomic-steamdeck.yml -o Containerfile
bluebuild build recipes/lyd-atomic-steamdeck.yml
```

Decky Loader can be installed with Bazzite's `ujust setup-decky install` or `lyd-decky install` as the regular user.

## Server and HTPC

The server build remains independent of Bazzite and the KDE workstation layer:

```bash
bluebuild generate recipes/lyd-server.yml -o Containerfile
bluebuild build recipes/lyd-server.yml
```

The HTPC continues to use its existing Fedora bootc recipe, Plasma Bigscreen configuration and media Flatpaks.

## GitHub Actions

The regular workflow builds `lyd-atomic-base` first, then builds the NVIDIA, NVIDIA open, server and HTPC images. It builds the workstation and NVIDIA gaming final images after their parent images are available. The Steam Deck job builds separately from `ghcr.io/ublue-os/bazzite-deck:stable`. Pull requests validate the independent image recipes; the NVIDIA gaming child image is built on pushes because its parent must already be available in GHCR. The dedicated Steam Deck workflow has been retired so Steam Deck builds are part of the same versioned image pipeline.

**Build all images and KDE live ISO** builds the same image set as the regular image workflow, then creates the installer ISO. **Build unified installer ISO** builds the Anaconda installer ISO with the edition selector. **Build installable ISO** converts an already-published image to a single-edition ISO.

## Unified installer ISO

The installer offers:

- **KDE Workstation** — Fedora Kinoite-based Lyd desktop with Waterfox, Flatpaks, virtualization, development tools and Mystical theme.
- **NVIDIA Gaming Workstation** — Fedora Kinoite proprietary NVIDIA base with native Steam, GameMode, MangoHud, Gamescope, Sunshine, gaming launchers, virtualization, development tools and Mystical theme.
- **Server** — the unchanged headless Fedora bootc server with Podman, Cockpit, SSH, firewalld and KVM/libvirt.
- **HTPC (Plasma Bigscreen)** — the existing living-room interface with controller navigation and media apps.
- **Steam Deck** — Bazzite Deck with Lyd tools, theme and integrations.

The selected image is downloaded from GHCR during installation; the operating-system images are not embedded in the ISO. An internet connection is required. Test the ISO in a UEFI virtual machine before physical installation and verify edition selection, storage layout, user creation, login, updates and rollback.

## Network shares

Run `lydsetup networkshare enable` for a guided Samba or NFS server setup. Samba shares require a password for the current user. NFS asks which client IP address or CIDR may mount the export. Both options enable the service and open only that protocol's firewalld service in the zone you choose. Run `lydsetup networkshare disable` to stop the Lyd-managed share configuration; the shared directory and Samba password remain.

## Signing

For signed images, create a Cosign key pair:

```bash
cosign generate-key-pair
```

Add `cosign.key` as the Actions secret `COSIGN_PRIVATE_KEY` and `cosign.pub` as `COSIGN_PUBLIC_KEY`. Keep the private key out of the repository. Without both secrets, the workflow uses BlueBuild's `--no-sign` option.

## NVIDIA and Secure Boot

The proprietary NVIDIA image uses Fedora Kinoite's proprietary NVIDIA driver base; the NVIDIA open image uses Fedora Kinoite's open kernel module base. Driver compatibility depends on GPU generation. Secure Boot behavior follows the selected upstream image's signing configuration. Test driver loading with `nvidia-smi` after installation.

## Mystical theme

The Mystical theme is maintained in [lyd-kde-themes](https://github.com/lydiaperspective/lyd-kde-themes). `files/scripts/install-mystical-theme.sh` pins a specific theme commit to keep builds reproducible. Update that pin only when intentionally moving to a new theme revision.

## Development tooling

The desktop editions include Distrobox, Podman and Podman Compose. Zed remains a separate per-user application and can be installed with Zed's official Linux installer. The BlueBuild development Distrobox is available with `lydev`.
