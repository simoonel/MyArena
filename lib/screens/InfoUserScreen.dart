import 'dart:convert'; // Import necessario per base64Decode
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';
import '../controllers/info_user_controller.dart';

class InfoUserScreen extends StatefulWidget {
  const InfoUserScreen({super.key});

  @override
  State<InfoUserScreen> createState() => _InfoUserScreenState();
}

class _InfoUserScreenState extends State<InfoUserScreen> {
  late InfoUserController _controller;
  DateTime? dataNascita;
  @override
  void initState() {
    super.initState();
    _controller = InfoUserController();
    _controller.loadUserData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Dati Utente"),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          if (_controller.isLoading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              behavior: HitTestBehavior.opaque,
              child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // FOTO PROFILO CON ICONA MATITA
                  Padding(padding: EdgeInsets.only(top: 30)),
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.blue,
                          backgroundImage: _controller.imageFile != null
                              ? FileImage(_controller.imageFile!)
                              : (_controller.base64Image != null
                                  ? MemoryImage(
                                      base64Decode(_controller.base64Image!),
                                    )
                                      as ImageProvider
                                  : null),
                          child: (_controller.imageFile == null &&
                                  _controller.base64Image == null)
                              ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              if (_controller.isEditing) {
                                _controller.pickImage();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.edit,
                                size: 18,
                                color: _controller.isEditing
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    _controller.isEditing
                        ? "Modifica i tuoi dati"
                        : "I tuoi dati",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  _buildLabel("Nome"),
                  AdaptiveTextField(
                    controller: _controller.nomeController,
                    placeholder: "Nome",
                    // prefix: const Icon(Icons.person_outline),
                    readOnly: !_controller.isEditing,
                    style: TextStyle(
                      color: !_controller.isEditing ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel("Cognome"),
                  AdaptiveTextField(
                    controller: _controller.cognomeController,
                    placeholder: "Cognome",
                    // prefix: const Icon(Icons.person_outline),
                    readOnly: !_controller.isEditing,
                    style: TextStyle(
                      color: !_controller.isEditing ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel("Email (non modificabile)"),
                  AdaptiveTextField(
                    controller: _controller.emailController,
                    placeholder: "Email",
                    readOnly: true, // SEMPRE true
                    // prefix: const Icon(Icons.email),
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel("Telefono"),
                  AdaptiveTextField(
                    controller: _controller.telefonoController,
                    placeholder: "Telefono",
                    keyboardType: TextInputType.phone,
                    // prefix: const Icon(Icons.phone),
                    readOnly: !_controller.isEditing,
                    style: TextStyle(
                      color: !_controller.isEditing ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel("Città"),
                  AdaptiveTextField(
                    controller: _controller.cittaController,
                    placeholder: "Città",
                    // prefix: const Icon(Icons.location_city),
                    readOnly: !_controller.isEditing,
                    style: TextStyle(
                      color: !_controller.isEditing ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel("Data di Nascita"),
                  GestureDetector(
                    onTap: () async {
                      if (!_controller.isEditing) return;
                      FocusScope.of(
                        context,
                      ).unfocus(); // chiude eventuale tastiera

                      DateTime temp = dataNascita ?? DateTime(2000, 1, 1);

                      // Apriamo un vero CupertinoDatePicker dentro un modal
                      final selected = await showCupertinoModalPopup<DateTime>(
                        context: context,
                        builder: (ctx) {
                          return Container(
                            height: 300,
                            color: CupertinoColors.systemBackground.resolveFrom(
                              ctx,
                            ),
                            child: Column(
                              children: [
                                // barra con pulsante "OK"
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: CupertinoButton(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    onPressed: () {
                                      Navigator.of(
                                        ctx,
                                      ).pop(temp); // ritorna la data scelta
                                    },
                                    child: const Text("OK"),
                                  ),
                                ),
                                Expanded(
                                  child: CupertinoDatePicker(
                                    mode: CupertinoDatePickerMode.date,
                                    maximumDate: DateTime.now(),
                                    minimumDate: DateTime(1900),
                                    initialDateTime: temp,
                                    onDateTimeChanged: (value) {
                                      temp =
                                          value; // aggiorniamo la variabile catturata
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );

                      if (selected != null) {
                        // AGGIORNA IL CONTROLLER CON LA NUOVA DATA
                        // Nota: dovrai implementare la logica per aggiornare dataNascita e dataNascitaController
                        setState(() {
                          dataNascita = selected;
                          _controller.dataNascitaController.text =
                              "${selected.day}/${selected.month}/${selected.year}";
                        });
                      }
                    },
                    child: AbsorbPointer(
                      child: AdaptiveTextField(
                        placeholder: "Data di nascita",
                        controller: _controller.dataNascitaController,
                        readOnly: true,
                        style: TextStyle(
                          color: !_controller.isEditing ? Colors.grey : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  AdaptiveButton.child(
                    onPressed: () async {
                      if (_controller.isEditing) {
                        // SALVA
                        final success = await _controller.saveUserData();
                        if (context.mounted) {
                          if (success) {
                            AdaptiveCustomAlertDialog.show(
                              context: context,
                              type: AlertType.success,
                              message: "Profilo aggiornato con successo!.",
                            );
                          } else {
                            AdaptiveCustomAlertDialog.show(
                              context: context,
                              type: AlertType.error,
                              message: "Errore durante l'aggiornamento.",
                            );
                          }
                        }
                      } else {
                        // ATTIVA MODIFICA
                        _controller.toggleEdit();
                      }
                    },
                    child: Text(
                      _controller.isEditing ? "Salva Modifiche" : "Modifica",
                    ),
                  ),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}
