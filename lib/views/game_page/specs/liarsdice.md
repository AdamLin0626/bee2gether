# Liar's Dice（吹牛骰）

- **ID:** `liarsdice`
- **模式:** 2P

## State

各玩家 `dice[]`、`diceCount`、`currentPlayer`、`currentBid{quantity, face}`、`round`、`phase`、`winner`。對手骰子在揭盅前不可出現在 public state。

## Actions

- `bid(quantity, face)`：新喊價必須高於目前喊價。
- `challenge()`：結算桌上符合點數的骰子數。
- `restartRound()` / `restart()`。

## 規則與 View

View 顯示自己的骰子、目前喊價、骰子數量和喊價/質疑控制。揭盅結果由 model 判定；骰子數歸零者輸掉比賽。
