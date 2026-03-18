# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.0.0] - 2026-03-18

### Added

- Initial release
- ESLint integration with JSON output parsing
- Support for `.js`, `.jsx`, `.ts`, `.tsx`, `.mjs`, `.cjs` files
- Automatic lint on save (configurable)
- Manual lint via Ctrl+Shift+J or plugin menu
- Local `node_modules/.bin/eslint` detection (up to 2 parent dirs)
- Fallback to global `eslint` in PATH
- Clickable documentation URLs for core ESLint rules
- Configurable extra ESLint arguments
