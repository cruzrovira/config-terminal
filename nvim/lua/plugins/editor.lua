-- This file contains the configuration for various Neovim plugins related to the editor.

-- Convierte HSL (h: 0-360, s/l: 0-100) a "#rrggbb".
local function hsl_to_hex(h, s, l)
  s, l = s / 100, l / 100
  local function f(n)
    local k = (n + h / 30) % 12
    local a = s * math.min(l, 1 - l)
    local c = l - a * math.max(-1, math.min(k - 3, 9 - k, 1))
    return math.floor(c * 255 + 0.5)
  end
  return string.format("#%02x%02x%02x", f(0), f(8), f(4))
end

return {
  {
    -- Plugin: goto-preview
    -- URL: https://github.com/rmagatti/goto-preview
    -- Description: Provides preview functionality for definitions, declarations, implementations, type definitions, and references.
    "rmagatti/goto-preview",
    event = "LspAttach",
    opts = {},
    keys = {
      { "gpd", function() require("goto-preview").goto_preview_definition() end, desc = "goto preview definition" },
      { "gpD", function() require("goto-preview").goto_preview_declaration() end, desc = "goto preview declaration" },
      { "gpi", function() require("goto-preview").goto_preview_implementation() end, desc = "goto preview implementation" },
      { "gpy", function() require("goto-preview").goto_preview_type_definition() end, desc = "goto preview type definition" },
      { "gpr", function() require("goto-preview").goto_preview_references() end, desc = "goto preview references" },
      { "gP", function() require("goto-preview").close_all_win() end, desc = "close all preview windows" },
    },
  },
  {
    -- Plugin: mini.hipatterns (ya incluido por LazyVim; aquí solo se añade el resaltado de colores HSL)
    -- URL: https://github.com/nvim-mini/mini.hipatterns
    "nvim-mini/mini.hipatterns",
    event = "LazyFile",
    opts = function(_, opts)
      opts.highlighters = opts.highlighters or {}
      opts.highlighters.hsl_color = {
        pattern = "hsl%(%d+,? ?%d+%%?,? ?%d+%%?%)",
        group = function(_, match)
          local h, s, l = match:match("hsl%((%d+),? ?(%d+)%%?,? ?(%d+)%%?%)")
          h, s, l = tonumber(h), tonumber(s), tonumber(l)
          if not (h and s and l) then
            return nil
          end
          return require("mini.hipatterns").compute_hex_color_group(hsl_to_hex(h, s, l), "bg")
        end,
      }
      return opts
    end,
  },
}
