// Fichier : xml_reader.dart

import 'package:xml/xml.dart';
import 'dart:async';

// ===============================================
// XML SOURCE DATA (Simule le fichier dans /Data)
// ===============================================

const String xmlSourceData = '''
<?xml version="1.0" encoding="UTF-8"?>
<Rencontre nom_competition="Exemple Pro A/B">
    <Equipe id="1" nom="Équipe A-D (Domicile)" club="CLIC-CLUB">
        <Joueur lettre="A" nom="Martin" prenom="Alexandre" points="1800"/>
        <Joueur lettre="B" nom="Dubois" prenom="Nicolas" points="1650"/>
        <Joueur lettre="C" nom="Petit" prenom="Sophie" points="1400"/>
        <Joueur lettre="D" nom="Leroy" prenom="David" points="1950"/>
    </Equipe>
    <Equipe id="2" nom="Équipe W-Z (Visiteur)" club="ASPTT">
        <Joueur lettre="W" nom="Bernard" prenom="Lucie" points="1750"/>
        <Joueur lettre="X" nom="Thomas" prenom="Julien" points="1550"/>
        <Joueur lettre="Y" nom="Robert" prenom="Emma" points="1350"/>
        <Joueur lettre="Z" nom="Richard" prenom="Antoine" points="2000"/>
    </Equipe>
    <Parties>
        <Partie numero="1" type="Simple" equipe1_joueur="A" equipe2_joueur="W"/>
        <Partie numero="2" type="Simple" equipe1_joueur="B" equipe2_joueur="X"/>
        <Partie numero="3" type="Simple" equipe1_joueur="C" equipe2_joueur="Y"/>
        <Partie numero="4" type="Simple" equipe1_joueur="D" equipe2_joueur="Z"/>
        <Partie numero="5" type="Simple" equipe1_joueur="A" equipe2_joueur="X"/>
        <Partie numero="6" type="Simple" equipe1_joueur="B" equipe2_joueur="W"/>
        <Partie numero="7" type="Simple" equipe1_joueur="D" equipe2_joueur="Y"/> 
        <Partie numero="8" type="Simple" equipe1_joueur="C" equipe2_joueur="Z"/>
        <Partie numero="9" type="Double" nom_double="Double 1" equipe1_joueurs="A, B" equipe2_joueurs="W, X"/>
        <Partie numero="10" type="Double" nom_double="Double 2" equipe1_joueurs="C, D" equipe2_joueurs="Y, Z"/>
        <Partie numero="11" type="Simple" equipe1_joueur="A" equipe2_joueur="Y"/>
        <Partie numero="12" type="Simple" equipe1_joueur="C" equipe2_joueur="W"/>
        <Partie numero="13" type="Simple" equipe1_joueur="D" equipe2_joueur="X"/>
        <Partie numero="14" type="Simple" equipe1_joueur="B" equipe2_joueur="Z"/>
    </Parties>
</Rencontre>
''';

// ===============================================
// MODÈLES DE DONNÉES
// ===============================================

class XmlPlayer {
  final String letter;
  final String nom;
  final String prenom;
  final String points;
  final String clubName;

  XmlPlayer({
    required this.letter,
    required this.nom,
    required this.prenom,
    required this.points,
    required this.clubName,
  });
}

// Nouveau modèle pour l'affichage dans le sélecteur
class MatchSummary {
  final int numero;
  final String displayInfo; // Ex: "A-W", "Double 1"
  
  MatchSummary({required this.numero, required this.displayInfo});
}


class XmlMatchDetails {
  final int numero;
  final String type;
  final XmlPlayer player1;
  final XmlPlayer player2;

  XmlMatchDetails({
    required this.numero,
    required this.type,
    required this.player1,
    required this.player2,
  });
}

// ===============================================
// LECTURE ET PARSING
// ===============================================

// Fonction simulant la lecture du fichier depuis le système de fichiers de la tablette
Future<String> readXmlFileFromTablet() async {
  // Simulation pour cet environnement :
  await Future.delayed(const Duration(milliseconds: 500)); 
  return xmlSourceData; 
}


