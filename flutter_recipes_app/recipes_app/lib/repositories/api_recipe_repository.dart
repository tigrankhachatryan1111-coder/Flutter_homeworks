import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import 'recipe_repository.dart';

class ApiRecipeRepository implements RecipeRepository {
  static const String _baseUrl = 'https://dummyjson.com';

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/recipes'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսերը');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final recipesJson = data['recipes'] as List<dynamic>;

    return recipesJson
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/recipes/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսը');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return Recipe.fromJson(data);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    final uri = Uri.parse('$_baseUrl/recipes/search').replace(
      queryParameters: {'q': query},
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Չհաջողվեց գտնել բաղադրատոմսերը');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final recipesJson = data['recipes'] as List<dynamic>;

    return recipesJson
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
