/// Bottom-navigation tab indices. Always use these instead of numbers, so
/// reordering tabs can never send a button to the wrong screen.
abstract final class AppTab {
  static const int home = 0;
  static const int maps = 1;
  static const int record = 2;
  static const int progress = 3;
  static const int you = 4;
}
