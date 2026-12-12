# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal Neovim configuration (lives at `~/.config/nvim`), originally forked from
kickstart.nvim and since restructured into multiple files. There is no build system, no
test suite, and no package.json — the "product" is the Lua config that Neovim loads.

Targets Neovim **0.12+** (0.11 at the absolute minimum): the config uses `vim.lsp.config`
/ `vim.lsp.enable`, `vim.diagnostic.jump`, `vim.hl`, and the `main`-branch rewrite of
nvim-treesitter, none of which exist on older versions.

## Commands

```sh
# Format all Lua (mandatory before finishing edits — see Style below).
# The stylua on PATH may be a rokit shim that fails; use the Mason-installed binary:
~/.local/share/nvim/mason/bin/stylua .
~/.local/share/nvim/mason/bin/stylua --check .      # verify only

# Smoke-test that the config loads without errors (prints nothing on success):
nvim --headless "+lua vim.cmd('quitall')"

# Sync plugins headlessly after editing a plugin spec:
nvim --headless "+Lazy! sync" +qa

# Force-load every plugin to catch errors in lazily-loaded `config` functions
# (they are invisible to the plain smoke test above):
nvim --headless -c 'lua vim.defer_fn(function()
  for _, p in pairs(require("lazy.core.config").plugins) do
    if not p._.loaded then require("lazy.core.loader").load(p, { cmd = "smoke" }) end
  end
  vim.cmd("qa!")
end, 3000)'
```

Inside Neovim: `:Lazy` (plugin manager), `:Mason` (LSP/tool installer),
`:checkhealth` (`:checkhealth config` runs `lua/config/health.lua`; a top-level
`lua/health.lua` is not discovered by Neovim),
`:ConformInfo` (which formatters apply to the current buffer), `:TSUpdate` (parsers).

`lazy-lock.json` is listed in `.gitignore` and is untracked — never add it to a commit.
`lua/custom/**` and `.tokensave` are gitignored too.

## Architecture

`init.lua` sets the leader keys first (they must be set before any plugin spec is
evaluated), then requires four core modules in order, then bootstraps lazy.nvim:

| module | holds |
| --- | --- |
| `lua/options.lua` | editor options only, nothing else |
| `lua/platform.lua` | OS / GUI / Godot detection that must run before plugins |
| `lua/keybinds.lua` | leader-independent core maps |
| `lua/autocmds.lua` | `vim.filetype.add` + editor-wide autocommands |

**Adding a plugin means creating a file in `lua/plugins/`.** `lazy.setup('plugins')`
imports every module in that directory automatically; there is no central registry to
update. `lua/plugins/init.lua` deliberately returns `{}` — it is the directory's index
comment, not a spec list. Each other file returns a single LazySpec or a list of them.

Plugins are disabled in place with `enabled = false` rather than deleted
(`nvim-cmp.lua`, `lint.lua`, `rustaceanvim` and `love2d` in `lang.lua`, the obsidian spec
in `obsidian.lua`). Superseded config is commented out next to its replacement rather
than removed. Don't "clean up" either — that history is the point.

### Two lazy.nvim footguns this config has been bitten by

1. `config` is called as `config(plugin, opts)`. Writing `config = function(opts)` binds
   the **plugin spec** to `opts`, so `require('x').setup(opts)` silently configures the
   plugin with garbage and it falls back to defaults. Use `opts = {...}` (preferred) or
   `config = function(_, opts)`.
2. Keys that only exist inside a `config` function force the plugin to load at startup.
   Declaring them in the spec's `keys` table defers loading until first press.

### LSP (`lua/plugins/lsp-config.lua`)

This is the densest file; read it before touching anything LSP-related.

- **Shared capabilities go through `vim.lsp.config('*', ...)`**, not a hand-built
  `capabilities` table threaded into each server. The only thing declared there is the
  folding-range capability nvim-ufo needs; blink.cmp registers its completion
  capabilities the same way from its own `plugin/` file and the two merge.
