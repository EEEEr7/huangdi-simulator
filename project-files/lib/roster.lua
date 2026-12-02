-- lib/roster.lua：人物名册（700 人，分片懒加载）
-- 数据：lib/data/roster_{wen_1..4,wu_1..2,fei_1..3}.lua，每个文件 return { {...}, ... }
-- 条目字段：
--   臣：id name role=wen|wu dept office age origin faction loyalty ability wisdom martial integrity bio
--   妃：id name role=fei rank family age origin beauty talent virtue wit bio
-- 本模块只做加载/索引/派生，不含游戏规则。
local R = {}

local FILES = {
  wen = { "lib.data.roster_wen_1", "lib.data.roster_wen_2", "lib.data.roster_wen_3", "lib.data.roster_wen_4" },
  wu = { "lib.data.roster_wu_1", "lib.data.roster_wu_2" },
  fei = { "lib.data.roster_fei_1", "lib.data.roster_fei_2", "lib.data.roster_fei_3" },
}

-- 立绘池：文臣偏文、武将偏武，妃嫔单独池；id 数字散列到池内
local ART = {
  wen = { "m1", "m3", "m4", "m9", "m10", "m11", "m12", "m13", "m14", "m19" },
  wu = { "m2", "m5", "m6", "m7", "m8", "m15", "m16", "m17", "m18", "m20" },
  fei = { "c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8", "c9", "c10",
    "c11", "c12", "c13", "c14", "c15", "c16", "c17", "c18", "c19", "c20" },
}

local cache = { wen = nil, wu = nil, fei = nil }
local by_id, by_name = {}, {}

local function int(v, d)
  v = tonumber(v)
  return v and math.floor(v) or d
end

local function id_num(id)
  local n = string.match(tostring(id or ""), "(%d+)")
  return tonumber(n) or 0
end

local function str(v, d)
  if type(v) == "string" and v ~= "" then return v end
  return d or ""
end

local function clamp(v, lo, hi)
  v = int(v, lo)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function art_of(role, id)
  local pool = ART[role] or ART.wen
  local n = #pool
  if n == 0 then return "m1" end
  return pool[((id_num(id) - 1) % n) + 1]
end

-- 统一形状：缺字段补默认，属性裁 1..100
local function normalize(e, role)
  if type(e) ~= "table" then return nil end
  local id = str(e.id, "")
  if id == "" then return nil end
  local name = str(e.name, "")
  if name == "" then return nil end
  local is_fei = (role == "fei") or e.role == "fei"
  if is_fei then
    return {
      id = id, name = name, role = "fei",
      rank = str(e.rank, "才人"), family = str(e.family, "寒门"),
      age = clamp(e.age, 16, 60), origin = str(e.origin, ""),
      beauty = clamp(e.beauty, 1, 100), talent = clamp(e.talent, 1, 100),
      virtue = clamp(e.virtue, 1, 100), wit = clamp(e.wit, 1, 100),
      bio = str(e.bio, ""), art = art_of("fei", id),
    }
  end
  return {
    id = id, name = name, role = (e.role == "wu") and "wu" or "wen",
    dept = str(e.dept, (e.role == "wu") and "军" or "吏"),
    office = str(e.office, ""), age = clamp(e.age, 20, 90), origin = str(e.origin, ""),
    faction = str(e.faction, "寒门"),
    loyalty = clamp(e.loyalty, 1, 100), ability = clamp(e.ability, 1, 100),
    wisdom = clamp(e.wisdom, 1, 100), martial = clamp(e.martial, 1, 100),
    integrity = clamp(e.integrity, 1, 100), bio = str(e.bio, ""),
    art = art_of((e.role == "wu") and "wu" or "wen", id),
  }
end

local function load_role(role)
  if cache[role] then return cache[role] end
  local out = {}
  for _, mod in ipairs(FILES[role] or {}) do
    local ok, t = pcall(require, mod)
    if ok and type(t) == "table" then
      for _, e in ipairs(t) do
        local v = normalize(e, role)
        if v and not by_id[v.id] then
          out[#out + 1] = v
          by_id[v.id] = v
          if not by_name[v.name] then by_name[v.name] = v end
        end
      end
    end
  end
  cache[role] = out
  return out
end

-- 全部加载（名册页需要跨分片筛选/翻页）
function R.ensure()
  load_role("wen"); load_role("wu"); load_role("fei")
  return R
end

function R.list(role)
  role = (role == "wu" and "wu") or (role == "fei" and "fei") or "wen"
  return load_role(role)
end

function R.count(role)
  return #load_role((role == "wu" and "wu") or (role == "fei" and "fei") or "wen")
end

function R.get(id)
  R.ensure()
  return by_id[tostring(id or "")]
end

function R.find(name)
  R.ensure()
  return by_name[tostring(name or "")]
end

-- 名册页：按派系/出身筛选，返回新数组（含 in_court/in_harem 标记由调用方补）
function R.filter(role, filter)
  local src = R.list(role)
  if type(filter) ~= "string" or filter == "" or filter == "全部" then
    local out = {}
    for i, v in ipairs(src) do out[i] = v end
    return out
  end
  local out = {}
  for _, v in ipairs(src) do
    local tag = (role == "fei") and v.family or v.faction
    if tag == filter then out[#out + 1] = v end
  end
  return out
end

-- 筛选标签集合（固定顺序，供 UI 轮换）
R.FILTERS = {
  wen = { "全部", "清流", "法家", "儒门", "兵家", "豪族", "寒门", "外戚", "宗室", "边将", "方技" },
  wu = { "全部", "兵家", "寒门", "豪族", "外戚", "宗室", "边将", "清流", "法家", "方技" },
  fei = { "全部", "书香", "将门", "商贾", "寒门", "宗室", "罪臣", "医家", "乐户", "农家", "方外" },
}

function R.label(role, v)
  if type(v) ~= "table" then return "" end
  if role == "fei" then
    return tostring(v.rank or "") .. " · " .. tostring(v.family or "") .. " · " .. tostring(v.age or 0) .. " 岁"
  end
  return tostring(v.dept or "") .. (v.office ~= "" and (" · " .. v.office) or "") ..
    " · " .. tostring(v.faction or "") .. " · " .. tostring(v.age or 0) .. " 岁"
end

function R.reset()
  cache = { wen = nil, wu = nil, fei = nil }
  by_id, by_name = {}, {}
end

return R
