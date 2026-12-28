# K7s Arsenal

可通过 `npx` 安装的 Agent Skill 集合，也提供本地部署的 MCP 服务。每个可安装 Skill 都位于仓库的 `skills/<名称>/` 目录下，无需克隆仓库或手动复制文件。

## 快速安装

### 环境要求

- Node.js 18 或更高版本。
- 支持项目级或用户级 Agent Skills 的 Kimi Code。

### 查看可安装的 Skill

```bash
npx --yes github:wnz27/K7s-Arsenal --list
```

### 安装到当前项目

在目标项目根目录执行：

```bash
npx --yes github:wnz27/K7s-Arsenal gamefx
```

文件会安装到当前项目的 `.agents/skills/`。也可以显式指定项目路径：

```bash
npx --yes github:wnz27/K7s-Arsenal gamefx --project /path/to/project
```

### 安装到用户级目录

```bash
npx --yes github:wnz27/K7s-Arsenal gamefx --user
```

文件会安装到 `~/.agents/skills/`，可在支持用户级 Skill 的项目中使用。

### 更新或重新安装

为避免静默覆盖本地改动，目标文件已存在时安装会停止。确认替换后执行：

```bash
npx --yes github:wnz27/K7s-Arsenal gamefx --force
```

用户级安装需要同时加上 `--user`。`--force` 只覆盖同名 Skill 及其命令文件，不影响其他 Skill。

安装或更新后，在 Kimi Code 中执行 `/reload` 刷新 Skill 列表。

## 可用 Skill

| Skill | 说明 |
|---|---|
| [`commit-kit`](skills/commit-kit/SKILL.md) | 为 npm 项目配置交互式提交和提交信息校验，支持迁移旧版 commit-kit |
| [`decision-handoff`](skills/decision-handoff/SKILL.md) | 任务需要用户决策时，通过 [Msg Tool](msg_tool/docs/DEPLOYMENT.md) MCP 提交选项并等待答复 |
| `gamefx` | 34 个游戏动效、系统机制与性能可视化命令 |
| [`k7-ablation`](skills/k7-ablation/SKILL.md) | 用单机制消融实验精简 diff、PR 或指定范围，依据行为、失败场景与成本决定删留 |
| [`tech-write`](skills/tech-write/README.md) | 《技术写作手册》蒸馏的 13 张能力卡：动笔定位、成稿工作流、质量自评、排版、审稿脱敏、传播、翻译、写书工程等 |

## MCP

[`k7_translater`](mcps/k7_translater/README.md) 通过 stdio 提供本地文本翻译能力，供本机支持 MCP 的 Agent 使用。安装依赖和接入方式见链接中的说明。

## Commit Kit

[`commit-kit`](skills/commit-kit/SKILL.md) 用 Commitizen 引导填写提交信息，通过 Husky 的 `commit-msg` 钩子运行 Commitlint。也可迁移旧版 commit-kit 的默认 `ghooks` 和 `validate-commit-msg` 配置。

### 安装与初始化

在使用 npm 的 Git 仓库主工作树根目录安装 Skill：

```bash
npx --yes github:wnz27/K7s-Arsenal commit-kit
```

安装只复制 Skill 文件。刷新 Skill 列表后，告诉 Agent「使用 commit-kit 初始化当前仓库的提交规范」。也可以直接运行项目内的脚本：

```bash
node .agents/skills/commit-kit/scripts/commit-kit.cjs init
```

初始化会安装开发依赖、配置 `prepare` 脚本并启用 Husky。请检查 `package.json`、npm 锁文件、`commitlint.config.cjs`、`.husky/commit-msg` 和 `.gitignore` 的变更。脚本会按需补充 `node_modules/` 忽略规则，遇到冲突的提交规则、钩子或包管理器时会停止并说明原因。

### 提交

确认变更并手动暂存后，运行 `npx cz`。普通提交标题格式为 `type(scope): 描述`，可省略 `(scope)`，整行最多 100 个字符。例如 `feat(cli): 支持项目级安装` 或 `docs: 更新安装说明`。支持的 11 种类型见 [校验规则](skills/commit-kit/assets/commitlint.config.cjs)。

## K7 Ablation

[`k7-ablation`](skills/k7-ablation/SKILL.md) 用消融实验简化代码：每次移除、内联、合并或替换一个机制，对比用户行为、失败场景与实际成本，判断它应该删除、保留还是待验证。目标是减少需要理解和维护的概念，同时守住原任务的行为与契约。

### 安装

在目标项目根目录执行：

```bash
npx --yes github:wnz27/K7s-Arsenal k7-ablation
```

