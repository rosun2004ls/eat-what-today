# 今天吃什么

一个单文件网页：点一下随机抽一道菜，直接看要买什么、怎么做。

菜谱数据取自 [Anduin2017/HowToCook](https://github.com/Anduin2017/HowToCook)（Unlicense），
从中挑选 20 道半小时左右能做完的家常菜，覆盖素菜、荤菜、水产、汤、主食、早餐。

## 使用

直接用浏览器打开 `index.html`，点「抽一道」或按空格键重新抽。
无需服务器、无外部依赖，菜谱数据内嵌在页面里。

手机和电脑都适配：宽屏是「采购清单 / 做法」左右两栏；窄屏（≤860px）自动改为上下堆叠，
抽菜按钮吸顶，滚到一半想换一道不用往上滑。

## 结构

```
web/
├── index.html        # 「今天吃什么」页面（HTML + CSS + JS + 菜谱数据，全内联）
├── src/app.js        # 示例模块（greet / sum），早期测试用
├── test/app.test.js  # 基于 node:test 的测试
└── package.json
```

## 运行测试

```bash
npm test
```

零第三方依赖，直接使用 Node 内置的 `node --test`。
其中一条用例会解析 `index.html` 内嵌的 `DISHES` 数据，校验是 20 道、且每道都有采购清单和步骤。
