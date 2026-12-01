# 空氣曲棍球

- **ID:** `airhockey`
- **模式:** 1P 對 AI / 2P 即時

## State

`puckPosition`、`puckVelocity`、雙方 `paddlePosition`、`scores[p1,p2]`、`phase`、`winner`。

## Actions / Events

- `movePaddle(playerId, position)`。
- `startRound()` / `restart()`。
- 固定時間步的 `tick(delta)` 更新物理、碰撞和進球。

## 規則與 View

View 畫桌面、球拍、冰球和比分，支援拖曳或搖桿操作。物理與得分由可測試的 model 更新，不在 Canvas painter 中改 state。先到 7 分獲勝。
