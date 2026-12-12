---@module 'lazy'
---@type LazySpec
return {
  {
    -- NOTE: `epwalsh/obsidian.nvim` was archived by its author; development
    -- continues at `obsidian-nvim/obsidian.nvim`. Still disabled here, but
    -- pointed at the maintained fork so enabling it doesn't pull dead code.
    'obsidian-nvim/obsidian.nvim',
    -- 'epwalsh/obsidian.nvim',
    enabled = false,
    version = '*',
    lazy = true,
    ft = 'markdown',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    opts = {
      workspaces = {
        {
          name = 'Absolute',
          path = '~/Documents/Obsidian/Absolute',
        },
      },
    },
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    enabled = true,
    ft = { 'markdown' },
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.nvim' }, -- if you use the mini.nvim suite
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {},
  },
  {
    'iamcco/markdown-preview.nvim',
    -- NOTE: unmaintained upstream since 2023, but still works on 0.12.
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    -- The plugin's own installer downloads the prebuilt preview server into
    -- `app/bin`. The previous `cd app && yarn install` needs `yarn`, which is
    -- not installed here, so the build had never succeeded and
    -- `:MarkdownPreview` had no server to start. (The README's
    -- `vim.fn['mkdp#util#install']()` form fails under lazy.nvim with E117:
    -- the plugin is not on 'runtimepath' yet when `build` runs.)
    build = jit.os == 'Windows' and 'cd app && install.cmd' or 'cd app && ./install.sh',
    -- build = 'cd app && yarn install',
    init = function()
      vim.g.mkdp_filetypes = { 'markdown' }
    end,
    ft = { 'markdown' },
  },
}
