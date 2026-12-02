# 交付报告：皇帝成长计划 1.2.2

- 生成时间：2026-12-02 10:05:46（UTC）
- 结论：**通过**（FAIL=0，MISSING=0）
- 一句话：1.2.2 修军国详情标题压线并补商城素材与提审

## 证据

| 项 | 结果 | 实际输出 |
|---|---|---|
| 工程 manifest | PASS | 皇帝成长计划 1.2.2 api=2.26 |
| 入口脚本存在 | PASS | D:\workspace\XTApp AI\huangdi-simulator\project-files\index.lua |
| 入口脚本无 BOM | PASS | 无 BOM |
| Lua VERSION 常量等于 manifest.version | PASS | 无 VERSION 常量，不适用 |
| preload_assets 都有 XIC | PASS | 1 项 |
| Studio 导入器能读 | PASS | files=22 assets=32 |
| zip 内 assets 非 0 | PASS | assets=32，manifest 预加载 1 |
| zip 素材与工程 assets 一致 | PASS | 32 项，一一对应 |
| Studio 工程校验无 error | PASS | 0 error |
| zip 与工程 manifest 一致 | PASS | zip=huangdi-growth-4b7e1c9a@1.2.2 工程=huangdi-growth-4b7e1c9a@1.2.2 |
| .xtapp 头部合法 | PASS | header.totalSize=420710 实际=420710 |
| .xtapp 与工程 manifest 一致 | PASS | xtapp=huangdi-growth-4b7e1c9a@1.2.2 工程=huangdi-growth-4b7e1c9a@1.2.2 |
| 命令：cd /d D:\workspace\XTApp_AI_huangdi 2>nul || cd /d "D:\workspace\XTApp AI\huangdi-simulator" && lua tests/run.lua && python tools/check_side_panel.py | PASS | exit=0 全绿：5/5 文件，2395 项检查全部通过 ⏎ == lib/game 月循环自检 ==  通过 47 / 失败 0 ⏎ ==================================================== ⏎ ALL PASS ⏎ left-column mean diff = 28.98 ⏎ [PASS] ������ѡ�������л� |
| 复现路径 | PASS | preview 41994：开始→后宫→选秀→下移 |
| 未验证风险 | PASS | 未上真机；英文分支未做 |
| 一句话结论 | PASS | 1.2.2 修军国详情标题压线并补商城素材与提审 |

## 复现路径

preview 41994：开始→后宫→选秀→下移

## 未验证风险

未上真机；英文分支未做
