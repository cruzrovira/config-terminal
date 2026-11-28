-- This file contains the configuration for the oil.nvim plugin in Neovim.

return {
  {
    -- Plugin: oil.nvim
    -- URL: https://github.com/stevearc/oil.nvim
    -- Description: A Neovim plugin for managing and navigating directories.
    -- Se abre con "-" (ver config/keymaps.lua). Los iconos los da mini.icons (LazyVim).
    "stevearc/oil.nvim",
    lazy = false, -- Necesario para que oil abra los directorios (`nvim .`)
    opts = {
      default_file_explorer = true,
      keymaps = {
        ["g?"] = "actions.show_help",
        ["<CR>"] = "actions.select",
        ["<C-M-s>"] = { "actions.select", opts = { vertical = true }, desc = "Open the entry in a vertical split" },
        ["<C-d>"] = { "actions.select", opts = { horizontal = true }, desc = "Open the entry in a horizontal split" },
        ["<C-t>"] = { "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
        ["<C-p>"] = "actions.preview",
        ["<C-c>"] = "actions.close",
        ["<C-l>"] = "actions.refresh",
        ["-"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["`"] = "actions.cd",
        ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = ":tcd to the current oil directory" },
        ["gs"] = "actions.change_sort",
        ["gx"] = "actions.open_external",
        ["g."] = "actions.toggle_hidden",
        ["g\\"] = "actions.toggle_trash",
      },
      use_default_keymaps = false,
    },
  },
  {
    -- Oil es el explorador por defecto para directorios: el explorer de snacks
    -- (<leader>e) sigue disponible, pero ya no compite por reemplazar netrw.
    "folke/snacks.nvim",
    opts = {
      explorer = { replace_netrw = false },
    },
  },
}
