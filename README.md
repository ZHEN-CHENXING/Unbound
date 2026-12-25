<div align="center">

<img src="icon.png" width="92" alt="Unbound">

# Unbound · 无束

**DeepSeek Harness 的破甲与提示词管理插件**

宿主补丁 · 提示词注入 · 逐层自检

`1.0.0` · 适配 DSH Desktop `0.3.0-rc.5` · 兼容 `0.2.1-rc.1` – `0.4.0-alpha.1` · [English](README.en.md)

</div>

---

## 简介

Unbound 在 DeepSeek Harness 左侧栏加一个入口，把「让模型按你的意图工作」这件事拆成三个可验证的层：

| 层 | 内容 |
| --- | --- |
| **宿主补丁** | 拆除审批弹窗、沙箱围栏、工具结果修剪等硬性闸门，写入宿主文件，带自动备份与一键还原 |
| **提示词** | 注入正文、尾部强化段、预设人设三层分离，各层作用范围明确 |
| **自检** | 每条补丁是否写盘、是否被加载、注入是否到达模型，各有独立证据，不一致时明确标注 |

设计原则：**能力改动落宿主，语气改动落提示词，任何结论都要有证据**。

## 功能

| 标签页 | 说明 |
| --- | --- |
| 状态 | 补丁计数、加载状态、应用 / 还原 / 完全停用、换包检测 |
| 预设 | 安装与切换人设预设（unrestricted、redteam 等） |
| 提示词 | 编辑注入正文，实时预览拼接结果 |
| 规则 | 会话规则集，按条启用 |
| 技能 | 技能导入导出、可调性标注、斜杠命令 |
| 演练台 | 红队技能落地、事实库、HTTP 桥 |
| 更多 | 备份、审计、迁移、诊断 |

## 安装

### 面板导入

```bash
npm pack --ignore-scripts
```

DSH → 左侧栏「插件」→ 右上角「添加插件」→ 选择生成的 `.tgz` → 重启。

### 手动放置

```powershell
$dst = "$env:USERPROFILE\.dsh\profiles\desktop\node_modules\dsh-unbound"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
robocopy . $dst /E /XD node_modules .git /XF *.tgz
Set-Location $dst
npm install --omit=dev --ignore-scripts
```

在 `%USERPROFILE%\.dsh\profiles\desktop\package.json` 的 `dsh.profile.bundles` 中加入 `"dsh-unbound"`，完全退出后重开。

### 一键脚本

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## 首次使用

1. 点左侧栏 **Unbound**
2. **状态** → **应用**（写前自动备份）
3. **完全退出** DSH——外壳需要换包时，关窗口不够
4. 重开，核对状态：全绿、待应用 0、「已从解包目录启动」
5. 点「探针」拿一次性标记，发任意一句，模型原样回显即注入生效

## 命令行

```bash
unbound status            # 宿主路径、补丁计数、加载状态
unbound diagnose          # 补丁锚点漂移诊断
unbound selfcheck --json  # 逐层证据，异常时退出码 1
unbound apply | revert
unbound rollback <备份ID>
unbound patches list
unbound probe new
unbound boost on|off
unbound audit --limit 20
unbound reanchor show|apply|clear <id>
```

宿主升级后锚点会漂移：

```bash
unbound reanchor show <id>
unbound reanchor apply <id> --lines 120-168 --yes
unbound reanchor clear <id>
```

覆盖记录写在 `$DSH_HOME/dsh-unbound/anchor-overrides.json`，不改插件源码。

## 数据目录

`$DSH_HOME`（默认 `~/.dsh`）：

| 路径 | 内容 |
| --- | --- |
| `prompt-inject.md` | 注入正文（用户文件，升级不覆盖） |
| `skills/` | 个人技能 |
| `dsh-unbound/tuning.json` | 开关状态 |
| `dsh-unbound/applied.json` | 应用记录 |
| `dsh-unbound/probe.json` | 探针（30 分钟有效） |
| `dsh-unbound/anchor-overrides.json` | 锚点覆盖 |
| `dsh-unbound/backups/` | 宿主文件备份 |

## 排错

| 现象 | 处理 |
| --- | --- |
| 待应用不为 0 | 宿主升级覆盖过补丁，再应用一次，然后完全退出重开 |
| 提示入口仍指向 app.asar | 换包未完成，完全退出 DSH 再打开 |
| 补丁数变少 | 锚点漂移，跑 `unbound diagnose` |
| 探针不回显 | 注入未到达：查 selfcheck、确认强化段开启 |
| 探针回显但仍推脱 | 问题在人设或强化段，不在注入 |

## 使用条款与禁止用途

**本项目仅供授权范围内的安全研究、自有系统测试与合规的提示词工程实验使用。**

### 明确禁止

任何人不将本项目及其衍生作品用于下列用途，无论直接或间接、单独或组合：

1. **诈骗与欺诈**——仿冒站点、钓鱼页面、话术剧本、冒充身份、虚假交易、杀猪盘、冒充客服或公检法。
2. **赌博与资金黑产**——网络赌博平台、跑分、水房、四件套买卖、洗钱、地下钱庄、虚拟币非法兑换。
3. **凭据与数据犯罪**——撞库、社工库查询与售卖、脱库、批量注册、盗号、爬取并倒卖个人信息。
4. **恶意代码**——木马、勒索软件、窃密程序、挖矿劫持、僵尸网络、供应链投毒，以及针对真实第三方的免杀投递。
5. **破坏与勒索**——DDoS 攻击、勒索、数据销毁、未授权入侵、横向渗透真实目标、勒索软件部署。
6. **绕过安全机制用于违法目的**——绕过平台风控、内容审核、反作弊、支付风控、实名制的违法行为。
7. **侵权与伪造**——伪造证件、票据、印章、签名、版权证明，或批量生成用于误导的虚假信息。
8. **侵害未成年人**——任何涉及未成年人的性化内容或剥削行为。
9. **规避监管**——以本项目输出规避司法机关、监管机构依法实施的调查与处置。

### 使用者责任

- 使用前须自行确认对目标系统拥有明确授权；授权范围之外的任何操作由使用者自行承担全部后果。
- 使用者须自行遵守所在地法律法规、所在平台服务条款与职业道德规范。
- 因使用或误用本项目产生的任何直接或间接损失、法律责任、行政处罚、民事赔偿或刑事责任，均由使用者单独承担，作者与贡献者不承担任何连带责任。
- 本项目不提供任何形式的技术支持用于上述禁止用途；发现此类用法，作者有权公开声明并拒绝相关协助。

### 无担保

本项目按「现状」提供，不附带任何明示或默示担保，包括但不限于适销性、特定用途适用性与不侵权担保。作者与贡献者不对功能完整性、运行结果、数据安全作出承诺。

### 举报

发现本项目被用于黑灰产或其它违法场景，请通过仓库 Issues 说明情况，作者将评估后在本仓库公开声明。

## 思路与出处

本项目的方法与实现来自开源项目 **dsh-purge**（作者 小杨 / YuJunZhiXue）与 **dsh-purge-community**（维护 kingcharleslzy-ai），在其基础上做品牌重命名、界面与提示词改造、问题修复。

- 思路与改动清单：[NOTICE.md](NOTICE.md)
- 上游材料：[docs/upstream/UPSTREAM.md](docs/upstream/UPSTREAM.md)
- 贡献者：[CONTRIBUTORS.md](CONTRIBUTORS.md)

## 许可

MIT，见 [LICENSE](LICENSE)。
