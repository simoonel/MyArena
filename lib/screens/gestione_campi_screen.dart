import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/screens/modifica_campi_screen.dart';
import '../sheets/alert_dialog.dart';

class GestioneCampiScreen extends StatelessWidget {
  const GestioneCampiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "I miei campi"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('campi')
            .where('id_creatore', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Non hai ancora inserito nessun campo."),
            );
          }

          final docs = snapshot.data!.docs;

          return Padding(
            padding: Platform.isIOS
                ? const EdgeInsets.only(top: 100)
                : const EdgeInsets.only(top: 0),
            child: Material(
              color: Colors.transparent,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;

                  final nome = data['nome'] ?? 'Campo senza nome';
                  final tipologia = data['tipologia'] ?? data['sport'] ?? 'Altro';
                  final prezzo = data['prezzo']?.toString() ?? '0';
                  final citta = data['citta'] ?? '';
                  final orarioApertura = data['orarioApertura'] ?? data['apertura'] ?? '--:--';
                  final orarioChiusura = data['orarioChiusura'] ?? data['chiusura'] ?? '--:--';
            
                  return Card(
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        
                        //ICONA SPORT
                        leading: SvgPicture.asset(
                          _getIconPath(tipologia),
                          width: 38,
                          height: 38,
                          colorFilter: ColorFilter.mode(
                            _getSportColor(tipologia),
                            BlendMode.srcIn,
                          ),
                        ),
            
                        //TITOLO
                        title: Text(
                          nome,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
            
                        //SOTTOTITOLO
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              _getDisplayTipologia(tipologia).toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: _getSportColor(tipologia),
                              ),
                            ),
                            const SizedBox(height: 2),
                            // Info Città, Prezzo e Orari
                            Text(
                              "$citta • €$prezzo/h\n$orarioApertura - $orarioChiusura",
                              style: TextStyle(color: Colors.grey[600], fontSize: 13, height: 1.4),
                            ),
                          ],
                        ),
            
                        //TASTI AZIONE
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueGrey),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ModificaCampoScreen(
                                      campoId: doc.id,
                                      datiCampo: data,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(context, doc.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  //HELPER PER ICONE E COLORI
  String _getIconPath(String sportName) {
    final s = sportName.toLowerCase();
    if (s.contains('calcio')) return 'assets/images/calcio.svg';
    if (s.contains('tennis')) return 'assets/images/tennis.svg';
    if (s.contains('padel')) return 'assets/images/padel.svg';
    if (s.contains('basket')) return 'assets/images/basket.svg';
    return 'assets/images/tutti.svg';
  }

  Color _getSportColor(String sportName) {
    final s = sportName.toLowerCase();
    if (s.contains('calcio')) return Colors.green;
    if (s.contains('basket')) return Colors.orange;
    if (s.contains('tennis')) return Colors.lime.shade700;
    if (s.contains('padel')) return Colors.blue;
    return Colors.grey;
  }

  String _getDisplayTipologia(String tipologia) {
    switch (tipologia.toLowerCase()) {
      case 'calcio_5':
        return 'Calcio a 5';
      case 'tennis':
        return 'Tennis';
      case 'padel':
        return 'Padel';
      case 'basket':
        return 'Basket';
      default:
        return tipologia.replaceAll('_', ' ');
    }
  }

  void _confirmDelete(BuildContext context, String docId) {
    AdaptiveCustomAlertDialog.show(
      context: context,
      type: AlertType.confirm,
      title: "Elimina Campo",
      message: "Sei sicuro? L'azione è irreversibile.",
      actions: [
        AlertAction(title: "Annulla", style: AlertActionStyle.destructive, onPressed: () {}),
        AlertAction(
          title: "Elimina",
          style: AlertActionStyle.cancel,
          onPressed: () async {
            try {
              // 1. Elimina tutte le prenotazioni del campo
              final prenotazioniSnapshot = await FirebaseFirestore.instance
                  .collection('campi')
                  .doc(docId)
                  .collection('prenotazioni')
                  .get();
              
              final batch = FirebaseFirestore.instance.batch();
              
              for (var prenotazioneDoc in prenotazioniSnapshot.docs) {
                // Elimina inviti collegati alla prenotazione
                final invitiSnapshot = await FirebaseFirestore.instance
                    .collection('inviti')
                    .where('prenotazioneId', isEqualTo: prenotazioneDoc.id)
                    .get();
                for (var invitoDoc in invitiSnapshot.docs) {
                  batch.delete(invitoDoc.reference);
                }
                
                // Elimina la prenotazione dalla copia utente
                final userId = prenotazioneDoc.data()['userId'];
                if (userId != null) {
                  final userPrenotazioneRef = FirebaseFirestore.instance
                      .collection('users')
                      .doc(userId)
                      .collection('prenotazioni')
                      .doc(prenotazioneDoc.id);
                  batch.delete(userPrenotazioneRef);
                }
                
                // Elimina la prenotazione dal campo
                batch.delete(prenotazioneDoc.reference);
              }
              
              // 2. Elimina TUTTI gli inviti che fanno riferimento a questo campo
              // (inclusi quelli accettati che potrebbero non essere collegati via prenotazioneId)
              final tuttiInvitiCampo = await FirebaseFirestore.instance
                  .collection('inviti')
                  .where('campoId', isEqualTo: docId)
                  .get();
              for (var invitoDoc in tuttiInvitiCampo.docs) {
                batch.delete(invitoDoc.reference);
              }
              
              // 3. Elimina il campo
              batch.delete(FirebaseFirestore.instance.collection('campi').doc(docId));
              
              await batch.commit();
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Campo e prenotazioni eliminate")),
                );
              }
            } catch (e) {
              //? print("Errore: $e");
            }
          },
        ),
      ],
    );
  }
}