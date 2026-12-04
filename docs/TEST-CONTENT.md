# 《皇帝成长计划》文案 / 素材审计报告

- 审计对象：`project-files/` 下 33 个 `.lua`（共 5086 行）与 `assets/` 下 374 个 `.xic`
- 方式：只读；Python 逐字符 `encode('gb2312')`、事件/诏令数据解析、素材 basename 与代码引用集合比对
- 结论口径：阻断级 = 会显示方框、缺图、内容错到影响判断；建议级 = 截断、死数据、命名/版本不一致
- **总结：阻断级 0 条 / 建议级 8 条**（可定位问题点：截断 20 处、孤儿素材 78 个、缺场景 5 个、health 文案缺失 5 处、乱码注释 5 处、错别字 4 处、版本号 1 处）

---

## 1. GB2312 外汉字（显示方框风险）

扫描 33 个 `.lua`，对每个非 ASCII 字符做严格 `encode('gb2312')`，仅排除 `— · ▲ ▼`。共 **5 处失败，全部位于注释，0 处在显示字符串**，因此不会出现用户可见方框。

| # | 文件:行:列 | 字符 | 所在行 |
|---|---|---|---|
| 1 | `lib/game.lua:163:18` | U+2194 `↔` | `-- ---------- 名册 ↔ 朝/宫 条目 ----------` |
| 2 | `lib/rng.lua:2:38` | U+2013 `–` | `-- 设备 Lua 是 32 位整数…Park–Miller + Schrage` |
| 3 | `lib/data/roster_fei_2.lua:2:30` | U+2013 `–` | `-- 南北朝、隋、唐，f101–f200` |
| 4 | `lib/data/roster_fei_3.lua:2:22` | U+2013 `–` | `-- …，f201–f300` |
| 5 | `lib/data/roster_wu_1.lua:1:23` | U+2013 `–` | `-- 武将名册：先秦至南北朝，id w261–w330` |

说明：`↔` 与 `–` 不在任务给定的例外集内，但均在 `--` 注释中，不进入 `g.text`；无用户可见影响。

---

## 2. 长文本截断（U.text / U.row 的 maxw）

判定按任务口径（小号字约 20px/汉字、10px/ASCII），并对照 `U.fit`（`ui.lua:83-96`）与 `U.row` 单元格宽度（`ui.lua:295-314`）。以下 20 条为确定性或可复现的溢出；事件选项 hint 最长 160px（cell 250）、诏令 hint 最长 200px（cell 300）、事件结果文案最长 320px（toast/近事 maxw≥400/524），这三类**不截断**，不计入。

