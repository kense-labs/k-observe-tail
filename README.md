# k-observe-tail

K0832 · 日志追尾 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按写者提供的轮转代数和编号备份逐文件追尾，只交付完整 LF 行。缓冲不足可重试，检测备份丢失、截断及已读前缀 CRC 变化。单文件上限 64 MiB，调用时应避免并发轮转。CRC 可能碰撞，未处理压缩、自动定位文件身份、跨进程同步或持久游标。

## 使用与验证

在消费项目运行 `k add kense-labs/k-observe-tail` 和 `k lock`，然后在源码中使用 `import observe_tail;`。

[实现](observe_tail.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种行长、六档行数、十二档输出容量与有无残行，核对交付前缀、游标和失败不消费。另测文件重命名后续读、原地替换、慢读者与历史丢失。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
