# web

最小可测试的静态 web 测试项目，用于验证 git 工作流（拉取 → 改动 → 提交 → 测试）。

## 结构

```
web/
├── index.html        # 静态页面
├── src/app.js        # 示例模块（greet / sum）
├── test/app.test.js  # 基于 node:test 的测试
└── package.json
```

## 运行测试

```bash
npm test
```

零第三方依赖，直接使用 Node 内置的 `node --test`。
