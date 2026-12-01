# 四子棋

- **ID:** `connectfour`
- **模式:** 1P / 2P

## State

`board[6][7]`、`currentPlayer`、`lastMove`、`phase`、`winner`。

## Actions

- `dropDisc(column)`：只接受 0–6 且未滿的欄。
- `restart()`。

## 規則與 View

棋子落到欄位最低空格。橫、直或斜向連續四子獲勝；盤滿無勝者則平手。View 顯示 6×7 棋盤、可選欄位和最後落子。
