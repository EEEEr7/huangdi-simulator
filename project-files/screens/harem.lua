-- screens/harem.lua —— 后宫：妃嫔列表、子嗣、选秀/临幸/立储
-- 数据形状（gs）：harem = { { name, favor, son, wife }, … }
--               heirs = { { name, age, intel, mother, crown }, … }
local U = require("ui")
local S = {}

local HINT = "▲▼ 选择　名册 看全量　左右 页签"
local MAX_ROW = 5
local SY, RY, RH = 72, 102, 30   -- 标题 / 首行 / 行距

local function safe(t)
  return type(t) == "table" and t or {}
end

local function draw_consorts(g, hits, rows, count, sel, x, w, picking)
  if #rows == 0 then
    U.empty(g, x, RY, w, 26 * count, count > 0 and "后宫虚位，尚待选秀。" or "（无）")
    return
  end
  local first = ((sel - 1) // count) * count + 1
  local last = math.min(first + count - 1, #rows)
  for gi = first, last do
    local i = gi - first + 1
    local r = rows[gi] or {}
    local ry = RY + (i - 1) * RH
    local cells
    if picking then
      cells = {
        { s = tostring(r.name or "-"), w = 120 },
        { s = "容 " .. tostring(r.beauty or 0), w = 84 },
        { s = "才 " .. tostring(r.talent or 0), w = 84 },
        { s = "秀女", w = 96, align = "right" },
      }
    else
      cells = {
        { s = tostring(r.name or "-"), w = 120 },
        { s = tostring(r.title or (r.wife and "皇后" or "妃嫔")), w = 64 },
        { s = "宠", w = 26 },
        { s = string.rep("●", math.max(0, math.min(5, math.floor((tonumber(r.favor) or 0) / 20)))), w = 84 },
        { s = "皇子 " .. tostring(r.son or 0), w = 96, align = "right" },
      }
    end
    U.row(g, x, ry, w, 28, cells, { selected = (gi == sel) })
    U.rowhit(hits, x, ry, w, 28, "select", gi)
  end
end

local function draw_heirs(g, V, hits, heirs, x, w)
  U.section(g, x, 252, w, "子嗣")
  if #heirs == 0 then
    U.paper(g, x, 274, w, 54)
    U.empty(g, x, 276, w, 50, "尚无子嗣。临幸后宫，或可绵延国祚。")
    return
  end
  for i = 1, math.min(3, #heirs) do
    local h = heirs[i] or {}
    U.text(g, x, 274 + (i - 1) * 22,
      tostring(h.name or "-") .. "　" .. tostring(h.age or 0) .. " 岁　生母 " ..
      tostring(h.mother or "-") .. "　才具 " .. tostring(h.intel or 0) ..
      (h.crown and "　【储君】" or ""),
      { size = "small", maxw = w - 160 })
  end
  if #heirs > 3 then
    U.text(g, x + w, 274 + 2 * 22, "… 另有 " .. tostring(#heirs - 3) .. " 人",
      { size = "small", align = "right" })
  end
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local hits = U.page(ctx, g, V, { tab = "harem", hint = HINT })
  local x, w = 256, 524
  local picking = (V.sub == "pick")
  local rows = picking and safe(V.candidates or gs.candidates) or safe(gs.harem)
  local sel = tonumber(V.cursor) or tonumber(V.index) or 1
  if sel < 1 then sel = 1 end
  if #rows > 0 and sel > #rows then sel = #rows end

  U.section(g, x, SY, w, picking and "待选秀女" or "六宫")
  U.paper(g, x - 2, 100, w + 4, math.min(MAX_ROW, #rows) * RH + 10)
  draw_consorts(g, hits, rows, MAX_ROW, sel, x, w, picking)

  local heirs = safe(gs.heirs)
  if picking then
    local cur = rows[sel] or {}
    U.section(g, x, 252, w, "家世")
    U.body(g, x, 270, w, 60,
      tostring(cur.desc or cur.family or "礼部呈册，尚未详录家世。"),
      { size = "small" })
  else
    -- 妃嫔少时补一张「侍寝档案」，免得中间空一大片
    local dy = RY + math.min(MAX_ROW, #rows) * RH + 4
    if #rows > 0 and dy < 232 then
      local r = rows[sel] or {}
      local box_h = math.min(96, 240 - dy)
      U.paper(g, x, dy - 2, w, box_h + 4)
      U.rect(g, x, dy, w, box_h)
      local tw = w - 20
      U.text(g, x + 10, dy + 18, tostring(r.name or ""), { size = "medium", maxw = tw })
      U.text(g, x + 10, dy + 42,
        "位分 " .. tostring(r.title or (r.wife and "皇后" or "妃嫔")) ..
        "　恩宠 " .. tostring(r.favor or 0) .. "　皇子 " .. tostring(r.son or 0),
        { size = "small", maxw = tw })
      if box_h >= 84 then
        U.text(g, x + 10, dy + 64,
          tostring(r.desc or r.note or "礼部册载：出身清白，性行温良。"),
          { size = "small", maxw = tw })
      end
    end
    draw_heirs(g, V, hits, heirs, x, w)
  end

  local bw, gap = 100, 6
  local bx = x
  local btns = {
    { label = picking and "选定" or "选秀", icon = "act_fan", cmd = "ok", arg = picking and "pick_done" or "pick",
      selected = picking },
    { label = "临幸", icon = "act_heart", cmd = "ok", arg = "visit", disabled = picking or #rows == 0 },
    { label = "立储", icon = "act_crown", cmd = "action", arg = "crown", disabled = picking or #heirs == 0 },
    { label = "画像", icon = "act_portrait", cmd = "action",
      arg = (picking and "person:v:" or "person:c:") .. tostring(sel),
      disabled = #rows == 0 },
    { label = "名册", icon = "act_roster", cmd = "action", arg = "roster:fei", disabled = picking },
  }
  for i = 1, #btns do
    local b = btns[i]
    local by = 348
    U.bicon(ctx, g, bx, by, bw, 34, b.icon, b.label, { selected = b.selected, disabled = b.disabled })
    if not b.disabled then U.rowhit(hits, bx, by, bw, 34, b.cmd, b.arg) end
    bx = bx + bw + gap
  end
  U.paper(g, x, 396, w, 26)
  U.text(g, x, 402, picking and "选秀一次，后宫添一人。"
    or ("在宫 " .. tostring(#rows) .. " 人 · 名册三百，可自选入。"),
    { size = "small", valign = "middle", maxw = 360 })
  return hits
end

return S
