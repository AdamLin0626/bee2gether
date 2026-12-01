# Guess Who

- **ID:** `guesswho`
- **模式:** 2P

## State

角色 catalog、雙方私有 `secretCharacterId`、各自 `candidates[]`、`askedQuestions[]`、`currentPlayer`、`phase`、`winner`。secret 只傳給擁有者。

## Actions

- `askQuestion(questionId)`：提交是非題並記錄回答。
- `eliminateCharacter(characterId)`：從自己的候選清單排除。
- `guessCharacter(characterId)`：猜錯或猜中依規則結束。
- `restart()`。

## 規則與 View

View 顯示角色卡、候選狀態、問題清單和回答紀錄。角色特徵與答案由 model 根據私有角色計算；UI 不自行判斷是非答案。
