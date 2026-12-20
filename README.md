# k-pqc-poly

K2017 · 多项式压缩与打包 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

FIPS 203 多项式压缩与位打包：精确 Compress_d / Decompress_d (d=1,4,5,10,11)、LSB 优先 ByteEncode_d / ByteDecode_d 无损打包及环距离量化误差界验证。

## 架构与安装

根门面 [`pqc_poly.k`](pqc_poly.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_poly;`：

```sh
k add kense-labs/k-pqc-poly --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_poly.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：压缩位宽 d (0/1/4/5/10/11/12) x 样本多项式 (0..3) x 越界系数标志 (0..1) 共 56 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
