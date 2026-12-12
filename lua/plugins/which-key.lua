-- Shows pending keybinds in a popup.
--
-- This is also the index of the leader prefixes this config uses -- add a group
-- here whenever a new `<leader>x` namespace is introduced, otherwise the popup
-- shows a bare key with no label.
---@module 'lazy'
---@type LazySpec
return {
  'folke/which-key.nvim',
  event = 'VeryLazy', -- was 'VimEnter'; nothing needs it before the UI settles
  opts = {},
  config = function(_, opts)
    local wk = require 'which-key'
    wk.setup(opts)

    -- document existing key chains
    -- NOTE: the `{ '<leader>x_', hidden = true }` entries that used to follow
    -- every group were a which-key v2 idiom (registering `_` as a placeholder
    -- child); v3's `wk.add` needs only the group itself.
    wk.add {
      { '<leader>c', group = '[C]ode' },
      { '<leader>d', group = '[D]ocument' },
      -- conform.nvim: <leader>ff format, <leader>fd/fb/fe disable/enable
      { '<leader>f', group = '[F]ormat' },
      { '<leader>g', group = '[G]it' },
      { '<leader>h', group = 'Git [H]unk' },
      -- nvim-jdtls: buffer-local, only bound in Java buffers
      { '<leader>j', group = '[J]ava (jdtls)' },
      -- luau-lsp.nvim: buffer-local, only bound in Luau buffers
      { '<leader>l', group = '[L]uau (Roblox)' },
      -- cmake-tools.nvim: buffer-local, only bound in c/cpp/cmake buffers
      { '<leader>m', group = 'C[M]ake' },
      { '<leader>r', group = '[R]ename' },
      { '<leader>s', group = '[S]earch' },
      -- toggles (blame, deleted, inlay hints) plus tsc.nvim's <leader>te/to/tc
      { '<leader>t', group = '[T]oggle / [T]ypecheck' },
      { '<leader>w', group = '[W]orkspace' },
      -- trouble.nvim
      { '<leader>x', group = 'Trouble (diagnostics)' },
    }

    -- Visual-mode label for gitsigns' visual <leader>hs / <leader>hr.
    wk.add {
      { '<leader>h', group = 'Git [H]unk', mode = 'v' },
    }
    -- wk.add({
    --   { '<leader>', group = 'VISUAL <leader>', mode = 'v' },
    --   { '<leader>h', desc = 'Git [H]unk', mode = 'v' },
    -- }, { mode = 'v' })
  end,
}
