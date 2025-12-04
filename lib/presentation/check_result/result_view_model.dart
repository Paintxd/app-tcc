import 'package:flutter/material.dart';
import 'package:food_analyzer/configuration/api/food_detector_network.dart';

import '../../configuration/food_calories.dart';
import '../../configuration/save_food_results.dart';

class ResultViewModel extends ChangeNotifier {
  String resultFood = '';
  bool loading = false;
  FoodData? foodData;

  Future<void> uploadUserResult(String imageUrl) async {
    loading = true;
    final result = await FoodDetectorNetwork().getFoodPrediction(imageUrl);
    if (!result.toString().contains('Falha')) {
      resultFood = result.toString();
      getFoodData();
    }
    loading = false;
    notifyListeners();
  }

  void getFoodData() {
    final key = resultFood.trim().toLowerCase();
    foodData = foodCalories[key];
  }

  void updateFoodData() {
    resultFood = resultadoController.text.isNotEmpty ? resultadoController.text : resultFood;
    foodData = FoodData(
      calorias: int.tryParse(caloriasController.text) ?? foodData?.calorias ?? 0,
      proteina: double.tryParse(proteinaController.text) ?? foodData?.proteina ?? 0,
      carboidratos: double.tryParse(carboidratosController.text) ?? foodData?.carboidratos ?? 0,
      gorduras: double.tryParse(gorduraController.text) ?? foodData?.gorduras ?? 0,
    );
    notifyListeners();
  }

  final TextEditingController resultadoController = TextEditingController();
  final TextEditingController caloriasController = TextEditingController();
  final TextEditingController carboidratosController = TextEditingController();
  final TextEditingController gorduraController = TextEditingController();
  final TextEditingController proteinaController = TextEditingController();

  Future<bool> saveResult(String imageUrl) async {
    return SaveFoodResults().saveFoodResult(
        food: resultFood,
        imageUrl: imageUrl,
        calories: foodData!.calorias,
        carboidrato: foodData!.carboidratos,
        gordura: foodData!.gorduras,
        proteina: foodData!.proteina);
  }
}
