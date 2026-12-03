-- screens/person.lua —— 人物画像：大立绘 + 名号 + 评语
-- 数据形状（V.person）：{ kind = "c"|"m", name, sub, art, lines = { {label, value}, … }, note }
local U = require("ui")
local S = {}

local PERSONA = {
  c1 = "凤仪端方，六宫之表。",
  c2 = "艳色倾城，性颇骄纵。",
  c3 = "素心寡言，善书。",
  c4 = "胡旋善舞，来自西域。",
  c5 = "曾典宫正，英气不让须眉。",
  c6 = "年方及笄，娇憨可人。",
  c7 = "教坊出身，一曲动京城。",
  c8 = "温顺少言，侍上甚谨。",
  m1 = "清流领袖，持身甚正。",
  m2 = "行伍出身，临阵先登。",
  m3 = "三朝老臣，深谙朝局。",
  m4 = "新科俊彦，文采斐然。",
  m5 = "权倾朝野，喜怒不形于色。",
  m6 = "家无余财，铁面无私。",
  m7 = "宗室近支，养尊处优。",
  m8 = "内廷总管，善窥上意。",
  m9 = "帷幄之才，善谋不善断。",
  m10 = "椒房之亲，长袖善舞。",
}
S.PERSONA = PERSONA

function S.draw(ctx, g, V)
  local p = V.person or {}
  local hits = U.page(ctx, g, V, {
    header = true, sidebar = false, tabs = false,
    hint = "BACK 返回", right = p.kind == "c" and "后宫画像" or "臣僚画像",
  })
  local art = tostring(p.art or "")
  U.text(g, 24, 54, p.title or "人物画像", { size = "medium", maxw = 320 })
  U.hline(g, 24, 76, 300)
  if art ~= "" then
    U.portrait(ctx, g, V, art, 24, 88, 240, 300)
  else
    U.rect(g, 24, 88, 240, 300)
    U.text(g, 144, 238, "无画像", { size = "medium", align = "center", valign = "middle" })
  end

  local x, w = 288, 480
  U.text(g, x, 96, tostring(p.name or ""), { size = "large", maxw = w })
  U.text(g, x, 132, tostring(p.sub or ""), { size = "small", maxw = w })
  U.hline(g, x, 158, w)
  local lines = p.lines or {}
  local many = #lines > 5
  for i = 1, math.min(#lines, 6) do
    local it = lines[i]
    local ly = 170 + (i - 1) * (many and 26 or 30)
    U.text(g, x, ly, tostring(it[1] or ""), { size = "small", maxw = 96 })
    U.text(g, x + 104, ly, tostring(it[2] or ""), { size = many and "small" or "medium", maxw = w - 104 })
  end
  local note = tostring(p.note or PERSONA[art] or "")
  if note ~= "" then
    local ny = many and (170 + math.min(#lines, 6) * 26 + 6) or 340
    U.hline(g, x, ny, w)
    U.body(g, x, ny + 10, w, (many and 72 or 48), "评：" .. note, { size = "small" })
  end

  U.bicon(ctx, g, 24, 400, 128, 32, "act_back", "返回", {})
  U.rowhit(hits, 24, 400, 128, 32, "action", "back")
  return hits
end

return S
