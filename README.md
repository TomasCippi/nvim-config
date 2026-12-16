# 🛠️ Neovim Config

> My personal Neovim configuration for Linux (Fedora, Ubuntu, Debian, Arch, openSUSE...) and Windows — built with vim-plug, coc.nvim and a clean onedark theme.

---

## 📁 Structure

```
~/.config/nvim/
├── init.vim              # Main config (options, sources)
├── pluggins.vim          # Plugin list (vim-plug)
├── pluggins-config.vim   # Plugin configuration
├── nnoremap.vim          # Custom keymaps
├── coc-settings.json     # Autocomplete / LSP settings
├── coc-extensions.txt    # CoC extensions (installed automatically)
├── lua/
│   ├── arbol.lua             # File explorer (nvim-tree) setup
│   ├── carpetas.lua          # Your own folder icons (e.g. shop/)
│   └── carpetas_material.lua # ~960 folder names from Material Icon Theme
├── install.sh            # Installer for Linux
├── install.ps1           # Installer for Windows
└── Snippets/
    ├── html.snippets
    └── python.snippets
```

---

## ⚙️ Installation

One command installs everything: Neovim (0.10+), Node.js, Git, Python + pynvim, SQLite, a Nerd Font, the plugins and the CoC language servers. If you already have a Neovim config it is backed up to `nvim.bak.<date>`.

**🐧 Linux** (Fedora, Ubuntu/Debian, Arch, openSUSE)
```bash
curl -fsSL https://raw.githubusercontent.com/TomasCippi/nvim-config/main/install.sh | bash
```

**🪟 Windows 10/11** (PowerShell, no admin needed)
```powershell
irm https://raw.githubusercontent.com/TomasCippi/nvim-config/main/install.ps1 | iex
```

Or clone the repo anywhere and run the installer from it (the config gets linked, so a `git pull` updates it):
```bash
git clone https://github.com/TomasCippi/nvim-config
cd nvim-config && ./install.sh                          # Linux
powershell -ExecutionPolicy Bypass -File .\install.ps1  # Windows
```

**Zero commands:** if you already have Neovim, Git, curl and Node.js, just clone the repo into `~/.config/nvim` (Linux) or `%LOCALAPPDATA%\nvim` (Windows) and open `nvim`: the first start downloads vim-plug, the plugins and the CoC extensions by itself.

After installing, set **JetBrainsMono Nerd Font** as your terminal font so the icons render. For Rust, install [rustup](https://rustup.rs) and run `rustup component add rust-analyzer` (the installer does it if Rust is already there).

---

## 🔌 Plugins

| Plugin | Purpose |
|--------|---------|
| `coc.nvim` | Autocompletion & LSP |
| `nvim-tree` + `nvim-web-devicons` | VS Code style file explorer, with Material Icon Theme folder icons |
| `lightline.vim` | Status bar |
| `emmet-vim` | HTML/CSS shortcuts |
| `auto-pairs` | Auto close brackets |
| `vim-surround` | Surround text objects |
| `ultisnips` + `vim-snippets` | Custom snippets |
| `nvim-colorizer` | Color preview in editor |
| `vim-live-server` | Live server for HTML |
| `gruvbox` / `onedark` / `nightfox` | Themes (active: onedark) |
| `vim-polyglot` | Syntax for many languages |
| `blink.indent` | Indent guides + highlight of the current block |
| `gitsigns.nvim` | Added / changed / deleted lines from git |
| `vim-dadbod` + `vim-dadbod-ui` | Open `.db` / `.sqlite` files and browse their tables |

---

## 📁 Folder icons

The explorer gives each folder its own icon and color, like VS Code's [Material Icon Theme](https://github.com/material-extensions/vscode-material-icon-theme) (MIT): `src`, `components`, `node_modules`, `.github`, `tests`, `assets`… around 960 names, also as `.name`, `_name` and `__name__`. Open folders change their icon too.

To customize one (like `shop/`), add a line to `lua/carpetas.lua`:

```lua
["shop"] = { "󰄐", "󰄐", "#ffa726" },  -- closed icon, open icon, color
```

Icons come from the [Nerd Fonts cheat sheet](https://www.nerdfonts.com/cheat-sheet).

---

## 🧩 CoC Language Servers

The extensions listed in `coc-extensions.txt` are installed automatically (Rust, Astro, CSS, HTML, Python, TypeScript/JavaScript, JSON, Emmet, snippets, Prettier, TOML, YAML, Shell). Add a line to that file to install another one.

The old command to install the extra servers (Flutter, C/C++, Go, Java, PHP, Tailwind, Vue...) still works:

```vim
:InstallCocAll
```

Files are formatted on save (Prettier for web files, rustfmt for Rust).

---

## ⌨️ Keymaps

| Key | Action |
|-----|--------|
| `Space + s` | Save file |
| `Space + q` | Quit |
| `Space + u` | Undo |
| `Space + a` | Toggle file explorer |
| `Ctrl + B` | Open terminal (vertical split) |
| `Ctrl + ←→↑↓` | Navigate between panes (tmux) |
| `Tab` / `Shift + Tab` | Next / previous autocomplete option |
| `Enter` | Confirm autocomplete |
| `Ctrl + Space` | Show autocomplete |
| `Space + f` | Format file (Prettier / language formatter) |
| `]h` / `[h` | Next / previous git change |
| `Space + hp` | Preview git change |
| `Space + hr` | Undo git change |
| `Space + hb` | Git blame of the line |

---

## ✨ Options

- Line numbers + relative numbers
- Mouse support enabled
- 4-space indentation
- Cursorline highlight
- No line wrap
- Transparent background
- UTF-8 encoding
- Open HTML files in browser with `:OpenInBrowser`

---

<p align="center">Made with ❤️ by <a href="https://github.com/TomasCippi">Tomas Cippitelli</a></p>
