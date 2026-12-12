// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';
import 'recipe_repository.dart';

class ApiRecipeRepository implements RecipeRepository {
  static const String _baseUrl = 'https://dummyjson.com';

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      print('📡 GET $uri → ${response.statusCode}');

      return response;
    } on TimeoutException {
      throw Exception('Սերվերը չի պատասխանում');
    } on SocketException {
      throw Exception('Ստուգեք ինտերնետ կապը');
    } on http.ClientException {
      throw Exception('Ստուգեք ինտերնետ կապը');
    }
  }

  void _checkStatus(http.Response response) {
    if (response.statusCode == 404) {
      throw Exception('Բաղադրատոմսը չի գտնվել');
    }

    if (response.statusCode != 200) {
      throw Exception('Սերվերի սխալ, փորձեք ավելի ուշ');
    }
  }

  List<Recipe> _parseRecipes(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final recipesJson = data['recipes'] as List<dynamic>;

    final recipes = recipesJson
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();

    print('🍽️ Ստացվել է ${recipes.length} բաղադրատոմս');

    return recipes;
  }

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final uri = Uri.parse('$_baseUrl/recipes');
    final response = await _get(uri);

    _checkStatus(response);

    return _parseRecipes(response);
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    final uri = Uri.parse('$_baseUrl/recipes/$id');
    final response = await _get(uri);

    _checkStatus(response);

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    print('🍽️ Ստացվել է 1 բաղադրատոմս');

    return Recipe.fromJson(data);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    final uri = Uri.parse('$_baseUrl/recipes/search').replace(
      queryParameters: {'q': query},
    );

    final response = await _get(uri);

    _checkStatus(response);

    return _parseRecipes(response);
  }
}