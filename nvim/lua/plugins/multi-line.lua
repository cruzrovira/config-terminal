-- Múltiples cursores.
-- vim-multiple-cursors está archivado y no es compatible con Neovim moderno;
-- vim-visual-multi es su sucesor recomendado (mismos atajos básicos: <C-n> sobre una palabra).

return {
  {
    -- Plugin: vim-visual-multi
    -- URL: https://github.com/mg979/vim-visual-multi
    "mg979/vim-visual-multi",
    branch = "master",
    event = "LazyFile",
    init = function()
      -- Evita que su mapeo por defecto <C-Up>/<C-Down> pise los de mover línea (config/keymaps.lua)
      vim.g.VM_maps = {
        ["Add Cursor Up"] = "<M-Up>",
        ["Add Cursor Down"] = "<M-Down>",
      }
    end,
  },
}
