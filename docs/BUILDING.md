# Building Lyd Atomic

## Build graph

All published OCI images use one parent. The build workflow follows these dependencies:

```text
Fedora Kinoite
  └─ Workstation Base
      └─ General Additions
          └─ Lyd Additions
              ├─ Mystical Theme ── Final Workstation
BlueBuild Fedora Kinoite NVIDIA (580.x)
  └─ Shared Workstation + General + Lyd modules
      └─ NVIDIA Proprietary Feature
          ├─ Mystical Theme ── Final NVIDIA Workstation
          └─ Gaming Packages ── Mystical Theme ── Final NVIDIA Gaming

BlueBuild Fedora Kinoite NVIDIA Open
  └─ Shared Workstation + General + Lyd modules
      └─ NVIDIA Open Feature
          └─ Mystical Theme ── Final NVIDIA Open Workstation

Fedora bootc
  └─ Server Base
      └─ Server Lyd Additions ── Final Server

Fedora bootc
  └─ HTPC Base
      └─ HTPC Additions
          └─ HTPC Lyd Additions ── Final HTPC
```

Reusable module fragments live in `recipes/`; they are included by image recipes with `from-file`. Published feature images are real OCI layers and can be independently pulled and inspected.

## Local builds

Build recipes in dependency order. For example:

```bash
bluebuild build recipes/lyd-atomic-base.yml
bluebuild build recipes/lyd-atomic-general.yml
bluebuild build recipes/lyd-atomic-additions.yml
bluebuild build recipes/lyd-atomic-mystic.yml
bluebuild build recipes/lyd-atomic-workstation.yml
```

NVIDIA feature images use BlueBuild's matching Fedora Kinoite driver bases, then compose the same `workstation-base.yml`, `general-additions.yml` and `lyd-additions.yml` modules used by the standard workstation. The proprietary branch uses the 580.x driver line for older supported GPUs; the open-kernel-module branch is for compatible newer GPUs. Gaming Packages builds on the proprietary NVIDIA feature image. Server and HTPC use their own independent Fedora bootc chains.

## Image list

| Image | Base |
|---|---|
| `lyd-atomic-base` | `quay.io/fedora-ostree-desktops/kinoite:45` |
| `lyd-atomic-server-base` | `quay.io/fedora/fedora-bootc:45` |
| `lyd-atomic-htpc-base` | `quay.io/fedora/fedora-bootc:45` |
| `lyd-atomic-nvidia-feature` | `ghcr.io/blue-build/base-images/fedora-kinoite-nvidia:latest` |
| `lyd-atomic-nvidia-open-feature` | `ghcr.io/blue-build/base-images/fedora-kinoite-nvidia-open:latest` |

Final image names are `lyd-atomic-workstation`, `lyd-atomic-nvidia`, `lyd-atomic-nvidia-open`, `lyd-atomic-nvidia-gaming`, `lyd-atomic-server` and `lyd-atomic-htpc`.

## NVIDIA drivers

The proprietary and open driver feature images start from BlueBuild's driver-specific Fedora Kinoite bases. The proprietary base tracks the 580.x driver line for older supported cards; the open-kernel-module base tracks the newer open driver and does not support Pascal-generation GPUs such as the GTX 1060. Both feature recipes reapply the shared workstation, general and Lyd modules. NVIDIA kernel module availability is still a runtime validation: test Secure Boot signing, `nvidia-smi`, display startup and suspend/resume on supported hardware before promoting an image as stable.

## Server behavior

The Server Base includes Cockpit, Cockpit addons, firewalld, SSH, Podman/Buildah/Skopeo, Samba/NFS and KVM/libvirt. Server Lyd Additions adds the Lyd management commands, Tailscale, user lingering, the `/var/lydsrv` storage setup service and the weekly Lyd update timer. The server remains headless.

## HTPC behavior

HTPC Base is Fedora bootc with the minimal KDE runtime. HTPC Additions adds Plasma Bigscreen, controller/media support and the system Flatpaks. HTPC Lyd Additions adds the management tools, Bigscreen autologin, Fcast receiver integration and the existing Sunday 3 AM update/reboot timer. It does not inherit the workstation or server image.

## Unified live ISO

The installer is built separately from the minimal KDE live base. It downloads the selected final image during installation. The edition selector includes the three desktop driver variants, NVIDIA Gaming, Server, HTPC and the retained Steam Deck option. Steam Deck automatic builds are paused; the published image is not rebuilt by the current workflow.

## CI behavior

- Pull requests validate recipe/workflow YAML and shell syntax.
- Main pushes build base and feature images in dependency order, then all six final images.
- The successful semantic version is committed only after every final image succeeds.
- The manual **Build all images and KDE live ISO** workflow calls the same image pipeline and builds the installer ISO only after all final images succeed.
- Steam Deck remains out of both automatic image build workflows until re-enabled.
