enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  final String label;

  const Difficulty(this.label);
}

class Recipe {
  final int id;
  final String name;
  final String cuisine;
  final int cookTimeMinutes;
  final Difficulty difficulty;
  final double rating;
  final String image;
  final List<String> ingredients;
  final List<String> instructions;

  const Recipe({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.rating,
    required this.image,
    required this.ingredients,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as int,
      name: json['name'] as String,
      cuisine: json['cuisine'] as String,
      cookTimeMinutes: json['cookTimeMinutes'] as int,
      difficulty: Difficulty.values.firstWhere(
        (value) => value.label == json['difficulty'],
        orElse: () => Difficulty.medium,
      ),
      rating: (json['rating'] as num).toDouble(),
      image: json['image'] as String,
      ingredients: List<String>.from(json['ingredients']),
      instructions: List<String>.from(json['instructions']),
    );
  }
}
