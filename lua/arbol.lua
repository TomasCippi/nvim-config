-- Explorador de archivos estilo VS Code (nvim-tree) con iconos de carpetas
-- por nombre, como el Material Icon Theme.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local api = require("nvim-tree.api")
local material = require("carpetas_material")
local ok, propias = pcall(require, "carpetas")
if not ok then propias = {} end

-- Un grupo de color por cada color usado
local grupos = {}
local function grupo(color)
  local nombre = "CarpetaColor" .. color:gsub("#", "")
  if not grupos[nombre] then
    vim.api.nvim_set_hl(0, nombre, { fg = color })
    grupos[nombre] = true
  end
  return nombre
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = function() grupos = {} end })

-- Busca la carpeta por nombre; acepta tambien ".src", "_src" y "__src__"
local function buscar(nombre)
  nombre = nombre:lower()
  local candidatos = { nombre, (nombre:gsub("^[._]+", "")), (nombre:gsub("^_+(.-)_+$", "%1")) }
  for _, n in ipairs(candidatos) do
    local d = propias[n] or material[n]
    if d then return d end
  end
end

local Carpetas = api.Decorator:extend()

function Carpetas:new()
  self.enabled = true
  self.highlight_range = "none"
  self.icon_placement = "none"
end

function Carpetas:icon_node(node)
  if node.nodes == nil then return nil end -- solo carpetas
  local d = buscar(node.name)
  if not d then return nil end
  return { str = node.open and d[2] or d[1], hl = { grupo(d[3]) } }
end

require("nvim-tree").setup({
  view = { width = 32 },
  filters = { dotfiles = false, git_ignored = false },
  update_focused_file = { enable = true },
  renderer = {
    root_folder_label = ":t",
    indent_markers = { enable = true },
    highlight_git = "name",
    decorators = { "Git", "Open", "Hidden", "Modified", "Bookmark", "Diagnostics", "Copied", Carpetas, "Cut" },
    icons = {
      git_placement = "right_align",
      glyphs = {
        folder = {
          arrow_closed = "\u{eab6}", arrow_open = "\u{eab4}",
          default = "󰉋", open = "󰝰", empty = "󰉖", empty_open = "󰷏",
          symlink = "󰉒", symlink_open = "󰝰",
        },
        git = {
          unstaged = "M", staged = "A", unmerged = "!", renamed = "R",
          untracked = "U", deleted = "D", ignored = "◌",
        },
      },
    },
  },
})

-- Color de las carpetas comunes (el gris azulado de Material)
local function colores()
  vim.api.nvim_set_hl(0, "NvimTreeFolderIcon", { fg = "#90a4ae" })
  vim.api.nvim_set_hl(0, "NvimTreeFolderName", { link = "Normal" })
  vim.api.nvim_set_hl(0, "NvimTreeOpenedFolderName", { link = "Normal" })
  vim.api.nvim_set_hl(0, "NvimTreeEmptyFolderName", { link = "Normal" })
end
colores()
vim.api.nvim_create_autocmd("ColorScheme", { callback = colores })

-- Tus iconos de archivos de antes (se mantiene el color de cada tipo)
local devicons = require("nvim-web-devicons")
local mios = { html = "󰌝", css = "󰌜", md = "󰋼", cs = "󰙱", cc = "󰙱", c = "󰙱", js = "\u{e781}", svg = "󰜡", png = "󰈟", jpg = "󰈟" }
local override = {}
for ext, icono in pairs(mios) do
  local _, color = devicons.get_icon_color("x." .. ext, ext, { default = true })
  override[ext] = { icon = icono, color = color, name = "Mio" .. ext }
end
devicons.set_icon(override)