安装位置为 `.agents/skills/k7-ablation/SKILL.md`。需要用户级安装时加 `--user`；更新时加 `--force`。安装或更新后，在 Kimi Code 中执行 `/reload`。

### 使用

向 Agent 明确指定 `k7-ablation`、目标范围，以及是仅评估还是直接精简，例如：

```text
使用 k7-ablation 精简当前未提交改动，保持现有行为和公开接口，直接完成并验证。
使用 k7-ablation 审查当前分支相对 main 的改动，仅评估，不修改正式源码。
使用 k7-ablation 评估 src/cache/ 的缓存机制，对比相关输入、失败场景和实际成本。
```

分支示例中的 `main` 应替换为实际目标分支；目录示例也应替换为实际路径。未指定范围时，默认检查当前变更。

### 工作方式与交付

按「明确责任 → 建立基线 → 单机制实验 → 证据取舍 → 验证与退役」执行：

- **保住行为**：先明确输入输出、公开契约和必要的失败防护。安全、数据完整性和恢复机制须验证对应失败场景。
- **逐项取舍**：每次只改变一个机制，根据证据决定删除、合并、替换、保留或待验证；单次调用或测试通过都不足以单独支持删除。
- **检查根因与职责**：沿调用和数据流识别症状补丁，必要时局部拆分多职责函数，保持行为、接口与任务范围。
- **遵循范围**：仅评估时在隔离副本中实验；授权精简时落实最小改动，保护用户已有工作，并检查本次改动产生的孤立项和旧入口。
- **说明证据**：交付候选取舍表、实际检查结果、同范围 diff 前后统计、相关成本变化与未验证边界；没有实测的数据明确标为未测量。

## GameFX

