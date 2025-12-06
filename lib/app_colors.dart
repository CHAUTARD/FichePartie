// Fichier : app_colors.dart

import 'package:flutter/material.dart';

// Classe contenant toutes les constantes de couleur de l'application.
class AppColors {
  // --- Couleurs de victoire et de fond ---
  
  // Vert clair pour le fond des scores de manche gagnée (par exemple 11-9)
  static const Color winningScoreBackground = Color(0xFFE0FFE0); 
  
  // Vert clair/moyen pour le texte du nom/prénom du joueur ayant gagné la partie (>= 3 manches)
  static const Color winningNameText = Color(0xFF81C784); 
  
  // Fond gris clair pour les champs en lecture seule (Nom, Prénom, Points, Entêtes)
  static const Color filledFieldColor = Color(0xFFF5F5F5); 

  // --- Couleurs des cartons ---
  
  // Fond Jaune pour carton J
  static final Color yellowCardColor = Colors.yellow.shade100;
  
  // Fond Orange pour carton J+R 1
  static final Color orangeRedCardColor = Colors.orange.shade100;
  
  // Fond Rouge pour carton J+R 2
  static final Color redCardColor = Colors.red.shade100;
}