import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'dart:async'; 
import 'dart:convert';
// Importation nécessaire pour kDebugMode
import 'package:flutter/foundation.dart';

// Import des modèles de données spécifiques à l'UI
import 'player_data.dart'; 
// Import des constantes de couleur
import 'app_colors.dart'; 
// Import du fichier contenant les modèles de données et la logique XML (pour MatchSheetScreen)

// ignore: unused_import
import 'xml_reader.dart'; 

// Import des écrans
import 'match_selection_screen.dart'; 
// NOUVEAU: Import du fichier de gestion de fin de partie
import 'match_completion_widgets.dart'; 

// ===============================================
// APPLICATION PRINCIPALE
// ===============================================

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fiche Partie',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
      ),
      home: MatchSelectionScreen(), // Utilisation de l'écran importé
    );
  }
}

// ===============================================
// ÉCRAN PRINCIPAL : Fiche de Match 
// ===============================================

class MatchSheetScreen extends StatefulWidget {
  final String initialMatchNumber;
  final PlayerData player1Data;
  final PlayerData player2Data;

  const MatchSheetScreen({super.key,  
    required this.initialMatchNumber,
    required this.player1Data,
    required this.player2Data,
  });

  @override
  // ignore: library_private_types_in_public_api
  _MatchSheetScreenState createState() => _MatchSheetScreenState();
}

class _MatchSheetScreenState extends State<MatchSheetScreen> {
  
  final TextEditingController _matchNumberController = TextEditingController(); 
  final TextEditingController _divisionController = TextEditingController();
  final TextEditingController _phaseController = TextEditingController();
  final TextEditingController _pouleController = TextEditingController();
  final TextEditingController _arbitreController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  // NOUVEAU: Variables d'état pour les signatures
  String? _refereeSignature;
  String? _player1Signature;
  String? _player2Signature;

  late PlayerData _player1Data;
  late PlayerData _player2Data;
  String? _selectedServiceSide; 

  int _timeoutSeconds = 60;
  Timer? _timer;
  bool _isGlobalTimeoutActive = false;
  
  @override
  void initState() {
    super.initState();
    
    _player1Data = widget.player1Data;
    _player2Data = widget.player2Data;
    
    _matchNumberController.text = widget.initialMatchNumber;
    _divisionController.text = 'Nationale 1 Hommes';
    _phaseController.text = 'Saison Régulière';
    _pouleController.text = 'A';
    _arbitreController.text = 'Dupont, Jean (FFTT)';
    
    _initializeDateTime();
    
    _saveMatchData(); 
  }
  
  void _initializeDateTime() {
    DateTime now = DateTime.now();
    
    String formattedDate = DateFormat('dd/MM/yyyy').format(now);
    String formattedTime = DateFormat('HH:mm').format(now);
    
    _dateController.text = formattedDate;
    _timeController.text = formattedTime;
  }
  
  @override
  void dispose() {
    _timer?.cancel(); 
    _matchNumberController.dispose();
    _divisionController.dispose();
    _phaseController.dispose();
    _pouleController.dispose();
    _arbitreController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    
    _player1Data.dispose(); 
    _player2Data.dispose();
    
    super.dispose();
  }

  // Méthode de sérialisation JSON de la feuille de match complète
  Map<String, dynamic> _matchDataToJson() {
    return {
      'matchNumber': _matchNumberController.text,
      'division': _divisionController.text,
      'phase': _phaseController.text,
      'poule': _pouleController.text,
      'arbitre': _arbitreController.text,
      'date': _dateController.text,
      'time': _timeController.text,
      'selectedServiceSide': _selectedServiceSide,
      'player1': _player1Data.toJson(),
      'player2': _player2Data.toJson(),
      // NOUVEAU: Enregistrement des chemins de signatures
      'refereeSignature': _refereeSignature,
      'player1Signature': _player1Signature,
      'player2Signature': _player2Signature,
    };
  }

