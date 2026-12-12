# 有限域契约验证

- 实现提交 `0facaab2686e9c1fd6c8c6ed9cc44e1cd7b7afaa`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按写者提供的轮转代数和编号备份逐文件追尾，只交付完整 LF 行。缓冲不足可重试，检测备份丢失、截断及已读前缀 CRC 变化。单文件上限 64 MiB，调用时应避免并发轮转。CRC 可能碰撞，未处理压缩、自动定位文件身份、跨进程同步或持久游标。
- [独立判据及枚举](model.k) 生成 720 个观察值，期望为真的有 570 个，为假的有 150 个。
- 输入边界为五种行长、六档行数、十二档输出容量与有无残行，核对交付前缀、游标和失败不消费。另测文件重命名后续读、原地替换、慢读者与历史丢失。
- 契约文件 SHA-256 为 `f10fc2742d0d860433302fee65386cb9cfd8c42fdc419a58f15717915c4208d7`。

## 结果

```text
states: 1439 generated, 720 distinct, 0 left on queue, depth 2
actions (times enabled): Done=719 Evaluate=719
VERDICT: PASS
states: 1441 generated, 721 distinct, 0 left on queue, depth 2
actions (times enabled): Done=720 Evaluate=720
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `i + 1 - c.offset > limit - out.len` 改为 `i + 1 - c.offset >= limit - out.len` 后，第 26 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
