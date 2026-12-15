# Changelog

## Unreleased compatibility fixes

- Support Omarchy `4.6.1-1`, in place of `4.0.4-1`. The bar is generated from its stock sources: six sections including the tray's drawer, the center box, widgets that keep their instance as they move, removal by dragging off the bar, display notches, and the glassy background.
- Each monitor's bar now keeps its own widgets, and a drag is written to the saved layout's own positions, so hidden group members and added buttons don't shift it. An open group's members can no longer be dragged.
- Workspace buttons follow Omarchy 4.6: ten workspaces per monitor, the layout glyph on the one shown, layout cycling by click, and scrolling. Minimal bars keep their configured IDs and labels.
- Settings save `bar.background` in place of `bar.transparent`, and keep a glassy bar glassy.
- Follow Omarchy's display language, live, in place of the system locale.
- Load the gear, glyph and workspace widgets on Omarchy 4.6, which takes file paths rather than URLs, and hand group widgets their service directly.

- Open the primary bar settings gear through the owning bar callback, preserving the callback when stock bar sources are regenerated.

- Keep legacy popup dismissal working by forwarding direct hover-suppression writes through the scoped bar setter.

- Fix custom bar asset resolution and bar-scoped monitor settings, retaining read compatibility with existing monitor layouts. Clarify that processes run without elevated privileges.
- Regenerate from Omarchy 4.0.4-1 so replacement-bar widgets receive the current scoped bar, panel, registry, and own-service APIs.

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Built-in Shelfish group editor, collapsible groups, ordering, status policies, and IPC controls on Full bars.
- Runtime group layouts that preserve original widget positions, duplicate instances, and configuration through group switches and restoration.

## [1.0.0] - 2026-08-26

### Added

- Per-monitor Full, Minimal, and Hidden bar modes.
- Primary monitor selection with a stock-compatible Full bar.
- Configurable monitor glyphs, workspace IDs, and workspace labels for Minimal bars.
- Monitor-scoped workspace display and dispatch.
- Settings panel with validation, unsaved-change protection, external-change handling, and stock-source sync controls.
- Generated stock `Bar.qml` and `BarModel.js` guarded by pinned SHA-256 hashes.

### Compatibility

- Supports Omarchy package `4.0.1-1` only.

[Unreleased]: https://github.com/PatrickFanella/omarchy-monitor-bar/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/PatrickFanella/omarchy-monitor-bar/releases/tag/v1.0.0
