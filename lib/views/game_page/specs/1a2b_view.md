# 1A2B 數字輸入畫面規格

此文件描述之後重寫的輸入元件；舊的 `A1B2View` Widget 已移除。答案與猜測判定由 `NumberGuessController` 負責，畫面只讀取 `NumberGuessModel` 並呼叫 Controller。

## Model 與操作

- Model：`lib/models/numberGuessModel.dart`
- Controller：`lib/views/numberGuessController.dart`
- 輸入使用 `model.input`，歷史紀錄使用 `model.history`，完成狀態使用 `model.finished`。
- 數字鍵呼叫 `addDigit(digit)`；清除呼叫 `clearInput()`；退格呼叫 `backspace()`；送出呼叫 `submit()`。
- `submit()` 僅接受四個不重複數字，成功時把猜測與 A/B 結果放入 history，並在全中時設為完成。
- 完成後禁用數字輸入；重新開始呼叫 `restart()`。

## 建議畫面內容

- 顯示四個輸入位置與猜測歷史。
- 顯示 0–9 數字鍵、清除、退格和送出控制。
- 輸入未滿四位、數字重複或遊戲已完成時，停用送出按鈕。
- 猜測歷史使用 Controller 產生的結果，不在 Widget 內重算 A/B。
