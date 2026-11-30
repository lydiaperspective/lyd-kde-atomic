# Building Lyd Atomic

## Build dependencies

The main image workflow builds these published layers in dependency order:

```text
Fedora Kinoite
  └─ lyd-atomic-base (Workstation Base)
       └─ lyd-atomic-general (General Additions)
            └─ lyd-atomic-additions (Lyd Additions)
                 ├─ lyd-atomic-mystic (Mystical Theme)
                 │    └─ lyd-atomic-workstation (Final Workstation)
                 └─ lyd-atomic-htpc-additions
                      └─ lyd-atomic-htpc (Final HTPC)

Fedora bootc
  └─ lyd-atomic-server-base
       └─ lyd-atomic-server-additions
            └─ lyd-atomic-server (Final Server)

Fedora Kinoite NVIDIA proprietary
  └─ lyd-atomic-nvidia-feature
       ├─ lyd-atomic-nvidia (Final NVIDIA Workstation)
       └─ lyd-atomic-gaming-packages
            └─ lyd-atomic-nvidia-gaming (Final NVIDIA Gaming)

Fedora Kinoite NVIDIA open
  └─ lyd-atomic-nvidia-open-feature
       └─ lyd-atomic-nvidia-open (Final NVIDIA Open Workstation)
```

The NVIDIA feature foundations are based on the matching Fedora Kinoite NVIDIA images so their driver and kernel-module lifecycle stays with the upstream driver image. They reuse the workstation/general/Lyd BlueBuild module fragments. The server has its own Lyd additions layer because OCI images have exactly one parent and the server foundation is separate from Kinoite.

## GitHub Actions

- `.github/workflows/build.yml` builds all intermediate layers and final images. It supports push, pull request, manual dispatch and reusable-workflow invocation.
- `.github/workflows/build-all-and-iso.yml` invokes the image workflow, then builds and publishes the unified KDE live installer ISO.
- `.github/workflows/build-minimal-live-base.yml` maintains the minimal live ISO base independently.

The Steam Deck recipe and installer choice remain in the repository, but the Steam Deck build is paused and is not part of the build dependencies or successful-version gate.

## Local validation

Install BlueBuild CLI and validate the changed recipe files before running a full build. Build in dependency order; a child image must not be built until its parent has been published to GHCR.

For a workstation rebuild:

1. `recipes/lyd-atomic-base.yml`
2. `recipes/lyd-atomic-general.yml`
3. `recipes/lyd-atomic-additions.yml`
4. `recipes/lyd-atomic-mystic.yml`
5. `recipes/lyd-atomic-workstation.yml`

For the server:

1. `recipes/server-base.yml`
2. `recipes/server-additions.yml`
3. `recipes/lyd-server.yml`

For NVIDIA editions, build the matching NVIDIA feature image first. For NVIDIA Gaming, publish `lyd-atomic-nvidia-feature`, then `lyd-atomic-gaming-packages`, then the final gaming recipe.

Do not treat a successful recipe build as proof of driver bootability or installer success. Validate each final image in a VM and on the target hardware before deployment.
