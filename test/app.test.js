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

test('index.html 是「今天吃什么」页面，内嵌 20 道菜且数据完整', () => {
  const file = path.join(__dirname, '..', 'index.html');
  assert.ok(fs.existsSync(file), 'index.html 应该存在');
  const html = fs.readFileSync(file, 'utf8');
  assert.match(html, /<title>今天吃什么<\/title>/);
  assert.match(html, /id="roll"/);

  const m = html.match(/const DISHES = (\[[\s\S]*?\]);\n/);
  assert.ok(m, 'index.html 应该内嵌 DISHES 数据');
  const dishes = JSON.parse(m[1]);
  assert.strictEqual(dishes.length, 20, '应该正好 20 道菜');
  for (const d of dishes) {
    assert.ok(d.name, '菜名不能为空');
    assert.ok(d.items.length >= 2, d.name + ' 的采购清单不完整');
    assert.ok(d.steps.length >= 2, d.name + ' 的步骤不完整');
    assert.ok(d.minutes > 0 && d.minutes <= 45, d.name + ' 的时长不合理');
  }
});

test('README.md 存在且非空', () => {
  const file = path.join(__dirname, '..', 'README.md');
  assert.ok(fs.existsSync(file), 'README.md 应该存在');
  assert.ok(fs.readFileSync(file, 'utf8').trim().length > 0, 'README.md 不应为空');
});
