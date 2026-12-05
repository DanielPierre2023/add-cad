# Releasing ADD CAD

ADD CAD has one workflow, `.github/workflows/build.yml`. On every push and pull request it runs
upstream's quality gate on Linux (`cargo xtask ci`) and builds the Windows x64 installer and
portable zip. On `main`, once both jobs pass, it publishes a GitHub Release tagged
`v<[workspace.package] version>` with the `.msi`, the portable `.zip` and `SHA256SUMS.txt` — if
that tag does not exist yet.

To ship a release: on a branch, bump the version with `cargo xtask version set <version>`, open a
pull request and merge it. The next run on `main` publishes the release. The files are not
code-signed, so Windows SmartScreen warns on first launch (**More info** → **Run anyway**); ADD
Launcher and the in-app updater verify every download against `SHA256SUMS.txt`.

User-facing names say **ADD CAD**. Files, binaries and ids stay lowercase
(`add-cad-<version>-<platform>-<arch>.<ext>`, `com.addindividualsolutions.add-cad`). The fork's
MSI is the same dual-scope package as upstream's, under the `ADD` suite folder (per-user by
default into `%LOCALAPPDATA%\Programs\ADD\ADD CAD`, per-machine into
`Program Files\ADD\ADD CAD`; see `packaging/windows/INSTALLATION.md`) with its own fixed upgrade
code, so it never upgrades or is upgraded by upstream's CADCraft package.

## Local packaging

The packaging scripts for the other platforms stay in the repository and work locally, unsigned:
`packaging/macos/package.sh` (ad-hoc signed DMG whose Finder window comes from
`packaging/macos/dmg/`), `packaging/linux/package.sh`, `packaging/freebsd/package.sh` and
`packaging/web/package.sh`. On Windows: `dotnet tool install -g wix --version 5.0.2`,
`wix extension add -g WixToolset.UI.wixext/5.0.2`, then
`pwsh packaging/windows/package.ps1 -Arch x64`.

## Icons

`assets/app-icon/add-cad.svg` is the canonical icon: the ADD brand mark with the app's label
(see [`assets/app-icon/README.md`](../assets/app-icon/README.md)). `packaging/icons.sh`
regenerates every PNG, the `.icns` and the `.ico` (packed by `cargo xtask ico`) from it, for the
release and nightly identities. It needs `resvg`, plus `iconutil` on macOS (elsewhere a Python
fallback writes the `.icns`). The outputs are committed, so packaging never needs those tools.

## Upstream: releasing CADCraft

The rest of this page is upstream's summary of CADCraft's release process, whose workflows,
signing secrets and Nightly channel are not part of this fork (see `tools/add-sync/README.md`).
It is kept for a later sync; the workflow files it names do not exist here.

- **Version:** `[workspace.package] version` in the root `Cargo.toml` is the single source. `cargo xtask version` prints it; `cargo xtask version set X.Y.Z[-pre]` changes it. The app shows it in About, `add-cad --version` and `add-cad-cli --version`; release builds also embed the commit (`ADD_CAD_BUILD_SHA`).
- **Cut a release:** bump the version on `main`, then push `main` to `release` (`git push origin main:release`). Every push to `release` runs `.github/workflows/release.yml` and creates or updates the draft GitHub Release `ADD CAD v<version>`. A `workflow_dispatch` run with `version: X.Y.Z-rc.N` makes a test build. A dispatch on any other branch is a dry run: the unsigned jobs (version, Linux, Linux riscv64, Flatpak, FreeBSD, web) build, the `release` environment refuses the signing jobs (macOS, Windows), and no release is drafted.
- **Artifacts:** macOS universal `.dmg` (Developer ID signed, notarized, stapled) and CLI `.zip`; Windows x64, x86 and arm64 `.msi` + portable `.zip` (Azure Trusted Signing); Linux x86_64 and aarch64 `.AppImage` (+ `.AppImage.zsync` for AppImageUpdate delta updates), `.flatpak` bundle (repackages the tarball, `packaging/linux/flatpak-bundle.sh`), `.deb`, `.rpm`, `.tar.gz` (+ the from-source Flathub manifest in `packaging/linux/flatpak/`); Linux riscv64 `.tar.gz` (cross-compiled on Ubuntu 24.04 against ports.ubuntu.com riscv64 libraries, CLI smoke-tested under QEMU); FreeBSD x86_64 `.tar.gz` (built in a FreeBSD VM); web `.zip` (wasm + `index.html`, see `packaging/web/README.md`); `SHA256SUMS.txt`.
- **Secrets:** the twelve signing secrets live in the `release` environment (deployable only from the `release` branch, which only org admins and release-managers can push). All are optional: a missing one produces unsigned artifacts with a warning.
- **Windows installer:** `packaging/windows/add-cad.wxs` (WiX v5 + `WixToolset.UI.wixext`). Its wizard has a Shortcuts page: the Start Menu shortcut is always created, the desktop shortcut is opt-in (`DESKTOPSHORTCUT=1` for silent installs, `DESKTOPSHORTCUT=0` drops it on an upgrade; otherwise upgrades keep the previous choice).
- **File types:** `.dxf` and `.dwg` (macOS document types, Windows "Open with", Linux MIME types).
- **Local packaging test:** `packaging/macos/package.sh` (ad-hoc signed DMG), `packaging/linux/package.sh`, `packaging/web/package.sh`.

Upstream also has a **Nightly** channel: a build channel with its own version line, identity,
icon and data profile, packaged by the `nightly*` scripts under `packaging/` and qualified by the
synthetic suite `packaging/nightly-tests.py` (which runs without an app build and is kept green
in this fork). Its producer and signer workflows, signing policy, release-dispatch contract test
and preparation doc are upstream's (storytold/cadcraft) and are not part of this fork.
