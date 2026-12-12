return { -- Fuzzy Finder (files, lsp, etc)
  'nvim-telescope/telescope.nvim',
  event = 'VimEnter',
  version = '*',
  -- branch = '0.1.x',
  dependencies = {
    'nvim-lua/plenary.nvim',
    { -- If encountering errors, see telescope-fzf-native README for installation instructions
      'nvim-telescope/telescope-fzf-native.nvim',
      build = 'make',
      cond = function()
        return vim.fn.executable 'make' == 1
      end,
    },
    { 'nvim-telescope/telescope-ui-select.nvim' },

    -- Useful for getting pretty icons, but requires a Nerd Font.
    { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },

    'debugloop/telescope-undo.nvim',
  },
  keys = {
    { -- lazy style key map
      '<leader>u',
      '<cmd>Telescope undo<cr>',
      desc = 'Telescope: undo history',
    },
  },
  config = function()
    -- [[ Configure Telescope ]]
    -- See `:help telescope` and `:help telescope.setup()`
    require('telescope').setup {
      defaults = {
        layout_strategy = 'vertical',
        layout_config = {
          vertical = { width = 0.8, height = 0.9 },
        },
        -- NOTE: this block used to sit at the top level of the setup table,
        -- where telescope ignores it -- insert-mode `<C-u>`/`<C-d>` were still
        -- scrolling the preview instead of being freed up. Keymap overrides
        -- belong under `defaults.mappings`.
        mappings = {
          i = {
            ['<C-u>'] = false,
            ['<C-d>'] = false,
          },
        },
      },
      pickers = {
        buffers = {
          show_all_buffers = true,
          sort_lastused = true,
          previewer = true,
          mappings = {
            i = {
              ['<S-d>'] = 'delete_buffer',
            },
            n = {
              ['d'] = 'delete_buffer',
            },
          },
        },
      },
      extensions = {
        undo = {},
        ['ui-select'] = {},
      },
    }

    -- Enable Telescope extensions if they are installed
    pcall(require('telescope').load_extension, 'fzf')
    pcall(require('telescope').load_extension, 'ui-select')
    -- harpoon2 ships no telescope extension (that was harpoon v1), so this
    -- was a silent no-op.
    -- pcall(require('telescope').load_extension, 'harpoon')
    pcall(require('telescope').load_extension, 'undo')

    -- See `:help telescope.builtin`
    local function nmap(key, func, opts_tab)
      vim.keymap.set('n', key, func, opts_tab)
    end
    local builtin = require 'telescope.builtin'
    nmap('<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
    nmap('<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
    nmap('<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
    nmap('<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
    nmap('<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
    nmap('<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
    nmap('<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
    nmap('<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
    nmap(
      '<leader>s.',
      builtin.oldfiles,
      { desc = '[S]earch Recent Files ("." for repeat)' }
    )
    nmap('<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

    -- Slightly advanced example of overriding default behavior and theme
    nmap('<leader>/', function()
      -- You can pass additional configuration to Telescope to change the theme, layout, etc.
      builtin.current_buffer_fuzzy_find(
        require('telescope.themes').get_dropdown { winblend = 10, previewer = false }
      )
    end, { desc = '[/] Fuzzily search in current buffer' })

    -- It's also possible to pass additional configuration options.
    --  See `:help telescope.builtin.live_grep()` for information about particular keys
    nmap('<leader>s/', function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end, { desc = '[S]earch [/] in Open Files' })

    -- Shortcut for searching your Neovim configuration files
    nmap('<leader>sn', function()
      builtin.find_files { cwd = vim.fn.stdpath 'config' }
    end, { desc = '[S]earch [N]eovim files' })
  end,
}
