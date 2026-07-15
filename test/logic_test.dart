// ロジック（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:darts/game/logic.dart';

void main() {
  group('区画番号', () {
    test('真上は20', () {
      // 上方向（y負）→ 20
      expect(segmentNumber(0, -1), 20);
    });
    test('右は6（標準配置）', () {
      // 右方向（x正, y=0）は時計回り90° → 配置上は6
      expect(segmentNumber(1, 0), 6);
    });
    test('下は3', () {
      expect(segmentNumber(0, 1), 3);
    });
    test('左は11', () {
      expect(segmentNumber(-1, 0), 11);
    });
  });

  group('得点', () {
    test('中心はダブルブル50', () {
      expect(scoreAt(0, 0, 1.0), 50);
    });
    test('シングルブル25', () {
      // doubleBull(0.07)より外、singleBull(0.17)以内
      expect(scoreAt(0, -0.12, 1.0), 25);
    });
    test('的の外は0', () {
      expect(scoreAt(0, -1.2, 1.0), 0);
    });
    test('真上シングル帯は20', () {
      // 内側シングル（singleBull〜tripleInner）の途中、r=0.35
      expect(scoreAt(0, -0.35, 1.0), 20);
    });
    test('真上トリプルは60', () {
      // tripleInner(0.55)〜tripleOuter(0.63) の途中 r=0.59
      expect(scoreAt(0, -0.59, 1.0), 60);
    });
    test('真上ダブルは40', () {
      // doubleInner(0.92)〜1.0 の途中 r=0.96
      expect(scoreAt(0, -0.96, 1.0), 40);
    });
  });
}