GameFX 覆盖 [Game Development Cheat Sheet](https://gamedev-cheatsheet.com/) 的完整 34 个条目。调用对应命令后，Agent 会读取独立配方，在当前项目中制作可运行、可调参、可验证的实现，而不只是返回概念解释或提示词。

### 功能

- **34 个独立命令**：覆盖 3D & Rendering、Game feel、Systems、Performance 四章。
- **真实机制与可视化**：实现射线检测、寻路、对象池、固定时间步等实际逻辑，并提供可观察的动画或调试层。
- **适配现有项目**：优先沿用目标项目的引擎、语言、渲染循环、依赖和代码约定。
- **独立演示**：没有现有工程且未指定技术栈时，可生成使用原生 Canvas 2D 或 WebGL 的单文件 HTML。
- **完整制作配方**：每个条目包含核心规则、动效分镜、常见错误和验收标准。
- **可信性能数据**：性能指标来自真实测量或内部状态；教学模拟数据必须明确标注。

### 使用

直接输入动效命令：

```text
/gamefx-screen-shake
```

也可以在命令后补充引擎、交互或视觉要求：

```text
/gamefx-pathfinding 制作一个可以切换障碍物的 A* 网格演示
/gamefx-particle-system 使用现有项目的引擎实现火花和烟雾
```

### 3D & Rendering

| 命令 | 功能 |
|---|---|
| `/gamefx-raycasting` | 射线检测、最近命中、命中点和法线 |
| `/gamefx-normals` | 动态法线、光照、反弹和坡度判断 |
| `/gamefx-lod` | 多级网格、距离切换和滞回 |
| `/gamefx-frustum-culling` | 相机视锥、包围体测试和剔除计数 |
| `/gamefx-fragment-shader` | UV、时间 uniforms、程序化图案和片元放大镜 |
| `/gamefx-billboarding` | 面向相机的血条、名字和竖直精灵 |
| `/gamefx-quaternions` | 四元数短弧插值和欧拉角对照 |
| `/gamefx-z-fighting` | 深度冲突、几何偏移和 polygon offset |

### Game feel

| 命令 | 功能 |
|---|---|
| `/gamefx-delta-time` | 帧率无关移动、计时和指数平滑 |
| `/gamefx-coyote-time` | 离地宽限和晚按跳跃 |
| `/gamefx-easing` | 缓动曲线和同步运动轨道 |
| `/gamefx-screen-shake` | trauma 驱动、连续噪声和轻重击震动 |
| `/gamefx-squash-and-stretch` | 速度拉伸、落地压扁和面积保持 |
| `/gamefx-camera-deadzone` | 相机死区、边缘补偿和世界边界 |
| `/gamefx-input-buffering` | 早按记录、动作排队和缓冲倒计时 |
| `/gamefx-acceleration-and-friction` | 加速度、减速度和反向制动 |
| `/gamefx-hit-stop` | 局部命中冻结和独立时间域 |
| `/gamefx-invincibility-frames` | 无敌帧、伤害保护、闪烁和击退 |

### Systems

| 命令 | 功能 |
|---|---|
| `/gamefx-object-pooling` | 对象预分配、复用槽位和耗尽策略 |
| `/gamefx-state-machine` | 显式状态转移、状态图和无效事件 |
| `/gamefx-hitbox-hurtbox` | 攻击盒、受击盒、有效帧和挥击去重 |
| `/gamefx-pathfinding` | A* 搜索、启发式、扩展计数和路径回溯 |
| `/gamefx-particle-system` | 粒子发射、生命周期曲线和对象池 |
| `/gamefx-fixed-timestep` | 固定时间步、累加器和渲染插值 |
| `/gamefx-steering-behaviors` | seek、arrive、separation 转向行为 |
| `/gamefx-tunneling` | 端点重叠与扫掠碰撞对照 |
| `/gamefx-seeded-noise` | 种子噪声、多 octave 地形和确定性重建 |

### Performance

| 命令 | 功能 |
|---|---|
| `/gamefx-frame-budget` | 分系统计时、慢帧和帧预算可视化 |
| `/gamefx-draw-calls` | GPU instancing 和真实绘制调用统计 |
| `/gamefx-spatial-partitioning` | 空间网格、候选对和精确碰撞 |
| `/gamefx-overdraw` | 透明叠加、逐像素层数和热力图 |
| `/gamefx-time-slicing` | AI 决策分桶和逐帧移动 |
| `/gamefx-texture-atlas` | 纹理图集、UV 映射和批次对照 |
| `/gamefx-chunk-streaming` | 分块加载、双半径和异步状态 |

### 验证安装

1. 在 Kimi Code 输入 `/`，确认候选列表中出现 `gamefx-` 命令。
2. 执行 `/gamefx-easing` 或任意其他命令。
3. 检查 Agent 是否读取 `.agents/skills/gamefx/SKILL.md` 及对应配方，并生成可运行实现。

## 仓库组织与新增 Skill

每个可安装 Skill 在 `skills/` 下独占一个目录，目录名就是安装时使用的名称。目录中必须包含 `SKILL.md`，安装器会自动发现，无需修改 CLI。

```text
K7s-Arsenal/
├── skills/
│   ├── bin/cli.mjs
│   ├── commit-kit/
│   │   ├── SKILL.md
│   │   ├── agents/openai.yaml
│   │   ├── assets/commitlint.config.cjs
│   │   └── scripts/commit-kit.cjs
│   ├── decision-handoff/
│   │   └── SKILL.md
│   ├── gamefx/
│   │   ├── SKILL.md
│   │   ├── references/
│   │   │   ├── 3d-rendering/
│   │   │   ├── game-feel/
│   │   │   ├── systems/
│   │   │   └── performance/
│   │   └── commands/
│   │       ├── gamefx-raycasting.md
│   │       ├── gamefx-screen-shake.md
│   │       └── ... 其余 32 个命令入口
│   ├── k7-ablation/
│   │   └── SKILL.md
│   ├── tech-write/
│   │   ├── SKILL.md
│   │   ├── references/       # 13 张能力卡 + 索引/词典/速查
│   │   ├── bundle/           # cangjie 蒸馏源码（可重编译）
│   │   ├── tests/            # 78 条压力测试用例
│   │   └── DIGEST.md         # 全书精华长文
│   └── <future-skill>/
│       ├── SKILL.md
│       ├── references/       # 可选
│       └── commands/         # 可选
├── mcps/
│   └── k7_translater/    # 本地翻译 MCP
├── package.json
├── docs/
└── README.md
```

安装器会将 `SKILL.md` 和已有的 `references/`、`agents/`、`assets/`、`scripts/` 复制到目标 Skill 目录。可选的 `commands/*.md` 会复制到目标 `.agents/skills/` 根目录。

## 参考与许可

GameFX 的概念与动画行为参考 [Game Development Cheat Sheet](https://gamedev-cheatsheet.com/)，配方与实现指南针对 GameFX 重新编写。

K7 Ablation 综合 [antfu-simplify](https://github.com/antfu/skills/blob/main/skills/antfu-simplify/SKILL.md) 的逐项 diff 精简方法与 [ajiang-ablation](https://github.com/wnz27/ajiang-vibe-coding-skills-learn/blob/main/skills/ajiang-ablation/SKILL.md) 的行为、失败场景和成本对照方法，重新组织为独立 skill。

本仓库使用 [MIT License](LICENSE)。
