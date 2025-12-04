import 'package:http/http.dart' as http;

class FoodDetectorNetwork {

  Future<String> getFoodPrediction(String imageUrl) async {
    return 'arroz';
    try{
      final url = Uri.http('http://165.227.68.166/api/detect');
      var response = await http.post(url, body: {'image_url': imageUrl});
      if (response.statusCode == 200) {
        return response.body.toString();
      } else {
        throw Exception('Falha ao obter previsão de comida');
      }
    } catch (e) {
      throw Exception('Falha no sistema: $e');
    }
  }
}