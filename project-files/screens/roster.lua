-- screens/roster.lua —— 名册：文臣/武将/妃嫔全量浏览（筛选、翻页、征辟/选入）
-- 视图数据（V.roster）：{ role="wen"|"wu"|"fei", filter, page, pages, total, rows(当前页), cursor }
local U = require("ui")
local S = {}

local HINT = "▲▼ 选人　左右 翻页　OK 征辟/选入　BACK 返回"
local PER = 5
local RY = 120

local function is_fei(V) return V.roster and V.roster.role == "fei" end

local function cells_for(row, role)
  if role == "fei" then
    return {
      { s = tostring(row.name or "-"), w = 104 },
      { s = tostring(row.rank or "-"), w = 44 },
      { s = "容" .. tostring(row.beauty or 0), w = 62 },
      { s = "才" .. tostring(row.talent or 0), w = 62 },
      { s = "德" .. tostring(row.virtue or 0), w = 62 },
      { s = "心" .. tostring(row.wit or 0), w = 62 },
      { s = tostring(row.family or ""), w = 56, align = "right" },
    }
  end
  return {
    { s = tostring(row.name or "-"), w = 80 },
    { s = tostring(row.office ~= "" and row.office or (row.dept .. "部")), w = 108 },
    { s = "忠" .. tostring(row.loyalty or 0), w = 60 },
    { s = "才" .. tostring(row.ability or 0), w = 60 },
    { s = "智" .. tostring(row.wisdom or 0), w = 60 },
    { s = "武" .. tostring(row.martial or 0), w = 60 },
  }
end

local function detail_lines(row, role)
  if role == "fei" then
    return "容 " .. tostring(row.beauty or 0) .. "　才 " .. tostring(row.talent or 0) ..
      "　德 " .. tostring(row.virtue or 0) .. "　心 " .. tostring(row.wit or 0) ..
      "　" .. tostring(row.family or "") .. "　" .. tostring(row.age or 0) .. " 岁"
  end
  return "忠 " .. tostring(row.loyalty or 0) .. "　才 " .. tostring(row.ability or 0) ..
    "　智 " .. tostring(row.wisdom or 0) .. "　武 " .. tostring(row.martial or 0) ..
    "　廉 " .. tostring(row.integrity or 0) .. "　" .. tostring(row.faction or "") ..
    "　" .. tostring(row.age or 0) .. " 岁"
end

function S.draw(ctx, g, V)
  local rv = V.roster or {}
  local role = rv.role or "wen"
  local gs = V.gs or {}
  local hits = U.page(ctx, g, V, { tab = (role == "fei") and "harem" or "court_list", hint = HINT })
  local x, w = 256, 524
  local fei = (role == "fei")
  local label = fei and "后宫名册" or ((role == "wu") and "武将名册" or "文臣名册")

  U.section(g, x, 78, w - 150, label)
  U.text(g, x + w, 78, "共 " .. tostring(rv.total or 0) .. " 人",
    { size = "small", align = "right" })

  -- 筛选行：一个可点的筛选签 + 页码
  U.chip(g, x, 98, tostring(rv.filter or "全部"), { on = true })
  U.rowhit(hits, x, 104, 96, 22, "action", "roster:filter")
  U.text(g, x + 108, 108, "左右 换筛选", { size = "small", valign = "middle" })
  U.text(g, x + w, 108, "第 " .. tostring(rv.page or 1) .. " / " .. tostring(rv.pages or 1) .. " 页",
    { size = "small", align = "right", valign = "middle" })

  local rows = rv.rows or {}
  if #rows == 0 then
    U.empty(g, x, RY, w, 140, "此筛选下无人。")
  else
    for i = 1, #rows do
      local row = rows[i] or {}
      local ry = RY + (i - 1) * 28
      local sel = (i == (rv.row_sel or 1))
      U.row(g, x, ry, w, 26, cells_for(row, role), { selected = sel })
      U.rowhit(hits, x, ry, w, 26, "select", i)
    end
  end

  -- 详情
  local row = rows[rv.row_sel or 1] or {}
  local by, bh = 258, 110
  U.rect(g, x, by, w, bh)
  U.text(g, x + 12, by + 24, tostring(row.name or "-"),
    { size = "medium", valign = "middle", maxw = 220 })
  local sub = fei and (tostring(row.rank or "") .. " · " .. tostring(row.family or ""))
    or (tostring(row.dept or "") .. (row.office ~= "" and (" · " .. row.office) or ""))
  U.text(g, x + w - 12, by + 24, sub, { size = "small", align = "right", valign = "middle" })
  U.hline(g, x + 8, by + 34, w - 16)
  local bio = tostring(row.bio or "")
  if bio == "" then bio = "名册未录小传。" end
  U.body(g, x + 12, by + 40, w - 24, 66, bio, { size = "small", overflow = "ellipsis" })

  -- 按钮
  local active = row.active == true
  U.bicon(ctx, g, x, 376, 92, 30, "act_portrait", "画像", { disabled = (row.name == nil) })
  if row.name ~= nil then U.rowhit(hits, x, 376, 92, 30, "action", "roster:person") end

  local act_label = fei and (active and "已在宫" or "选入") or (active and "已在朝" or "征辟")
  U.bicon(ctx, g, x + 100, 376, 110, 30, "act_ok", act_label, { disabled = (row.name == nil or active) })
  if row.name ~= nil and not active then
    U.rowhit(hits, x + 100, 376, 110, 30, "action", fei and "roster:take" or "roster:recruit")
  end

  U.bicon(ctx, g, x + 218, 376, 92, 30, "act_back", "返回", {})
  U.rowhit(hits, x + 218, 376, 92, 30, "action", "roster:back")

  U.bicon(ctx, g, x + w - 150, 376, 70, 30, "act_left", "", { disabled = (rv.page or 1) <= 1 })
  if (rv.page or 1) > 1 then U.rowhit(hits, x + w - 150, 376, 70, 30, "action", "roster:page:-1") end
  U.bicon(ctx, g, x + w - 72, 376, 70, 30, "act_right", "", { disabled = (rv.page or 1) >= (rv.pages or 1) })
  if (rv.page or 1) < (rv.pages or 1) then U.rowhit(hits, x + w - 72, 376, 70, 30, "action", "roster:page:1") end

  return hits
end

return S
