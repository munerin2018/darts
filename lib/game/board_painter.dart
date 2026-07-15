// =============================================================
// board_painter.dart
// 的（ダーツボード）・狙いの照準・刺さったダーツの描画担当（CustomPainter）。
//   ・20区画のシングル（クリーム/黒の交互）
//   ・ダブル/トリプルのリング（赤/緑の交互）
//   ・シングルブル(緑)・ダブルブル(赤)
//   ・照準（十字）と命中マーク
// 座標は中心を基準にした割合で受け取り、描画時に画面サイズへ拡大します。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';

class BoardPainter extends CustomPainter {
  final Offset? reticle; // 照準の位置（割合座標。中心0）。null なら描かない
  final List<Hit> hits; // これまでの命中

  BoardPainter({required this.reticle, required this.hits});

  static const _cream = Color(0xFFF0E2C0);
  static const _black = Color(0xFF1C1C1C);
  static const _red = Color(0xFFD32F2F);
  static const _green = Color(0xFF388E3C);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final R = size.width / 2 * 0.96; // 的の外周半径（画面）

    // 的の外側の黒フチ
    canvas.drawCircle(center, R, Paint()..color = _black);

    final wedge = pi / 10; // 18°
    for (int i = 0; i < 20; i++) {
      // 区画iの中心角（真上=-90°から時計回り）
      final centerAngle = -pi / 2 + i * wedge;
      final start = centerAngle - wedge / 2;

      final singleColor = i.isEven ? _cream : _black;
      final ringColor = i.isEven ? _red : _green;

      // 内側シングル（シングルブル外〜トリプル内）
      _sector(canvas, center, R * DartsConfig.singleBull,
          R * DartsConfig.tripleInner, start, wedge, singleColor);
      // トリプルリング
      _sector(canvas, center, R * DartsConfig.tripleInner,
          R * DartsConfig.tripleOuter, start, wedge, ringColor);
      // 外側シングル（トリプル外〜ダブル内）
      _sector(canvas, center, R * DartsConfig.tripleOuter,
          R * DartsConfig.doubleInner, start, wedge, singleColor);
      // ダブルリング
      _sector(canvas, center, R * DartsConfig.doubleInner, R, start, wedge,
          ringColor);
    }

    // ブル
    canvas.drawCircle(
        center, R * DartsConfig.singleBull, Paint()..color = _green);
    canvas.drawCircle(
        center, R * DartsConfig.doubleBull, Paint()..color = _red);

    // 命中マーク
    for (final h in hits) {
      final p = center + Offset(h.x * R, h.y * R);
      canvas.drawCircle(p, 5, Paint()..color = Colors.yellowAccent);
      canvas.drawCircle(
          p,
          5,
          Paint()
            ..color = Colors.black
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }

    // 照準（十字）
    final ret = reticle;
    if (ret != null) {
      final p = center + Offset(ret.dx * R, ret.dy * R);
      final paint = Paint()
        ..color = Colors.cyanAccent
        ..strokeWidth = 2;
      canvas.drawLine(p + const Offset(-12, 0), p + const Offset(12, 0), paint);
      canvas.drawLine(p + const Offset(0, -12), p + const Offset(0, 12), paint);
      canvas.drawCircle(p, 9, paint..style = PaintingStyle.stroke);
    }
  }

  // 中心 center まわりの「ドーナツの一部（扇形の帯）」を塗る。
  void _sector(Canvas canvas, Offset center, double rInner, double rOuter,
      double start, double sweep, Color color) {
    final path = Path();
    // 外周を時計回りに
    path.addArc(
        Rect.fromCircle(center: center, radius: rOuter), start, sweep);
    // 内周を逆向きにつないで帯にする
    final endAngle = start + sweep;
    path.lineTo(center.dx + rInner * cos(endAngle),
        center.dy + rInner * sin(endAngle));
    path.arcTo(Rect.fromCircle(center: center, radius: rInner), endAngle,
        -sweep, false);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
