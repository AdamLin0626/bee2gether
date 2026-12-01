# Blackjack

- **ID:** `blackjack`
- **模式:** 玩家對莊家；可有多個本機玩家

## State

`shoe`、`dealer.hand/status`、每位玩家的 `bankroll/hands/bet`、`activePlayerIndex`、`activeHandIndex`、`rules`、`phase`、`roundResult`。

## Actions

- `deal(bets)`、`hit()`、`stand()`、`split()`、`doubleDown()`、`restart()`。

## 規則與 View

Model 計算 A 的 1/11 點、莊家 soft 17、自然 21、爆牌、分牌和加倍結果。View 分區顯示莊家與玩家手牌、點數、下注、bankroll 和當前可用操作；不直接計算勝負。
