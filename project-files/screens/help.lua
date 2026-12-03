-- screens/help.lua —— 御览规例：操作、数值、月流程、结局
local U = require("ui")
local S = {}

local HINT = "BACK 返回　点按「返回」亦可"

-- 每行 ≤9 个汉字（246px 内不折行、不被截断）
local LEFT = {
  { "操作", "上下移动、中间键确认" },
  { "", "触屏可直接点按" },
  { "", "返回键回上一页" },
  { "月流程", "一月一道折子" },
  { "", "月末结算税粮" },
  { "", "九十月秋收加倍" },
}
local MID = {
  { "六维", "国势 民心 军心" },
  { "", "威望 才略 德行" },
  { "国用", "银粮可透支" },
  { "健康", "每月耗损" },
  { "", "六十以下调养" },
}
local RIGHT = {
  { "诏令", "十六道每月一道" },
  { "", "颁诏立即生效" },
  { "后宫", "选秀添人" },
  { "", "临幸得嗣 立储" },
  { "军国", "征伐耗银粮" },
  { "", "和亲岁币 戍边" },
}

local function column(g, x, y, w, rows)
  local cy = y
  for i = 1, #rows do
    local r = rows[i]
    if r[1] ~= "" then
      if i > 1 then cy = cy + 6 end
      U.text(g, x, cy, r[1], { size = "medium", maxw = w })
      cy = cy + 30
    end
    U.text(g, x, cy, r[2], { size = "small", maxw = w })
    cy = cy + 24
  end
  return cy
end

function S.draw(ctx, g, V)
  local hits = U.page(ctx, g, V, {
    header = true, sidebar = false, tabs = false, hint = HINT, right = "规例",
  })
  U.text(g, 24, 52, "御览规例", { size = "medium", maxw = 300 })
  U.hline(g, 24, 74, 752)
  U.section(g, 24, 86, 240, "朝仪")
  U.section(g, 280, 86, 240, "身国")
  U.section(g, 536, 86, 240, "政务")
  column(g, 24, 120, 240, LEFT)
  column(g, 280, 120, 240, MID)
  column(g, 536, 120, 240, RIGHT)
  U.hline(g, 24, 372, 752)
  U.text(g, 24, 384, "天下之事，在一念之间。批红易，收局难。", { size = "small", maxw = 560 })
  U.bicon(ctx, g, 648, 386, 128, 32, "act_back", "返回", {})
  U.rowhit(hits, 648, 386, 128, 32, "action", "back")
  return hits
end

return S
