# 模板继承接口草案

建议导入名为 `template_inherit`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_template(set, name, parent, body) -> bool
find_node(set, name) -> i64
has_template(set, name) -> bool
update_template(set, name, parent, body) -> bool
remove_template(set, name) -> bool
is_descendant_of(set, leaf, ancestor) -> bool
resolve_parent(set, leaf, out) -> i64
inherit_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为模板继承构造最小有效模板源与变量表，调用 resolve_parent。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
