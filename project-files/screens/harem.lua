-- screens/harem.lua —— 后宫（场景化：六宫庭院 + 名牒 + 立绘）
local U = require("ui")
local A = require("app.assets")
local S = {}

local MAX_ROW = 5
local LX, LY, LW, LH = 424, 96, 356, 46   -- 名牒列表
local RH = 50

local function safe(t) return type(t) == "table" and t or {} end

local function icon_btn(ctx, g, hits, x, y, icon, cmd, arg, disabled, selected)
  U.paper(g, x, y, 56, 56)
  U.rect(g, x, y, 56, 56)
  if selected then U.rect(g, x + 3, y + 3, 50, 50) end
  local key = "ui_" .. icon .. "_24"
  if disabled then
    A.draw(ctx, g, key, x + 16, y + 16, 24, 24)
    U.dashrect(g, x, y, 56, 56)
  else
    A.draw(ctx, g, key, x + 16, y + 16, 24, 24)
    U.rowhit(hits, x, y, 56, 56, cmd, arg)
  end
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local hits = {}
  A.draw(ctx, g, "bg_harem", 0, 0, 800, 480, { gray = true })
  U.scene_tabs(ctx, g, V, hits)
  U.scene_date(ctx, g, V, hits)

  local picking = (V.sub == "pick")
  local rows = picking and safe(V.candidates or gs.candidates) or safe(gs.harem)
  local sel = tonumber(V.cursor) or 1
  if sel < 1 then sel = 1 end
  if #rows > 0 and sel > #rows then sel = #rows end
  local cur = rows[sel] or {}

  -- 左：选中人物立绘，站在庭院里
  local art = tostring(cur.art or (picking and "c1" or "c1"))
  U.portrait(ctx, g, V, art, 40, 96, 250, 300)

  -- 左下：人物名牒
  A.draw(ctx, g, "ui_scene_strip", 26, 404, 300, 46)
  U.text(g, 46, 412, tostring(cur.name or "—"), { size = "medium", maxw = 150 })
  U.text(g, 300, 416,
    tostring(picking and "秀女" or cur.title or (cur.wife and "皇后") or "妃嫔"),
    { size = "small", align = "right", maxw = 110 })

  -- 右：名牒列表
  local first = ((sel - 1) // MAX_ROW) * MAX_ROW + 1
  local last = math.min(first + MAX_ROW - 1, #rows)
  for gi = first, last do
    local i = gi - first + 1
    local r = rows[gi] or {}
    local y = LY + (i - 1) * RH
    A.draw(ctx, g, "ui_scene_strip", LX, y, LW, 42)
    if gi == sel then
      U.rect(g, LX - 2, y - 2, LW + 4, 46)
    end
    U.text(g, LX + 16, y + 8, tostring(r.name or "-"), { size = "small", maxw = 110 })
    if picking then
      U.text(g, LX + 140, y + 8,
        "容 " .. tostring(r.beauty or 0) .. "　才 " .. tostring(r.talent or 0),
        { size = "small", maxw = 200 })
    else
      U.text(g, LX + 140, y + 8,
        tostring(r.title or (r.wife and "皇后" or "妃嫔")) ..
        "　宠 " .. tostring(r.favor or 0) .. "　子 " .. tostring(r.son or 0),
        { size = "small", maxw = 210 })
    end
    U.rowhit(hits, LX - 2, y - 2, LW + 4, 46, "select", gi)
  end

  -- 右下：档案牌
  A.draw(ctx, g, "ui_scene_plaque", 424, 350, 356, 48)
  local desc
  if picking then
    desc = "容 " .. tostring(cur.beauty or 0) .. "　才 " .. tostring(cur.talent or 0) ..
           "　出身 " .. tostring(cur.family or "礼部选送")
  else
    desc = "位分 " .. tostring(cur.title or (cur.wife and "皇后" or "妃嫔")) ..
           "　恩宠 " .. tostring(cur.favor or 0) .. "　皇子 " .. tostring(cur.son or 0)
  end
  U.text(g, 446, 362, desc, { size = "small", maxw = 316 })

  -- 底部：五枚事件按钮（印章式）
  icon_btn(ctx, g, hits, 424, 412, picking and "act_ok" or "act_fan", "ok", picking and "pick_done" or "pick", false, picking)
  icon_btn(ctx, g, hits, 486, 412, "act_heart", "ok", "visit", picking or #rows == 0)
  local heirs = safe(gs.heirs)
  icon_btn(ctx, g, hits, 548, 412, "act_crown", "action", "crown", picking or #heirs == 0)
  icon_btn(ctx, g, hits, 610, 412, "act_portrait", "action",
    (picking and "person:v:" or "person:c:") .. tostring(sel), #rows == 0)
  icon_btn(ctx, g, hits, 672, 412, "act_roster", "action", "roster:fei", picking)
  return hits
end

return S
