# 播棋（Kalah）

- **ID:** `mancala`
- **模式:** 1P / 2P

## State

`pits[14]`（含兩個 store）、`currentPlayer`、`phase`、`scores`、`winner`。

## Actions

- `sow(pitIndex)`：只能選自己的非空 pit。
- `restart()`。

## 規則與 View

Model 負責逐坑播子、略過對手 store、落入己方 store 的續手、空坑捕獲和一側清空後結算。View 顯示雙方 pit、store、回合及得分。
