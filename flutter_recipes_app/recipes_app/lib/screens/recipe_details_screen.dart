import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:recipes_app/models/recipe.dart';
import 'package:recipes_app/providers/favorites_provider.dart';
import 'package:recipes_app/repositories/api_recipe_repository.dart';
import 'package:recipes_app/repositories/recipe_repository.dart';
import 'package:recipes_app/widgets/error_view.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final int recipeId;
  final Recipe? recipe;

  const RecipeDetailsScreen({
    super.key,
    required this.recipeId,
    this.recipe,
  });

  @override
  State<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState
    extends State<RecipeDetailsScreen> {
  final RecipeRepository repository = ApiRecipeRepository();

  late Future<Recipe> recipeFuture;

  final Set<int> checkedIngredients = {};

  @override
  void initState() {
  super.initState();

  recipeFuture = widget.recipe != null
      ? Future.value(widget.recipe!)
      : repository.fetchRecipeById(widget.recipeId);
}

  void reloadRecipe() {
    setState(() {
      recipeFuture = repository.fetchRecipeById(widget.recipeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F3),
      body: FutureBuilder<Recipe>(
        future: recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFB54415),
              ),
            );
          }

          if (snapshot.hasError) {
            final errorMessage = snapshot.error
                .toString()
                .replaceFirst('Exception: ', '');

            return ErrorView(
              message: errorMessage,
              onRetry: reloadRecipe,
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Բաղադրատոմսը չի գտնվել'),
            );
          }

          final recipe = snapshot.data!;

          final isFavorite = context.select<FavoritesProvider, bool>(
            (provider) => provider.isFavorite(recipe.id),
          );

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: const Color(0xFFB54415),
                foregroundColor: Colors.white,
                title: const Text('Բաղադրատոմս'),
                actions: [
                  IconButton(
                    onPressed: () {
                      context
                          .read<FavoritesProvider>()
                          .toggle(recipe.id);
                    },
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                  ),
                ],
                flexibleSpace: LayoutBuilder(
                  builder: (context, constraints) {
                    return FlexibleSpaceBar(
                      background: Hero(
                        tag: 'recipe-image-${recipe.id}',
                        child: Image.network(
                          recipe.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade300,
                              child: const Icon(
                                Icons.broken_image,
                                size: 50,
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            recipe.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildInfoChip(
                            Icons.restaurant,
                            recipe.cuisine,
                          ),
                          _buildInfoChip(
                            Icons.signal_cellular_alt,
                            recipe.difficulty.name,
                          ),
                          _buildInfoChip(
                            Icons.timer_outlined,
                            '${recipe.cookTimeMinutes} րոպե',
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Բաղադրիչներ',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      ...recipe.ingredients.asMap().entries.map(
                        (entry) {
                          final index = entry.key;
                          final ingredient = entry.value;
                          final isChecked =
                              checkedIngredients.contains(index);

                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity:
                                ListTileControlAffinity.leading,
                            activeColor: const Color(0xFFB54415),
                            value: isChecked,
                            title: Text(
                              ingredient,
                              style: TextStyle(
                                decoration: isChecked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isChecked
                                    ? Colors.grey
                                    : Colors.black87,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  checkedIngredients.add(index);
                                } else {
                                  checkedIngredients.remove(index);
                                }
                              });
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Պատրաստման եղանակը',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      ...recipe.instructions.asMap().entries.map(
                        (entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor:
                                      const Color(0xFFB54415),
                                  child: Text(
                                    '${entry.key + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      entry.value,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(
        icon,
        size: 18,
        color: const Color(0xFFB54415),
      ),
      label: Text(label),
      backgroundColor: Colors.white,
      side: BorderSide.none,
    );
  }
}