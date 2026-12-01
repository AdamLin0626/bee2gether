# Game Page 規格

此目錄保存遊戲規則與 UI 重寫規格。遊戲邏輯已拆成 Model 和 Controller：Model 放在 `lib/models/`，Controller 放在 `lib/views/`。舊遊戲專屬 Widget 已移除，UI 可以依照本目錄的規格重新實作。

## 入口

遊戲按鈕可沿用：

```dart
onPressed: () => newPage(context, 'tictactoe')
```

`newPage(BuildContext context, String gameId)` 位於 `lib/views/newPage.dart`，會依 ID 建立 Controller 並開啟空白通用頁。新 UI 可在 `GameHostPage` 的 body 接入，或自行讀取 Model／呼叫 Controller。

若要在自訂畫面使用邏輯：

```dart
final controller = TicTacToeController();
final state = controller.model;
controller.addListener(onStateChanged);
controller.play(0);
```

畫面關閉時移除 listener 並呼叫 `controller.dispose()`。通用 `newPage` 頁面會自動 dispose 它建立的 Controller。

## 遊戲與程式檔案

| ID | Model | Controller | 規格 |
|---|---|---|---|
| `1a2b` | `numberGuessModel.dart` | `numberGuessController.dart` | [1a2b.md](specs/1a2b.md) |
| `tictactoe` | `ticTacToeModel.dart` | `ticTacToeController.dart` | [tictactoe.md](specs/tictactoe.md) |
| `dotsandboxes` | `dotsAndBoxesModel.dart` | `dotsAndBoxesController.dart` | [dotsandboxes.md](specs/dotsandboxes.md) |
| `yahtzee` | `yahtzeeModel.dart` | `yahtzeeController.dart` | [yahtzee.md](specs/yahtzee.md) |
| `chess` | `chessModel.dart` | `chessController.dart` | [chess.md](specs/chess.md) |
| `battleship` | `battleshipModel.dart` | `battleshipController.dart` | [battleship.md](specs/battleship.md) |
| `airhockey` | `airHockeyModel.dart` | `airHockeyController.dart` | [airhockey.md](specs/airhockey.md) |
| `connectfour` | `connectFourModel.dart` | `connectFourController.dart` | [connectfour.md](specs/connectfour.md) |
| `reversi` | `reversiModel.dart` | `reversiController.dart` | [reversi.md](specs/reversi.md) |
| `memory` | `memoryModel.dart` | `memoryController.dart` | [memory.md](specs/memory.md) |
| `sudoku` | `sudokuModel.dart` | `sudokuController.dart` | [sudoku.md](specs/sudoku.md) |
| `mancala` | `mancalaModel.dart` | `mancalaController.dart` | [mancala.md](specs/mancala.md) |
| `slapjack` | `slapjackModel.dart` | `slapjackController.dart` | [slapjack.md](specs/slapjack.md) |
| `blackjack` | `blackjackModel.dart` | `blackjackController.dart` | [blackjack.md](specs/blackjack.md) |
| `liarsdice` | `liarsDiceModel.dart` | `liarsDiceController.dart` | [liarsdice.md](specs/liarsdice.md) |
| `ninetynine` | `ninetyNineModel.dart` | `ninetyNineController.dart` | [ninetynine.md](specs/ninetynine.md) |
| `guesswho` | `guessWhoModel.dart` | `guessWhoController.dart` | [guesswho.md](specs/guesswho.md) |
| `dominoes` | `dominoesModel.dart` | `dominoesController.dart` | [dominoes.md](specs/dominoes.md) |

## UI 與遊戲邏輯分工

- Model 保存棋盤、手牌、回合、分數和結束狀態。
- Controller 驗證操作、更新 Model，並以 `ChangeNotifier` 通知畫面重建。
- UI 讀取 `controller.model`，使用 Controller 的方法送出操作；不要直接改 Model 欄位。
- `lib/models/gameCatalogModel.dart` 保存遊戲 ID、名稱、簡介和圖示；`lib/views/gameControllerFactory.dart` 依 ID 建立 Controller。
- `airHockeyController` 的計時器需由 UI 呼叫 `start()`，頁面結束時必須 dispose Controller。
- 隱藏答案或對手資訊只供本機遊戲邏輯使用；製作線上模式時，不可把秘密欄位傳給對手。

`specs/<id>.md` 記錄目標遊戲規則與 UI 需求；目前搬出的 Controller 保留舊參考版已實作的簡化規則。若規格提到的動作不在 [interfaces.md](interfaces.md) 的 API 表中，代表該規則尚未接入 Controller，UI 開發前需先補上遊戲邏輯。

每款遊戲的狀態、操作和畫面需求見 `specs/`。其中 `1a2b_view.md` 保留 A1B2 畫面的輸入與歷史紀錄需求。
