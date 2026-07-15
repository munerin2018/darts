// =============================================================
// models.dart
// ダーツのデータと固定値。
//   ・命中スコアの計算 は logic.dart
//   ・画面（狙い・投げ・UI）は game_screen.dart
//   ・的とダーツの描画 は board_painter.dart
// に分けています。
//
// 座標は「中心を(0,0)とした割合」で扱い、的の半径も割合で持ちます。
// =============================================================

// ゲームの進行状態
enum GameState { ready, playing, gameOver }

class DartsConfig {
  static const int throwsPerGame = 5; // 1ゲームの投げ数

  // 的の各リングの半径（的の外周を 1.0 とした割合）
  static const double doubleBull = 0.07; // ダブルブル(50)
  static const double singleBull = 0.17; // シングルブル(25)
  static const double tripleInner = 0.55; // トリプルリング内側
  static const double tripleOuter = 0.63; // トリプルリング外側
  static const double doubleInner = 0.92; // ダブルリング内側
  // 1.0 が的の外周（ダブルリング外側）

  // 的の番号配置（真上の「20」から時計回り）
  static const List<int> segmentOrder = [
    20, 1, 18, 4, 13, 6, 10, 15, 2, 17,
    3, 19, 7, 16, 8, 11, 14, 9, 12, 5,
  ];
}

// 命中結果（表示用）。
//   x,y    … 当たった位置（中心を0とした割合座標）
//   score  … 得点
class Hit {
  final double x;
  final double y;
  final int score;
  const Hit(this.x, this.y, this.score);
}
