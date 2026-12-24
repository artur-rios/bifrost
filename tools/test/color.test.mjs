import { test } from 'node:test';
import assert from 'node:assert/strict';
import { contrast, toArgb, mix, parseHex } from '../lib/color.mjs';

test('given black and white, when contrast is computed, then it is 21', () => assert.equal(contrast('#000000', '#ffffff'), 21));
test('given the same colour twice, when contrast is computed, then it is 1', () => assert.equal(contrast('#1459b3', '#1459b3'), 1));
test('given two colours, when contrast is computed either way, then it is the same', () => assert.equal(contrast('#5c5c5c', '#ffffff'), contrast('#ffffff', '#5c5c5c')));
test('given a hex, when converted for Dart, then it is opaque upper-case ARGB', () => assert.equal(toArgb('#1459b3'), '0xFF1459B3'));
test('given a hex, when parsed, then it is its three channels', () => assert.deepEqual(parseHex('#1459b3'), [20, 89, 179]));
test('given two colours, when mixed with t 0.5, then each channel is the rounded midpoint', () => assert.equal(mix('#000000', '#ffffff', 0.5), '#808080'));
test('given two colours, when mixed with t 1, then it is the first colour', () => assert.equal(mix('#1459b3', '#ffffff', 1), '#1459b3'));
test('given two colours, when mixed with t 0.14, then t is the share of the first', () => assert.equal(mix('#ff0000', '#000000', 0.14), '#240000'));
