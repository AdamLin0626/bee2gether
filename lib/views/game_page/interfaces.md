# Model 與 Controller 介面

舊遊戲專屬 Widget 已移除。每款遊戲的 Model 放在 `lib/models/`，Controller 放在 `lib/views/`；Controller extends `ChangeNotifier`，修改狀態後會通知 listener。以下列出目前程式碼確實提供的欄位與方法。

> `specs/<id>.md` 是目標遊戲規格；現有 Controller 保留舊參考版已完成的簡化玩法。規格中未列在下表的動作還沒有接入 Controller，若 UI 需要該規則，應先擴充 Model／Controller。

## 建立與監聽

```dart
final controller = TicTacToeController();
controller.addListener(handleChange);

// 在 build 中讀取，不要由 UI 直接修改 model 欄位。
final model = controller.model;
controller.play(4);

controller.removeListener(handleChange);
controller.dispose();
```

可用 `AnimatedBuilder(animation: controller, builder: ...)` 監聽。Model 欄位目前是可變欄位；請由 Controller 更新，避免 UI 繞過規則驗證。

## 入口、目錄和工廠

- `GameInfo`、`gameCatalog`、`gameInfoFor(String id)`：`lib/models/gameCatalogModel.dart`。查無 ID 回傳 `null`。
- `createGameController(String gameId)`：`lib/views/gameControllerFactory.dart`。回傳對應的 `ChangeNotifier`；未知 ID 丟出 `ArgumentError`。若要使用具體 Model 型別，依 ID 建立對應 Controller 類別。
- `newPage(BuildContext context, String gameId)`：`lib/views/newPage.dart`。有效 ID 開啟通用空白頁並建立 Controller；未知 ID 不開頁。通用頁會在關閉時 dispose Controller。自訂 UI 可改寫 `GameHostPage` 的 body，或自行建立 Controller 和頁面。

```dart
FilledButton(
  onPressed: () => newPage(context, 'reversi'),
  child: const Text('開始黑白棋'),
)
```

若自訂頁面自行建立 Controller，請由該頁持有並 dispose；不要同時呼叫 `newPage` 建立第二份遊戲狀態。

## 各遊戲的實際 API

