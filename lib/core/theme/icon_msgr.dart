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
  static const double toolbar = 30.0;
  static const double content = 25.0;
  static const double extralarge = 55.0;
}