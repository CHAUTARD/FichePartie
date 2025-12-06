// Fichier : player_data.dart

import 'package:flutter/material.dart';

// --- CLASSE D'ENCAPSULATION DES DONNÉES JOUEUR (Modèle UI) ---
class PlayerData {
  final String matchLetter; 
  final TextEditingController lastNameController;
  final TextEditingController firstNameController;
  final TextEditingController pointsController; 
  
  // Contrôleur combiné Nom, Prénom, Club pour affichage des cartons
  final TextEditingController nameController; 
  final TextEditingController yellowCardController;
  final TextEditingController yr1CardController;
  final TextEditingController yr2CardController;
  bool isTimeoutUsed; 
  
  // NOUVEAU: Contrôleurs pour les 5 manches de la partie
  final List<TextEditingController> gameScoreControllers; // 5 controllers (M1 à M5)
  
  PlayerData({
    required this.matchLetter, 
    required String lastName, 
    required String firstName, 
    required String clubName, 
    required String points, 
    this.isTimeoutUsed = false,
  }) : lastNameController = TextEditingController(text: lastName),
       firstNameController = TextEditingController(text: firstName),
       pointsController = TextEditingController(text: points), 
       nameController = TextEditingController(text: '$lastName, $firstName ($clubName)'), 
       yellowCardController = TextEditingController(),
       yr1CardController = TextEditingController(),
       yr2CardController = TextEditingController(),
       // Initialisation des 5 contrôleurs de score
       gameScoreControllers = List.generate(5, (_) => TextEditingController(text: ''));

  List<TextEditingController> get cardControllers => [
    yellowCardController, 
    yr1CardController, 
    yr2CardController
  ];
  
  // NOUVEAU : Méthode de sérialisation JSON pour le joueur
  Map<String, dynamic> toJson() {
    return {
      'matchLetter': matchLetter,
      'lastName': lastNameController.text,
      'firstName': firstNameController.text,
      'points': pointsController.text,
      'nameFull': nameController.text,
      'isTimeoutUsed': isTimeoutUsed,
      'cardYellow': yellowCardController.text,
      'cardYR1': yr1CardController.text,
      'cardYR2': yr2CardController.text,
      'scores': gameScoreControllers.map((c) => c.text).toList(),
    };
  }
  
  void dispose() {
    nameController.dispose();
    lastNameController.dispose();
    firstNameController.dispose();
    pointsController.dispose();
    yellowCardController.dispose();
    yr1CardController.dispose();
    yr2CardController.dispose();
    // Disposal des nouveaux contrôleurs
    for (var controller in gameScoreControllers) {
      controller.dispose();
    }
  }
}