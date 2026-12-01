# Slapjack

- **ID:** `slapjack`
- **模式:** 1P 對 AI / 2P

## State

`hands[p1,p2]`、`pile`、`currentPlayer`、`slapWindowId`、`slapWindowOpen`、`falseSlapPenalty`、`phase`、`winner`。

## Actions

- `playTopCard()`：目前玩家出牌並建立新的 slap window。
- `slap(windowId, playerId)`：只有有效 window 可收牌。
- `penalizeFalseSlap(playerId)`、`restart(seed?)`。

## 規則與 View

J 出現時打開拍牌時限；最快正確拍牌者收走牌堆。錯拍依規則扣牌。View 顯示頂牌、牌堆數、手牌數和可拍狀態；時間窗由 controller 管理。
