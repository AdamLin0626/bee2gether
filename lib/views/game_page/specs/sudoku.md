# 數獨

- **ID:** `sudoku`
- **模式:** 單人解題 / 2P 共用棋盤輪流填格

## State

`puzzle[81]`、`entries[81]`、`selectedCell`、`activePlayer`、`mistakes`、`phase`、`result`。原始題目不可被輸入覆蓋。

## Actions

- `selectCell(index)`。
- `setValue(index, digit)`：digit 為 1–9，且不違反列、欄、九宮格規則。
- `erase(index)`、`requestHint(index)`、`checkSolution()`、`restart()`。

## 規則與 View

View 顯示 9×9 棋盤、固定題目、使用者輸入、選取格、數字鍵盤和錯誤/提示狀態。完成且符合解答才結束。
