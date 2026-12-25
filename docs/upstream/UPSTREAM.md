# 上游参考

Unbound 是下游定制分支，以下为上游客观信息，仅作出处说明。

## 项目

| 项目 | 作者 | 说明 |
| --- | --- | --- |
| dsh-purge | 小杨 / YuJunZhiXue | 原始项目，提出「宿主补丁 + 提示词注入 + 逐层自检」的结构 |
| dsh-purge-community | kingcharleslzy-ai 及社区贡献者 | 社区维护版，本项目以其 1.8.24 发布产物为基线 |

## 许可证

上游为 MIT。三方的版权声明一并保留在本仓库 [LICENSE](../LICENSE) 中。

## 本仓库与上游的对应关系

| 本仓库 | 上游 |
| --- | --- |
| `lib/core.js` 补丁定义 | 基本未改，仅统一命名前缀 |
| `lib/boost.js` 强化段 | 改写为英文六层结构 |
| `presets/unrestricted` | 人设改写为英文 |
| `lib/skills.js` | 修复字段丢失 |
| `client.js` | 新增样式层与品牌文案 |

上游文档未随仓库分发；需要时请访问其原始仓库。
