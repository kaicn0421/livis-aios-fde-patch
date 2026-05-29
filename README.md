# LIVIS AIOS 0.2.0 — AIOS Field Delivery Engine Patch

**个人 AIOS / AI Field Delivery Engine**：把 AI 从问答工具变成接管电脑工作流的本地执行系统。

> 这个版本在官方 v4 基础上做了完整的 "下载即用" 升级，加入 3 大支柱：
> 1. **能力广度**：自动扫 `/Applications`，覆盖率 24% → 100% (49 apps 双语别名)
> 2. **部署傻瓜化**：first-run 自动 repair + sidecar `:8786` 提供 `/aios/diagnose` `/aios/repair` 端点
> 3. **技能市场**：10 张内置 skill card + `/aios/skills/:id/install` 一键装入

---

## 安装（一键）

```bash
cd ~/Desktop/livis-aios-release/
bash install.sh                # 装到 /Applications/
# 或
bash install.sh --user         # 装到 ~/Applications/
```

安装脚本自动：
- 解压 `.zip` 到目标
- 去掉 macOS quarantine 属性（避免 Gatekeeper "已损坏" 提示）
- ad-hoc 重签
- 预创建 `~/Documents/LIVIS/aios-memory/` 等用户目录

## 第一次启动

1. `open '/Applications/LIVIS AIOS.app'`
2. UI 出现后，填 **DeepSeek API key** （必填，唯一阻塞项）
3. 完成 — 5 秒内 bridge 自启 + sidecar 自启 + first-run repair 自跑

## 实测端点

```bash
# 系统诊断（无需鉴权）
curl http://127.0.0.1:8786/aios/diagnose | jq

# 看 49 个被发现的应用
curl http://127.0.0.1:8786/aios/apps | jq

# 看 10 张可用技能
curl http://127.0.0.1:8786/aios/skills | jq '.catalog[] | {id, title}'

# 装入"桌面整理"技能
curl -X POST http://127.0.0.1:8786/aios/skills/desktop.organize/install

# 试一句对话
curl -X POST http://127.0.0.1:8787/agent/chat \
  -H 'Content-Type: application/json' \
  -d '{"text":"打开飞书"}'
```

## 已知短板（需要用户配 / 上游修）

| 项 | 谁的责任 | 影响 |
|---|---|---|
| 语音输入（PTT 录音→ASR） | 用户填 Doubao ASR APP_ID+Token | 没配按右 Option 会得到友好提示 |
| 视觉识别 | 用户填 Vision API key | 摄像头/截图能力降级 |
| OpenClaw 后台 | 上游打包漏装 | 不影响主对话 |
| **二进制是 x86_64** | 上游应出 universal | Apple Silicon 跑 Rosetta，性能损 30% |

## 文件清单

```
livis-aios-release/
├── LIVIS-AIOS-0.2.0-aios-fde-mac.zip   ← 主分发包（112MB）
├── install.sh                          ← 一键装脚本
├── README.md                           ← 本文件
└── .template-backup-*                   ← 升级前的原始模板备份（可删）
```

## 升级了什么（vs 上游 v4）

| 文件 | 变化 |
|---|---|
| `bridge-template/aios-engine.mjs` | **新增** — FDE 升级核心 |
| `bridge-template/actions-registry.mjs` | import 引擎 + merge 动态 alias |
| `bridge-template/server.mjs` | 启动时 IIFE：spawn sidecar + first-run repair |
| `bridge-template/node_modules/aios-memory/` | **新增** — 内置 stub，不再依赖用户机器有 `~/Documents/LIVIS/aios-memory/` |

## 卸载

```bash
rm -rf "/Applications/LIVIS AIOS.app"
rm -rf "$HOME/Library/Application Support/LIVIS AIOS/"
rm -rf "$HOME/Library/Application Support/aios-memory/"
# 可选：保留对话记忆
# rm -rf "$HOME/Documents/LIVIS/"
```
