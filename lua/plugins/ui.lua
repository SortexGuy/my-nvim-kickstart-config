-- Visual aids that decorate the buffer: indent guides, inline colours and
-- highlighted TODO comments.
---@module 'lazy'
---@type LazySpec
return {
  {
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = {
      indent = { char = '┊' },
      scope = { enabled = true },
    },
  },

  {
    'folke/todo-comments.nvim',
    -- Was `VimEnter`, which loads it even for an empty session; keyed off a
    -- real buffer instead.
    event = { 'BufReadPost', 'BufNewFile' },
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },

  {
    -- Renders `#rrggbb`, `blue`, etc. with their actual colour.
    -- Maintenance moved from NvChad to catgoose; GitHub redirects the old path.
    'catgoose/nvim-colorizer.lua',
    -- 'NvChad/nvim-colorizer.lua',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = {
      filetypes = { '*' },
      user_default_options = {
        RGB = true, -- #RGB hex codes
        RRGGBB = true, -- #RRGGBB hex codes
        names = true, -- "Name" codes like Blue or blue
        RRGGBBAA = false, -- #RRGGBBAA hex codes
        AARRGGBB = false, -- 0xAARRGGBB hex codes
        rgb_fn = false, -- CSS rgb() and rgba() functions
        hsl_fn = false, -- CSS hsl() and hsla() functions
        css = false, -- Enable all CSS features: rgb_fn, hsl_fn, names, RGB, RRGGBB
        css_fn = false, -- Enable all CSS *functions*: rgb_fn, hsl_fn
        -- Available modes for `mode`: foreground, background,  virtualtext
        mode = 'background', -- Set the display mode.
        -- Available methods are false / true / "normal" / "lsp" / "both"
        -- True is same as normal
        tailwind = false, -- Enable tailwind colors
        -- parsers can contain values used in |user_default_options|
        sass = { enable = false, parsers = { 'css' } }, -- Enable sass colors
        virtualtext = '■',
        -- update color values even if buffer is not focused
        -- example use: cmp_menu, cmp_docs
        always_update = false,
      },
      -- all the sub-options of filetypes apply to buftypes
      buftypes = {},
    },
    -- The explicit `config` wrapper below is equivalent to letting lazy.nvim
    -- call `require('colorizer').setup(opts)` for us, which is what `opts` now
    -- does -- `main` is inferred from the repo name.
    -- config = function()
    --   require('colorizer').setup { ... }
    -- end,
    main = 'colorizer',
  },
}
