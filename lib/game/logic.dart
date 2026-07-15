// =============================================================
// logic.dart
// ダーツの計算部分（純粋なロジック）。
//   ・当たった位置から得点を計算（ブル／シングル／ダブル／トリプル）
//   ・位置の角度から「どの番号の区画か」を求める
// Flutter に依存しないので、test/logic_test.dart で検証できます。
//
// 座標は中心を(0,0)、的の外周半径を 1.0 とした割合で扱います。
// （x は右が正、y は下が正＝画面と同じ向き）
// =============================================================

import 'dart:math';

import 'models.dart';

// 当たった位置(dx,dy)が、どの番号の区画かを返す（外周まで・外れ含めて20分割）。
// dx,dy は中心からのオフセット（向きだけ使うので大きさは不問）。
int segmentNumber(double dx, double dy) {
  // 真上(12時)からの時計回りの角度を求める。
  //   atan2(dx, -dy): 上=0, 右=+90°, 下=180°, 左=270°（時計回り）
  double deg = atan2(dx, -dy) * 180 / pi;
  if (deg < 0) deg += 360;

  // 各区画は18°幅で、真上の「20」が ±9° に広がる。
  // +9 してから18で割ると、区画のインデックス(0〜19)になる。
  final index = (((deg + 9) % 360) / 18).floor();
  return DartsConfig.segmentOrder[index];
}

// 当たった位置から得点を計算する。
//   dx,dy        … 中心からのオフセット（割合）
//   boardRadius  … 的の外周半径（割合。通常 1.0 をそのまま渡す想定）
// 返り値：得点（外れは0）
int scoreAt(double dx, double dy, double boardRadius) {
  // 中心からの距離を「外周=1.0」に正規化する。
  final r = sqrt(dx * dx + dy * dy) / boardRadius;

  // ブル（中心）の判定
  if (r <= DartsConfig.doubleBull) return 50; // ダブルブル
  if (r <= DartsConfig.singleBull) return 25; // シングルブル

  // 的の外なら0点
  if (r > 1.0) return 0;

  final base = segmentNumber(dx, dy);

  // トリプルリング
  if (r >= DartsConfig.tripleInner && r <= DartsConfig.tripleOuter) {
    return base * 3;
  }
  // ダブルリング
  if (r >= DartsConfig.doubleInner && r <= 1.0) {
    return base * 2;
  }
  // それ以外はシングル
  return base;
}
