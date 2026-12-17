-- Managed by Home Manager (nix-config: home/khiemnd/development/neovim.nix).
-- YAML/Helm syntax colours in the style of VS Code's One Dark Pro, layered on
-- top of whatever colorscheme is active (only the yaml/helm captures change).

local c = {
  red = "#e06c75", -- keys
  green = "#98c379", -- string values
  orange = "#d19a66", -- numbers, booleans, null
  purple = "#c678dd", -- tags (!Ref ...)
  cyan = "#56b6c2", -- anchors / aliases
  fg = "#abb2bf", -- punctuation
  comment = "#7f848e",
}

local function apply()
  local set = vim.api.nvim_set_hl
  for _, lang in ipairs({ "yaml", "helm" }) do
    set(0, "@property." .. lang, { fg = c.red })
    set(0, "@string." .. lang, { fg = c.green })
    set(0, "@boolean." .. lang, { fg = c.orange })
    set(0, "@number." .. lang, { fg = c.orange })
    set(0, "@constant.builtin." .. lang, { fg = c.orange }) -- null / ~
    set(0, "@punctuation.delimiter." .. lang, { fg = c.fg }) -- `:` `,`
    set(0, "@punctuation.special." .. lang, { fg = c.fg }) -- `-`, `---`
    set(0, "@punctuation.bracket." .. lang, { fg = c.fg })
    set(0, "@label." .. lang, { fg = c.cyan }) -- &anchors / *aliases
    set(0, "@type." .. lang, { fg = c.purple }) -- !tags
    set(0, "@comment." .. lang, { fg = c.comment, italic = true })
  end
end

-- LazyVim applies the colorscheme from inside another autocmd, and Neovim does
-- not fire nested autocmds, so ColorScheme alone misses the startup theme.
-- Spec files are also evaluated before any theme loads, so never apply here.
local group = vim.api.nvim_create_augroup("yaml_highlight", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = apply })
vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", callback = apply })
vim.api.nvim_create_autocmd("FileType", { group = group, pattern = { "yaml", "helm" }, callback = apply })

return {}
