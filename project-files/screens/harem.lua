-- screens/harem.lua —— 后宫：妃嫔列表、子嗣、选秀/临幸/立储
-- 数据形状（gs）：harem = { { name, favor, son, wife }, … }
--               heirs = { { name, age, intel, mother, crown }, … }
local U = require("ui")
local S = {}

local HINT = "▲▼ 选择　名册 看全量　左右 页签"
local MAX_ROW = 4
local SY, RY, RH, RHH = 74, 172, 26, 24   -- 标题 / 首行 / 行距 / 行高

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
    U.row(g, x, ry, w, RHH, cells, { selected = (gi == sel) })
    U.rowhit(hits, x, ry, w, RHH, "select", gi)
  end
end

local function draw_heirs(g, V, hits, heirs, x, w)
  U.section(g, x, 278, w, "子嗣")
  if #heirs == 0 then
    U.empty(g, x, 296, w, 42, "尚无子嗣。临幸后宫，或可绵延国祚。")
    return
  end
  for i = 1, math.min(3, #heirs) do
    local h = heirs[i] or {}
    U.text(g, x, 296 + (i - 1) * 20,
      tostring(h.name or "-") .. "　" .. tostring(h.age or 0) .. " 岁　生母 " ..
      tostring(h.mother or "-") .. "　才具 " .. tostring(h.intel or 0) ..
      (h.crown and "　【储君】" or ""),
      { size = "small", maxw = w - 160 })
  end
  if #heirs > 3 then
    U.text(g, x + w, 296 + 2 * 20, "… 另有 " .. tostring(#heirs - 3) .. " 人",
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
  U.scene(ctx, g, V, picking and "s_harem" or "s_harem", x, 92, w, 74)
  draw_consorts(g, hits, rows, MAX_ROW, sel, x, w, picking)

  local heirs = safe(gs.heirs)
  if picking then
    -- 候选详情：列表下方一块，y 随行数走；家世收进框里，不再用「家世」小节压住列表
    local cur = rows[sel] or {}
    local n = math.min(MAX_ROW, #rows)
    local dy = RY + n * RH + 4
    local bh = math.min(92, 342 - dy)
    if #rows > 0 and bh >= 30 then
      U.rect(g, x, dy, w, bh)
      U.body(g, x + 12, dy + 10, w - 24, bh - 16,
        tostring(cur.desc or cur.family or "礼部呈册，尚未详录家世。"),
        { size = "small", overflow = "ellipsis" })
    end
  else
    -- 妃嫔少时补一张「侍寝档案」，高度按剩余空间收；行数多时让位给「子嗣」
    local dy = RY + math.min(MAX_ROW, #rows) * RH + 4
    local avail = 274 - dy
    if #rows > 0 and avail >= 34 then
      local r = rows[sel] or {}
      local tw = w - 20
      local stat = "位分 " .. tostring(r.title or (r.wife and "皇后" or "妃嫔")) ..
        "　恩宠 " .. tostring(r.favor or 0) .. "　皇子 " .. tostring(r.son or 0)
      if avail >= 80 then
        -- 三行：名 + 位分/恩宠/皇子 + 小传（当前列数下用不到，留给以后腾空间时）
        U.rect(g, x, dy, w, 80)
        U.text(g, x + 10, dy + 4, tostring(r.name or ""), { size = "medium", maxw = tw })
        U.text(g, x + 10, dy + 30, stat, { size = "small", maxw = tw })
        U.text(g, x + 10, dy + 54,
          tostring(r.desc or r.note or "礼部册载：出身清白，性行温良。"),
          { size = "small", maxw = tw })
      elseif avail >= 56 then
        -- 两行：名（24px 行高）+ 位分/恩宠/皇子（20px），56 高收得住
        U.rect(g, x, dy, w, 56)
        U.text(g, x + 10, dy + 4, tostring(r.name or ""), { size = "medium", maxw = tw })
        U.text(g, x + 10, dy + 32, stat, { size = "small", maxw = tw })
      else
        -- 只剩一行：名与位分合并，34 高
        U.rect(g, x, dy, w, 34)
        U.text(g, x + 10, dy + 17, tostring(r.name or "") .. "　" .. stat,
          { size = "small", valign = "middle", maxw = tw })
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
    local by = 358
    U.bicon(ctx, g, bx, by, bw, 34, b.icon, b.label, { selected = b.selected, disabled = b.disabled })
    if not b.disabled then U.rowhit(hits, bx, by, bw, 34, b.cmd, b.arg) end
    bx = bx + bw + gap
  end
  U.text(g, x, 404, picking and "选秀一次，后宫添一人。"
    or ("在宫 " .. tostring(#rows) .. " 人 · 名册三百，可自选入。"),
    { size = "small", valign = "middle", maxw = 360 })
  return hits
end

return S
