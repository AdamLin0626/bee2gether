# 黑白棋（Reversi）

- **ID:** `reversi`
- **模式:** 1P / 2P

## State

`board[64]`、`currentPlayer`、`legalMoves`、`passedPlayer`、`phase`、`scores`、`winner`。

## Actions

- `placeDisc(cell)`：只接受合法落點，並翻轉所有夾住的對手棋子。
- `passTurn()`：目前玩家沒有合法落點時才可用。
- `restart()`。

## 規則與 View

View 顯示 8×8 棋盤、合法落點提示、雙方棋子數和跳過回合提示。棋盤填滿或雙方皆無合法步時，棋子較多者獲勝。
