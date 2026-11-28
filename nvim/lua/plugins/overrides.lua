-- This file contains the configuration overrides for specific Neovim plugins.
-- Notas:
--   * El outline de símbolos ahora lo da el extra `editor.outline` (outline.nvim, <leader>cs),
--     que sustituye a symbols-outline.nvim (archivado y en conflicto con <leader>cs de trouble).
--   * trouble.nvim v3 ya no admite `use_diagnostic_signs`, por eso se eliminó.

return {
  {
    -- Plugin: nvim-lspconfig
    -- URL: https://github.com/neovim/nvim-lspconfig
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false }, -- Disable inlay hints
    },
  },
}
