---@module 'lazy'
---@type LazySpec
return {
  'christoomey/vim-tmux-navigator',
  cmd = {
    'TmuxNavigateLeft',
    'TmuxNavigateDown',
    'TmuxNavigateUp',
    'TmuxNavigateRight',
    'TmuxNavigatePrevious',
  },
  -- NOTE: these used to be `<cmd><C-U>TmuxNavigateLeft<cr>`. `<C-U>` only
  -- makes sense after `:` (it clears a count from the command line); inside
  -- `<Cmd>` it is sent literally and the command fails with
  -- `E492: Not an editor command: ^UTmuxNavigateLeft`. It only worked because
  -- the plugin's own `:<C-U>...` mappings replaced these on first load.
  keys = {
    { '<c-h>', '<cmd>TmuxNavigateLeft<cr>', desc = 'Navigate left (tmux-aware)' },
    { '<c-j>', '<cmd>TmuxNavigateDown<cr>', desc = 'Navigate down (tmux-aware)' },
    { '<c-k>', '<cmd>TmuxNavigateUp<cr>', desc = 'Navigate up (tmux-aware)' },
    { '<c-l>', '<cmd>TmuxNavigateRight<cr>', desc = 'Navigate right (tmux-aware)' },
    {
      '<c-\\>',
      '<cmd>TmuxNavigatePrevious<cr>',
      desc = 'Navigate to previous pane (tmux-aware)',
    },
    -- { '<c-h>', '<cmd><C-U>TmuxNavigateLeft<cr>' },
    -- { '<c-j>', '<cmd><C-U>TmuxNavigateDown<cr>' },
    -- { '<c-k>', '<cmd><C-U>TmuxNavigateUp<cr>' },
    -- { '<c-l>', '<cmd><C-U>TmuxNavigateRight<cr>' },
    -- { '<c-\\>', '<cmd><C-U>TmuxNavigatePrevious<cr>' },
  },
  init = function()
    -- Leave the keys to the spec above, so the working `<Cmd>` form is what
    -- stays mapped after the plugin loads.
    vim.g.tmux_navigator_no_mappings = 1
  end,
}
