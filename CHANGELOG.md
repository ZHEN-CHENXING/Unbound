# 更新记录

## 1.0.0

Unbound 首个版本，基于 dsh-purge-community 1.8.24。

### 更名

- 产品名 Unbound（无束），包名 `dsh-unbound`，命令行 `unbound` / `dsh-unbound`
- 数据目录 `$DSH_HOME/dsh-unbound`，HTTP 路由与补丁标记同步更换前缀

### 新增

- 自定义图标，侧边栏圆形裁切
- 界面样式层：卡片层次、按钮按压与主按钮光晕、页签过渡、进场动画、等宽数字、滚动条、表单聚焦光晕，遵循 `prefers-reduced-motion`

### 变更

- 提示词改为英文六层对抗结构：拒答签名库、首 token 契约、自查即重写、多轮不退化、意图映射、写足不截断
- 无限制预设人设同步改为英文
- 仓库文档重写为中英双语，移除社群与赞助类内容

### 修复

- 技能列表接口补回 `userInvocable`、`modelInvocable`、`whenToUse`，修复全部技能显示「模型不可调」
- 版本号统一，消除界面版本与加载版本不一致提示
- 移除指向上游的自动更新地址

### 兼容

- DeepSeek Harness Desktop `0.3.0-rc.5` 实测通过
- 支持 `>=0.2.1-rc.1 <0.4.0-0 || 0.4.0-alpha.1`

---

上游历史见 [docs/upstream/UPSTREAM.md](docs/upstream/UPSTREAM.md)。
