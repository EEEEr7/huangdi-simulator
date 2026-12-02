# 交付报告：皇帝成长计划 1.2.0

- 生成时间：2026-12-02 07:35:48（UTC）
- 结论：**通过**（FAIL=0，MISSING=0）
- 一句话：1.2.0 工程/zip/xtapp 一致，测试 47 项与打包校验 FAIL=0，待真机点测

## 证据

| 项 | 结果 | 实际输出 |
|---|---|---|
| 工程 manifest | PASS | 皇帝成长计划 1.2.0 api=2.26 |
| 入口脚本存在 | PASS | D:\workspace\XTApp AI\huangdi-simulator\project-files\index.lua |
| preload_assets 都有 XIC | PASS | 1 项 |
| Studio 导入器能读 | PASS | files=22 assets=32 |
| zip 内 assets 非 0 | PASS | assets=32，manifest 预加载 1 |
| Studio 工程校验无 error | PASS | 0 error |
| zip 与工程 manifest 一致 | PASS | zip=huangdi-growth-4b7e1c9a@1.2.0 工程=huangdi-growth-4b7e1c9a@1.2.0 |
| .xtapp 头部合法 | PASS | header.totalSize=418246 实际=418246 |
| .xtapp 与工程 manifest 一致 | PASS | xtapp=huangdi-growth-4b7e1c9a@1.2.0 工程=huangdi-growth-4b7e1c9a@1.2.0 |
| 命令：cd .. && lua tests/run.lua | PASS | exit=0   endings.lua  OK   9 个 / 必备 8 名齐全 ⏎ ------------------------------------------------ ⏎ 全绿：5/5 文件，2395 项检查全部通过 ⏎ == lib/game 月循环自检 ==  通过 47 / 失败 0 ⏎ ==================================================== ⏎ ALL PASS |
| 命令：cd ..\.. && node tools/verify-all-zips.mjs | PASS | exit=0 OK    files=  7 assets= 38  远山时钟_u-47ed8064_2.9_0.1.8.zip ⏎ OK    files=  9 assets= 35  Yuanshan_u-dc896a0c_2.9_0.1.7.zip ⏎ OK    files=  8 assets= 43  霓虹时钟_u-3c7f9a21_2.9_0.1.2.zip ⏎ OK    files=  8 assets= 43  Neon Time_neon_time_en-9b4d2c71_2.9_1.0.1.zip ⏎  ⏎ TOTAL=729 OK=190 WARN=7 FAIL=0 SKIP=532 CONFLICTS=0 LINT_WARN=109 |
| 复现路径 | PASS | 本地虚拟机 http://127.0.0.1:41994 → 开始新政 → 后宫选秀 → 画像；臣僚 → 开科/任命 → 画像 |
| 未验证风险 | PASS | 未上真机（F:\XTApps 未挂载）；设备 32 位随机数仅虚拟机验证；英文分支未做 |
| 一句话结论 | PASS | 1.2.0 工程/zip/xtapp 一致，测试 47 项与打包校验 FAIL=0，待真机点测 |

## 复现路径

本地虚拟机 http://127.0.0.1:41994 → 开始新政 → 后宫选秀 → 画像；臣僚 → 开科/任命 → 画像

## 未验证风险

未上真机（F:\XTApps 未挂载）；设备 32 位随机数仅虚拟机验证；英文分支未做