  // Méthode de sauvegarde simulee
  void _saveMatchData() async {
    final matchData = _matchDataToJson();
    final jsonString = JsonEncoder.withIndent('  ').convert(matchData);
    
    final now = DateTime.now();
    final formattedDateDir = DateFormat('yyyyMMdd').format(now);
    
    final matchNumber = _matchNumberController.text;
    
    final simulatedPath = 'Data/$formattedDateDir/Partie_$matchNumber.json';
    
    // --- SIMULATION DE L'ÉCRITURE FICHIER ---
    if (kDebugMode) {
      print('✅ SAUVEGARDE AUTOMATIQUE RÉUSSIE:');

      print('   Chemin simulé: $simulatedPath');
      print('   Contenu JSON:');
      print(jsonString);
    }
  }


  void _startGlobalTimeout() {
    if (_isGlobalTimeoutActive) return;

    setState(() {
      _isGlobalTimeoutActive = true;
      _timeoutSeconds = 60;
    });
    _saveMatchData(); 

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeoutSeconds > 0) {
        setState(() {
          _timeoutSeconds--;
        });
      } else {
        _stopGlobalTimeout();
      }
    });
  }

  void _stopGlobalTimeout() {
    _timer?.cancel();
    setState(() {
      _isGlobalTimeoutActive = false;
      _timeoutSeconds = 60; 
    });
    _saveMatchData(); 
  }

  String _extractClubName(String playerInfo) {
    final start = playerInfo.lastIndexOf('(');
    final end = playerInfo.lastIndexOf(')');
    if (start != -1 && end != -1 && end > start) {
      return playerInfo.substring(start + 1, end).trim();
    }
    return 'Club Inconnu';
  }

  Widget _buildFormField(String label, {double widthFactor = 0.5, TextEditingController? controller, bool readOnly = true, String hintText = ''}) {
    return Expanded(
      flex: (widthFactor * 100).toInt(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text('$label:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 8.0),
            Expanded(
              child: TextField(
                controller: controller,
                readOnly: readOnly, 
                decoration: InputDecoration(
                  hintText: hintText,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
                  border: const UnderlineInputBorder(),
                  fillColor: readOnly ? Colors.grey.shade100 : Colors.transparent, 
                  filled: readOnly,
                ),
                textAlign: TextAlign.left,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormHeader() {
    final String club1 = _extractClubName(_player1Data.nameController.text);
    final String club2 = _extractClubName(_player2Data.nameController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildFormField('Partie N°', widthFactor: 0.2, controller: _matchNumberController),
            _buildFormField('Division', widthFactor: 0.3, controller: _divisionController),
            _buildFormField('Phase', widthFactor: 0.3, controller: _phaseController),
            _buildFormField('Poule', widthFactor: 0.2, controller: _pouleController),
          ],
        ),
        Row(
          children: [
            _buildFormField('Arbitre', widthFactor: 0.5, controller: _arbitreController),
            _buildFormField('Date', widthFactor: 0.3, controller: _dateController), 
            _buildFormField('Heure', widthFactor: 0.2, controller: _timeController), 
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text('Clubs :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  '$club1 contre $club2',
                  style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownClock() {
    String displayTime = '${(_timeoutSeconds ~/ 60).toString().padLeft(1, '0')}:${(_timeoutSeconds % 60).toString().padLeft(2, '0')}';
    
    final Color clockColor = _timeoutSeconds <= 10 ? Colors.red.shade700 : Colors.black;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.yellow.shade100,
          border: Border.all(color: Colors.black, width: 2.0),
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.grey)],
        ),
        child: Column(
          children: [
            const Text(
              "TEMPS MORT",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey),
            ),
            const SizedBox(height: 5),
            Text(
              displayTime,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: clockColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (_timeoutSeconds == 0)
              const Text(
                "FIN DU TEMPS MORT",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
            if (_isGlobalTimeoutActive)
              TextButton(
                onPressed: _stopGlobalTimeout,
                child: const Text('ARRÊTER LE COMPTEUR', style: TextStyle(color: Colors.blue)),
              ),
          ],
        ),
      ),
    );
  }

  TextStyle _getServiceTextStyle(String side) {
    if (_selectedServiceSide == null) {
      return TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey.shade700);
    }
    
    if (_selectedServiceSide == side) {
      return const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black);
    } else {
      return TextStyle(
        fontSize: 12, 
        color: Colors.red.shade700, 
        decoration: TextDecoration.lineThrough,
        decorationColor: Colors.red.shade700,
      );
    }
  }

  // Détermine si le score entré correspond à une manche gagnée selon les règles TT (>= 11 et +2)
  bool _isWinningScore(int playerScore, int opponentScore) {
    return playerScore >= 11 && (playerScore >= opponentScore + 2) && playerScore > opponentScore;
  }

  // Retourne la couleur de fond du champ de score
  Color _getScoreBackgroundColor(int playerScore, int opponentScore) {
    if (playerScore >= 0 && opponentScore >= 0 && _isWinningScore(playerScore, opponentScore)) {
      return AppColors.winningScoreBackground; 
    }
    return Colors.white; // Fond blanc par défaut
  }
  
  // Compte le nombre de manches gagnées par le joueur jusqu'à un certain index de manche (non inclus)
  int _getGamesWonCountUpTo(PlayerData player, int maxIndexExclusive) {
    int gamesWon = 0;
    final PlayerData opponent = (player == _player1Data) ? _player2Data : _player1Data;

    // On boucle de la manche 1 (index 0) jusqu'à maxIndexExclusive - 1
    for (int i = 0; i < maxIndexExclusive; i++) {
      final int playerScore = int.tryParse(player.gameScoreControllers[i].text) ?? -1;
      final int opponentScore = int.tryParse(opponent.gameScoreControllers[i].text) ?? -1;
      
      if (playerScore >= 0 && playerScore <= 31 && opponentScore >= 0 && opponentScore <= 31) {
        if (_isWinningScore(playerScore, opponentScore)) {
          gamesWon++;
        }
      }
    }
    return gamesWon;
  }


  // Compte le nombre total de manches gagnées par le joueur (pour le style de nom)
  int _getGamesWonCount(PlayerData player) {
    return _getGamesWonCountUpTo(player, 5); // 5 est l'index exclusif max (manches 1 à 5)
  }

  // Retourne la couleur du texte du nom/prénom du joueur
  Color _getPlayerNameColor(PlayerData player) {
    if (_getGamesWonCount(player) >= 3) {
      return AppColors.winningNameText; 
    }
    return Colors.black; // Couleur par défaut
  }
  
  Widget _buildMatchAndScores() {
    
    List<Widget> scoreHeaders = [
      const Expanded(flex: 3, child: Center(child: Text('Détails Joueur', style: TextStyle(fontWeight: FontWeight.bold)))),
      const Expanded(flex: 2, child: Center(child: Text('TEMPS MORT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
      const Expanded(flex: 5, child: Center(child: Text('MANCHES', style: TextStyle(fontWeight: FontWeight.bold)))),
    ];

    List<Widget> mancheNumbers = [
      const Spacer(flex: 5), 
      ...List.generate(5, (index) => Expanded(child: Center(child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold))))),
    ];
    
    Widget serviceLine = Row(
      children: [
        const Spacer(flex: 5), 
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, 
              children: [
                Text(
                  'Premier service : ',
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey.shade700),
                ),
                
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedServiceSide = 'GAUCHE';
                    });
                    _saveMatchData(); 
                  },
                  child: Text('GAUCHE', style: _getServiceTextStyle('GAUCHE')),
                ),
                
                Text(' - ', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey.shade700)),
                
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedServiceSide = 'DROITE';
                    });
                    _saveMatchData(); 
                  },
                  child: Text('DROITE', style: _getServiceTextStyle('DROITE')),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    Widget buildInlineTimeoutBox(PlayerData player) {
      final otherPlayer = (player == _player1Data) ? _player2Data : _player1Data; 

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Temps mort', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                if (!player.isTimeoutUsed) {
                  player.isTimeoutUsed = true;
                  if (!_isGlobalTimeoutActive) {
                    _startGlobalTimeout();
                  }
                } else {
                  player.isTimeoutUsed = false;
                  
                  if (!otherPlayer.isTimeoutUsed && _isGlobalTimeoutActive) {
                    _stopGlobalTimeout();
                  }
                }
              });
              _saveMatchData();
            },
            child: Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1.5),
                color: player.isTimeoutUsed ? Colors.blue.shade100 : Colors.white, 
              ),
              child: Center(
                child: Text(
                  player.isTimeoutUsed ? 'X' : ' ', 
                  style: TextStyle(
                    fontSize: 14, 
                    fontWeight: FontWeight.bold, 
                    color: player.isTimeoutUsed ? Colors.blue.shade900 : Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    Widget playerRow(PlayerData player) {
      final PlayerData opponent = (player == _player1Data) ? _player2Data : _player1Data;
      final Color playerNameColor = _getPlayerNameColor(player);

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 20,
                          child: Center(
                            child: Text(
                              player.matchLetter,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: player.lastNameController,
                            readOnly: true, 
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              border: const OutlineInputBorder(),
                              filled: true,
                              fillColor: AppColors.filledFieldColor, 
                            ),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: playerNameColor),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: player.firstNameController,
                            readOnly: true, 
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              border: const OutlineInputBorder(),
                              filled: true,
                              fillColor: AppColors.filledFieldColor, 
                            ),
                            style: TextStyle(fontSize: 13, color: playerNameColor),
                          ),
                        ),
                      ],
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.only(left: 24.0, top: 4.0), 
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 65, 
                            child: TextField(
                              controller: player.pointsController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              readOnly: true, 
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.all(5),
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text('pts', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.center,
                child: buildInlineTimeoutBox(player), 
              ),
            ),
            
            // LOGIQUE DE SAISIE DES SCORES AVEC MISE À JOUR ADVERSAIRE
            ...List.generate(5, (index) {
              final controller = player.gameScoreControllers[index];
              final opponentController = opponent.gameScoreControllers[index];
              
              // Déterminer si le match est déjà terminé avant cette manche
              final int p1WinsBeforeThisGame = _getGamesWonCountUpTo(_player1Data, index);
              final int p2WinsBeforeThisGame = _getGamesWonCountUpTo(_player2Data, index);
              final bool matchAlreadyWon = p1WinsBeforeThisGame >= 3 || p2WinsBeforeThisGame >= 3;
              
              // Le champ est bloqué si le match est déjà gagné.
              final bool isReadOnly = matchAlreadyWon;

              final int playerScore = int.tryParse(controller.text) ?? -1;
              final int opponentScore = int.tryParse(opponentController.text) ?? -1;
              final Color backgroundColor = _getScoreBackgroundColor(playerScore, opponentScore);

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    readOnly: isReadOnly, 
                    onChanged: isReadOnly ? null : (newValue) { 
                      // 1. Gère l'effacement complet
                      if (newValue.isEmpty) {
                        opponentController.text = ''; 
                        controller.text = '';
                      } else {
                        final int pScore = int.tryParse(newValue) ?? 0;
                        
                        // Le score saisi (pScore) est le score du perdant
                        // 2. Calcul du score gagnant (oScore) pour l'adversaire
                        // Le score gagnant doit être max(11, pScore + 2)
                        final int oScore = (pScore + 2) > 11 ? (pScore + 2) : 11;

                        // 3. Mise à jour du score de l'adversaire (le gagnant)
                        opponentController.text = oScore.toString();
                        
                        // Mise à jour du score du joueur actuel (le perdant)
                        controller.text = pScore.toString(); 
                      }
                      
                      // 4. Re-dessine l'interface (pour la couleur verte) et sauvegarde
                      setState(() {});
                      _saveMatchData();
                    },
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.all(5),
                      border: const OutlineInputBorder(),
                      // Griser si bloqué, sinon utiliser la couleur normale/gagnante
                      fillColor: isReadOnly ? Colors.grey.shade200 : backgroundColor, 
                      filled: true,
                    ),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
          ],
        ),
      );
    }
    
    return Column(
      children: [
        Container(
          color: Colors.grey.shade200,
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(children: scoreHeaders),
        ),
        
        Container(
          padding: const EdgeInsets.only(bottom: 4.0),
          child: Row(children: mancheNumbers),
        ),
        
        serviceLine, 
        
        playerRow(_player1Data),
        const SizedBox(height: 5),
        const Text('contre', textAlign: TextAlign.center, style: TextStyle(fontStyle: FontStyle.italic, color: Colors.red)),
        const SizedBox(height: 5),
        playerRow(_player2Data),
      ],
    );
  }

  Widget _cardInputField({
    required TextEditingController controller,
    required Color activeColor,
  }) {
    final bool hasContent = controller.text.isNotEmpty;
    
    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: GestureDetector(
          onTap: () {
            setState(() {
              if (controller.text.isEmpty) {
                String formattedTime = DateFormat('HH:mm').format(DateTime.now());
                controller.text = formattedTime;
              } else {
                controller.text = '';
              }
            });
            _saveMatchData(); 
          },
          child: Container(
            decoration: BoxDecoration(
              color: hasContent ? activeColor : Colors.white, 
              border: Border.all(color: hasContent ? Colors.red.shade400 : Colors.black, width: 1),
              borderRadius: BorderRadius.circular(4.0)
            ),
            child: AbsorbPointer(
              absorbing: true,
              child: TextField(
                controller: controller,
                readOnly: true,
                keyboardType: TextInputType.text,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(5),
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildCardRowForPlayer(PlayerData player) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextField(
                controller: player.nameController,
                readOnly: true, 
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  border: OutlineInputBorder(borderSide: BorderSide(width: 1, color: Colors.grey.shade400)),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                ),
              ),
            ),
          ),
          
          _cardInputField(controller: player.yellowCardController, activeColor: AppColors.yellowCardColor),
          _cardInputField(controller: player.yr1CardController, activeColor: AppColors.orangeRedCardColor),
          _cardInputField(controller: player.yr2CardController, activeColor: AppColors.redCardColor),
        ],
      ),
    );
  }

  Widget _buildCardsSection() {
    final List<String> cardLabels = ['Jaune', 'Jaune/Rouge 1', 'Jaune/Rouge 2'];
    
    List<Widget> cardHeaders = [
      const Expanded(flex: 4, child: Center(child: Text('Carton(s)', style: TextStyle(fontWeight: FontWeight.bold)))),
      
      ...cardLabels.map((label) => Expanded(
        flex: 2, 
        child: Center(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red))),
      )),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: Colors.red.shade100, 
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(children: cardHeaders),
        ),
        
        _buildCardRowForPlayer(_player1Data),
        
        const SizedBox(height: 10),
        
        _buildCardRowForPlayer(_player2Data),
      ],
    );
  }
  
  // NOTE: L'ancienne méthode _buildSignatureAndNotes() est supprimée
  // et remplacée par le widget MatchCompletionSection dans la méthode build.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Fiche Partie N°${widget.initialMatchNumber}"),
        backgroundColor: Colors.blueGrey.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            _buildFormHeader(),
            const Divider(height: 30, thickness: 1, color: Colors.black),

            if (_isGlobalTimeoutActive)
              _buildCountdownClock(),
            
            _buildMatchAndScores(),
            const Divider(height: 30, thickness: 1, color: Colors.black),

            _buildCardsSection(),
            const Divider(height: 30, thickness: 1, color: Colors.black),

            // NOUVEAU: Appel du widget de gestion de fin de partie
            MatchCompletionSection(
              player1Data: _player1Data,
              player2Data: _player2Data,
              gamesWonP1: _getGamesWonCount(_player1Data),
              gamesWonP2: _getGamesWonCount(_player2Data),
              refereeName: _arbitreController.text, // Nom de l'arbitre
              refereeSignature: _refereeSignature,
              player1Signature: _player1Signature,
              player2Signature: _player2Signature,
              onSignatureTaken: (type, path) {
                setState(() {
                  if (type == 'referee') {
                    _refereeSignature = path;
                  } else if (type == 'player1') {
                    _player1Signature = path;
                  } else if (type == 'player2') {
                    _player2Signature = path;
                  }
                });
                _saveMatchData(); // Déclenche la sauvegarde JSON du match
              },
            ),
            
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                // Retourne à l'écran de sélection de partie
                Navigator.pop(context); 
              },
              icon: const Icon(Icons.refresh),
              label: const Text(
                "Changer de Partie / Recharger le Fichier XML",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}