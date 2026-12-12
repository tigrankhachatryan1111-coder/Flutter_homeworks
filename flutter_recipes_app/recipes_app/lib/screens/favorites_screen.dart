import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:recipes_app/models/recipe.dart';
import 'package:recipes_app/providers/favorites_provider.dart';
import 'package:recipes_app/repositories/api_recipe_repository.dart';
import 'package:recipes_app/repositories/recipe_repository.dart';
import 'package:recipes_app/screens/recipe_details_screen.dart';
import 'package:recipes_app/widgets/error_view.dart';
import 'package:recipes_app/widgets/recipe_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final RecipeRepository repository = ApiRecipeRepository();

  late Future<List<Recipe>> recipesFuture;

  @override
  void initState() {
    super.initState();
    recipesFuture = repository.fetchRecipes();
  }

  void reloadRecipes() {
    setState(() {
      recipesFuture = repository.fetchRecipes();
    });
  }

  void removeFavorite(Recipe recipe) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Հանվեց սիրելիներից'),
        action: SnackBarAction(
          label: 'Չեղարկել',
          onPressed: () {
            context.read<FavoritesProvider>().toggle(recipe.id);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.select<FavoritesProvider, Set<int>>(
      (provider) => provider.ids,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB54415),
        foregroundColor: Colors.white,
        title: const Text('Սիրելիներ'),
      ),
      body: FutureBuilder<List<Recipe>>(
        future: recipesFuture,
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
              onRetry: reloadRecipes,
            );
          }

          final allRecipes = snapshot.data ?? [];

          final favoriteRecipes = allRecipes
              .where((recipe) => favoriteIds.contains(recipe.id))
              .toList();

          if (favoriteRecipes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Դեռ սիրելի չկա',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: favoriteRecipes.length,
            itemBuilder: (context, index) {
              final recipe = favoriteRecipes[index];

              return RecipeCard(
                recipe: recipe,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailsScreen(
                        recipeId: recipe.id,
                        recipe: recipe,
                      ),
                    ),
                  );
                },
                onFavoriteRemoved: () {
                  removeFavorite(recipe);
                },
              );
            },
          );
        },
      ),
    );
  }
}