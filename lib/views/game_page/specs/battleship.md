# 海戰棋

- **ID:** `battleship`
- **模式:** 1P / 2P

## State

每位玩家的 `fleet`（船艦座標、方向、長度）、`shots`、`hits`、`ready`；另有 `currentPlayer`、`phase` 和 `winner`。對手未被擊中的船座標必須隱藏。

## Actions

- `selectShip(shipId)`、`rotateShip()`、`placeShip(startCell)`、`setReady()`。
- `fire(cell)`：只可射擊對手尚未射過的格子。
- `restart()`。

## 規則與 View

使用 10×10 海域與標準船隊。設定階段可放置和旋轉船；對戰階段輪流射擊。View 分開呈現己方船位和對手海域，顯示命中、落空、擊沉及輪到誰。
