---
name: commit-kit
description: 在 npm Git 仓库初始化 Commitizen、Husky 和 Commitlint，或迁移旧版 commit-kit 的 ghooks 和 validate-commit-msg。用于 commit-kit init 或明确要求配置提交规范时，不用于日常提交或撰写提交信息。
---

用户要求初始化或升级时，在目标 Git 仓库的主工作树中执行 `node "<技能目录>/scripts/commit-kit.cjs" init`。将 `<技能目录>` 替换为本文件所在目录的绝对路径，工作目录保持在目标仓库。

脚本保留原有 11 种类型、可选 scope 和标题 100 字符限制。遇到自定义规则、钩子或包管理器冲突时报告原因，不强制覆盖。

脚本检查仓库根目录的 .gitignore，缺少有效规则时补充 node_modules/。若 Git 已跟踪其中的文件，转达警告，不自动取消跟踪。成功后提醒用户检查 .gitignore、package.json、锁文件、commitlint.config.cjs 和 .husky/commit-msg，暂存后用 `npx cz` 提交。不要自动暂存或提交。
