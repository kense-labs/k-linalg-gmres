# 广义残差迭代设计

## 责任范围

在线性代数场景中处理矩阵与形状参数，仅负责广义残差迭代，向调用方交付张量或分解结果。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/linalg.md)。

## 技术路径

- 建议采用标准模块扩展。先核对 tensor,mat 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-num-decimal](https://github.com/kense-labs/k-num-decimal)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `minimize_residual` 时的约束为「不合法维度返回形状诊断」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
