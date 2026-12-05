# Upstream sync

`UPSTREAM_COMMIT` is the commit of storytold/cadcraft that ADD CAD was last taken from
(CADCraft 0.21.0). The weekly sync reads it, renames the newer upstream changes the same way
and merges them, then moves it forward.

## Renames

| Upstream | ADD CAD |
|---|---|
| CADCraft, CadCraft, CADCRAFT (display name, any casing) | ADD CAD |
| `cadcraft` (binaries, packages, folders, kebab ids, MCP server name) | `add-cad` |
| `cadcraft_` / `_cadcraft` / `cadcraft::` (Rust crate names, snake ids, log targets; log-filter directives use `add_cad*`) | `add_cad_` / `_add_cad` / `add_cad::` |
| `CADCraft<Name>`, `CadCraft<Name>`, `Cadcraft<Name>`, `…::CADCraft` (identifiers, WiX ids) | `AddCad<Name>`, `…::AddCad` |
| `cadcraft<Name>` (camelCase) | `addCad<Name>` |
| `CADCRAFT_` (environment variables, e.g. `CADCRAFT_BUILD_SHA`, `CADCRAFT_CORPUS_DIR`) | `ADD_CAD_` |
| Windows registry class `CADCraft.Drawing` | `AddCad.Drawing` (a class name takes no space) |
| `ai.storyteller.cadcraft` (bundle, app and desktop id, `.nightly-v1` included) | `com.addindividualsolutions.add-cad` |
| storytold/cadcraft (any case), getartcraft.com/apps/cadcraft | DanielPierre2023/add-cad |
| storytold/craft-libs (Cargo.toml, Cargo.lock) | DanielPierre2023/craft-libs, same revision |
| `CARGO_BIN_EXE_cadcraft…` | `CARGO_BIN_EXE_add-cad…` (Cargo keeps the dash) |
| `Programs\ArtCraft\CADCraft`, MSI suite folder `ArtCraft` | `Programs\ADD\ADD CAD`, `ADD` |
| "ArtCraft Launcher" | "ADD Launcher" |
| Manufacturer / vendor / developer Learning Machines LLC, registry key `Software\Learning Machines LLC\CADCraft` | ADD Individual Solutions Ltd, `Software\ADD Individual Solutions Ltd\ADD CAD` |
| the built-in plot devices "CADCraft PDF", "CADCraft PNG", "CADCraft SVG" | "ADD CAD PDF", "ADD CAD PNG", "ADD CAD SVG" (the old names still resolve, see below) |
| the drafting font's name "CADCraft Stroke" | "ADD CAD Stroke" in the interface (files keep the old name, see below) |

"a ADD" in English text becomes "an ADD". The WiX UpgradeCode and the `AddCadApp` and
`DesktopShortcut` component GUIDs are ADD CAD's own and must never take upstream's values, so
ADD CAD installs beside CADCraft.

### The name has a space

Upstream's display name and binary name fold to the same word (`CADCraft` → `cadcraft`). "ADD CAD"
and `add-cad` do not, so every place that derived one from the other by changing case needs
care after a sync:

- quote "ADD CAD" in shell scripts (`packaging/macos/nightly-lib.sh`);
- names looked up case-insensitively take the hyphen in both spellings: the test-only LISP
  function `ADD-CAD-TEST-PANIC` (`crates/engine/src/lisp/builtins.rs`), the SHX test fonts
  `ADD-CAD-*` / `Add-Cad-*.SHX` (`crates/fonts`), the static-font test stems
  `addcad…-regular` (`crates/fonts/src/craft_fonts.rs`);
- data-folder fences list both `ADD CAD` and `add-cad` (`apps/add-cad/src/profile_root.rs`);
- a plot device is found by its lower-cased name: `"add cad pdf"`, not `"add-cad pdf"`
  (`crates/engine/tests/plotters.rs`);
- an environment-variable prefix takes the underscore: `craft_window::Prefix::new("ADD_CAD")`
  (`crates/ui-egui/src/framework.rs`), which reads `ADD_CAD_TITLEBAR`.

## Kept as upstream wrote them

Drawings, user files and the shared craft-libs crates depend on these:

- drawings: DXF, DWG and DWT carry no app name, and the file associations (`.dxf`, `.dwg`) are
  unchanged;
- what ADD CAD writes into a drawing for itself, so a drawing saved by either program opens
  whole in the other (`crates/io/src/dxf_ext.rs`, `dxf_raw.rs`): the registered application
  `CADCRAFT` of its extended data (`1001 CADCRAFT`), the named-object-dictionary keys
  `CADCRAFT_CONSTRAINTS`, `CADCRAFT_LAYERSTATES`, `CADCRAFT_PLOTSTYLES`, `CADCRAFT_ANNOTATION`,
  `CADCRAFT_HANDSEED`, `CADCRAFT_MLEADERSTYLE` and `CADCRAFT_UCSNAME`, and the header
  variables `CADCRAFT_LAYERP`, `CADCRAFT_LAYISO` and `CADCRAFT_REVCLOUDMAXARCLEN`
  (`crates/engine/src/cmd/layer.rs`, `draw2/revcloud.rs`; `sysvars.rs` hides that prefix).
  The rename script turns a bare `CADCRAFT` into "ADD CAD" and `CADCRAFT_` into `ADD_CAD_`:
  after a sync, put these back (the `crates/io` tests fail until they are), and restore
  `examples/apartment.dxf` byte for byte;
