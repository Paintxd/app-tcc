import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:food_analyzer/presentation/check_result/edit_result_view.dart';
import 'package:food_analyzer/presentation/check_result/result_view_model.dart';
import 'package:food_analyzer/presentation/widgets/button_border_widget.dart';
import 'package:food_analyzer/presentation/widgets/button_full_widget.dart';
import 'package:provider/provider.dart';

class CheckResultView extends StatefulWidget {
  const CheckResultView({required this.imageBase64, required this.imageUrl, super.key});

  final String imageUrl;
  final Uint8List imageBase64;

  @override
  State<CheckResultView> createState() => _CheckResultViewState();
}

class _CheckResultViewState extends State<CheckResultView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ResultViewModel>(context, listen: false).uploadUserResult(widget.imageUrl);
    });
    final viewModel = Provider.of<ResultViewModel>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ResultViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado da Análise'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const EditResultView(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Image.network(
                      widget.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Resultado: ${viewModel.resultFood}',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Text('Tabela Nutricional:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  Text(
                    'Calorias: ${viewModel.foodData!.calorias} kcal para cada 100g (valor estimado)',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Carboidratos: ${viewModel.foodData!.carboidratos} para cada 100g (valor estimado)',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Gordura: ${viewModel.foodData!.gorduras} para cada 100g (valor estimado)',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Proteinas: ${viewModel.foodData!.proteina} para cada 100g (valor estimado)',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  Center(
                      child: ButtonFull(
                    label: 'Salvar Avaliação',
                    onPressed: () async {
                      final result = await viewModel.saveResult(widget.imageUrl);
                      if (result) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Avaliação salva com sucesso!'),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Não foi possível salvar a avaliação. Tente novamente mais tarde.'),
                          ),
                        );
                      }
                      Navigator.of(context).pop();
                    },
                  )),
                ],
              ),
            ),
            if (viewModel.loading) ...[
              Container(
                color: Colors.white,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.green),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