class XmlParser {
  // Nouvelle méthode pour charger les résumés de toutes les parties
  static Future<List<MatchSummary>> loadAllMatchSummaries(String xmlContent) async {
    final document = XmlDocument.parse(xmlContent);
    final List<MatchSummary> summaries = [];

    final allMatchElements = document.findAllElements('Partie');
    
    for (var element in allMatchElements) {
      final numero = int.tryParse(element.getAttribute('numero') ?? '') ?? 0;
      final type = element.getAttribute('type');

      String displayInfo = 'Erreur';

      if (type == 'Simple') {
        final letter1 = element.getAttribute('equipe1_joueur') ?? '?';
        final letter2 = element.getAttribute('equipe2_joueur') ?? '?';
        displayInfo = '$letter1 - $letter2';
      } else if (type == 'Double') {
        displayInfo = element.getAttribute('nom_double') ?? 'Double Inconnu';
      }

      if (numero > 0) {
        summaries.add(MatchSummary(numero: numero, displayInfo: displayInfo));
      }
    }
    
    // Trier par numéro
    summaries.sort((a, b) => a.numero.compareTo(b.numero));
    return summaries;
  }
  
  static Future<XmlMatchDetails> loadMatchDetails(int matchNumber, String xmlContent) async {
    
    final document = XmlDocument.parse(xmlContent);

    final Map<String, XmlPlayer> playerLookup = {};
    
    // Extraction des joueurs
    document.findAllElements('Equipe').forEach((teamElement) {
      final clubName = teamElement.getAttribute('club') ?? 'Club Inconnu';
      
      teamElement.findAllElements('Joueur').forEach((playerElement) {
        final player = XmlPlayer(
          letter: playerElement.getAttribute('lettre')!,
          nom: playerElement.getAttribute('nom')!,
          prenom: playerElement.getAttribute('prenom')!,
          points: playerElement.getAttribute('points')!,
          clubName: clubName,
        );
        playerLookup[player.letter] = player;
      });
    });

    // Recherche de la partie
    final targetMatchElement = document
        .findAllElements('Partie')
        .firstWhere((e) => e.getAttribute('numero') == matchNumber.toString(),
            orElse: () => throw Exception('Partie $matchNumber non trouvée dans le XML.'));

    final type = targetMatchElement.getAttribute('type')!;
    
    if (type == 'Simple') {
      final player1Letter = targetMatchElement.getAttribute('equipe1_joueur')!;
      final player2Letter = targetMatchElement.getAttribute('equipe2_joueur')!;

      final player1Data = playerLookup[player1Letter];
      final player2Data = playerLookup[player2Letter];

      if (player1Data == null || player2Data == null) {
        throw Exception("Données de joueur manquantes pour $player1Letter ou $player2Letter.");
      }

      return XmlMatchDetails(
        numero: matchNumber,
        type: type,
        player1: player1Data,
        player2: player2Data,
      );
    } else if (type == 'Double') {
      // Pour les doubles, on ne prend que le premier joueur mentionné pour l'affichage temporaire
      // Pour une application réelle, cette logique doit être complétée.
      final player1Letters = targetMatchElement.getAttribute('equipe1_joueurs')!;
      final player2Letters = targetMatchElement.getAttribute('equipe2_joueurs')!;
      
      final player1Letter = player1Letters.split(',').first.trim();
      final player2Letter = player2Letters.split(',').first.trim();

      final player1Data = playerLookup[player1Letter];
      final player2Data = playerLookup[player2Letter];

      if (player1Data == null || player2Data == null) {
        throw Exception("Données de joueur (double) manquantes pour $player1Letter ou $player2Letter.");
      }

      return XmlMatchDetails(
        numero: matchNumber,
        type: type,
        player1: player1Data,
        player2: player2Data,
      );
    } else {
      throw UnimplementedError("Le type de partie '$type' n'est pas supporté (Partie $matchNumber).");
    }
  }
}