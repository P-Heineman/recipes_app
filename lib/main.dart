import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'מתכונים',
      home: RecipesScreen(),
    );
  }
}

class RecipesScreen extends StatefulWidget {
  @override
  _RecipesScreenState createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  List meals = [];
  bool isLoading = false;
  TextEditingController controller = TextEditingController();

  Future<void> fetchRecipes(String query) async {
    setState(() => isLoading = true);
    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=$query'),
    );
    final data = json.decode(response.body);
    setState(() {
      meals = data['meals'] ?? [];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('מתכונים')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'חפש מתכון (chicken, meat...)',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => fetchRecipes(controller.text),
                ),
              ),
              onSubmitted: fetchRecipes,
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      return ListTile(
                        leading: Image.network(
                          meal['strMealThumb'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                        title: Text(meal['strMeal']),
                        subtitle: Text(meal['strCategory']),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
