import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'dart:typed_data'; // Nécessaire pour gérer les données d'image (PNG)
import 'package:signature/signature.dart'; // Import de la librairie de signature
import 'player_data.dart'; 

// ===============================================
// WIDGETS DE FIN DE PARTIE & SIGNATURES
// ===============================================

// Définition du type de fonction de rappel pour la signature
typedef SignatureCallback = void Function(String type, String path);

// --- MODIFICATION: FENÊTRE DE DIALOGUE UTILISANT LA LIBRAIRIE 'signature' ---
class _SignatureCaptureDialog extends StatefulWidget {
  final String signerName;
  
  const _SignatureCaptureDialog({required this.signerName});

  @override
  _SignatureCaptureDialogState createState() => _SignatureCaptureDialogState();
}

class _SignatureCaptureDialogState extends State<_SignatureCaptureDialog> {
  
  // Contrôleur de la librairie 'signature'
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 5,
    penColor: Colors.black,
    exportBackgroundColor: Colors.grey.shade100, // Couleur de fond de l'image exportée
    exportPenColor: Colors.black,
  );

  @override
  void initState() {
    super.initState();
    // Ajout d'un écouteur pour forcer le rebuild de la validation
    _controller.addListener(() {
      setState(() {}); 
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _saveSignature() async {
    if (_controller.isEmpty) {
      return null;
    }

    // Capture la signature sous forme d'image PNG
    final Uint8List? data = await _controller.toPngBytes();

    if (data == null) {
      return null;
    }

    // Dans un environnement de production, vous enverriez 'data' à un serveur
    // ou le sauvegarderiez localement (ex: base de données, fichier).
    // Ici, nous simulons un chemin d'accès contenant une représentation de la signature (taille du fichier)
    
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final sanitizedName = widget.signerName.replaceAll(RegExp(r'[^\w]'), '');
    
    // Le chemin contient la taille des données (approximation de la complexité de la signature)
    final result = 'Sig_${sanitizedName}_$timestamp (Bytes: ${data.length})'; 
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    // Vérifie si la zone contient du dessin
    final bool isSigned = _controller.isNotEmpty;

    return AlertDialog(
      title: Text(
        '✍️ Signature Électronique', 
        style: TextStyle(fontWeight: FontWeight.bold)
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                'Signataire : **${widget.signerName}**',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800),
              ),
            ),
            
            // Zone de Signature réelle (Utilisation du widget Signature)
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueGrey, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Signature(
                controller: _controller,
                height: 200,
                backgroundColor: Colors.grey.shade100,
              ),
            ),
            
            if (isSigned)
              TextButton.icon(
                onPressed: _controller.clear,
                icon: Icon(Icons.clear, color: Colors.red),
                label: Text('Effacer la Signature', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null), // Annuler (renvoie null)
          child: const Text('Retour', style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: isSigned ? () async {
            final result = await _saveSignature();
            // ignore: use_build_context_synchronously
            Navigator.of(context).pop(result);
          } : null, // Désactivé si rien n'est signé
          style: ElevatedButton.styleFrom(
            backgroundColor: isSigned ? Colors.blueGrey : Colors.grey,
            foregroundColor: Colors.white,
          ),
          child: const Text('Valider et Enregistrer')
        ),
      ],
    );
  }
}

// Le reste du fichier (MatchCompletionSection) reste inchangé
class MatchCompletionSection extends StatefulWidget {
  // ... (code inchangé)
  final PlayerData player1Data;
  final PlayerData player2Data;
  final int gamesWonP1;
  final int gamesWonP2;
  final String refereeName;
  final String? refereeSignature;
  final String? player1Signature;
  final String? player2Signature;
  final SignatureCallback onSignatureTaken;

  const MatchCompletionSection({super.key, 
    required this.player1Data,
    required this.player2Data,
    required this.gamesWonP1,
    required this.gamesWonP2,
    required this.refereeName,
    required this.refereeSignature,
    required this.player1Signature,
    required this.player2Signature,
    required this.onSignatureTaken,
  });

  @override
  // ignore: library_private_types_in_public_api
  _MatchCompletionSectionState createState() => _MatchCompletionSectionState();
}

class _MatchCompletionSectionState extends State<MatchCompletionSection> {
  
  bool _isMatchOver() => widget.gamesWonP1 >= 3 || widget.gamesWonP2 >= 3;

  bool _hasPlayerReceivedACard(PlayerData player) {
    return player.cardControllers.any((controller) => controller.text.isNotEmpty);
  }

  void _openSignatureDialog(String type, String displayName) async {
    final result = await showDialog<String?>(
      context: context,
      builder: (BuildContext context) {
        return _SignatureCaptureDialog(signerName: displayName);
      },
    );

    if (result != null) {
      widget.onSignatureTaken(type, result);
    }
  }

  Widget _buildSignatureBox(String title, String displayName, String type, String? currentSignaturePath) {
    final bool isSigned = currentSignaturePath != null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '$title : $displayName', 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
              ),
            ),
            
            TextButton.icon(
              onPressed: isSigned ? null : () => _openSignatureDialog(type, displayName),
              icon: Icon(isSigned ? Icons.check_circle : Icons.edit, size: 16),
              label: Text(isSigned ? 'SIGNÉ' : 'SIGNER', style: TextStyle(fontSize: 14)),
              style: TextButton.styleFrom(
                foregroundColor: isSigned ? Colors.green.shade700 : Colors.blue.shade700,
              ),
            ),
          ],
        ),
        
        Container(
          height: 1,
          margin: const EdgeInsets.only(top: 8.0),
          color: Colors.black,
        ),
        
        if (isSigned)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              'Enregistré: $currentSignaturePath',
              style: TextStyle(fontSize: 10, color: Colors.green.shade600),
            ),
          ),
        
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    
    final bool matchOver = _isMatchOver();
    final bool p1HasCard = _hasPlayerReceivedACard(widget.player1Data);
    final bool p2HasCard = _hasPlayerReceivedACard(widget.player2Data);
    
    if (!matchOver) {
      return const SizedBox.shrink(); 
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.lightGreen.shade100,
            border: Border.all(color: Colors.lightGreen.shade600),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            '✅ PARTIE TERMINÉE (3 manches atteintes). Veuillez procéder aux signatures.',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
            textAlign: TextAlign.center,
          ),
        ),

        // 1. Signature de l'Arbitre
        _buildSignatureBox(
          'Signature de l\'Arbitre', 
          widget.refereeName, 
          'referee',
          widget.refereeSignature,
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 15.0),
          child: Text(
            '(1) indiquer le motif au dos et pour les épreuves individuelles faire signer le joueur(s) ayant reçu un Carton Jaune/Rouge.',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey.shade600),
          ),
        ),
        
        // 2. Signature du Joueur 1 (si carton)
        if (p1HasCard) 
          _buildSignatureBox(
            'Signature du Joueur 1 (Carton)', 
            widget.player1Data.nameController.text, 
            'player1',
            widget.player1Signature,
          ),

        // 3. Signature du Joueur 2 (si carton)
        if (p2HasCard) 
          _buildSignatureBox(
            'Signature du Joueur 2 (Carton)', 
            widget.player2Data.nameController.text, 
            'player2',
            widget.player2Signature,
          ),
        
        if (p1HasCard || p2HasCard)
          const SizedBox(height: 10),
      ],
    );
  }
}