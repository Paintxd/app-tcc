import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SaveFoodResults {
  Future<bool> saveFoodResult({
    required int calories,
    required double carboidrato,
    required double gordura,
    required double proteina,
    required String food,
    required String imageUrl,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return false;
      }

      final userId = user.uid;

      // Referência para o documento do usuário
      final userDocRef = FirebaseFirestore.instance.collection("results").doc(userId);

      // Subcoleção com ID aleatório
      final itemsCollectionRef = userDocRef.collection("items");

      await itemsCollectionRef.add({
        "calories": calories,
        "food": food,
        "imageUrl": imageUrl,
        "createdAt": DateTime.now(),
        "carboidrato": carboidrato,
        "gordura": gordura,
        "proteina": proteina,
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserFoodResults() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return [];

      final userId = user.uid;
      final itemsCollectionRef = FirebaseFirestore.instance.collection("results").doc(userId).collection("items");

      final querySnapshot = await itemsCollectionRef.orderBy("createdAt", descending: true).get();

      return querySnapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }
}
