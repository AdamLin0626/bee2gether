# 西洋棋

- **ID:** `chess`
- **模式:** 1P / 2P

## State

`board[64]`、`sideToMove`、`selectedSquare`、`legalMoves`、`castlingRights`、`enPassantTarget`、`phase`、`winner`。

## Actions

- `selectSquare(square)`。
- `move(from, to, promotionPiece?)`：只能提交 legal move。
- `restart()`。

## 規則與 View

View 顯示 8×8 棋盤、棋子、選取狀態、合法目的格、將軍和升變選項。Model 驗證將軍、將死、逼和、王車易位、吃過路兵與升變；不可只檢查棋子移動方向。
