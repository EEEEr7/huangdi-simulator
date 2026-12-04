# TEST-UI 缺陷修复记录（UI 重叠/截断）

来源：`docs/TEST-UI.md`（2026-12-03 试玩报告）UI-01 ~ UI-08。
改动范围：只动 `project-files/screens/*.lua` 与 `project-files/ui.lua`（本次 ui.lua 未改）。
验证：`lua tools/syntax.lua project-files` → 33 files, 0 errors；本地虚拟机截图逐屏自查（见文末）。

## 逐条结论

| 编号 | 结论 | 改法 |
| --- | --- | --- |
| UI-01 后宫档案行被框线穿 / 压「子嗣」 | 已修 | 档案框高按剩余空间分档：avail≥80 三行 h80（desc 只在此时画）、avail≥56 两行 h56、avail≥34 一行 h34、否则不画；行距 30→26、行高 28→24，4 行止于 274，子嗣 section 278/空态 296 h42 不再被压 |
| UI-02 选秀「家世」标题压列表 | 已修 | 删掉选秀分支的 `U.section(x,252,w,"家世")` + `U.body(270,h60)`；候选 desc 放进列表下方详情框（dy 按行数算、bh=min(92,342-dy)、overflow=ellipsis） |
| UI-03 名册标题压页签 | 已修 | `section y 54→78`（页签下划线 70..71 以下留 7px）、section 宽 w-150 避开右侧「共 N 人」；chip 88→98、筛选/页码文字 96→108（valign middle） |
| UI-04 后宫名册 bio 裁半句 | 已修 | bio 高 62→66（3 行）+ `overflow="ellipsis"`，超长末尾出「…」 |
| UI-05 开科 bio 裁半句 | 已修 | 同上：bio 高 82→66 + ellipsis；详情框 bh 138→116；顺带把 `origin` 列 190→150（原右对齐到 810 被画布裁掉） |
| UI-06 「在册 N 人」被分隔线穿 | 已修 | court_list `section` 宽 w→w-140；开科同类问题 `section` 宽 w→w-140 |
| UI-07 court_list 列宽 / 提示截断 | 已修 | 差遣列 60→96（容纳「兵部尚书」4 字）；画像按钮 88→96、名册右移 x+252→x+260；右下「三年一科 · 名册四百」移到 footer 带 y=462、maxw=300（414 处扣掉按钮后最多 162px，必然截断） |
| UI-08 颁诏 toast 压按钮 | 已修 | 详情框 bh 150→140、提示文字 by+120→by+112、颁诏按钮 y 390→372 h34（372..406），与 toast（414..443）留 8px |

## 未改

- 无。UI-01 ~ UI-08 均已修并复验。
- 备注（超出本次清单、未改）：左栏人物立绘/属性区未改动；`U.footer` 仍忽略 hint（既有问题，属全局行为，未扩大范围）。

## 复验截图（.tmp/）

- `v3-harem.png` 后宫主页（1 人：两行档案框，无穿线）
- `v4-harem-select.png` 选秀（无「家世」压列表，候选详情框）
- `v5-harem-2.png` 后宫 2 人（档案收成一行 h34，不压子嗣）
- `v6-harem-3.png` 后宫 3 人（档案让位，行止于 250、子嗣 278）
- `v7-courtlist.png` 臣僚主页（在册 6 人无穿线；差遣全显示；画像/名册/右下提示不截断）
- `v8-roster-wen.png` 文臣名册（标题在页签下；bio 三行带「…」）
- `v11-keju-fixed.png` 开科（共 3 人无穿线；bio 带「…」；籍贯列完整）
- `v10-decree-issue.png` 诏令颁诏（toast 与按钮上下分开，不覆盖）
