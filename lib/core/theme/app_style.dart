class _ItemPadding {
  final double top;
  final double bottom;
  final double small;
  final double extra;

  const _ItemPadding({
    this.top = 16.0,
    this.bottom = 16.0,
    this.small = 8.0,
    this.extra = 24.0,
  });

  double get buttom => bottom;
}

/// 全域間距常數
const itemPadding = _ItemPadding(
  top: 20.0,
  bottom: 24.0,
  small: 8.0,
  extra: 32.0,
);

/// 圖示尺寸定義類別
class IconSize {
  final double small;
  final double medium;
  final double large;
  final double extra;

  const IconSize({
    this.small = 16.0,
    this.medium = 24.0,
    this.large = 28.0,
    this.extra = 36.0,
  });
}
