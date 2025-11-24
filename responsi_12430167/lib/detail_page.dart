import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'api_service.dart';

class DetailPage extends StatelessWidget {
  final String idMeal;
  final ApiService apiService = ApiService();

  DetailPage({required this.idMeal});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Meal Detail")),
      body: FutureBuilder<Map<String, dynamic>>(
        future: apiService.fetchMealDetail(idMeal),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) return Center(child: Text("No Data"));

          var meal = snapshot.data!;
          
          return SingleChildScrollView(
            child: Column(
              children: [
                Image.network(meal['strMealThumb']),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          meal['strMeal'],
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(child: Text("Category: ${meal['strCategory']} | Area: ${meal['strArea']}")),
                      SizedBox(height: 20),
                      
                      Text("Ingredients", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Divider(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: 20,
                        itemBuilder: (context, index) {
                          String? ingredient = meal['strIngredient${index + 1}'];
                          String? measure = meal['strMeasure${index + 1}'];
                          
                          if (ingredient != null && ingredient.isNotEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.0),
                              child: Row(
                                children: [
                                  Icon(Icons.circle, size: 8),
                                  SizedBox(width: 8),
                                  Text("$measure $ingredient"),
                                ],
                              ),
                            );
                          }
                          return SizedBox.shrink();
                        },
                      ),
                      
                      SizedBox(height: 20),
                      Text("Instructions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Divider(),
                      Text(meal['strInstructions']),
                      
                      SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.play_circle_fill),
                          label: Text("Watch Tutorial"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            if (meal['strYoutube'] != null && meal['strYoutube'] != "") {
                              _launchURL(meal['strYoutube']);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("No video available")),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}