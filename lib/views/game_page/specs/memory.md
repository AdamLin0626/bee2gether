# 記憶配對

- **ID:** `memory`
- **模式:** 1P / 2P

## State

`cards[]`（pairId、顯示內容）、`revealedIndices`、`matchedPairs`、`activePlayer`、`scores`、`isResolving`、`phase`。

## Actions

- `reveal(index)`：同時最多翻開兩張未配對卡。
- `resolvePair()`：由 controller 在配對檢查延遲後提交。
- `restart(seed?)`。

## 規則與 View

相同配對收下並得分，通常可繼續；未配對則蓋回並換人。動畫期間鎖住輸入。所有卡牌配對後依分數決定勝負。
