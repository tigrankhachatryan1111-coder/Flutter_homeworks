
import 'package:flutter/material.dart';

import 'package:recipes_app/models/recipe.dart';
import 'package:recipes_app/repositories/recipe_repository.dart';
import 'package:recipes_app/repositories/api_recipe_repository.dart';
import 'package:recipes_app/widgets/recipe_tile.dart';
import 'package:recipes_app/screens/recipe_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RecipeRepository repository = ApiRecipeRepository();

  late Future<List<Recipe>> recipesFuture;

  Future<List<Recipe>>? searchFuture;

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';
  Difficulty? selectedDifficulty;

  @override
  void initState() {
    super.initState();
    recipesFuture = repository.fetchRecipes();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void onSearchChanged(String query) {
    setState(() {
      searchQuery = query.trim();

      if (searchQuery.isEmpty) {
        searchFuture = null;
      } else {
        searchFuture = repository.searchRecipes(searchQuery);
      }
    });
  }

  void reloadRecipes() {
    setState(() {
      if (searchQuery.isEmpty) {
        recipesFuture = repository.fetchRecipes();
      } else {
        searchFuture = repository.searchRecipes(searchQuery);
      }
    });
  }

  Future<void> onRefresh() async {
    final future = searchQuery.isEmpty
        ? repository.fetchRecipes()
        : repository.searchRecipes(searchQuery);

    setState(() {
      if (searchQuery.isEmpty) {
        recipesFuture = future;
      } else {
        searchFuture = future;
      }
    });

    try {
      await future;
    } catch (_) {}
  }

  List<Recipe> filterRecipes(List<Recipe> recipes) {
    if (selectedDifficulty == null) {
      return recipes;
    }

    return recipes
        .where((recipe) => recipe.difficulty == selectedDifficulty)
        .toList();
  }

  Widget buildDifficultyChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFB54415),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? const Color(0xFFB54415)
              : Colors.grey.shade300,
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : const Color(0xFF1F2937),
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB54415),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Բաղադրատոմսեր',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Որոնել բաղադրատոմս...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
              ),
            ),
          ),

          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  buildDifficultyChip(
                    label: 'Բոլորը',
                    isSelected: selectedDifficulty == null,
                    onTap: () {
                      setState(() => selectedDifficulty = null);
                    },
                  ),
                  const SizedBox(width: 8),
                  buildDifficultyChip(
                    label: 'Easy',
                    isSelected:
                        selectedDifficulty == Difficulty.easy,
                    onTap: () {
                      setState(() {
                        selectedDifficulty =
                            selectedDifficulty == Difficulty.easy
                                ? null
                                : Difficulty.easy;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  buildDifficultyChip(
                    label: 'Medium',
                    isSelected:
                        selectedDifficulty == Difficulty.medium,
                    onTap: () {
                      setState(() {
                        selectedDifficulty =
                            selectedDifficulty == Difficulty.medium
                                ? null
                                : Difficulty.medium;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: FutureBuilder<List<Recipe>>(
              future: searchQuery.isEmpty
                  ? recipesFuture
                  : searchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFB54415),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Color(0xFFB54415),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Սխալ տեղի ունեցավ տվյալները բեռնելիս',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: reloadRecipes,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFB54415),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Կրկին փորձել'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allRecipes = snapshot.data ?? [];
                final filteredRecipes =
                    filterRecipes(allRecipes);

                if (filteredRecipes.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: onRefresh,
                    color: const Color(0xFFB54415),
                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Text(
                            searchQuery.isNotEmpty
                                ? 'Ոչինչ չի գտնվել'
                                : 'Բաղադրատոմսեր չկան',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: onRefresh,
                  color: const Color(0xFFB54415),
                  child: ListView.separated(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(14),
                    itemCount: filteredRecipes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];

                      return RecipeTile(
                        recipe: recipe,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RecipeDetailsScreen(
                                recipeId: recipe.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
