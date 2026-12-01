# 快艇骰子（Yahtzee）

- **ID:** `yahtzee`
- **模式:** 1P / 2P

## State

`dice[5]`、`held[5]`、`rollsRemaining`、`activePlayer`、各玩家 `scorecard`、`phase`、`result`。

## Actions

- `rollDice()`：每回合最多 3 次；保留已鎖定骰子。
- `toggleDie(index)`：切換骰子保留狀態。
- `scoreCategory(categoryId)`：每位玩家每個分類只能填一次。
- `restart()`。

## 規則與 View

顯示 5 顆骰子、重擲次數、分類分數表和總分。分類得分只由 model 計算；全部分類完成後比較總分並結束。