| ID | Model 欄位／型別 | Controller 方法 |
|---|---|---|
| `1a2b` | `String secret`, `String input`, `List<NumberGuessEntry> history`, `bool finished` | `addDigit(String)`, `clearInput()`, `backspace()`, `submit() -> bool`, `restart()` |
| `tictactoe` | `List<int> cells`（9 格，0 空／1／2）, `int turn`, `int winner`（0 進行中／-1 平手／玩家編號） | `play(int index)`, `restart()` |
| `dotsandboxes` | `List<int> lines`, `List<int> owners`（各 9 格）, `int turn`, `int score1`, `int score2` | `drawSideForBox(int box)`, `restart()` |
| `yahtzee` | `List<int> dice`, `Set<int> held`, `List<Set<String>> used`, `List<int> scores`, `int turn`（0/1）, `int rollsLeft` | `toggleHeld(int index)`, `roll()`, `scoreFor(String category) -> int`, `keepScore(String category) -> bool`, `restart()` |
| `chess` | `List<String> board`（64 格，空格為空字串）, `int turn`（1 白／2 黑）, `int? selected`, `String status`, `bool finished` | `canMove(int from, int to) -> bool`, `selectOrMove(int index)`, `restart()` |
| `battleship` | `Set<int> enemyShips`, `Set<int> playerShips`, `Set<int> shots`, `Set<int> enemyShots`, `int hitCount`, `int lostCount`, `String status`, `bool finished` | `fire(int index)`, `restart()`；格子索引 0–63 |
| `airhockey` | `HockeyPoint puck`, `HockeyPoint velocity`（`x/y` 為正規化座標）, `double bottomPaddle`, `double topPaddle`, `int score1/score2`, `bool finished` | `start()`, `stop()`, `setBottomPaddle(double x)`, `tick()`, `restart()` |
| `connectfour` | `List<int> cells`（42 格，row-major）, `int turn`, `int winner`（0 進行中／-1 平手／玩家編號） | `drop(int column)`, `restart()` |
| `reversi` | `List<int> cells`（64 格，0 空／1／2）, `int turn`, `bool finished` | `legalMoves([int? player]) -> List<int>`, `play(int index) -> bool`, `restart()` |
| `memory` | `List<String> cards`, `Set<int> open`, `Set<int> matched`, `int? first`, `int turn`, `int score1/score2`, `bool checking/finished` | `flip(int index) -> Future<void>`, `restart()`；第二張牌會等待 700ms 後結算 |
| `sudoku` | `List<int> cells`（81 格，0 空）, `int? selected`, `bool finished` | `select(int index)`, `isValid(int index, int value) -> bool`, `setValue(int value) -> bool`, `clearValue()`, `restart()` |
| `mancala` | `List<int> pits`（0–5 玩家1、6 store、7–12 玩家2、13 store）, `int turn`, `bool finished` | `sideEmpty(int player) -> bool`, `move(int index)`, `restart()` |
| `slapjack` | `List<int> deck`, `List<int> pile`, `int turn`, `int score1/score2`, `bool awaitSlap/finished`, `String status` | `playCard()`, `slap(int player) -> bool`, `restart()` |
| `blackjack` | `List<int> player`, `List<int> dealer`, `bool finished`, `String status` | `handValue(List<int>) -> int`, `cardLabel(int) -> String`, `deal()`, `hit()`, `stand()`, `restart()` |
| `liarsdice` | `List<int> dice1/dice2`, `int bidCount`, `int bidFace`, `int turn`, `String status` | `bid(int face)`, `challenge() -> bool`, `newRound()`, `restart()` |
| `ninetynine` | `int total/turn/lives1/lives2`, `List<int> hand`, `String status`, `bool finished` | `play(int index)`, `cardLabel(int rank) -> String`, `restart()` |
| `guesswho` | `List<GuessWhoCharacter> characters`, `int secret`, `Set<int> removed`, `int? selected`, `bool finished`, `String status` | `askAboutGlasses(bool)`, `eliminate(int index)`, `guess(int index)`, `restart()` |
| `dominoes` | `List<List<int>> hand1/hand2/boneyard/chain`, `int turn`, `bool finished`; `currentHand` 依 turn 回傳手牌 | `canPlay(List<int> tile) -> bool`, `play(List<int>) -> bool`, `drawTile() -> bool`, `passTurn() -> bool`, `restart()` |

## 目前簡化規則

這次搬移以舊參考 Dart 寫過的行為為範圍，並未補齊各規格中的完整規則：

- 點格棋目前以每格累積四次 `drawSideForBox(box)` 代表完成方格，尚未建模實際水平／垂直邊。
- 西洋棋驗證基本棋子移動與路徑，沒有將軍、將死、王車易位、吃過路兵或升變。
- 海戰棋目前是固定 8×8 船位，沒有放船設定階段；吹牛骰目前依 face 累加喊價次數。
- Blackjack 目前只有發牌、要牌和停牌；快艇骰分類與牌局流程採用參考版簡化規則。
- Slapjack 沒有拍牌時限或錯拍處罰；猜猜我是誰目前只支援詢問眼鏡特徵。

## UI 與生命週期

1. UI 只讀 Model；落子、出牌、擲骰和選擇都呼叫 Controller。
2. 用 Model 的回合、完成狀態、分數和可行動資訊呈現畫面；不要在 Widget 重算勝負或移動規則。
3. 1A2B 的 `secret`、猜猜我是誰的 `secret`、海戰棋船位和吹牛骰的骰子都在本機 Model 中可讀。製作線上模式時，需拆分玩家可見資料，不能把完整 Model 傳給對手。
4. Controller 為頁面持有資源；離開頁面時移除 listener 並 dispose。Air Hockey 預設不啟動計時器，畫面準備好後呼叫 `start()`，離開或暫停時呼叫 `stop()`。

逐款遊戲的畫面需求與目標規則見同目錄的 `specs/<id>.md`。
