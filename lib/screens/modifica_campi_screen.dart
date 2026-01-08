import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';

class ModificaCampoScreen extends StatefulWidget {
  final String campoId;
  final Map<String, dynamic> datiCampo;

  const ModificaCampoScreen({
    super.key,
    required this.campoId,
    required this.datiCampo,
  });

  @override
  State<ModificaCampoScreen> createState() => _ModificaCampoScreenState();
}

class _ModificaCampoScreenState extends State<ModificaCampoScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Dichiarazione dei controller (LATE significa "li inizializzo dopo, in initState")
  late TextEditingController _nomeController;
  late TextEditingController _indirizzoController;
  late TextEditingController _cittaController; // <--- ECCOLO
  late TextEditingController _prezzoController;
  late TextEditingController _descrizioneController;
  late TextEditingController _orarioAperturaController;
  late TextEditingController _orarioChiusuraController;
  late TextEditingController _fotoUrlController;
  
  String? _selectedTipologia;
  bool _isLoading = false;

  final List<String> tipologie = ['Calcio a 5', 'Padel', 'Tennis', 'Basket'];

  @override
  void initState() {
    super.initState();
    
    // --- INIZIALIZZAZIONE CONTROLLER (Fondamentale!) ---
    // Usiamo ?? '' per evitare errori se il campo nel DB è null
    _nomeController = TextEditingController(text: widget.datiCampo['nome'] ?? '');
    _indirizzoController = TextEditingController(text: widget.datiCampo['indirizzo'] ?? '');
    
    // QUESTA RIGA MANCAVA O DAVA ERRORE:
    _cittaController = TextEditingController(text: widget.datiCampo['citta'] ?? ''); 
    
    _prezzoController = TextEditingController(text: widget.datiCampo['prezzo']?.toString() ?? '0');
    _descrizioneController = TextEditingController(text: widget.datiCampo['descrizione'] ?? '');
    
    _orarioAperturaController = TextEditingController(
      text: widget.datiCampo['orarioApertura'] ?? widget.datiCampo['apertura'] ?? '09:00'
    );
    _orarioChiusuraController = TextEditingController(
      text: widget.datiCampo['orarioChiusura'] ?? widget.datiCampo['chiusura'] ?? '23:00'
    );
    _fotoUrlController = TextEditingController(
      text: widget.datiCampo['fotoUrl'] ?? widget.datiCampo['immagine'] ?? ''
    );

    // Gestione tipologia sport
    String currentTipologia = widget.datiCampo['tipologia'] ?? widget.datiCampo['sport'] ?? tipologie.first;
    
    if (tipologie.any((t) => t.toLowerCase() == currentTipologia.toLowerCase())) {
        _selectedTipologia = tipologie.firstWhere((t) => t.toLowerCase() == currentTipologia.toLowerCase());
    } else {
        _selectedTipologia = currentTipologia;
    }
    
    if (_selectedTipologia == null || _selectedTipologia!.isEmpty) {
      _selectedTipologia = tipologie.first;
    }
  }

  @override
  void dispose() {
    // Pulizia della memoria
    _nomeController.dispose();
    _indirizzoController.dispose();
    _cittaController.dispose(); // <--- Ricordati di fare il dispose anche qui
    _prezzoController.dispose();
    _descrizioneController.dispose();
    _orarioAperturaController.dispose();
    _orarioChiusuraController.dispose();
    _fotoUrlController.dispose();
    super.dispose();
  }

  Future<void> _salvaModifiche() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('campi').doc(widget.campoId).update({
        'nome': _nomeController.text.trim(),
        'indirizzo': _indirizzoController.text.trim(),
        'citta': _cittaController.text.trim(), // <--- Salvataggio città
        'prezzo': double.tryParse(_prezzoController.text.replaceAll(',', '.')) ?? 0.0,
        'descrizione': _descrizioneController.text.trim(),
        'orarioApertura': _orarioAperturaController.text.trim(),
        'orarioChiusura': _orarioChiusuraController.text.trim(),
        'fotoUrl': _fotoUrlController.text.trim(),
        'tipologia': _selectedTipologia,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        /*Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Modifiche salvate con successo!")),
        );*/
        Navigator.pop(context);
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.success,
          message: "Campo modificato con successo!",
        );
      }
    } catch (e) {
      if (mounted) {
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.error,
          message: "Errore nella modificato!",
        );
        /*ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Errore: $e"), backgroundColor: Colors.red),
        );*/

      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Modifica Campo"),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.only(top: 90),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTextField("Nome Campo", _nomeController),
                  const SizedBox(height: 16),
                  
                  // CAMPO CITTÀ
                  _buildTextField("Città", _cittaController),
                  const SizedBox(height: 16),
                  
                  _buildTextField("Indirizzo", _indirizzoController),
                  const SizedBox(height: 16),
                  
                  _buildTextField("Prezzo orario (€)", _prezzoController, isNumber: true),
                  const SizedBox(height: 16),
                  
                  _buildTextField("Link Foto (URL)", _fotoUrlController),
                  const SizedBox(height: 16),
          
                  Row(
                    children: [
                      Expanded(child: _buildTextField("Apertura", _orarioAperturaController)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildTextField("Chiusura", _orarioChiusuraController)),
                    ],
                  ),
                  const SizedBox(height: 16),
          
                  const Text("Tipologia Sport", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Platform.isIOS ? _buildCupertinoPicker() : _buildAndroidDropdown(),
          
                  const SizedBox(height: 16),
                  _buildTextField("Descrizione", _descrizioneController, maxLines: 3),
          
                  const SizedBox(height: 30),
                  
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator.adaptive())
                  else
                    AdaptiveButton(
                      onPressed: _salvaModifiche,
                      label: "Salva Modifiche",
                      style: AdaptiveButtonStyle.filled,
                      color: Colors.blue,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false, int maxLines = 1}) {
    if (Platform.isIOS) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 5),
          CupertinoTextField(
            controller: controller,
            padding: const EdgeInsets.all(12),
            maxLines: maxLines,
            keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            decoration: BoxDecoration(
              color: CupertinoColors.systemGrey6,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      );
    }
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.1),
      ),
      validator: (val) {
         if (label.contains("Nome") && (val == null || val.isEmpty)) return "Obbligatorio";
         return null;
      },
    );
  }

  Widget _buildAndroidDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedTipologia,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.1),
      ),
      items: tipologie.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (val) => setState(() => _selectedTipologia = val),
    );
  }

  Widget _buildCupertinoPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        onTap: () {
          showCupertinoModalPopup(
            context: context,
            builder: (_) => Container(
              height: 250,
              color: Colors.white,
              child: CupertinoPicker(
                itemExtent: 32,
                onSelectedItemChanged: (index) {
                  setState(() => _selectedTipologia = tipologie[index]);
                },
                children: tipologie.map((s) => Text(s)).toList(),
              ),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_selectedTipologia ?? "Seleziona", style: const TextStyle(fontSize: 16)),
            const Icon(CupertinoIcons.chevron_down, size: 16),
          ],
        ),
      ),
    );
  }
}