# Changelog

The format follows the spirit of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). BloodUI uses semantic versions. A published version is a git tag such as `v0.1.0`.

## [Unreleased]

### Changed

- Requires Blood 0.0.26. Copied components that name `motion` (accordion, drawer, sheet, switch) or `ui.tokens` (accordion, dialog) need `Dep { name: "motion", source: .Blood }` or `Dep { name: "ui.tokens", source: .Blood }` in the app's `package.blood`.
- `combobox_overlay` requires `Msg: std.Storable`.
- The browser host files in `web/` are merged with the ones from Blood 0.0.26.
- `input_field` and `textarea_field` now take `label.FieldText` after the key, followed by the editable value. Replace the old positional strings with `.{ label: "Email", placeholder: "you@example.com", helper: "Required" }, value`. Both `placeholder` and `helper` are optional.
- `TextareaPalette` now derives `Copy`. `ToastPalette` no longer derives `Copy`, so callers should borrow it when reusing it.

### Fixed

- Calendar and date picker now place the first day of each month under its real weekday, with leading empty cells, and reserve enough overlay height for six-week months.

## [0.1.0] - 2026-12-26

First public snapshot. Requires Blood 0.0.23. Tag `v0.1.0` when the GitHub repository is published.

### Added

- Design tokens for theme, spacing, radius, typography, and shared box styles.
- Components: accordion, badge, button, card, dialog, divider, icon, switch, and toast.
- Headless primitives for accordion and dialog.
- Docs and preview app for the native window and the WebAssembly browser host.
- Install registry in `registry/` and generated payloads in `public/r/`.
