-- screens/court_list.lua —— 臣僚（场景化：朝堂长廊 + 朝班名牒 + 立绘）
local U = require("ui")
local A = require("app.assets")
local S = {}

local MAX_ROW = 5
local LX, LY, LW = 24, 96, 470
local RH = 50

local function safe(t) return type(t) == "table" and t or {} end

local function icon_btn(ctx, g, hits, x, y, icon, cmd, arg, disabled, selected)
  U.paper(g, x, y, 54, 54)
  U.rect(g, x, y, 54, 54)
  if selected then U.rect(g, x + 3, y + 3, 48, 48) end
  local key = "ui_" .. icon .. "_24"
  if disabled then
    A.draw(ctx, g, key, x + 15, y + 15, 24, 24)
    U.dashrect(g, x, y, 54, 54)
  else
    A.draw(ctx, g, key, x + 15, y + 15, 24, 24)
    U.rowhit(hits, x, y, 54, 54, cmd, arg)
  end
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local hits = {}
  A.draw(ctx, g, "bg_courtlist", 0, 0, 800, 480, { gray = true })
  U.scene_tabs(ctx, g, V, hits)
  U.scene_date(ctx, g, V, hits)

  local rows = safe(gs.court)
  local sel = tonumber(V.cursor) or 1
  if sel < 1 then sel = 1 end
  if #rows > 0 and sel > #rows then sel = #rows end
  local cur = rows[sel] or {}

  -- 左：朝班名牒
  local first = ((sel - 1) // MAX_ROW) * MAX_ROW + 1
  local last = math.min(first + MAX_ROW - 1, #rows)
  for gi = first, last do
    local i = gi - first + 1
    local c = rows[gi] or {}
    local y = LY + (i - 1) * RH
    A.draw(ctx, g, "ui_scene_strip", LX, y, LW, 42)
    if gi == sel then U.rect(g, LX - 2, y - 2, LW + 4, 46) end
    U.text(g, LX + 16, y + 8, tostring(c.name or "-"), { size = "small", maxw = 96 })
    U.text(g, LX + 116, y + 8, tostring(c.dept or "") .. "部", { size = "small", maxw = 56 })
    U.text(g, LX + 178, y + 8, tostring(c.title or (c.chief and "主官" or "属官")), { size = "small", maxw = 104 })
    U.text(g, LX + 284, y + 8, "忠 " .. tostring(c.loyalty or 0), { size = "small", maxw = 70 })
    U.text(g, LX + 362, y + 8, "才 " .. tostring(c.ability or c.skill or 0), { size = "small", maxw = 70 })
    U.rowhit(hits, LX - 2, y - 2, LW + 4, 46, "select", gi)
  end

  -- 右：立绘 + 名牒
  local art = tostring(cur.art or "m1")
  U.portrait(ctx, g, V, art, 536, 90, 236, 292)
  A.draw(ctx, g, "ui_scene_strip", 512, 392, 280, 46)
  U.text(g, 530, 398, tostring(cur.name or "—"), { size = "medium", maxw = 130 })
  U.text(g, 786, 402,
    tostring(cur.dept or "") .. " · " .. tostring(cur.title or (cur.chief and "主官" or "属官")),
    { size = "small", align = "right", maxw = 130 })

  -- 底部：七枚事件按钮
  local bx = 24
  local function b(icon, cmd, arg, disabled, selected)
    icon_btn(ctx, g, hits, bx, 412, icon, cmd, arg, disabled, selected)
    bx = bx + 60
  end
  b("act_ok", "action", "appoint", #rows == 0)
  b("act_back", "action", "dismiss", #rows == 0)
  b("act_coin", "action", "reward", #rows == 0)
  b("act_sword", "action", "impeach", #rows == 0)
  b("act_book", "ok", "keju")
  b("act_portrait", "action", "person:m:" .. tostring(sel), #rows == 0)
  b("act_roster", "action", "roster:wen")
  return hits
end

return S
