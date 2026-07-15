// =============================================================
// game_screen.dart
// ダーツ本体（画面・狙い・投げ・UI）。
//   ・照準が的の上を動き回るので、タイミングよくタップして投げる
//   ・投げると少しブレ（ランダム誤差）が加わって命中位置が決まる
//   ・規定回数（5投）の合計点で競う
// 計算は logic.dart、描画は board_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'board_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  final List<Hit> _hits = [];
  int _total = 0;
  int _thrown = 0;
  GameState _state = GameState.ready;
  String _message = '';

  Timer? _timer;
  double _t = 0; // 経過時間（照準の動きに使う）
  Offset _reticle = Offset.zero; // 照準位置（割合・中心0）

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _hits.clear();
    _total = 0;
    _thrown = 0;
    _t = 0;
    _state = GameState.playing;
    _message = '照準を狙ってタップ！';

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      _t += 0.016;
      _updateReticle();
      setState(() {});
    });
    setState(() {});
  }

  // 照準を的の上で動かす（2つの異なる周期で揺らしてランダム感を出す）
  void _updateReticle() {
    final x = 0.75 * sin(_t * 1.7);
    final y = 0.75 * sin(_t * 2.3 + 1.0);
    _reticle = Offset(x, y);
  }

  // タップ＝投げる
  void _throw() {
    if (_state != GameState.playing) return;

    // 照準位置に少しブレ（±0.06割合）を加える
    final wobbleX = (_random.nextDouble() - 0.5) * 0.12;
    final wobbleY = (_random.nextDouble() - 0.5) * 0.12;
    final hx = _reticle.dx + wobbleX;
    final hy = _reticle.dy + wobbleY;

    final score = scoreAt(hx, hy, 1.0);
    _hits.add(Hit(hx, hy, score));
    _total += score;
    _thrown++;
    _message = '$score 点！';

    if (_thrown >= DartsConfig.throwsPerGame) {
      _state = GameState.gameOver;
      _timer?.cancel();
      _message = '終了！ 合計 $_total 点';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15202B),
      appBar: AppBar(
        title: const Text('ダーツ'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(child: Center(child: _buildBoard())),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('合計 $_total',
              style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          Text('残り ${DartsConfig.throwsPerGame - _thrown} 投',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTapDown: (_) => _throw(),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: BoardPainter(
                  reticle: _state == GameState.playing ? _reticle : null,
                  hits: _hits,
                ),
              ),
            ),
            if (_message.isNotEmpty && _state == GameState.playing)
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: Text(_message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
            if (_state == GameState.ready)
              _buildOverlay('🎯 ダーツ', 'Start Game'),
            if (_state == GameState.gameOver)
              _buildOverlay('🎯 終了！ 合計 $_total 点', 'Restart'),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay(String title, String button) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.65),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(button),
              ),
              const SizedBox(height: 12),
              const Text('動く照準にタイミングを合わせてタップ\n中心(ブル)や高得点区画を狙おう',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
