import 'package:flutter/material.dart';
import 'package:food_analyzer/presentation/check_result/result_view_model.dart';
import 'package:provider/provider.dart';

import '../../configuration/food_calories.dart';

class EditResultView extends StatefulWidget {
  const EditResultView({super.key});

  @override
  State<EditResultView> createState() => _EditResultViewState();
}

class _EditResultViewState extends State<EditResultView> {
  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ResultViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Resultado'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resultado Atual: ${viewModel.resultFood}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: viewModel.resultadoController,
                decoration: const InputDecoration(
                  labelText: 'Editar Resultado',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Calorias: ${viewModel.foodData!.calorias} kcal',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: viewModel.caloriasController,
                decoration: const InputDecoration(
                  labelText: 'Editar Resultado',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Carboidratos: ${viewModel.foodData!.carboidratos}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: viewModel.carboidratosController,
                decoration: const InputDecoration(
                  labelText: 'Editar Resultado',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Gordura: ${viewModel.foodData!.gorduras}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: viewModel.gorduraController,
                decoration: const InputDecoration(
                  labelText: 'Editar Resultado',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Proteinas: ${viewModel.foodData!.proteina}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: viewModel.proteinaController,
                decoration: const InputDecoration(
                  labelText: 'Editar Resultado',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  viewModel.updateFoodData();
                  Navigator.of(context).pop();
                },
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
