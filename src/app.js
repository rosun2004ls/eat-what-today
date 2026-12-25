'use strict';

/**
 * 一个刻意保持极简的示例模块，用来验证「拉取 → 改动 → 提交 → 测试」链路。
 */

function greet(name) {
  if (!name) {
    throw new Error('name is required');
  }
  return `Hello, ${name}!`;
}

function sum(a, b) {
  return a + b;
}

module.exports = { greet, sum };
