-- 开科取士：三名新科进士，点人看小传，任命入朝
local U = require("ui")
local G = require("lib.game")

local S = {}
local HINT = "上下 选人　OK 任命　　左右 页签"

local function cells(row)
  return {
    { s = tostring(row.name or "-"), w = 92 },
    { s = "才" .. tostring(row.skill or 0), w = 56 },
    { s = "智" .. tostring(row.wisdom or 0), w = 56 },
    { s = "忠" .. tostring(row.loyalty or 0), w = 56 },
    { s = tostring(row.dept or "") .. "部", w = 56 },
    { s = tostring(row.origin or ""), w = 150, align = "right" },
  }
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local rows = (gs.flags and gs.flags.keju_candidates) or {}
  local hits = U.page(ctx, g, V, { tab = "court_list", hint = HINT })
  local x, w = 256, 524

  U.section(g, x, 74, w - 140, "新科进士")
  U.text(g, x + w, 78, "共 " .. tostring(#rows) .. " 人", { size = "small", align = "right" })

  if #rows == 0 then
    U.empty(g, x, 108, w, 120, "本科无人，来年再试。")
  else
    for i = 1, #rows do
      local ry = 104 + (i - 1) * 34
      U.row(g, x, ry, w, 32, cells(rows[i]), { selected = (i == (V.cursor or 1)) })
      U.rowhit(hits, x, ry, w, 32, "select", i)
    end
  end

  local row = rows[V.cursor or 1] or {}
  local by, bh = 214, 116
  U.rect(g, x, by, w, bh)
  U.text(g, x + 12, by + 24, tostring(row.name or "-"),
    { size = "medium", valign = "middle", maxw = 240 })
  U.text(g, x + w - 12, by + 24,
    tostring(row.dept or "") .. "部 · " .. tostring(row.office or "待授"),
    { size = "small", align = "right", valign = "middle" })
  U.hline(g, x + 8, by + 36, w - 16)
  U.body(g, x + 12, by + 44, w - 24, 66, tostring(row.bio or "名册未录小传。"),
    { size = "small", overflow = "ellipsis" })

  local cap = G.court_count and G.court_count(gs) or #(gs.court or {})
  local cmax = G.court_max and G.court_max() or 12
  U.text(g, x, 364, "朝列 " .. tostring(cap) .. " / " .. tostring(cmax) .. " 员。选中一人授官。",
    { size = "small" })

  U.bicon(ctx, g, x, 392, 120, 30, "act_ok", "任命", { disabled = (row.name == nil) })
  if row.name ~= nil then U.rowhit(hits, x, 392, 120, 30, "action", "keju:appoint") end
  U.bicon(ctx, g, x + 132, 392, 92, 30, "act_back", "返回", {})
  U.rowhit(hits, x + 132, 392, 92, 30, "action", "keju:back")

  return hits
end

return S
