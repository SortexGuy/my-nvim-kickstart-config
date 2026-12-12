-- `:checkhealth config`
--
-- NOTE: this used to live at `lua/health.lua`. `:checkhealth` only discovers
-- `lua/<name>/health.lua` (or `lua/<name>/health/init.lua`), so a top-level
-- `lua/health.lua` was never run. It also still carried kickstart's 0.9.4
-- version floor, while this config needs `vim.lsp.config` / `vim.lsp.enable`
-- (0.11+) and targets 0.12.

local check_version = function()
  local verstr = tostring(vim.version())

  if vim.version.cmp(vim.version(), { 0, 11, 0 }) < 0 then
    vim.health.error(
      string.format(
        "Neovim out of date: '%s'. This config needs 0.11+ (0.12 recommended)",
        verstr
      )
    )
  elseif vim.version.cmp(vim.version(), { 0, 12, 0 }) < 0 then
    vim.health.warn(
      string.format(
        "Neovim version is '%s'. Works, but this config targets 0.12+",
        verstr
      )
    )
  else
    vim.health.ok(string.format("Neovim version is: '%s'", verstr))
  end
end

---@param exe string
---@param why string
---@param required boolean
local function check_exe(exe, why, required)
  if vim.fn.executable(exe) == 1 then
    vim.health.ok(string.format("Found executable: '%s'", exe))
  elseif required then
    vim.health.error(string.format("Could not find executable: '%s' (%s)", exe, why))
  else
    vim.health.warn(string.format("Could not find executable: '%s' (%s)", exe, why))
  end
end

local check_external_reqs = function()
  check_exe('git', 'lazy.nvim, gitsigns, fugitive', true)
  check_exe('make', 'telescope-fzf-native and LuaSnip builds', false)
  check_exe('unzip', 'Mason package installs', false)
  check_exe('rg', 'telescope live_grep / grep_string', false)
  check_exe('fd', 'faster telescope find_files; luau-lsp file discovery', false)
  check_exe('cc', 'compiling treesitter parsers', true)
  check_exe('node', 'JS/TS language servers, js-debug-adapter, prettier', false)
  check_exe('python3', "Mason's pip-based tools (codespell, sqlfmt, cmakelang)", false)

  -- The `main` branch of nvim-treesitter builds parsers with the CLI.
  if vim.fn.executable 'tree-sitter' == 0 then
    vim.health.error "Could not find executable: 'tree-sitter' (nvim-treesitter `main` needs it)"
  else
    local out = vim.fn.system { 'tree-sitter', '--version' }
    local version = vim.version.parse(out)
    if version and vim.version.cmp(version, { 0, 26, 1 }) >= 0 then
      vim.health.ok(string.format("Found 'tree-sitter' %s", tostring(version)))
    else
      vim.health.error(
        string.format("'tree-sitter' %s is too old; nvim-treesitter needs >= 0.26.1", out)
      )
    end
  end
end

return {
  check = function()
    vim.health.start 'nvim config'

    vim.health.info [[NOTE: Not every warning is a 'must-fix' in `:checkhealth`

  Fix only warnings for plugins and languages you intend to use.
    Mason will give warnings for languages that are not installed.
    You do not need to install, unless you want to use those languages!]]

    vim.health.info('System Information: ' .. vim.inspect(vim.uv.os_uname()))

    check_version()
    check_external_reqs()
  end,
}
