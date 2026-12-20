# k-observe-tail

K0832 · 日志追尾 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按写者提供的轮转代数和编号备份逐文件追尾，只交付完整 LF 行。缓冲不足可重试，检测备份丢失、截断及已读前缀 CRC 变化。单文件上限 64 MiB，调用时应避免并发轮转。CRC 可能碰撞，未处理压缩、自动定位文件身份、跨进程同步或持久游标。

## 架构与安装

根门面 [`observe_tail.k`](observe_tail.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import observe_tail;`：

```sh
k add kense-labs/k-observe-tail --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](observe_tail.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五种行长、六档行数、十二档输出容量与有无残行，核对交付前缀、游标和失败不消费。另测文件重命名后续读、原地替换、慢读者与历史丢失。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
