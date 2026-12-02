-- 名册数据自检：数量、唯一性、属性范围、bio 长度、字段完整
package.path = "project-files/?.lua;" .. package.path
local R = require("lib.roster")
R.ensure()
local fails, n = 0, 0
local function ck(cond, msg)
  n = n + 1
  if not cond then fails = fails + 1; print("FAIL " .. msg) end
end
local function ids(role)
  local seen, names = {}, {}
  for _, r in ipairs(R.list(role)) do
    ck(not seen[r.id], "dup id " .. tostring(r.id))
    ck(not names[r.name], "dup name " .. tostring(r.name))
    seen[r.id], names[r.name] = true, true
    for _, k in ipairs({ "loyalty", "ability", "wisdom", "martial", "integrity" }) do
      if role ~= "fei" then ck(type(r[k]) == "number" and r[k] >= 1 and r[k] <= 100, r.id .. " " .. k) end
    end
    for _, k in ipairs({ "beauty", "talent", "virtue", "wit" }) do
      if role == "fei" then ck(type(r[k]) == "number" and r[k] >= 1 and r[k] <= 100, r.id .. " " .. k) end
    end
    local bio = tostring(r.bio or "")
    local bl = utf8.len(bio) or #bio
    ck(bl >= 30 and bl <= 120, (r.id or "?") .. " bio len " .. bl)
    ck(type(r.art) == "string" and r.art ~= "", (r.id or "?") .. " art")
  end
end
ids("wen"); ids("wu"); ids("fei")
ck(R.count("wen") == 260, "wen count " .. R.count("wen"))
ck(R.count("wu") == 140, "wu count " .. R.count("wu"))
ck(R.count("fei") == 300, "fei count " .. R.count("fei"))
print(string.format("roster: %d checks, %d fail", n, fails))
os.exit(fails == 0 and 0 or 1)
