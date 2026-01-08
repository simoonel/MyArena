import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:prova_dart/controllers/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/campo_dettaglio_controller.dart';
import '../controllers/organizzatore_controller.dart';
import '../model/campo.dart';
import '../model/prenotazione.dart';

class DettaglioInvitoScreen extends StatefulWidget {
  final Prenotazione prenotazione;

  const DettaglioInvitoScreen({super.key, required this.prenotazione});

  @override
  State<DettaglioInvitoScreen> createState() => _DettaglioInvitoScreenState();
}

class _DettaglioInvitoScreenState extends State<DettaglioInvitoScreen> {
  Campo? _campo;
  Map<String, dynamic>? _organizzatoreData;
  bool _loading = true;

  late CampoDettaglioController campoController;
  late OrganizzatoreController organizzatoreController;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      String campoId = widget.prenotazione.campoId;

      // Se campoId è vuoto, prova a recuperarlo dalla prenotazione originale usando prenotazioneId
      if (campoId.isEmpty && widget.prenotazione.id.isNotEmpty) {
        // Cerca nei campi - prova a estrarre campoId dal path della prenotazione
        // Le prenotazioni sono in /campi/{campoId}/prenotazioni/{prenotazioneId}
        // Quindi cerchiamo tutte le prenotazioni e filtriamo
        final prenotazioniSnapshot = await FirebaseFirestore.instance
            .collectionGroup('prenotazioni')
            .get();

        for (var doc in prenotazioniSnapshot.docs) {
          if (doc.id == widget.prenotazione.id) {
            // Estrai campoId dal path: campi/{campoId}/prenotazioni/{id}
            final pathSegments = doc.reference.path.split('/');
            if (pathSegments.length >= 2) {
              campoId = pathSegments[1]; // Il secondo segmento è il campoId
            }
            break;
          }
        }
      }

      // Carica campo (solo se campoId non è vuoto)
      if (campoId.isNotEmpty) {
        final campoDoc = await FirebaseFirestore.instance
            .collection('campi')
            .doc(campoId)
            .get();

        if (campoDoc.exists) {
          _campo = Campo.fromFirestore(campoDoc.data()!, campoDoc.id);
          campoController = CampoDettaglioController(campo: _campo!);
        }
      }

      // Carica organizzatore (solo se userId non è vuoto)
      organizzatoreController = OrganizzatoreController(
        prenotazione: widget.prenotazione,
      );
      if (widget.prenotazione.userId.isNotEmpty) {
        _organizzatoreData = await organizzatoreController
            .getOrganizzatoreData();
      }

      setState(() {
        _loading = false;
      });
    } catch (e) {
      debugPrint("Errore caricamento dati: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const AdaptiveScaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (_campo == null) {
      return const AdaptiveScaffold(
        appBar: AdaptiveAppBar(title: "Errore"),
        body: Center(child: Text("Campo non trovato")),
      );
    }

    final dateStr = DateFormat(
      'EEEE d MMMM yyyy',
      'it',
    ).format(widget.prenotazione.start);
    final timeStart = DateFormat('HH:mm').format(widget.prenotazione.start);
    final timeEnd = DateFormat('HH:mm').format(widget.prenotazione.end);

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(useNativeToolbar: true),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 IMMAGINE CAMPO
              campoController.buildImage(),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 BADGE INVITO
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "INVITO",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 🔹 NOME CAMPO
                    Text(
                      _campo!.nome,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // 🔹 INDIRIZZO + PREZZO
                    GestureDetector(
                      onTap: () => campoController.openMap(
                        _campo!.latitudine,
                        _campo!.longitudine,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _campo!.indirizzo,
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            "€${_campo!.prezzo.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🔹 DESCRIZIONE
                    const Text(
                      "Descrizione",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _campo!.descrizione.isNotEmpty
                          ? _campo!.descrizione
                          : "Nessuna descrizione disponibile.",
                    ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),

                    // DATA E ORA PARTITA
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.CardColor(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.sheetColor(context),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.calendar_today,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$timeStart - $timeEnd",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),

                    // 🔹 ORGANIZZATORE
                    const Text(
                      "Organizzatore",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.CardColor(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Nome
                          _buildInfoRow(
                            icon: CupertinoIcons.person_fill,
                            iconColor: Colors.blue,
                            label: "Nome",
                            value: organizzatoreController.formatNomeCompleto(
                              _organizzatoreData,
                            ),
                          ),
                          const Divider(height: 24),
                          // Telefono
                          GestureDetector(
                            onTap: () => _callPhone(
                              organizzatoreController.getTelefono(
                                _organizzatoreData,
                              ),
                            ),
                            child: _buildInfoRow(
                              icon: CupertinoIcons.phone_fill,
                              iconColor: Colors.green,
                              label: "Telefono",
                              value: organizzatoreController.getTelefono(
                                _organizzatoreData,
                              ),
                              isClickable: false,
                            ),
                          ),
                          if (organizzatoreController
                              .getEmail(_organizzatoreData)
                              .isNotEmpty) ...[
                            const Divider(height: 24),
                            // Email
                            GestureDetector(
                              onTap: () => _sendEmail(
                                organizzatoreController.getEmail(
                                  _organizzatoreData,
                                ),
                              ),
                              child: _buildInfoRow(
                                icon: CupertinoIcons.mail_solid,
                                iconColor: Colors.orange,
                                label: "Email",
                                value: organizzatoreController.getEmail(
                                  _organizzatoreData,
                                ),
                                isClickable: true,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 🔹 PULSANTE CHIAMA
                    SizedBox(
                      width: double.infinity,
                      child: AdaptiveButton.child(
                        onPressed: () => _callPhone(
                          organizzatoreController.getTelefono(
                            _organizzatoreData,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(CupertinoIcons.phone_fill, size: 20,color: Colors.white,),
                            SizedBox(width: 8),
                            Text("Chiama l'organizzatore"),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    bool isClickable = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isClickable ? Colors.blue : null,
                  decoration: isClickable ? TextDecoration.underline : null,
                ),
              ),
            ],
          ),
        ),
        if (isClickable) Icon(Icons.chevron_right, color: Colors.grey.shade400),
      ],
    );
  }

  Future<void> _callPhone(String phone) async {
    debugPrint("Tentativo chiamata: $phone");
    
    if (phone.isEmpty || phone == 'Non disponibile') {
      debugPrint("Numero non valido");
      return;
    }
    
    // Rimuovi spazi e caratteri non numerici eccetto +
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    
    debugPrint("URI chiamata: $uri");
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint("Impossibile lanciare $uri");
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
