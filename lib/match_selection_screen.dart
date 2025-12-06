import 'package:flutter/material.dart';
// Import du fichier principal pour accéder à MatchSheetScreen
import 'main.dart'; 
// Assurez-vous que ces fichiers existent dans votre projet
import 'xml_reader.dart'; 
import 'player_data.dart'; 

// ===============================================
// ÉCRAN DE SÉLECTION (Mode Grille Uniquement)
// ===============================================

class MatchSelectionScreen extends StatefulWidget {
  const MatchSelectionScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MatchSelectionScreenState createState() => _MatchSelectionScreenState();
}

class _MatchSelectionScreenState extends State<MatchSelectionScreen> {
  
  int? _currentMatchNumber; // Numéro de partie sélectionné
  String? _errorMessage;
  bool _isLoading = true; 
  
  List<MatchSummary> _matchSummaries = []; 

  @override
  void initState() {
    super.initState();
    _loadAllMatchSummaries();
  }
  
  void _loadAllMatchSummaries() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final String xmlContent = await readXmlFileFromTablet();
      final summaries = await XmlParser.loadAllMatchSummaries(xmlContent);
      
      if (mounted) {
        setState(() {
          _matchSummaries = summaries;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Erreur de chargement des résumés: ${e.toString().replaceAll('Exception: ', '')}";
          _isLoading = false;
        });
      }
    }
  }

  void _loadMatch() async {
    final matchNumber = _currentMatchNumber;

    if (matchNumber == null) {
      setState(() {
        _errorMessage = "Veuillez choisir un numéro de partie.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final String xmlContent = await readXmlFileFromTablet();
      final matchDetails = await XmlParser.loadMatchDetails(matchNumber, xmlContent);

      final player1Data = PlayerData(
        matchLetter: matchDetails.player1.letter,
        lastName: matchDetails.player1.nom,
        firstName: matchDetails.player1.prenom,
        clubName: matchDetails.player1.clubName,
        points: matchDetails.player1.points,
      );

      final player2Data = PlayerData(
        matchLetter: matchDetails.player2.letter,
        lastName: matchDetails.player2.nom,
        firstName: matchDetails.player2.prenom,
        clubName: matchDetails.player2.clubName,
        points: matchDetails.player2.points,
      );

      if (!mounted) return;

      // Navigue vers l'écran principal (MatchSheetScreen est dans main.dart)
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MatchSheetScreen( 
            initialMatchNumber: matchNumber.toString(),
            player1Data: player1Data,
            player2Data: player2Data,
          ),
        ),
      );

    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Erreur: ${e.toString().replaceAll('Exception: ', '').replaceAll('UnimplementedError: ', '')}";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Fonction utilitaire pour construire un bouton de la grille
  Widget _buildMatchButton(int number, Map<int, MatchSummary> summaryMap) {
    final summary = summaryMap[number];
    final isSelected = number == _currentMatchNumber;
    
    final String displayLabel = summary != null 
      ? 'N°$number\n${summary.displayInfo}' 
      : 'N°$number\nChargement...';
      
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: ElevatedButton(
          // Appel direct à _loadMatch à l'appui du bouton (validation directe)
          onPressed: summary == null ? null : () {
            setState(() {
              _currentMatchNumber = number;
              _errorMessage = null;
            });
            _loadMatch();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected 
              ? Colors.blueGrey.shade700 
              : (summary != null ? Colors.blueGrey.shade200 : Colors.grey.shade400),
            foregroundColor: isSelected ? Colors.white : Colors.black,
            padding: const EdgeInsets.all(5),
            minimumSize: const Size.fromHeight(80), 
          ),
          child: Text(
            displayLabel, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.2),
          ),
        ),
      ),
    );
  }

  // Implémentation du mode Grille avec disposition 4-4-2-4
  Widget _buildGridSelector() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final Map<int, MatchSummary> summaryMap = {
      for (var summary in _matchSummaries) summary.numero: summary
    };

    final List<int> group1 = [1, 2, 3, 4];
    final List<int> group2 = [5, 6, 7, 8];
    final List<int> group3 = [9, 10];
    final List<int> group4 = [11, 12, 13, 14];
    
    // Fonction pour créer une ligne de boutons, complétée par des Spacers
    Widget buildRow(List<int> numbers, int totalColumns) {
      final List<Widget> children = numbers.map((n) => _buildMatchButton(n, summaryMap)).toList();
      
      final int spacersNeeded = totalColumns - numbers.length;
      if (spacersNeeded > 0) {
        children.addAll(List.generate(spacersNeeded, (_) => const Spacer(flex: 1)));
      }
      
      // FIX: Ajout d'un SizedBox pour garantir une hauteur minimale de la ligne (90)
      // et empêcher les problèmes de contraintes de taille dans le SingleChildScrollView.
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: SizedBox(
          height: 90, 
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildRow(group1, 4), // Parties 1 à 4
        buildRow(group2, 4), // Parties 5 à 8
        buildRow(group3, 4), // Parties 9 et 10 (2 boutons + 2 spacers)
        buildRow(group4, 4), // Parties 11 à 14
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sélection de la Partie"),
        backgroundColor: Colors.blueGrey.shade700,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Sélectionnez la partie à gérer (cliquez pour charger) :',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              
              _buildGridSelector(),
              
              if (_errorMessage != null && !_isLoading)
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Text('Erreur: $_errorMessage', style: TextStyle(color: Colors.red.shade700)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}