- **mason-lspconfig is v2**: `handlers` and `automatic_installation` no longer exist.
  `automatic_enable` is what hands Mason-installed servers to `vim.lsp.enable()`, with
  `exclude = { 'stylua', 'jdtls', 'luau_lsp' }`: stylua so the *formatter* binary doesn't
  get attached as a redundant Lua LSP client, jdtls and luau_lsp because nvim-jdtls and
  luau-lsp.nvim start their own clients.
- The local `servers` table is for **per-server overrides only**, and doubles as
  mason-tool-installer's `ensure_installed` list.
- Keymaps (`gd`, `gr`, `gI`, `K`, `<leader>rn`, `<leader>ca`, `<leader>th`, …), document
  highlighting, and the inlay-hint toggle attach inside one `LspAttach` autocmd, gated on
  `client:supports_method(...)`. Goto-* maps route through `telescope.builtin`.
- Inlay hints use the built-in `vim.lsp.inlay_hint` only (no plugin): off by default,
  `<leader>th` / `:InlayHintsToggle|Enable|Disable` act on the current buffer.
- Neovim's default `grn`/`gra`/`grr`/`gri`/`grt`/`grx` normal-mode maps are deleted in
  `lua/keybinds.lua` so the custom `gr` (references) fires without a `timeoutlen` wait.
- `gdscript`, `hyprls` and `fish_lsp` are enabled by name from the configs nvim-lspconfig
  ships (guarded by `vim.fn.executable`), rather than hand-rolled `vim.lsp.start` calls in
  BufEnter autocmds. `clangd`'s args stay OS-dependent behind a `jit.os` check.

### Treesitter (`lua/plugins/treesitter.lua`)

Uses the **`main` branch rewrite**, which is a different plugin from `master`:
`setup{}` accepts only `install_dir`; highlighting/indent/folding are enabled by Neovim
via a `FileType` autocmd (`vim.treesitter.start()`, `indentexpr`); parsers install to
`stdpath('data')/site`; it cannot be lazy-loaded; it needs the `tree-sitter` CLI ≥ 0.26.1
on `$PATH`. Textobjects moved to hand-written keymaps calling
`nvim-treesitter-textobjects.{select,move,swap}`. The whole `master` spec is preserved
commented at the bottom of the file — if you restore it, you **must** also pin
`branch = 'master'`, since the repo's default branch is now the rewrite.

**Folding is owned by nvim-ufo**, so treesitter deliberately does not set a `foldexpr`.

### Formatting (`lua/plugins/conform.lua`)

Format-on-save with `lsp_format = 'fallback'`, except `c`/`cpp` (`'never'`) and when
`vim.g.disable_autoformat` / `vim.b[bufnr].disable_autoformat` is set — toggled by the
`:FormatDisable`/`:FormatDisable!`/`:FormatEnable` commands defined in that file.

Two conform semantics worth remembering: a plain list runs **every** formatter in it in
sequence (use `stop_after_first = true` for "first one installed"), and formatter names
are conform's own (`cmake_format`, not `cmake-format`; there is no `lua_ls` or
`spellcheck` formatter). The `['*']` codespell entry is gated on the binary existing,
because a missing formatter there makes *every* buffer error on save. That check must be a
function (evaluated at format time): as a plain value it runs at spec-import time, before
Mason has put its `bin/` on `$PATH`, and is always false. It is limited to prose filetypes
because `--write-changes` rewrites single-candidate "typos" in code (e.g. `[T]ypes`).

## Style

Lua in this repo is formatted by stylua with a non-default `.stylua.toml`:
90-column width, 2-space indent, single quotes, and **`call_parentheses = "None"`** —
single-argument string/table calls are written without parens, e.g. `require 'options'`,
`vim.lsp.enable 'gdscript'`, `require('mini.ai').setup { n_lines = 500 }`.
Match that idiom when writing new code, and run stylua before finishing.

Plugin spec files are annotated with `---@module 'lazy'` / `---@type LazySpec` (and
`---@type vim.lsp.Config` / `trouble.Config` / `blink.cmp.Config` where applicable) so
lua_ls type-checks them. Add them to files you create.
