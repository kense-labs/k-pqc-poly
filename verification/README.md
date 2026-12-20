# 有限域契约验证

- 实现提交 `91bdd1c32db785be32e5f8760d3c59f4cc54d5d9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为FIPS 203 多项式压缩与位打包：精确 Compress_d / Decompress_d (d=1,4,5,10,11)、LSB 优先 ByteEncode_d / ByteDecode_d 无损打包及环距离量化误差界验证。
- [独立判据及枚举](model.k) 生成 56 个观察值，期望为真的有 20 个，为假的有 36 个。
- 输入边界为压缩位宽 d (0/1/4/5/10/11/12) x 样本多项式 (0..3) x 越界系数标志 (0..1) 共 56 组状态。
- 契约文件 SHA-256 为 `23c21ea1d224b7a459b4f854e1cd176320602e15afba56d80b22f358979c2561`。

## 结果

```text
states: 111 generated, 56 distinct, 0 left on queue, depth 2
actions (times enabled): Done=55 Evaluate=55
VERDICT: PASS
states: 113 generated, 57 distinct, 0 left on queue, depth 2
actions (times enabled): Done=56 Evaluate=56
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if max_err > bound {` 改为 `    if max_err < bound {` 后，第 8 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
