-- lib/rng.lua：可重放的线性同余随机数（纯 Lua、纯整数、无 ctx）
-- 设备 Lua 是 32 位整数，直接乘大常数会溢出；这里用 Park–Miller + Schrage 拆分，
-- 所有中间乘积都小于 2^31，32 位/64 位结果一致。
local RNG = {}

local M = 2147483647 -- 2^31-1（梅森素数）
local A = 16807
local Q = 127773 -- M // A
local R = 2836   -- M % A
local DEFAULT_SEED = 12345

local function norm(n)
  n = math.floor(tonumber(n) or DEFAULT_SEED) % M
  if n <= 0 then n = n + 1 end
  return n
end

function RNG.set(state, seed)
  state.rng = norm(seed)
  return state.rng
end

-- Schrage：x = A * (s % Q) - R * (s // Q)，负数补 M，不产生溢出
function RNG.next(state)
  if type(state) ~= "table" then
    error("RNG.next: state 必须是表", 2)
  end
  local s = norm(state.rng)
  local hi = s // Q
  local lo = s % Q
  local x = A * lo - R * hi
  if x <= 0 then x = x + M end
  state.rng = x
  return x
end

-- perMille ∈ [0, 1000]，返回布尔；<=0 必假，>=1000 必真
function RNG.chance(state, perMille)
  local p = math.floor(tonumber(perMille) or 0)
  local roll = RNG.next(state) % 1000
  return roll < p
end

-- 闭区间整数 [a, b]
function RNG.range(state, a, b)
  a = math.floor(tonumber(a) or 0)
  b = math.floor(tonumber(b) or 0)
  if b < a then a, b = b, a end
  return a + RNG.next(state) % (b - a + 1)
end

function RNG.pick(state, list)
  if type(list) ~= "table" or #list == 0 then return nil end
  return list[RNG.range(state, 1, #list)]
end

-- 原地洗牌（Fisher-Yates），返回同一表
function RNG.shuffle(state, list)
  if type(list) ~= "table" then return list end
  for i = #list, 2, -1 do
    local j = RNG.range(state, 1, i)
    list[i], list[j] = list[j], list[i]
  end
  return list
end

return RNG
