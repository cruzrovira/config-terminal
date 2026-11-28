return {
  -- Plugin: noice.nvim
  -- URL: https://github.com/folke/noice.nvim
  -- Se usa `opts` (no `config`) para fusionarse con la configuración de LazyVim
  -- en lugar de reemplazarla (overrides de LSP/markdown, rutas de mensajes, etc.).
  {
    "folke/noice.nvim",
    opts = {
      cmdline = {
        view = "cmdline", -- Línea de comandos clásica abajo
      },
      presets = {
        bottom_search = true, -- Búsqueda abajo
        command_palette = false, -- Incompatible con cmdline.view = "cmdline"
        lsp_doc_border = true, -- Borde en la documentación LSP
      },
    },
  },

  -- Plugin: nvim-docs-view
  -- URL: https://github.com/amrbashir/nvim-docs-view
  {
    "amrbashir/nvim-docs-view",
    cmd = "DocsViewToggle",
    opts = {
      position = "right",
      width = 60,
    },
  },

  -- Plugin: lualine.nvim
  -- URL: https://github.com/nvim-lualine/lualine.nvim
  -- "kanagawa" no está instalado; se usa el tema del colorscheme activo.
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        theme = "auto", -- toma el tema lualine del colorscheme (catppuccin)
        icons_enabled = true,
      },
    },
  },

  -- Plugin: incline.nvim
  -- URL: https://github.com/b0o/incline.nvim
  -- Description: Nombre del archivo en una ventana flotante (sustituye a bufferline, deshabilitado).
  {
    "b0o/incline.nvim",
    event = "LazyFile",
    opts = {
      window = { margin = { vertical = 0, horizontal = 1 } },
      hide = { cursorline = true },
      render = function(props)
        local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
        if filename == "" then
          filename = "[No Name]"
        end
        -- LazyVim usa mini.icons (y simula nvim-web-devicons), así que se usa directamente.
        local icon, hl = require("mini.icons").get("file", filename)
        if vim.bo[props.buf].modified then
          filename = "[+] " .. filename
        end
        return { { icon, group = hl }, { " " }, { filename } }
      end,
    },
  },

  -- Plugin: mini.animate (lo instala el extra `ui.mini-animate`)
  -- Antes se cargaba mini.nvim completo solo para esto, lo que duplicaba los módulos
  -- mini.* que LazyVim ya instala por separado (mini.ai, mini.pairs, mini.icons...).
  {
    "nvim-mini/mini.animate",
    optional = true,
    opts = {
      resize = { enable = false },
      open = { enable = false },
      close = { enable = false },
      scroll = { enable = false },
    },
  },

  -- Plugin: zen-mode.nvim
  -- URL: https://github.com/folke/zen-mode.nvim
  {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    opts = {
      plugins = {
        gitsigns = true,
        tmux = false, -- Se usa zellij, no tmux
        kitty = { enabled = false, font = "+2" },
        twilight = { enabled = true },
      },
    },
    keys = { { "<leader>z", "<cmd>ZenMode<cr>", desc = "Zen Mode" } },
  },
}
