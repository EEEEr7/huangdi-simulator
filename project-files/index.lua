-- index.lua —— 皇帝成长计划 · 横屏 800×480
-- 启动 / 路由（按键·触摸）/ 月循环 / 存档；界面全部由 ui.lua 与 screens/*.lua 绘制。
local U = require("ui")
local G = require("lib.game")
local A = require("app.assets")
local Store = require("app.store")
local ROSTER = require("lib.roster")

local TABS = { "court", "decree", "harem", "court_list", "war" }
local ERAS = { "承平", "开元", "永昌" }

local ctx_, gs, V
local hits = {}
local focus = 0
local roster_sel_row

-- ---------- 工具 ----------
local function toast(text)
  V.toast = { text = tostring(text or "") }
end

local function tab_at(name)
  for i = 1, #TABS do if TABS[i] == name then return i end end
  return 0
end

local function era_index(name)
  for i = 1, #ERAS do if ERAS[i] == name then return i end end
  return 1
end

local function save()
  if ctx_ and gs then Store.save(ctx_, gs) end
end

local function n0(v)
  return tostring(math.floor((tonumber(v) or 0) + 0.5))
end

local function set_screen(name)
  V.screen = name
  if tab_at(name) > 0 then V.tab = name end
  V.cursor = 1
  V.sub = nil
  focus = 0
  V.want_start = (name == "title")
end

-- ---------- 视图快照 ----------
local function war_row(t)
  local our = (tonumber(gs.stats.jun) or 0) * 2 + (tonumber(gs.res.troops) or 0) * 3
    + (tonumber(gs.stats.cai) or 0) + (tonumber(gs.res.tech) or 0)
  local power = math.max(1, (tonumber(t.power) or 50) * 8)
  local p = math.floor(our * 1000 / (our + power))
  if p < 50 then p = 50 end
  if p > 900 then p = 900 end
  return {
    name = tostring(t.name or "—"),
    enemy = tostring(t.power or "—"),
    chance = math.floor(p / 10),
    relation = tostring(t.relation or "未服"),
    note = tostring(t.note or ""),
  }
end

local function decree_rows()
  local list = G.decree_list(gs) or {}
  local out = {}
  for i = 1, #list do
    local it = list[i]
    local cost = it.cost or {}
    local bits = {}
    if (tonumber(cost.gold) or 0) ~= 0 then bits[#bits + 1] = "银" .. tostring(cost.gold) end
    if (tonumber(cost.grain) or 0) ~= 0 then bits[#bits + 1] = "粮" .. tostring(cost.grain) end
    local hint = tostring(it.hint or "")
    if #bits > 0 then hint = hint .. "（" .. table.concat(bits, " ") .. "）" end
    local tag = ""
    if it.used then tag = "已行" elseif not it.afford then tag = "不足" elseif it.ok then tag = "可行" end
    out[i] = { name = tostring(it.name or "—"), hint = hint, tag = tag, done = it.used == true }
  end
  return out
end

local function snapshot()
  local v = G.save_view(gs)
  v.screen = V.screen
  v.tab = V.tab
  v.cursor = V.cursor
  v.sub = V.sub
  v.candidates = V.candidates
  v.toast = V.toast
  v.has_save = Store.has(ctx_)
  v.era_index = tonumber(V.era_index) or era_index(gs.era)
  v.diff_index = tonumber(V.diff_index) or tonumber(gs.difficulty) or 2
  if V.screen == "decree" then
    v.decrees = decree_rows()
  elseif V.screen == "war" then
    local out, list = {}, G.targets() or {}
    for i = 1, #list do out[i] = war_row(list[i]) end
    v.war_targets = out
  end
  -- 左栏：后宫/臣僚屏跟随当前选中的人，其余屏用皇帝六维
  v.side = nil
  local sel = tonumber(V.cursor) or 1
  if V.screen == "harem" then
    local rows = (V.sub == "pick" and V.candidates) or gs.harem or {}
    local p = rows[sel]
    if type(p) == "table" then
      local st = {}
      if V.sub == "pick" then
        st[#st + 1] = { "容貌", n0(p.beauty) }
        st[#st + 1] = { "才情", n0(p.talent) }
        st[#st + 1] = { "出身", "礼部选送" }
      else
        st[#st + 1] = { "位分", tostring(p.title or (p.wife and "皇后" or "妃嫔")) }
        st[#st + 1] = { "恩宠", n0(p.favor) }
        st[#st + 1] = { "子嗣", tostring(p.sons or p.son or 0) }
      end
      v.side = {
        art = p.art,
        name = tostring(p.name or "—"),
        sub = (V.sub == "pick") and "待选秀女" or (p.wife and "中宫" or "后宫"),
        stats = st,
      }
    end
  elseif V.screen == "court_list" then
    local c = (gs.court or {})[sel]
    if type(c) == "table" then
      v.side = {
        art = c.art,
        name = tostring(c.name or "—"),
        sub = tostring(c.dept or "吏") .. "部",
        stats = {
          { "忠诚", n0(c.loyalty) },
          { "才具", n0(c.skill) },
          { "差遣", tostring(c.title or "堂官") },
        },
      }
    end
  elseif V.screen == "keju" then
    local cands = (gs.flags and gs.flags.keju_candidates) or {}
    v.keju = { rows = cands, sel = sel }
    local c = cands[sel]
    if type(c) == "table" then
      v.side = {
        art = c.art, name = tostring(c.name or "—"),
        sub = "新科进士 · " .. tostring(c.dept or "吏") .. "部",
        stats = { { "才具", n0(c.skill) }, { "忠诚", n0(c.loyalty) }, { "智略", n0(c.wisdom) } },
      }
    end
  elseif V.screen == "roster" and type(V.roster) == "table" then
    v.roster = V.roster
    local r = roster_sel_row()
    if type(r) == "table" then
      if V.roster.role == "fei" then
        v.side = {
          art = r.art, name = tostring(r.name or "—"),
          sub = tostring(r.rank or "嫔御") .. " · " .. tostring(r.family or ""),
          stats = { { "容貌", n0(r.beauty) }, { "才情", n0(r.talent) }, { "德行", n0(r.virtue) } },
        }
      else
        v.side = {
          art = r.art, name = tostring(r.name or "—"),
          sub = tostring(r.dept or "吏") .. "部 · " .. tostring(r.faction or ""),
          stats = { { "忠诚", n0(r.loyalty) }, { "才具", n0(r.ability) }, { "智略", n0(r.wisdom) } },
        }
      end
    end
  end
  return v
end

local function refresh()
  V.gs = snapshot()
  V.side = V.gs and V.gs.side
  V.A = A
  V.U = U
end

-- ---------- 名册视图 ----------
local function build_roster()
  local rv = V.roster
  if type(rv) ~= "table" then return end
  local all = G.roster_rows(gs, rv.role, rv.filter) or {}
  rv.total = #all
  rv.pages = math.max(1, math.ceil(rv.total / 5))
  if (tonumber(rv.page) or 1) < 1 then rv.page = 1 end
  if (tonumber(rv.page) or 1) > rv.pages then rv.page = rv.pages end
  local from = (rv.page - 1) * 5 + 1
  local rows = {}
  for i = from, math.min(rv.total, from + 4) do rows[#rows + 1] = all[i] end
  rv.rows = rows
  if (tonumber(rv.sel) or 1) > #rows then rv.sel = math.max(1, #rows) end
  if (tonumber(rv.sel) or 1) < 1 then rv.sel = 1 end
  rv.row_sel = rv.sel
  return rv
end

local function open_roster(role)
  V.prev_screen = V.screen
  V.roster = { role = (role == "wu" and "wu") or (role == "fei" and "fei") or "wen",
    filter = "全部", page = 1, sel = 1 }
  V.screen = "roster"
  V.tab = (V.roster.role == "fei") and "harem" or "court_list"
  V.cursor, V.sub, focus = 1, nil, 0
  build_roster()
end

roster_sel_row = function()
  local rv = V.roster or {}
  return (rv.rows or {})[tonumber(rv.sel) or 1]
end

local function cycle_roster_filter(dir)
  local rv = V.roster
  if type(rv) ~= "table" then return end
  local list = ROSTER.FILTERS[rv.role] or { "全部" }
  local at = 1
  for i = 1, #list do if list[i] == rv.filter then at = i end end
  at = (at - 1 + (dir or 1)) % #list + 1
  rv.filter = list[at]
  rv.page = 1
  rv.sel = 1
  build_roster()
end

-- ---------- 焦点 ----------
local function nav_positions()
  local out = {}
  for i = 1, #hits do
    local h = hits[i]
    if type(h) == "table" and h.cmd and h.cmd ~= "tab" and (h.w or 0) > 0 then out[#out + 1] = i end
  end
  return out
end

local function list_total()
  if V.screen == "decree" then return #(V.gs.decrees or {}) end
  if V.screen == "court_list" then return #(gs.court or {}) end
  if V.screen == "harem" then
    local rows = (V.sub == "pick" and V.candidates) or gs.harem or {}
    return math.min(#rows, 5)
  end
  if V.screen == "war" then return #(V.gs.war_targets or {}) end
  if V.screen == "roster" then return #((V.roster or {}).rows or {}) end
  if V.screen == "court" then
    local p = gs.pending
    if type(p) == "table" and type(p.result) == "string" and p.result ~= "" then return 0 end
    local ev = current_event()
    return ev and #(ev.choices or {}) or 0
  end
  return 0
end

local function clamp_focus()
  local nav = nav_positions()
  if #nav == 0 then focus = 0 return end
  local ok = false
  for i = 1, #nav do if nav[i] == focus then ok = true break end end
  if not ok then focus = nav[1] end
end

local function step_focus(dir)
  local nav = nav_positions()
  if #nav == 0 then focus = 0 return end
  V.want_start = nil
  clamp_focus()
  local h = hits[focus]
  local total = list_total()
  -- 行列表翻页：停在页尾再按下，光标越页
  if dir > 0 and h and h.cmd == "select" and total > 0 then
    local c = tonumber(h.arg) or 0
    local last_sel = true
    for k = 1, #nav do
      local o = hits[nav[k]]
      if o.cmd == "select" and nav[k] > focus then last_sel = false end
    end
    if last_sel and c < total then
      V.cursor = c + 1
      focus = nav[1]
      return
    end
  end
  local pos = 1
  for i = 1, #nav do if nav[i] == focus then pos = i end end
  local nxt = pos + dir
  if nxt < 1 then nxt = 1 end
  if nxt > #nav then nxt = #nav end
  focus = nav[nxt]
  local o = hits[focus]
  if o and o.cmd == "select" and o.arg then V.cursor = tonumber(o.arg) or V.cursor end
end

-- ---------- 业务 ----------
function current_event()
  local p = gs and gs.pending
  if type(p) == "table" and type(p.choices) == "table" and #p.choices > 0 then return p end
  local q = gs and gs.queue
  if type(q) == "table" and type(q[1]) == "table" then return q[1] end
  return nil
end

local function pending_text()
  local p = gs.pending
  if type(p) == "table" and type(p.result) == "string" and p.result ~= "" then return p.result end
  return nil
end

local function court_resolve(i)
  local ev = current_event()
  if not ev then toast("本月无折子。") return end
  local out = G.resolve_issue(gs, ev, i)
  if type(gs.pending) == "table" and type(out) == "table" then
    gs.pending.result = tostring(out.text or "已批。")
  end
  save()
end

local function court_continue()
  gs.pending = nil
  if #(gs.queue or {}) > 0 then
    save()
  else
    set_screen("summary")
    save()
  end
end

local function seed_now()
  local ok, v = pcall(function() return ctx_.clock:millis() end)
  if ok and type(v) == "number" then return (v % 2147483646) + 1 end
  return 12345
end

local function start_game()
  local diff = tonumber(V.diff_index) or 2
  local ei = tonumber(V.era_index) or era_index(gs.era)
  local era = ERAS[ei] or "承平"
  V.era_index = ei
  gs = G.new({ difficulty = diff, era = era, seed = seed_now() })
  G.start_month(gs)
  V.candidates, V.sub = nil, nil
  set_screen("court")
  toast("改元" .. era .. "，新政伊始。")
  save()
end

local function load_game()
  local loaded = Store.load(ctx_)
  if loaded then
    gs = loaded
    if type(gs.ended) == "table" then set_screen("ending") else set_screen("court") end
    toast("旧档已启。")
  else
    toast("并无旧档。")
  end
end

local function advance_month()
  gs = G.advance_month(gs) or gs
  V.candidates, V.sub = nil, nil
  if type(gs.ended) == "table" then
    set_screen("ending")
  else
    set_screen("court")
  end
  save()
end

local function switch_tab(dir)
  local cur = tab_at(V.tab)
  if cur == 0 then cur = 1 end
  local nxt = cur + dir
  if nxt < 1 then nxt = #TABS end
  if nxt > #TABS then nxt = 1 end
  V.prev_screen = V.screen
  V.screen = TABS[nxt]
  V.tab = TABS[nxt]
  V.cursor, V.sub, focus = 1, nil, 0
end

local function do_action(arg)
  local a = tostring(arg or "")
  local kind, val = a:match("^(%w+):(.*)$")
  if kind == "era" then
    V.era_index = era_index(val)
    V.era_name = val
    return
  end
  if kind == "difficulty" then
    V.diff_index = tonumber(val) or 2
    return
  end
  if kind == "person" then
    local who, num = val:match("^(%a):(%d+)$")
    local i = tonumber(num) or 1
    local p
    if who == "c" then
      local r = (gs.harem or {})[i]
      if type(r) == "table" then
        local title = r.title or (r.wife and "皇后" or "妃嫔")
        p = { kind = "c", name = tostring(r.name or ""), art = r.art or ("c" .. ((i - 1) % 8 + 1)),
          sub = title .. " · 恩宠 " .. tostring(r.favor or 0),
          lines = { { "位分", title }, { "恩宠", r.favor or 0 }, { "皇子", r.son or 0 },
                    { "形容", (r.beauty and r.beauty > 65) and "明艳照人" or "温婉端静" } } }
      end
    elseif who == "v" then
      local r = (V.candidates or {})[i]
      if type(r) == "table" then
        p = { kind = "c", name = tostring(r.name or ""), art = r.art or ("c" .. ((i - 1) % 8 + 1)),
          title = "待选秀女",
          sub = "容貌 " .. tostring(r.beauty or 0) .. " · 才情 " .. tostring(r.talent or 0),
          lines = { { "容貌", r.beauty or 0 }, { "才情", r.talent or 0 }, { "出身", "礼部选送" } } }
      end
    else
      local r = (gs.court or {})[i]
      if type(r) == "table" then
        p = { kind = "m", name = tostring(r.name or ""), art = r.art or ("m" .. ((i - 1) % 10 + 1)),
          sub = tostring(r.dept or "") .. "部 · " .. tostring(r.title or "属官"),
          lines = { { "部院", r.dept or "-" }, { "忠诚", r.loyalty or 0 },
                    { "才具", r.skill or 0 }, { "差遣", r.title or "属官" } } }
      end
    end
    if p then
      V.person = p
      V.prev_screen = V.screen
      set_screen("person")
    else
      toast("查无此人。")
    end
    return
  end
  if kind == "roster" then
    local rv = V.roster or {}
    if val == "wen" or val == "wu" or val == "fei" then
      local ok2, e2 = pcall(open_roster, val)
      pcall(function() ctx_.log:info("HD open roster " .. tostring(ok2) .. " " .. tostring(e2)) end)
      return
    end
    if val == "filter" then cycle_roster_filter(1) return end
    if val == "back" then set_screen(V.prev_screen or "court_list") return end
    local pg = val:match("^page:(%-?%d+)$")
    if pg then
      rv.page = (tonumber(rv.page) or 1) + (tonumber(pg) or 0)
      rv.sel = 1
      build_roster()
      return
    end
    local row = roster_sel_row()
    if type(row) ~= "table" then toast("名册无人。") return end
    if val == "recruit" then
      local out = G.recruit(gs, row.id)
      toast(out and out.text or "征辟未成。")
      save(); build_roster(); return
    end
    if val == "take" then
      local out = G.take_consort_id(gs, row.id)
      toast(out and out.text or "选入未成。")
      save(); build_roster(); return
    end
    if val == "person" then
      local fei = (rv.role == "fei")
      local lines = {}
      if fei then
        lines = { { "位分", row.rank or "-" }, { "出身", row.family or "-" },
          { "容貌", row.beauty or 0 }, { "才情", row.talent or 0 },
          { "德行", row.virtue or 0 }, { "心计", row.wit or 0 },
          { "籍贯", row.origin or "-" }, { "年龄", (row.age or 0) .. " 岁" } }
      else
        lines = { { "部院", (row.dept or "-") .. "部" }, { "官职", row.office or "-" },
          { "派系", row.faction or "-" }, { "籍贯", row.origin or "-" },
          { "年龄", (row.age or 0) .. " 岁" },
          { "忠诚", row.loyalty or 0 }, { "才具", row.ability or 0 },
          { "智略", row.wisdom or 0 }, { "武略", row.martial or 0 },
          { "清廉", row.integrity or 0 } }
      end
      V.person = { kind = fei and "c" or "m", name = tostring(row.name or ""),
        art = tostring(row.art or ""), sub = ROSTER.label(rv.role, row),
        lines = lines, note = tostring(row.bio or "") }
      V.prev_screen = "roster"
      set_screen("person")
      return
    end
    toast("名册无此令。")
    return
  end
  if V.screen == "keju" and a == "keju:appoint" then
    local cands = (gs.flags and gs.flags.keju_candidates) or {}
    local cand = cands[tonumber(V.cursor) or 1]
    local out = cand and G.appoint(gs, cand) or { ok = false, text = "无人可授。" }
    if out and out.ok then
      gs.flags.keju_candidates = nil
      gs.flags.keju_candidate = nil
      toast(out.text or "已授官。")
      set_screen("court_list")
    else
      toast(out and out.text or "授官未成。")
    end
    save()
    return
  end
  if V.screen == "keju" and a == "keju:back" then
    set_screen("court_list")
    return
  end
  if a == "help" then
    V.prev_screen = "title"
    set_screen("help")
    return
  end
  if a == "crown" then
    local n = #(gs.heirs or {})
    if n == 0 then toast("尚无皇子。") return end
    local out = G.crown(gs, 1)
    toast(out and out.text or "已立储。")
    save()
    return
  end
  if a == "appoint" then
    local cand = gs.flags and gs.flags.keju_candidate
    if type(cand) ~= "table" then toast("朝无新科，先开科取士。") return end
    local out = G.appoint(gs, cand)
    if out and out.ok then gs.flags.keju_candidate = nil end
    toast(out and out.text or "已授官。")
    save()
    return
  end
  if a == "dismiss" then
    local out = G.dismiss(gs, V.cursor)
    toast(out and out.text or "已罢。")
    save()
    return
  end
  if a == "reward" then
    local c = (gs.court or {})[V.cursor]
    if type(c) ~= "table" then toast("未选臣僚。") return end
    if (tonumber(gs.res.gold) or 0) < 10 then toast("府库不足十金。") return end
    G.apply(gs, { gold = -10 })
    c.loyalty = math.min(100, (tonumber(c.loyalty) or 50) + 6)
    toast("赐" .. tostring(c.name) .. "帛十匹。")
    save()
    return
  end
  if a == "impeach" then
    local c = (gs.court or {})[V.cursor]
    if type(c) ~= "table" then toast("未选臣僚。") return end
    if (tonumber(c.loyalty) or 50) < 45 then
      local nm = tostring(c.name or "此人")
      G.apply(gs, { wei = 2, corr = 2 })
      G.dismiss(gs, V.cursor)
      toast("查有实据，" .. nm .. "下狱。")
    else
      G.apply(gs, { min = -2, de = -1 })
      toast("查无实据，反伤人心。")
    end
    save()
    return
  end
  if a == "back" then
    set_screen(V.prev_screen or "title")
    return
  end
  toast("此事未明。")
end

local function do_ok(arg)
  local a = tostring(arg or "")
  local sc = V.screen

  if sc == "title" then
    if a == "start" then start_game()
    elseif a == "continue" then load_game()
    elseif a == "help" then
      V.prev_screen = "title"
      set_screen("help")
    end
    return
  end

  if sc == "court" then
    if a == "continue" then court_continue()
    elseif a == "next_month" then set_screen("summary")
    else court_resolve(V.cursor) end
    return
  end

  if sc == "summary" then
    if a == "next_month" then advance_month() end
    return
  end

  if sc == "decree" and a == "decree" then
    local list = G.decree_list(gs) or {}
    local it = list[V.cursor]
    if type(it) ~= "table" then toast("未选诏令。") return end
    local out = G.apply_decree(gs, it.id)
    toast(out and out.text or "诏令已下。")
    save()
    return
  end

  if sc == "harem" then
    if a == "pick" then
      V.sub = "pick"
      V.candidates = G.harem_picks(gs)
      V.cursor, focus = 1, 0
    elseif a == "pick_done" then
      local out = G.take_consort(gs, V.cursor)
      if out and out.ok then V.sub, V.candidates, V.cursor = nil, nil, 1 end
      toast(out and out.text or "无人可选。")
      save()
    elseif a == "visit" then
      local out = G.visit(gs, V.cursor)
      toast(out and out.text or "无人可幸。")
      save()
    end
    return
  end

  if sc == "court_list" and a == "keju" then
    local cands = V.prev_screen and nil or nil
    local rv = (gs.flags and gs.flags.keju_candidates) or nil
    if type(rv) == "table" and #rv > 0 and gs.flags.keju_last == gs.year then
      cands = rv
    else
      cands = G.open_keju(gs)
    end
    if type(cands) == "table" and #cands > 0 then
      V.prev_screen = "court_list"
      V.screen, V.tab = "keju", "court_list"
      V.cursor, focus = 1, 0
      toast("取士 " .. tostring(#cands) .. " 人，选一人授官。")
    else
      toast("今年已开科，或府库不足。")
    end
    save()
    return
  end

  if sc == "war" then
    if a == "war" then
      local t = (G.targets() or {})[V.cursor]
      local out = G.war(gs, t)
      toast(out and out.text or "战报未至。")
      save()
    elseif a == "peace" then
      local out = G.peace(gs)
      toast(out and out.text or "和议已成。")
      save()
    elseif a == "levy" then
      local out = G.levy(gs)
      toast(out.text)
      save()
    elseif a == "fortify" then
      if (tonumber(gs.res.gold) or 0) < 10 then toast("府库不足，难修边墙。") return end
      G.apply(gs, { gold = -10, jun = 3, wei = 2 })
      toast("拨银十万贯，戍卒加饷。")
      save()
    end
    return
  end

  if sc == "ending" and a == "restart" then
    Store.clear(ctx_)
    gs = G.new({ difficulty = tonumber(V.diff_index) or 2 })
    V.era_index, V.candidates, V.sub = nil, nil, nil
    set_screen("title")
    save()
    return
  end

  if sc == "help" and (a == "close_help" or a == "back") then
    set_screen(V.prev_screen or "title")
    return
  end

  toast("此处无可为。")
end

local function execute(cmd, arg)
  if cmd == "tab" then
    V.prev_screen = V.screen
    V.screen = tostring(arg or V.tab)
    V.tab = V.screen
    V.cursor, V.sub, focus = 1, nil, 0
    return
  end
  if cmd == "select" then
    V.cursor = tonumber(arg) or 1
    if V.screen == "court" then court_resolve(V.cursor) end
    if V.screen == "roster" and type(V.roster) == "table" then
      V.roster.sel = V.cursor
      build_roster()
    end
    return
  end
  if cmd == "action" then do_action(arg) return end
  if cmd == "ok" then do_ok(arg) return end
end

-- OK 键：行上按主操作，按钮/页签按命中区
local function confirm()
  clamp_focus()
  local h = hits[focus]
  if not h then
    if V.screen == "court" then court_resolve(V.cursor) end
    return
  end
  if h.cmd == "select" then
    local sc = V.screen
    if sc == "court" then
      court_resolve(tonumber(h.arg) or V.cursor)
    elseif sc == "decree" then
      V.cursor = tonumber(h.arg) or V.cursor
      do_ok("decree")
    elseif sc == "harem" then
      V.cursor = tonumber(h.arg) or V.cursor
      do_ok(V.sub == "pick" and "pick_done" or "visit")
    elseif sc == "war" then
      V.cursor = tonumber(h.arg) or V.cursor
      do_ok("war")
    elseif sc == "court_list" then
      V.cursor = tonumber(h.arg) or V.cursor
      do_action("appoint")
    end
    return
  end
  execute(h.cmd, h.arg)
end

-- ---------- 绘制焦点竖条 ----------
local function focus_bar(g)
  local h = hits[focus]
  if type(h) ~= "table" or not h.cmd or h.cmd == "tab" then return end
  local bh = math.max(6, (tonumber(h.h) or 0) - 6)
  U.fill(g, (tonumber(h.x) or 0) - 4, (tonumber(h.y) or 0) + 3, 3, bh)
end

-- ---------- 生命周期 ----------
function on_load(ctx)
  ctx_ = ctx
  U.init(ctx)
  A.reset()
  V = { screen = "title", tab = "court", cursor = 1, sub = nil, diff_index = 2, want_start = true }
  V.has_save = Store.has(ctx)
  gs = G.new({ difficulty = 2 })
  V.era_index = era_index(gs.era)
  refresh()
end

function on_draw(ctx, g)
  gs = gs or G.new({ difficulty = 2 })
  local ok, err = pcall(refresh)
  if not ok then
    pcall(function() ctx.log:info("HD draw refresh error: " .. tostring(err)) end)
  end
  local ok2, res = pcall(U.dispatch, ctx, g, V)
  if not ok2 then
    pcall(function() ctx.log:info("HD draw error: " .. tostring(res)) end)
    res = {}
  end
  hits = res or {}
  clamp_focus()
  if V.want_start then
    for i = 1, #hits do
      local h = hits[i]
      if type(h) == "table" and h.cmd == "ok" and h.arg == "start" then
        focus = i
        V.want_start = nil
      end
    end
  end
  pcall(function() focus_bar(g) end)
  V.toast = nil
  pcall(function() ctx.log:info("HD draw ok " .. tostring(V.screen)) end)
end

local function tap(x, y)
  for i = #hits, 1, -1 do
    local h = hits[i]
    if type(h) == "table" and h.cmd then
      local hx, hy, hw, hh = tonumber(h.x), tonumber(h.y), tonumber(h.w), tonumber(h.h)
      if hx and hy and hw and hh and x >= hx and x <= hx + hw and y >= hy and y <= hy + hh then
        focus = i
        pcall(function() ctx_.log:info("HD tap " .. tostring(h.cmd) .. " " .. tostring(h.arg) .. " @" .. tostring(h.x) .. "," .. tostring(h.y)) end)
        if h.cmd == "select" then
          V.cursor = tonumber(h.arg) or 1
          if V.screen == "court" then court_resolve(V.cursor) end
          if V.screen == "roster" and type(V.roster) == "table" then
            V.roster.sel = V.cursor
            build_roster()
          end
        else
          execute(h.cmd, h.arg)
        end
        return true
      end
    end
  end
  return false
end

local function kick(ctx)
  if ctx then pcall(function() ctx:invalidate() end) end
end

local input_impl

function on_input(ctx, ev)
  if type(ev) ~= "table" then return false end
  local ok, err = pcall(input_impl, ctx, ev)
  if not ok then
    pcall(function() ctx.log:info("HD input error: " .. tostring(err)) end)
    return true
  end
  return err
end

input_impl = function(ctx, ev)
  if ev.type == "key" then
    if ev.phase ~= "down" then return true end
    local k = ev.key
    if k == "up" then
      step_focus(-1)
    elseif k == "down" then
      step_focus(1)
    elseif k == "left" or k == "right" then
      if V.screen == "title" or V.screen == "help" or V.screen == "ending"
        or V.screen == "person" then return true end
      if V.screen == "roster" then
        cycle_roster_filter(k == "right" and 1 or -1)
      else
        switch_tab(k == "right" and 1 or -1)
      end
    elseif k == "ok" then
      confirm()
    elseif k == "back" then
      if V.screen == "title" then
        return true
      elseif V.screen == "help" then
        set_screen(V.prev_screen or "title")
      elseif V.screen == "person" then
        set_screen(V.prev_screen or "harem")
      elseif V.screen == "roster" then
        set_screen(V.prev_screen or "court_list")
      else
        V.prev_screen = V.screen
        set_screen("title")
      end
    end
    kick(ctx)
    return true
  end
  if ev.type == "pointer" then
    if ev.phase == "up" then
      local x, y = tonumber(ev.x), tonumber(ev.y)
      if x and y then tap(x, y) end
      kick(ctx)
      return true
    end
    return false
  end
  return false
end
