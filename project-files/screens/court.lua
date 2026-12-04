-- screens/court.lua —— 朝会（场景化版：太和殿全屏 + 卷轴奏折 + 朱批纸条 + 御玺）
local U = require("ui")
local A = require("app.assets")
local S = {}

local EMPTY = "本月无急奏。可下诏施政，或去后宫、军国走一遭。"
local NUM = { "一", "二", "三", "四", "五" }
local TABS = {
  { key = "court",      icon = "ui_tab_court_24" },
  { key = "decree",     icon = "ui_tab_decree_24" },
  { key = "harem",      icon = "ui_tab_harem_24" },
  { key = "court_list", icon = "ui_tab_courtlist_24" },
  { key = "war",        icon = "ui_tab_war_24" },
}

local function event_of(gs)
  local p = gs.pending
  if type(p) == "table" then
    if type(p.event) == "table" then return p.event end
    return p
  end
  local q = gs.queue
  if type(q) == "table" and type(q[1]) == "table" then
    if type(q[1].event) == "table" then return q[1].event end
    return q[1]
  end
  return nil
end

local function result_of(gs)
  local p = gs.pending
  if type(p) ~= "table" then return nil end
  local r = p.result or p.outcome
  if type(r) == "string" and r ~= "" then return r end
  if type(r) == "table" then
    local t = r.text or r.desc or r.body
    if type(t) == "string" and t ~= "" then return t end
  end
  return nil
end

local function queue_len(gs)
  local n = 0
  local q = gs.queue
  if type(q) == "table" then n = #q end
  if gs.pending then n = n + 1 end
  return n
end

local function tabs(ctx, g, V, hits)
  for i = 1, #TABS do
    local tx = 470 + (i - 1) * 66
    U.paper(g, tx, 8, 58, 34)
    U.rect(g, tx, 8, 58, 34)
    A.draw(ctx, g, TABS[i].icon, tx + 17, 13, 24, 24, { invert = (V.screen == TABS[i].key) })
    U.rowhit(hits, tx, 8, 58, 34, "tab", TABS[i].key)
  end
end

local function month_tag(ctx, g, V, hits)
  A.draw(ctx, g, "ui_scene_plaque", 8, 4, 292, 46)
  local d = (V.gs and V.gs.derived) or {}
  U.text(g, 62, 16, tostring(d.date_text or "承平 1 年 · 正月"):gsub(" · ", " "), { size = "small", maxw = 240 })
  U.rowhit(hits, 8, 4, 292, 46, "action", "back_title")
end

local function seal_button(ctx, g, hits, x, y, cmd, arg)
  A.draw(ctx, g, "ui_scene_seal", x, y, 88, 88)
  U.rowhit(hits, x, y, 88, 88, cmd, arg)
end

local function scroll_panel(ctx, g, x, y, w, h)
  A.draw(ctx, g, "ui_scene_scroll", x, y, w, h)
end

function S.draw(ctx, g, V)
  local gs = V.gs or {}
  local hits = {}

  A.draw(ctx, g, "bg_court", 0, 0, 800, 480, { gray = true })
  tabs(ctx, g, V, hits)
  month_tag(ctx, g, V, hits)

  local x, w = 150, 500
  local res = result_of(gs)

  if res then
    scroll_panel(ctx, g, 120, 120, 560, 190)
    U.text(g, 150, 140, "批红", { size = "medium", maxw = 120 })
    U.body(g, 150, 176, 500, 100, tostring(res), { size = "small" })
    seal_button(ctx, g, hits, 690, 380, "ok", "continue")
    return hits
  end

  local ev = event_of(gs)
  local qn = queue_len(gs)

  if not ev then
    scroll_panel(ctx, g, 120, 150, 560, 160)
    U.body(g, 150, 180, 500, 90, U.t(V, "court_empty", EMPTY), { size = "medium" })
    seal_button(ctx, g, hits, 690, 380, "ok", "next_month")
    U.text(g, 150, 330, "本月无事　按玉玺入下月", { size = "small", maxw = 400 })
    return hits
  end

  scroll_panel(ctx, g, 110, 96, 580, 176)
  U.text(g, 152, 110, tostring(ev.title or "奏折"), { size = "medium", maxw = 380 })
  U.text(g, 612, 112, tostring(ev.tag or ""), { size = "small", align = "right", maxw = 64 })
  local body = tostring(ev.text or ev.body or ev.desc or "")
  U.body(g, 152, 146, 500, 108, body, { size = "small" })

  local choices = type(ev.choices) == "table" and ev.choices or {}
  local cur = tonumber(V.cursor) or 1
  if cur < 1 then cur = 1 end
  if #choices > 0 and cur > #choices then cur = #choices end
  for i = 1, math.min(#choices, 4) do
    local c = choices[i] or {}
    local y = 300 + (i - 1) * 54
    A.draw(ctx, g, "ui_scene_strip", 40, y, 400, 48)
    if cur == i then
      U.rect(g, 38, y - 2, 404, 52)
      U.rect(g, 41, y + 1, 398, 46)
    end
    U.text(g, 58, y + 8, (NUM[i] or tostring(i)) .. "、" .. tostring(c.label or "-"),
      { size = "small", maxw = 210 })
    U.text(g, 358, y + 8, tostring(c.hint or c.cost or ""),
      { size = "small", align = "right", maxw = 196 })
    U.rowhit(hits, 38, y - 2, 404, 52, "select", i)
  end

  seal_button(ctx, g, hits, 690, 372, "ok", "resolve")
  return hits
end

return S
