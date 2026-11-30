enum AppIcon {
    add,
    aDot,
    back,
    cake,
    calender,
    diary,
    games,
    heart,
    home,
    image,
    language,
    list,
    login,
    logout,
    message,
    meun,
    payment,
    settings,
    user,
    notification,
    mute,
    pencil
}

extension AppIconPath on AppIcon {
  String get svg =>
      'assets/icons/${name}.svg';
}

class IconSize {
  static const double small = 16.0;  // 次要小圖示 (如輸入框前綴、標籤小圖)
  static const double medium = 20.0;  // 一般標準圖示 (如列表項目、AppBar 按鈕)
  static const double large = 28.0;   // 強調圖示 (如底部導覽列 Toolbar)
  static const double extra = 36.0;  // 特大圖示 (如卡片主視覺、空狀態圖示)
}