-- Tus carpetas personalizadas. Pisan a las de Material (lua/carpetas_material.lua).
--
-- Formato:  ["nombre"] = { "icono cerrada", "icono abierta", "#color" },
--   - El nombre va en minusculas (se compara sin importar mayusculas).
--   - Tambien vale para ".nombre", "_nombre" y "__nombre__".
--   - Iconos: copialos de https://www.nerdfonts.com/cheat-sheet (busca "folder").
local tienda = { "󰄐", "󰄐", "#ffa726" }

return {
  ["shop"]      = tienda,
  ["shops"]     = tienda,
  ["tienda"]    = tienda,
  ["cart"]      = tienda,
  ["checkout"]  = tienda,
  ["ecommerce"] = tienda,
  ["products"]  = tienda,
  ["productos"] = tienda,
  ["snippets"]  = { "󰚝", "󰮟", "#ffca28" },
}
