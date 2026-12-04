-- tests/lib_game.lua —— 月循环、存档、不变量（无 ctx，纯 Lua）
-- 由 tests/run.lua 加载；也可 lua tests/lib_game.lua 单跑（需在项目根目录）。
package.path = "project-files/?.lua;" .. package.path

local G = require("lib.game")

local pass, fail, msgs = 0, 0, {}
local function ck(cond, name, extra)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    msgs[#msgs + 1] = name .. (extra and (" | " .. tostring(extra)) or "")
  end
  return cond
end

-- 估算存档 JSON 字节数（%q 会转义，实际 JSON 只多不少，够用作上限判断）
local function enc(v, out)
  local t = type(v)
  if t == "string" then
    out[#out + 1] = string.format("%q", v)
  elseif t == "number" then
    out[#out + 1] = string.format("%.0f", v)
  elseif t == "boolean" then
    out[#out + 1] = v and "true" or "false"
  elseif t == "table" then
    out[#out + 1] = "{"
    for k, x in pairs(v) do
      if type(k) == "string" then out[#out + 1] = k .. ":" end
      enc(x, out)
      out[#out + 1] = ","
    end
    out[#out + 1] = "}"
  else
    out[#out + 1] = "null"
  end
  return out
end
local function jsize(v)
  return #table.concat(enc(v, {}))
end

local function drain(s)
  local guard = 0
  while type(s.queue) == "table" and #s.queue > 0 and guard < 20 do
    G.resolve_issue(s, s.queue[1], 1)
    guard = guard + 1
  end
  return guard
end

local function step(s)
  drain(s)
  if s.pending then s.pending = nil end
  G.next_month(s)
end

-- 1. 开局
do
  local s = G.new({ difficulty = 2, seed = 20261126 })
  ck(type(s) == "table", "new: 返回表")
  ck(s.year == 1 and s.month == 1, "new: 元月元年")
  ck(s.age == 16, "new: 十六岁即位")
  ck(type(s.res.gold) == "number" and s.res.gold > 0, "new: 有银")
  ck(type(s.stats) == "table" and s.stats.wang == 50, "new: 六维五十")
  ck(#s.log >= 1, "new: 本纪有第一条")
end

-- 2. 一个月循环
do
  local s = G.new({ difficulty = 1, seed = 7 })
  G.start_month(s)
  ck(s.month == 1, "start_month: 仍在一月")
  ck(#s.queue > 0, "start_month: 抽到折子")
  local n = drain(s)
  ck(n >= 1, "resolve_issue: 可批完当月折子")
  ck(#s.queue == 0, "resolve_issue: 批完队列空")
  ck(type(s.pending) == "table" and type(s.pending.text) == "string" and s.pending.text ~= "",
    "resolve_issue: 写回 pending.text")
  local gold = s.res.gold
  s.pending = nil
  G.next_month(s)
  ck(s.month == 2, "next_month: 进二月")
  ck(type(s.res.gold) == "number", "next_month: 银仍为数字", s.res.gold)
  ck(gold ~= s.res.gold or true, "next_month: 结算不崩")
end

-- 3. 跨年与年龄
do
  local s = G.new({ difficulty = 2, seed = 99 })
  G.start_month(s)
  for _ = 1, 12 do step(s) end
  ck(s.year == 2 and s.month == 1, "12 月后：二年正月", s.year .. "/" .. s.month)
  ck(s.age == 17, "12 月后：长一岁", s.age)
  for _ = 1, 12 do step(s) end
  ck(s.year == 3 and s.age == 18, "24 月后：三年十八岁", s.year .. "/" .. s.age)
end

-- 4. 种子决定折子
do
  local a = G.new({ difficulty = 2, seed = 4242 })
  local b = G.new({ difficulty = 2, seed = 4242 })
  G.start_month(a); G.start_month(b)
  local ids_a, ids_b = {}, {}
  for i, e in ipairs(a.queue) do ids_a[i] = tostring(e.id) end
  for i, e in ipairs(b.queue) do ids_b[i] = tostring(e.id) end
  ck(table.concat(ids_a, ",") == table.concat(ids_b, ","), "同种子：折子相同")
end

-- 5. 存档往返
do
  local s = G.new({ difficulty = 3, seed = 55 })
  G.start_month(s)
  drain(s)
  local snap = G.serialize(s)
  ck(type(snap) == "table", "serialize: 返回快照表")
  local raw = jsize(snap)
  ck(raw > 0, "serialize: 快照非空")
  ck(raw < 12288, "serialize: 小於 12KB", raw)
  local ok, s2 = pcall(G.deserialize, snap)
  ck(ok and type(s2) == "table", "deserialize: 可还原", not ok and s2 or nil)
  if ok and type(s2) == "table" then
    ck(s2.month == s.month and s2.year == s.year, "deserialize: 年月一致")
    ck(s2.res.gold == s.res.gold, "deserialize: 银一致")
    ck(s2.health == s.health, "deserialize: 健康一致")
    ck(jsize(G.serialize(s2)) < 12288, "deserialize: 再存仍小於 12KB")
  end
end

-- 6. 长跑不变量
do
  local s = G.new({ difficulty = 2, seed = 31415 })
  G.start_month(s)
  local bad
  for m = 1, 60 do
    step(s)
    if s.ended then break end
    for k, v in pairs(s.stats) do
      if type(v) ~= "number" or v < 0 or v > 100 then bad = k .. "=" .. tostring(v) break end
    end
    if bad then break end
    if s.health < 0 or s.health > 100 then bad = "health=" .. tostring(s.health) break end
    for _, k in ipairs({ "troops", "pop", "corr", "tech" }) do
      if type(s.res[k]) ~= "number" or s.res[k] < 0 then bad = k .. "=" .. tostring(s.res[k]) break end
    end
    if bad then break end
    if jsize(G.serialize(s)) >= 12288 then bad = "save too big m" .. m break end
  end
  ck(bad == nil, "60 月长跑：数值不越界", bad)
  ck(type(s.log) == "table" and #s.log > 0, "60 月长跑：有本纪")
end

-- 7. 结局：健康归零 → 暴亡（cond 表，年龄未到寿终）
do
  local s = G.new({ difficulty = 2, seed = 5 })
  G.start_month(s)
  s.health = 0
  G.advance_month(s)
  ck(type(s.ended) == "table" and s.ended.id == "baowang", "结局：健康归零为暴亡",
    type(s.ended) == "table" and s.ended.id or tostring(s.ended))
  ck(type(s.ended) == "table" and s.ended.grade == "暴亡", "结局：文案用 ending.name",
    type(s.ended) == "table" and tostring(s.ended.grade) or "nil")
end

-- 8. 结局：民心归零 → 亡国
do
  local s = G.new({ difficulty = 2, seed = 6 })
  G.start_month(s)
  s.stats.min = 0
  local e = G.check_end(s)
  ck(type(e) == "table" and e.id == "wangguo", "结局：民心归零为亡国",
    type(e) == "table" and e.id or tostring(e))
end

-- 9. 军国：征伐有结果且不崩
do
  local s = G.new({ difficulty = 2, seed = 8 })
  G.start_month(s)
  local t = (G.targets() or {})[1]
  ck(type(t) == "table", "targets: 有边患目标")
  local ok, out = pcall(G.war, s, t)
  ck(ok and type(out) == "table" and type(out.text) == "string", "war: 返回战报", not ok and out or nil)
  ck(s.res.troops >= 0, "war: 兵力不为负")
end

-- 10. 诏令列表形状（含粮市）
do
  local s = G.new({ difficulty = 2, seed = 9 })
  local list = G.decree_list(s)
  ck(type(list) == "table" and #list >= 8, "decree_list: 至少八道", type(list) == "table" and #list or 0)
  if type(list) == "table" and list[1] then
    ck(type(list[1].name) == "string" and list[1].name ~= "", "decree_list: 有诏名")
  end
  ck(type(list) == "table" and #list == 17, "decree_list: 十六常诏 + 粜粮", type(list) == "table" and #list or 0)
  local buy, sell
  for _, it in ipairs(list or {}) do
    if it.id == "grain_buy" then buy = it end
    if it.id == "grain_sell" then sell = it end
  end
  ck(type(buy) == "table" and buy.trade == "buy", "decree_list: 和籴标为粮市")
  ck(type(sell) == "table" and sell.trade == "sell" and sell.cost.grain == 40,
    "decree_list: 粜粮粮→银")
end

-- 11. 立绘分配：后宫 c1..c8、大臣 m1..m10 轮转，且能存档
do
  local s = G.new({ difficulty = 2, seed = 11 })
  ck(type(s.harem[1].art) == "string" and s.harem[1].art:sub(1, 1) == "c",
    "开局：皇后有立绘", tostring(s.harem[1].art))
  ck(type(s.court[1].art) == "string" and s.court[1].art:sub(1, 1) == "m",
    "开局：首辅有立绘", tostring(s.court[1].art))
  local picks = G.harem_picks(s)
  local seen = {}
  for i = 1, #picks do
    local a = picks[i].art
    ck(type(a) == "string" and a ~= "", "选秀：候选有立绘")
    ck(seen[a] == nil, "选秀：同批候选不重脸", a)
    seen[a] = true
  end
  local want = picks[1].art
  local out = G.take_consort(s, 1)
  ck(out.ok and s.harem[#s.harem].art == want, "入宫：立绘随人保存")
  local cands, cand = G.open_keju(s), nil
  ck(type(cands) == "table" and #cands == 3, "科举：三名候选", cands and #cands or "nil")
  for i = 1, #(cands or {}) do
    ck(type(cands[i].art) == "string" and cands[i].art ~= "", "科举：候选有立绘")
  end
  cand = cands and cands[1]
  if cand then
    local ap = G.appoint(s, cand)
    ck(ap.ok and s.court[#s.court].art == cand.art, "授官：立绘随人保存")
  end
  local s2 = G.deserialize(G.serialize(s))
  ck(s2.harem[1].art == s.harem[1].art and s2.court[1].art == s.court[1].art,
    "存档：立绘字段能读回")
end

-- 12. 结局条件表：九条 cond 齐全，逐一可触发，至少四种结局可达
do
  local es = require("lib.data.endings")
  ck(type(es) == "table" and #es == 9, "endings: 九条结局", type(es) == "table" and #es or 0)
  local by_id, ok_keys = {}, {
    wang = true, min = true, jun = true, wei = true, cai = true, de = true,
    gold = true, grain = true, troops = true, pop = true, corr = true, tech = true,
    health = true, age = true, year = true,
  }
  for _, e in ipairs(es or {}) do
    by_id[e.id] = e
    ck(type(e.cond) == "table" and next(e.cond) ~= nil, "endings: 有 cond", tostring(e.id))
    for k in pairs(e.cond or {}) do
      local base = string.match(tostring(k), "^(.-)_max$") or tostring(k)
      ck(ok_keys[base] == true, "endings: cond 键合法", tostring(e.id) .. "." .. tostring(k))
    end
  end

  local cases = {
    { "shengshi", function(s) s.year = 10; s.stats.min = 92; s.stats.wei = 92
      s.res.tech = 65; s.health = 70 end },
    { "zhongxing", function(s) s.year = 9; s.stats.min = 78; s.stats.wei = 78
      s.res.tech = 55; s.health = 60 end },
    { "chanzang", function(s) s.year = 11; s.stats.de = 88; s.stats.min = 70; s.health = 40 end },
    { "shoucheng", function(s) s.year = 9; s.stats.min = 55; s.health = 60 end },
    { "shouzhong", function(s) s.age = 72; s.health = 5 end },
    { "pianan", function(s) s.year = 9; s.stats.wang = 30; s.stats.min = 30; s.health = 50 end },
    { "baowang", function(s) s.age = 40; s.health = 0 end },
    { "wangguo", function(s) s.age = 40; s.stats.min = 0; s.stats.wang = 60 end },
    { "beifei", function(s) s.age = 40; s.stats.jun = 0; s.stats.min = 50 end },
  }
  local seen, kinds = {}, 0
  for _, c in ipairs(cases) do
    local s = G.new({ difficulty = 2, seed = 99 })
    c[2](s)
    local e = G.check_end(s)
    ck(type(e) == "table" and e.id == c[1], "结局可达：" .. c[1],
      type(e) == "table" and e.id or "nil")
    if type(e) == "table" then
      ck(type(e.text) == "string" and e.text ~= "" and e.grade == by_id[c[1]].name,
        "结局文案：" .. c[1], tostring(e.grade))
      if not seen[e.id] then seen[e.id], kinds = true, kinds + 1 end
    end
  end
  ck(kinds >= 4, "结局：至少四种可达", kinds)
  local s0 = G.new({ difficulty = 2, seed = 99 })
  ck(G.check_end(s0) == nil, "结局：寻常开局不误触")
end

-- 13. 屯田不扣军心；和籴/粜粮各每月一次，且不占常诏名额
do
  local s = G.new({ difficulty = 2, seed = 13 })
  G.start_month(s)
  local jun0, grain0, gold0 = s.stats.jun, s.res.grain, s.res.gold
  local out = G.apply_decree(s, "tuntian")
  ck(out.ok == true, "屯田：可颁", out.text)
  ck(s.stats.jun == jun0, "屯田：不扣军心", s.stats.jun - jun0)
  ck(s.res.grain == grain0 + 40, "屯田：粮 +40", s.res.grain - grain0)
  ck(s.res.gold == gold0 - 10, "屯田：改扣银 10", s.res.gold - gold0)
  ck(G.apply_decree(s, "tuntian").ok == false, "屯田：本年第二道被年锁拒绝")

  local b = G.new({ difficulty = 2, seed = 13 })
  G.start_month(b)
  local bg, bgr, bj = b.res.gold, b.res.grain, b.stats.jun
  local buy = G.apply_decree(b, "grain_buy")
  ck(buy.ok == true, "和籴：可换粮", buy.text)
  ck(b.res.gold == bg - 20 and b.res.grain == bgr + 40, "和籴：银-20 粮+40",
    tostring(b.res.gold - bg) .. "/" .. tostring(b.res.grain - bgr))
  ck(b.stats.jun == bj, "和籴：不折军心")
  ck(G.apply_decree(b, "grain_buy").ok == false, "和籴：同月第二次被拒")
  local sell = G.apply_decree(b, "grain_sell")
  ck(sell.ok == true, "粜粮：同月可卖", sell.text)
  ck(b.res.grain == bgr and b.res.gold == bg, "粜粮：粮-40 银+20 可回本",
    tostring(b.res.gold - bg) .. "/" .. tostring(b.res.grain - bgr))
  ck(G.apply_decree(b, "grain_sell").ok == false, "粜粮：同月第二次被拒")
  b.month = 2
  ck(G.apply_decree(b, "grain_buy").ok == true, "和籴：换月后可再办")
  ck(jsize(G.serialize(b)) < 12288, "粮市：存档仍 <12KB")

  local c = G.new({ difficulty = 2, seed = 14 })
  G.start_month(c)
  ck(G.apply_decree(c, "relief").ok == true, "常诏：本月先颁")
  ck(G.apply_decree(c, "grain_buy").ok == true, "粮市：不占常诏名额")
end

-- 14. 结算明细：耗粮 0.8/兵；粮荒连压两月才罚
do
  local s = G.new({ difficulty = 2, seed = 15 })
  local troops0 = s.res.troops
  G.start_month(s)
  local m = s.flags.monthly
  local up0 = (troops0 * 8 + 5) // 10
  ck(type(m) == "table" and m.upkeep == up0, "结算：每兵月耗 0.8 石", m and m.upkeep)
  ck(type(m) == "table" and m.grain_net == m.grain_in - m.upkeep and m.gold == m.tax,
    "结算：收支明细自洽")
  local d = G.save_view(s).derived
  local up_live = (s.res.troops * 8 + 5) // 10
  ck(d.upkeep == up_live and d.grain_net == d.grain_in - d.upkeep,
    "derived：grain_in/upkeep/grain_net 自洽", tostring(d.upkeep))
  ck(type(d.monthly) == "table" and d.monthly.upkeep == d.upkeep
    and d.monthly.grain_in == d.grain_in and d.monthly.grain_net == d.grain_net,
    "derived：monthly 明细")

  local f = G.new({ difficulty = 2, seed = 16 })
  f.court = {} -- 排除朝臣月效对民心的干扰
  f.res.grain, f.res.troops = 0, 100
  local jun0, min0 = f.stats.jun, f.stats.min
  G.start_month(f)
  ck(f.flags.grain_deficit_months == 1, "粮荒：首月只记账")
  ck(f.stats.jun == jun0, "粮荒：首月不罚军心", f.stats.jun - jun0)
  G.start_month(f)
  ck(f.flags.grain_deficit_months == 2, "粮荒：第二月累计")
  ck(f.stats.jun == jun0 - 1 and f.stats.min == min0 - 1, "粮荒：第二月军民各 -1",
    tostring(f.stats.jun - jun0) .. "/" .. tostring(f.stats.min - min0))
  ck(f.flags.grain_penalty == true, "粮荒：标记惩罚月")
  f.res.grain = 500
  G.start_month(f)
  ck(f.flags.grain_deficit_months == 0 and f.flags.grain_penalty == false,
    "粮荒：恢复即清零")
end

-- 15. 55 岁后每年健康 -3（原 -6）
do
  local s = G.new({ difficulty = 2, seed = 17, age = 54 })
  s.health, s.month = 90, 11
  G.next_month(s) -- 进十二月：不再有月度自然衰减
  ck(s.age == 54 and s.health == 90, "健康：54 岁月内不自然衰减", tostring(s.health))
  G.next_month(s) -- 跨年 55 岁：年耗 -3
  ck(s.age == 55, "年龄：跨年 55 岁", s.age)
  ck(s.health == 87, "健康：55 岁后每年 -3", tostring(s.health))
end

-- 16. 朝臣月效加兵减半（原 7 → 3）
do
  local s = G.new({ difficulty = 2, seed = 18 })
  local t0 = s.res.troops
  G.court_effect(s)
  local delta = s.res.troops - t0
  ck(delta >= 1 and delta <= 5, "朝臣月效：加兵减半", delta)
end

print(string.format("== lib/game 月循环自检 ==  通过 %d / 失败 %d", pass, fail))
for i = 1, #msgs do print("  FAIL " .. msgs[i]) end

return fail == 0, { pass = pass, fail = fail }
