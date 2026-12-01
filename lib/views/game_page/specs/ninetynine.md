# 99

- **ID:** `ninetynine`
- **模式:** 2P 或多人

## State

`deck`、各玩家 `hand`、`total`、`direction`、`currentPlayer`、`lives`、`phase`、`winner`。

## Actions

- `playCard(handIndex, chosenValue?)`。
- `restart(seed?)`。

## 規則與 View

Model 定義每張牌的點數、方向/跳過效果、可選數值和超過 99 的代價。超過上限者失去生命；生命耗盡時結束。View 顯示總點數、生命、自己的手牌和目前回合。
