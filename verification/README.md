# 有限域契约验证

- 实现提交 `428c3bd73081e54922059a8c2ea78d4f3282b32a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为模板继承链解析器 (extends + block 覆盖)，遍历子模板到根父模板并按就近覆盖合并内容，检测继承环与缺失父模板。
- [独立判据及枚举](model.k) 生成 27 个观察值，期望为真的有 15 个，为假的有 12 个。
- 输入边界为覆盖 1..3 层继承链、直接自环、双节点环与缺失父模板共 24 组样本。
- 契约文件 SHA-256 为 `a744afac733c4aa0265568516c5103ba59a311ca976701a914740649601528be`。

## 结果

```text
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
states: 55 generated, 28 distinct, 0 left on queue, depth 2
actions (times enabled): Done=27 Evaluate=27
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return 2;` 改为 `return 0;` 后，第 12 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
