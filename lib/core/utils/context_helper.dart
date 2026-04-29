class ContextHelper {
  static const List<String> breakfastCategories = ['Breakfast'];
  static const List<String> lunchCategories = ['Chicken', 'Pasta', 'Vegetarian'];
  static const List<String> dinnerCategories = ['Beef', 'Seafood', 'Lamb'];

  static String getMealTimeLabel() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) return 'Breakfast';
    if (hour >= 11 && hour < 17) return 'Lunch';
    return 'Dinner';
  }

  static String getMealTimeCategory() {
    switch (getMealTimeLabel()) {
      case 'Breakfast':
        return breakfastCategories.first;
      case 'Lunch':
        return lunchCategories.first;
      default:
        return dinnerCategories.first;
    }
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning!';
    if (hour >= 12 && hour < 17) return 'Good Afternoon!';
    if (hour >= 17 && hour < 21) return 'Good Evening!';
    return 'Good Night!';
  }

  static String getMealEmoji() {
    switch (getMealTimeLabel()) {
      case 'Breakfast':
        return '🍳';
      case 'Lunch':
        return '🥗';
      default:
        return '🍽️';
    }
  }
}
