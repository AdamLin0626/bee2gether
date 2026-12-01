class GuessWhoCharacter {
  const GuessWhoCharacter({
    required this.name,
    required this.hasHat,
    required this.hasGlasses,
  });

  final String name;
  final bool hasHat;
  final bool hasGlasses;
}

class GuessWhoModel {
  GuessWhoModel({required this.secret})
    : characters = const [
        GuessWhoCharacter(name: '小蜜蜂', hasHat: true, hasGlasses: false),
        GuessWhoCharacter(name: '蜂蜜熊', hasHat: false, hasGlasses: true),
        GuessWhoCharacter(name: '太陽花', hasHat: true, hasGlasses: true),
        GuessWhoCharacter(name: '月亮兔', hasHat: false, hasGlasses: false),
        GuessWhoCharacter(name: '草莓貓', hasHat: true, hasGlasses: false),
        GuessWhoCharacter(name: '星星狐', hasHat: false, hasGlasses: true),
      ];

  final List<GuessWhoCharacter> characters;
  int secret;
  final Set<int> removed = {};
  int? selected;
  bool finished = false;
  String status = '先問對方是否戴眼鏡，再排除角色。';
}
