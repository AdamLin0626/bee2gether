# Dominoes

- **ID:** `dominoes`
- **模式:** 2P

## State

各玩家 `hands[]`、`chain[]`、`boneyard[]`、`leftEnd/rightEnd`、`currentPlayer`、`roundNumber`、`scores`、`phase`、`winner`。

## Actions

- `playTile(tileId, side)`：只接受能接上指定端點的牌。
- `drawTile()`：沒有合法牌時且 boneyard 尚有牌才能抽。
- `passTurn()`：沒有合法牌且牌庫為空時才能 pass。
- `restartRound()` / `restartMatch()`。

## 規則與 View

View 顯示桌面牌鏈、兩端點數、自己的牌、對手手牌數、抽牌堆和分數。清空手牌或封鎖回合後結算；先達 150 分者贏得比賽。
