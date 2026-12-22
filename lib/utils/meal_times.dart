/// Minutes after midnight at which a meal of this kind is usually eaten, for
/// a planned meal that has no time of its own.
int usualMealMinutes(String mealType) => switch (mealType.toLowerCase()) {
      'breakfast' => 8 * 60,
      'snack' => 15 * 60,
      'appetizer' => 17 * 60,
      'dinner' => 18 * 60,
      'dessert' => 19 * 60 + 30,
      _ => 12 * 60,
    };
