# Changelog

## [1.3.3](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.3.2...v1.3.3) (2026-12-28)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([c850423](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/c85042314037cef150bac950a7a8119009c0c198))

## [1.3.2](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.3.1...v1.3.2) (2026-12-18)

### Bug Fixes

* keep an empty plan argument as one argument ([93a4fb7](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/93a4fb71112d78d29914746216387c71f98ff8b5))
* offer no file after a fish option's value ([53b07d2](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/53b07d25c70b477bc6e550ff76ccdf7bfcb86407))

## [1.3.1](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.3.0...v1.3.1) (2026-12-01)

### Bug Fixes

* meet the family's lint and test rules ([2ecabab](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/2ecabab8e81ffae99ca0e7b3c25c4462cd141da8))

## [1.3.0](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.2.1...v1.3.0) (2026-11-19)

### Bug Fixes

* fold a table wider than the terminal ([8d5ba66](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/8d5ba6653221673e892ceb07e75aa1db71da2256))
* read the grep of macOS as bsd in doctor ([1d0a961](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/1d0a961592f0355dff2db7048c79d97438ef4eb6))
* stop a recording that hangs ([c57f295](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/c57f29506481b611ac4e861bbd18e2106d5cd128))

### Features

* name unknown setting values in doctor ([87df31a](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/87df31ab8f00835b60fc8f20ca9aa186b89d619b))

## [1.2.1](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.2.0...v1.2.1) (2026-11-18)

### Bug Fixes

* stop counting some characters twice ([e8fdd50](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/e8fdd5081cf3ce710d74418fce9c19fe820bebbb))

## [1.2.0](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.1.1...v1.2.0) (2026-11-17)

### Features

* add swipe and the drop on another session ([7a93ea6](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/7a93ea64a287877efea701fcb7fe38970240bc0c))

## [1.1.1](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.1.0...v1.1.1) (2026-11-17)

### Bug Fixes

* carry command-line settings to the keys ([9597992](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/959799290400ccf26290ec7f1c24cc0a287b1861))

## [1.1.0](https://github.com/tmux-revamped/tmux-reorder-revamped/compare/v1.0.1...v1.1.0) (2026-11-16)

### Features

* add a shared desktop notifier ([b3b4722](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/b3b47220a9dbd31cb81409f76e40e5255c954c68))
* **family:** accept bot updates in the audit ([1d71403](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/1d7140310d5f8dce461263359e7729b8eac7a33a))
* rewrite the plugin in POSIX sh ([ccc7617](https://github.com/tmux-revamped/tmux-reorder-revamped/commit/ccc7617d45d5c2ce12619e5e61d596b0c9e32308))

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.1] - 2026-10-27

### Fixed

* The plugin loads under TPM. Its entry point was committed without the
  executable bit, and TPM runs an entry point as a program and discards its
  errors, so no binding was ever installed.
* Tabs slide while dragged when the plugin directory path contains a single
  quote, a double quote, a dollar sign or a backslash.
* On tmux 3.7 to 3.7c, clicking a tab switches to that window again. Those
  versions print a single `list-keys` match to the status line instead of
  returning it, so the stock click binding was lost when the plugin wrapped it.

## [1.0.0] - 2026-10-16

### Added

* Drag a window tab along the status bar and it slides into each tab it
  crosses while the button is held, the way browser tabs move; release it
  where you see it.
* Releasing over `status-left` moves the window first; releasing over
  `status-right`, or over empty space after a left-justified window list,
  moves it last. `@reorder_revamped_edges off` turns these off.
* `@reorder_revamped_mode swap` exchanges only the two windows, on release.
* `@reorder_revamped_live off` keeps the tabs still until release.
* A drag counts only when it began with a press on a tab, so a text selection
  in a pane that runs across the bar moves nothing. The stock
  `MouseDown1Status` command keeps running.
* Works on tmux 3.2 and later; tmux below 3.2 binds nothing.
