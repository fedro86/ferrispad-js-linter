# JavaScript Lint Plugin for FerrisPad

Run [ESLint](https://eslint.org/) on JavaScript and TypeScript files directly from FerrisPad.

## Requirements

- [Node.js](https://nodejs.org/) (for ESLint)
- [ESLint](https://eslint.org/) installed globally (`npm install -g eslint`) or locally in your project (`npm install --save-dev eslint`)

## Supported File Types

`.js`, `.jsx`, `.ts`, `.tsx`, `.mjs`, `.cjs`

## Installation

### Manual Install (via URL)

1. Open FerrisPad
2. Go to **Plugin Manager** (Ctrl+Shift+X) -> **Community** tab
3. Enter: `https://github.com/fedro86/ferrispad-js-linter`
4. Click **Install** and confirm the permissions dialog

### Manual Install (file copy)

Copy this directory to `~/.config/ferrispad/plugins/javascript-lint/`

## Usage

- **Lint on Save**: Automatically runs ESLint when you save a JS/TS file (enabled by default)
- **Manual Lint**: Press `Ctrl+Shift+J` or use the plugin menu -> "Run Lint"
- Diagnostics appear in the diagnostic panel with clickable rule links

## Configuration

| Option | Description | Default |
|--------|-------------|---------|
| Lint on Save | Automatically lint when saving | `true` |
| Extra ESLint Arguments | Additional CLI arguments passed to ESLint | _(empty)_ |

## ESLint Detection

The plugin searches for ESLint in this order:
1. `./node_modules/.bin/eslint` (project-local)
2. `../node_modules/.bin/eslint` (one level up)
3. `../../node_modules/.bin/eslint` (two levels up)
4. Global `eslint` in PATH

## Version

1.0.0