| # | 位置 | 预览 / 数据 | 宽度 vs 上限 |
|---|---|---|---|
| 1 | `screens/court_list.lua:86-87` | `"三年一科 · 名册四百"` | 8 汉字=160 > maxw 150（加中点/空格约 190） |
| 2 | `screens/roster.lua:15` + `lib/data/roster_fei_3.lua:90` | `叶赫那拉·杏贞` | 7 字=140 > 104 |
| 3 | `screens/roster.lua:15` + `lib/data/roster_fei_3.lua:92` | `叶赫那拉·静芬` | 140 > 104 |
| 4 | `screens/roster.lua:15` + `lib/data/roster_fei_3.lua:93` | `郭布罗·婉容` | 6 字=120 > 104 |
| 5 | `screens/roster.lua:15` + `lib/data/roster_fei_3.lua:94` | `额尔德特·文绣` | 7 字=140 > 104 |
| 6 | `screens/roster.lua:26` + `lib/data/roster_wen_4.lua:7` | 官职 `翰林学士承旨` | 6 字=120 > 108 |
| 7 | `screens/roster.lua:26` + `lib/data/roster_wen_4.lua:8` | 官职 `翰林学士承旨` | 120 > 108 |
| 8 | `screens/roster.lua:26` + `lib/data/roster_wen_4.lua:17` | 官职 `翰林学士承旨` | 120 > 108 |
| 9 | `screens/roster.lua:26` + `lib/data/roster_wen_4.lua:13` | 官职 `参议中书省事` | 120 > 108 |
| 10 | `screens/roster.lua:25` + `lib/data/roster_wu_2.lua:50` | 姓名 `完颜陈和尚` | 5 字=100 > 80 |
| 11 | `screens/roster.lua:25` + `lib/data/roster_wu_2.lua:51` | 姓名 `纥石烈志宁` | 100 > 80 |
| 12 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:5` | 差遣 `御史中丞` | 80 > 60 |
| 13 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:6` | 差遣 `礼部尚书` | 80 > 60 |
| 14 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:11` | 差遣 `中书左丞` | 80 > 60 |
| 15 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:14` | 差遣 `刑部尚书` | 80 > 60 |
| 16 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:18` | 差遣 `侍讲学士` | 80 > 60 |
| 17 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:15` | 差遣 `中书右丞相` | 100 > 60 |
| 18 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:7` | 差遣 `翰林学士承旨` | 120 > 60 |
| 19 | `screens/court_list.lua:42` + `lib/data/roster_wen_4.lua:13` | 差遣 `参议中书省事` | 120 > 60 |
| 20 | `screens/ending.lua:56` + `lib/game.lua:453` | 结局时 `push_log("——" .. ended.text)`，`endings.lua` 9 段结局文本宽 520–860 | > maxw 336 |

补充（同属截断，未计入 20 条）：
- `screens/harem.lua:56-60`：子嗣行 `name + 岁 + 生母 + 才具 + 【储君】`，`maxw = w-160 = 364`；生母为 `叶赫那拉·杏贞` 这类 7 字名且立储时约 430px，必截断。
- `screens/ending.lua:56` 的 `"· "` 前缀使可用宽度再少 30px，结局文本截断更明显。
- `ui.lua:556` toast 的 `maxw = tw-20`（`tw=min(measure+28,420)`）在文本超过 400px 时会截断；当前事件结果最长 320px，暂不触发，但属于潜在点。

---

## 3. 素材一致性

### 3.1 代码引用但 assets 不存在

**直接引用缺失 0 个。** 核对集合：
- `U.icon/U.ibtn` 直接 key：`ui_act_play`、`ui_act_book`、`ui_act_help`（`screens/title.lua:86-90`），全部存在。
- `U.bicon` 18/24 变体（`ui.lua:358-379`）：`ui_act_{right,book,portrait,roster,seal,play,ok,back,coin,sword,fan,heart,crown,castle,levy}_24`、`ui_act_{back,ok,left,right,portrait}_18`，全部存在。
- 固定图标：`ui_st_*_18`（`ui.lua:20-25`）、`ui_tab_*_24`（`ui.lua:38-42`）、`ui_act_heart_16/ui_st_min_16/ui_st_guo_16`（`ui.lua:419-421`），全部存在。
- 立绘：`m1-m120`、`c1-c120` 全量存在；`p_emp`、`p_emp_old` 存在（`ui.lua:511` 按年龄切换）。
- 场景（渲染实际使用）：`t_throne`、`e_end`、`s_audience`、`s_harem` 与 court tag 映射的 `s_flood/s_famine/s_harem/s_court/s_mystery/s_war/s_omen/s_reform`，全部存在。

### 3.2 数据里的 scene 缺失（死数据，不显示缺图）

`events.lua` 的 `scene` 字段共 10 个 key，其中 5 个 assets 不存在：**`s_collapse`（3 条）、`s_treasury`（8 条）、`s_hunt`（2 条）、`s_prosper`（2 条）、`s_keju`（1 条）**；`endings.lua` 另用 `s_prosper/s_court/s_collapse`，其中 2 个缺失。

但渲染层不读事件/结局自带的 `scene`：
- `screens/court.lua:13-17` 用 tag→SCENE 映射（天灾→`s_flood`、人祸→`s_famine`、后宫→`s_harem`、朝争→`s_court`、奇案→`s_mystery`、边患→`s_war`、祥瑞→`s_omen`、变法→`s_reform`）；
- `screens/court.lua:95` 无折子时用 `s_audience`；
- `screens/ending.lua:39` 固定 `U.gray(..., "e_end", ...)`；
- `screens/harem.lua:79` 固定 `s_harem`。

因此这 5 个缺失 key 是**死字段/未接入**，不会出现空框；建议二选一：补图并接入，或从数据中删掉以免误导。

### 3.3 孤儿素材（存在但无引用）

按上面的引用集合重算，**78 个**，分组如下：

| 组 | 数量 | 明细 |
|---|---:|---|
| 人物立绘 | 1 | `p_empress` |
| 翻页图标 | 8 | `ui_act_page_up`、`ui_act_page_down` 及各自 `_16/_18/_24`（全项目无引用） |
| act 图标未用基础图 | 13 | `ui_act_{back,castle,coin,crown,fan,heart,left,ok,portrait,right,roster,seal,sword}` |
| act 图标未用 `_16` | 16 | `ui_act_{back,book,castle,coin,crown,fan,help,left,levy,ok,play,portrait,right,roster,seal,sword}_16` |
| act 图标未用 `_18` | 8 | `ui_act_{castle,coin,crown,fan,heart,help,levy,sword}_18` |
| act 图标未用 `_24` | 1 | `ui_act_help_24` |
| 六维图标 | 16 | `ui_st_{cai,de,guo,jun,min,wei}` 基础图；`_16` 仅 `cai/de/jun/wei` 未用；`_24` 全部未用 |
| 页签图标 | 15 | `ui_tab_{court,decree,harem,courtlist,war}` 基础图、`_16`、`_18`（实际只用 `_24`） |

原因：`U.bicon` 只解析 `_18/_24`；`U.STATS` 固定 `_18`；`U.TABS` 固定 `_24`；header 固定 `_16` 三枚；title 只用 `play/book/help` 基础图。其余尺寸变体从无调用。

---

## 4. 文案一致性

### 4.1 选项后果与 effects 键：通过

- `events.lua`：40 条事件 / 120 条 choice，**120/120** 均有 `label + hint + effect`；hint 中的键、符号、数值与 `effect` 逐条完全一致，**0 处不一致**；无未知 effect 键；tag 均在 8 类内。
- `decrees.lua`：16 条诏令，hint 写的是 `cost + effect` 的净变化，**16/16** 完全一致（例：`mint` cost gold=10 + effect gold=40 → hint `银+30`；`market` cost 20 + effect +15 → `银-5`）。

### 4.2 RES label 不齐：health 无标签（5 处）

- `lib/game.lua:8-11`：`STAT_KEYS` 六维 + `RES_KEYS` 六项，`RES_LABEL` **没有 `health`**。
- `lib/game.lua:337-345` 的 `fmt_fx` 只遍历 `STAT_KEYS` 和 `RES_KEYS`，**没有 health 分支**。
- 受影响内容：
  - `events.lua:224` 整宫 `health=-3`
  - `events.lua:231` 选秀 `health=-3`
  - `events.lua:233` 缓议 `health=+1`
  - `events.lua:314` 试丹 `health=+3`
  - `decrees.lua:20` 巡狩 `health=-3`
- 实际表现：选择后 `G.resolve_issue`（`game.lua:343-366`）用 `fmt_fx(out.effects)` 拼结果，以上 4 条事件的批红结果与日志只显示银/粮/国势等，**健康变化完全不显示**；玩家只能从顶栏数字自己发现。诏令 `apply_decree` 只回“诏令已下：名”，巡狩的健康-3 仅 hint 可见。
- 命名不统一：hint 用“健”，顶栏/结算用“健康”。建议在 `RES_LABEL`/`fmt_fx` 补 `health`，或把 health 并入 STAT 显示。

### 4.3 错别字（抽样，未完成 10 条）

已确认 3 个词、4 处：

| # | 文件:行 | 原文 | 应为 | 说明 |
|---|---|---|---|---|
| 1 | `lib/data/roster_wen_4.lua:7` | 赵孟俯 | 赵孟頫 | 元代书画家，名用“頫” |
| 2 | `lib/data/roster_fei_3.lua:39` | 赵孟俯之妻 | 赵孟頫之妻 | 同上，管道升条 |
| 3 | `lib/data/roster_wu_1.lua:21` | 王赫 | 王龁 | 秦将王龁，长平之战事可对 |
| 4 | `lib/data/roster_wu_1.lua:26` | 陈希 | 陈豨 | 周勃传“击破韩王信、陈豨” |

> 其余 6 条常用错别字（己/已、侯/候、赈/振、籍/藉等）尚未完成逐条人工复核，本节标注**部分完成**；不影响 4.1/4.2 的结论。

---

## 5. manifest.json 与 index.lua

| 项 | manifest | 代码/资产 | 结论 |
|---|---|---|---|
| `api` | `"2.26"` | `index.lua` 无 api 声明；项目内仅 `app/assets.lua:15` 注释提到 api | 与 ceo/coder/designer/huang 等同类 app 的 `2.26` 一致，**通过** |
| `entry` | `"index.lua"` | `project-files/index.lua` 存在（864 行） | **通过** |
| `version` | `"1.3.3"` | `screens/title.lua:94` 页脚 `U.footer(..., "v1.2")` | **不一致**：标题页显示 v1.2，manifest 是 1.3.3 |
| `preload_assets` | `["app_icon_s"]` | `assets/app_icon_s.xic` 存在 | **通过** |
| `app_icon_s` | `"app_icon_s"` | 同上 | **通过** |

说明：XTApp manifest 的 `api` 按同类工程惯例是字符串（`"2.26"`），不是数字；此处无类型问题。`index.lua` 不自带版本号，无需对照。唯一问题是标题页脚版本号落后。

---

## 总结

- **阻断级 0 条**：无用户可见 GB2312 方框；无代码直接引用缺失素材；无 preload 缺 key；无选项后果键缺失。
- **建议级 8 条**：
  1. GB2312 外字符 5 处，全在注释（不影响显示）
  2. 文本截断 20 处（court_list 静态行、roster 姓名/官职列、court_list 差遣列、ending 本纪）
  3. 事件/结局数据引用 5 个不存在的 scene（死数据，渲染层未接入）
  4. 孤儿素材 78 个（69 个 UI 尺寸变体 + 8 个翻页图标 + `p_empress`）
  5. `fmt_fx`/`RES_LABEL` 缺 health，4 条事件 + 巡狩的健康变化不显示
  6. “健/健康”命名不统一
  7. 错别字 3 词 4 处（赵孟俯、王赫、陈希）
  8. 标题页脚 `v1.2` 与 manifest `1.3.3` 不一致
