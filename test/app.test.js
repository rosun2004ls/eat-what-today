'use strict';

const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');

const { greet, sum } = require('../src/app.js');

test('greet 返回正确问候语', () => {
  assert.strictEqual(greet('World'), 'Hello, World!');
});

test('greet 缺少参数时抛错', () => {
  assert.throws(() => greet(''), /name is required/);
});

test('sum 正确求和', () => {
  assert.strictEqual(sum(2, 3), 5);
  assert.strictEqual(sum(-1, 1), 0);
});

test('index.html 存在且包含页面标题', () => {
  const file = path.join(__dirname, '..', 'index.html');
  assert.ok(fs.existsSync(file), 'index.html 应该存在');
  const html = fs.readFileSync(file, 'utf8');
  assert.match(html, /<title>.+<\/title>/);
  assert.match(html, /Web 测试项目/);
});

test('README.md 存在且非空', () => {
  const file = path.join(__dirname, '..', 'README.md');
  assert.ok(fs.existsSync(file), 'README.md 应该存在');
  assert.ok(fs.readFileSync(file, 'utf8').trim().length > 0, 'README.md 不应为空');
});
