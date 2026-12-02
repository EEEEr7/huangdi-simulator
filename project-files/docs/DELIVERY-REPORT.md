# 交付报告：皇帝成长计划 1.3.0

- 生成时间：2026-12-02 12:23:21（UTC）
- 结论：**通过**（FAIL=0，MISSING=0）
- 一句话：1.3.0：700 人名册与科举授官接入，测试全绿

## 证据

| 项 | 结果 | 实际输出 |
|---|---|---|
| 工程 manifest | PASS | 皇帝成长计划 1.3.0 api=2.26 |
| 入口脚本存在 | PASS | D:\workspace\XTApp AI\huangdi-simulator\project-files\index.lua |
| 入口脚本无 BOM | PASS | 无 BOM |
| Lua VERSION 常量等于 manifest.version | PASS | 无 VERSION 常量，不适用 |
| preload_assets 都有 XIC | PASS | 1 项 |
| Studio 导入器能读 | PASS | files=34 assets=54 |
| zip 内 assets 非 0 | PASS | assets=54，manifest 预加载 1 |
| zip 素材与工程 assets 一致 | PASS | 54 项，一一对应 |
| Studio 工程校验无 error | PASS | 0 error |
| zip 与工程 manifest 一致 | PASS | zip=huangdi-growth-4b7e1c9a@1.3.0 工程=huangdi-growth-4b7e1c9a@1.3.0 |
| .xtapp 头部合法 | PASS | header.totalSize=888586 实际=888586 |
| .xtapp 与工程 manifest 一致 | PASS | xtapp=huangdi-growth-4b7e1c9a@1.3.0 工程=huangdi-growth-4b7e1c9a@1.3.0 |
| 命令：cd .. && lua tests/run.lua | PASS | exit=0   endings.lua  OK   9 个 / 必备 8 名齐全 ⏎ ------------------------------------------------ ⏎ 全绿：5/5 文件，2395 项检查全部通过 ⏎ == lib/game 月循环自检 ==  通过 50 / 失败 0 ⏎ ==================================================== ⏎ ALL PASS |
| 命令：cd .. && lua tools/check_roster.lua | PASS | exit=0 roster: 6003 checks, 0 fail |
| 复现路径 | PASS | http://127.0.0.1:41994/ 开始新政→臣僚→名册→选人→任命；后宫→名册→选入 |
| 未验证风险 | PASS | 未上真机；700 人名册只抽查；1.3.0 未重新提审 |
| 一句话结论 | PASS | 1.3.0：700 人名册与科举授官接入，测试全绿 |

## 复现路径

http://127.0.0.1:41994/ 开始新政→臣僚→名册→选人→任命；后宫→名册→选入

## 未验证风险

未上真机；700 人名册只抽查；1.3.0 未重新提审
