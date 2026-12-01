# 圈叉棋

- **ID:** `tictactoe`
- **模式:** 1P / 2P

## State

`board[9]`、`currentPlayer`、`placementOrder`、`phase`、`winner`。

## Actions

- `place(cellIndex)`：只接受 0–8 的空格，且必須是目前玩家回合。
- `restart()`。

## 規則與 View

顯示 3×3 棋盤、玩家標記、回合和結果。三子連線即獲勝。GameRoom 的移動棋盤規則是棋盤滿後移除最早放置的標記，再放新標記；此規則應由 model 處理，View 不自行刪格。滿盤且無勝者時依規則繼續，不直接判定平手。