- the built-in font's name inside a file: a style's `CADCRAFT` xdata names it
  "CADCraft Stroke" (`BUILTIN_FONT_BEFORE_RENAME` in `crates/fonts/src/lib.rs`); the reader
  turns that into "ADD CAD Stroke" and the writer writes it back the old way;
- the format markers of the plotter and plot-style files users save: `"cadcraftPlotter"` and
  `"cadcraftPlotStyleTable"`, so files saved by CADCraft keep opening;
- the shared DXF reader's limit: craft-libs' `craft-dxf` reads the environment variable
  `CADCRAFT_MAX_DXF_TAGS` and names it, and CADCraft, in its "drawing too large" message
  (`crates/io/src/tests.rs` asserts that text as the library writes it);
- the web page API: `window.cadcraft` (`const APP` in `apps/add-cad-web/src/api.rs`), so pages
  written against upstream keep driving the web build;
- the ADD Launcher's on-disk layout: the `ArtCraftLauncher` directory literals in
  `apps/add-cad/src/profile_root.rs` and `xdg-data/ArtCraft/versions` in the Flatpak manifests
  (the launcher's own folder names, not this app's);
- other storytold repositories: storytold/egui, storytold/winit and storytold/vectorcraft (URLs
  unchanged at upstream's revisions), storytold/craft-fonts and storytold/cadcraft-corpus in
  upstream's docs and messages, craft-contrib, and links to numbered upstream issues and pull
  requests;
- authorship: "CADCraft contributors" in ATTRIBUTION.md, the licences, NOTICE and
  `docs/contributors.md`; the translation rows' provenance ("translations of CADCraft English
  strings"); upstream's screenshots in `docs/images/` (taken of CADCraft before the rename).

## Not taken from upstream

- The ArtCraft brand: `docs/brand/`, the Discord links (About, the macOS app menu's "Join the
  ArtCraft Discord…" item, Windows and Linux package metadata) and the Discord, getartcraft.com,
  SonarCloud, CodeRabbit and "Crafting Apps" parts of the README.
- The set-square icon: `assets/app-icon/` is the ADD mark with the CAD label (`add-cad.svg`,
  `add-cad-small.svg`), rendered by `packaging/icons.sh` (resvg; the Nightly variants are the
  same artwork on a deeper tile); upstream's `nightly-provenance.json` is gone. The macOS DMG
  background (`packaging/macos/dmg/`) is retitled and recoloured, and its TIFF and Finder layout
  are regenerated from it.
- Upstream's workflows (`.github/workflows/*`), `.github/dependabot.yml`, the nightly-signing
  policy and Linux public key, their contract test (`packaging/nightly-release-tests.py`, and
  its line in `packaging/nightly-tests.py`), `docs/nightly-release-preparation.md` and
  `sonar-project.properties`. CI is `.github/workflows/build.yml`.
- LICENSE-MIT, NOTICE, README.md, AGENTS.md's "This repository" section, ATTRIBUTION.md's
  policy paragraph and icon rows, `assets/app-icon/README.md` and `docs/releasing.md` carry ADD's
  own text: merge upstream changes into them by hand.

## ADD's own additions

- Self-update from this repository's releases, with the ADD icon, navy accent, developer and
  bundle id (`UPDATE_APP` in `crates/ui-egui/src/lib.rs`); the Windows version resource's
  CompanyName and LegalCopyright (`apps/add-cad/build.rs`).
- About: "ADD Individual Solutions Ltd's version of CADCraft by the ArtCraft team." and a
  "Report a problem" link to this repository's issues (`crates/ui-egui/src/dialogs.rs`).
- Romanian (`ro`) as an interface language: `crates/ui-egui/src/i18n/ro.tsv`, its `LANGUAGES`
  row, `Preference::Romanian` and `plural_ro` in `crates/ui-egui/src/i18n.rs`. When upstream adds
  English strings, add their Romanian rows (`cargo xtask i18n` lists the gaps).
- The built-in plot devices also resolve by their CADCraft names (`BUILTIN_BEFORE_RENAME` in
  `crates/engine/src/cmd/plotters.rs`), so a drawing saved by CADCraft keeps its page setup's
  device.
- The Windows MSI installs under the `ADD` suite folder with its own upgrade code and component
  GUIDs (`packaging/windows/add-cad.wxs`, `install-policy.json`), and the profile-root fences
  follow those folders (`apps/add-cad/src/profile_root.rs`).
