# 點格棋

- **ID:** `dotsandboxes`
- **模式:** 1P / 2P

## State

`horizontalEdges`、`verticalEdges`、`boxOwners`、`scores[p1,p2]`、`currentPlayer`、`phase`。棋盤尺寸由規則設定提供。

## Actions

- `drawEdge(edgeId)`：只接受尚未畫出的相鄰點邊。
- `restart()`。

## 規則與 View

View 顯示點、已畫線、已完成方格和分數。玩家完成方格時取得該格並保留回合；未完成方格則換人。所有鄰接、完成方格和最後勝負判定由 model 計算。
