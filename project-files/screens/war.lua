-- screens/war.lua —— 军国：边患、胜算、征伐/和亲/戍边
-- 数据形状（gs）：war_targets = { { name, enemy, relation, chance, note }, … }
local U = require("ui")
local S = {}

local HINT = "▲▼ 选边患　OK 查看　左右 页签"
local NAMES = { "北狄", "南蛮", "西羌" }
local PER = 3
local SY, RY, RH = 130, 154, 30

local function targets_of(gs)
  local t = gs.war_targets or gs.war or gs.targets
  if type(t) == "table" and #t > 0 then return t end
  local out = {}
  for i = 1, #NAMES do out[i] = { name = NAMES[i] } end
  return out
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local hits = U.page(ctx, g, V, { tab = "war", hint = HINT, right = "军国" })
  local x, w = 256, 524
  local rows = targets_of(gs)
  local n = #rows
  local sel = tonumber(V.cursor) or tonumber(V.index) or 1
  if sel < 1 then sel = 1 end
  if n > 0 and sel > n then sel = n end

  U.scene(ctx, g, V, "s_war", x, 78, w, 58)
  U.section(g, x, SY, w, "边患")

  for i = 1, math.min(PER, math.max(n, 1)) do
    local t = rows[i] or {}
    local ry = RY + (i - 1) * RH
    local is_sel = (i == sel)
    local chance = tonumber(t.chance)
    U.row(g, x, ry, w, 28, {
      { s = tostring(t.name or NAMES[i] or "-"), w = 96 },
      { s = "敌众 " .. tostring(t.enemy or "-"), w = 96 },
      { s = chance and (tostring(chance) .. "%") or "未探", w = 52 },
      { s = tostring(t.relation or "-"), w = 60, align = "right" },
    }, { selected = is_sel })
    U.rowhit(hits, x, ry, w, 28, "select", i)
  end

  -- 详情
  local t = rows[sel] or {}
  local by, bh = 250, 90
  U.rect(g, x, by, w, bh)
  U.text(g, x + 12, by + 26, tostring(t.name or "-") .. "　" ..
    tostring(t.relation or ""), { size = "medium", valign = "middle", maxw = 300 })
  U.text(g, x + w - 12, by + 26,
    t.chance and ("胜算 " .. tostring(t.chance) .. "%") or "胜算未探",
    { size = "small", align = "right", valign = "middle" })
  U.hline(g, x + 8, by + 36, w - 16)
  local note = tostring(t.note or t.desc or "")
  if note == "" then note = "边关消息未至，敌情不明。可先遣使探之。" end
  U.body(g, x + 12, by + 38, w - 24, 16, note, { size = "small" })

  local st, res = gs.stats or {}, gs.res or {}
  U.text(g, x + 12, by + 62,
    "兵" .. tostring(res.troops or 0) .. " 粮" .. tostring(res.grain or 0) ..
    " 银" .. tostring(res.gold or 0) .. " 民" .. tostring(st.min or 0) ..
    " 军" .. tostring(st.jun or 0) .. " 健" .. tostring(gs.health or 0),
    { size = "small", maxw = w - 24 })

  local gap = 8
  local bw = math.floor((w - gap * 3) / 4)
  local btns = {
    { label = "征伐", icon = "act_sword", arg = "war" },
    { label = "和亲", icon = "act_coin", arg = "peace" },
    { label = "戍边", icon = "act_castle", arg = "fortify" },
    { label = "造兵", icon = "act_levy", arg = "levy" },
  }
  for i = 1, #btns do
    local bx = x + (i - 1) * (bw + gap)
    U.bicon(ctx, g, bx, 360, bw, 34, btns[i].icon, btns[i].label, {})
    U.rowhit(hits, bx, 360, bw, 34, "ok", btns[i].arg)
  end
  return hits
end

return S
