return {
  {
    -- Las opciones (transparencia, integraciones) van en catppuccin, no en LazyVim.
    -- LazyVim ya trae su propio spec de catppuccin con las integraciones
    -- de sus plugins (blink, snacks, noice, mini, etc.); aquí solo se extienden.
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "macchiato",
      transparent_background = true,
      integrations = {
        gitsigns = true,
        treesitter = true,
        mini = { enabled = true, indentscope_color = "" },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin",
    },
  },
}
