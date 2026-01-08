import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/controllers/register_controller.dart';
import 'package:prova_dart/controllers/app_theme.dart';

class RegisterSheet extends StatefulWidget {
  const RegisterSheet({super.key});
  @override
  State<RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends State<RegisterSheet> {
  late final RegisterController controller;
  DateTime? dataNascita;
  bool _obscurePassword = true;
  late FocusNode emailFocus;
  late FocusNode passFocus;
  late FocusNode confirmFocus;

  @override
  void initState() {
    super.initState();
    controller = RegisterController();

    emailFocus = FocusNode();
    passFocus = FocusNode();
    confirmFocus = FocusNode();

    emailFocus.addListener(() {
      if (!emailFocus.hasFocus) {
        setState(() {});
      }
    });

    passFocus.addListener(() {
      if (!passFocus.hasFocus) {
        setState(() {});
      }
    });

    confirmFocus.addListener(() {
      if (!confirmFocus.hasFocus) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    // controller.dataNascitaController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    final content = Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.sheetColor(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            padding: const EdgeInsets.all(30),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              behavior: HitTestBehavior.opaque,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Text(
                "Registrati",
                 style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.w600,
                  color: AppTheme.sheetTextColor(context),
                ),
              ),
              const SizedBox(height: 20),

              // FOTO PROFILO
              Center(
                child: GestureDetector(
                  onTap: () async {
                    await controller.pickImage();
                    setState(() {});
                  },
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue.withOpacity(0.2),
                        backgroundImage: controller.imageFile != null
                            ? FileImage(controller.imageFile!)
                            : null,
                        child: controller.imageFile == null
                            ? Icon(
                                CupertinoIcons.person_solid,
                                size: 50,
                                color: Theme.of(context).primaryColor,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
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
                          child: const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Contenuto scrollabile (solo i textfields)
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Nome
                      AdaptiveTextField(
                        placeholder: "Nome",
                        controller: controller.nomeController,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),

                      AdaptiveTextField(
                        placeholder: "Cognome",
                        controller: controller.cognomeController,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),

                      AdaptiveTextField(
                        placeholder: "Email",
                        controller: controller.emailController,
                        focusNode: emailFocus,
                        textInputAction: TextInputAction.next,
                      ),
                      if (controller.emailController.text.isNotEmpty &&
                          !controller.emailRegex.hasMatch(
                            controller.emailController.text,
                          ))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            "Il formato dell'e-mail è errato",
                            style: TextStyle(
                              color: CupertinoColors.destructiveRed,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      AdaptiveTextField(
                        placeholder: "Password",
                        controller: controller.passController,
                        focusNode: passFocus,
                        textInputAction: TextInputAction.next,
                        obscureText: _obscurePassword,
                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                          child: Icon(
                            _obscurePassword
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                      if (controller.passController.text.isNotEmpty &&
                          !controller.passRegex.hasMatch(
                            controller.passController.text,
                          ))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            "La password deve contenere 8 caratteri, una maiuscola, una minuscola, un numero e un simbolo.",
                            style: TextStyle(
                              color: CupertinoColors.destructiveRed,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      AdaptiveTextField(
                        placeholder: "Conferma password",
                        controller: controller.confirmPassController,
                        focusNode: confirmFocus,
                        textInputAction: TextInputAction.next,
                        obscureText: _obscurePassword,
                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                          child: Icon(
                            _obscurePassword
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                      if (controller.confirmPassController.text.isNotEmpty &&
                          controller.confirmPassController.text !=
                              controller.passController.text)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            "Le due password non corrispondono",
                            style: TextStyle(
                              color: CupertinoColors.destructiveRed,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      AdaptiveTextField(
                        placeholder: "Città",
                        controller: controller.cittaController,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),

                      //Nascita
                      AdaptiveTextField(
                        placeholder: "Data di nascita",
                        controller: controller.dataNascitaController,
                        readOnly: true,
                        onTap: () async {
                          FocusScope.of(context).unfocus();

                          DateTime temp = dataNascita ?? DateTime(2000, 1, 1);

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
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: CupertinoButton(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        onPressed: () {
                                          Navigator.of(ctx).pop(temp);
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
                                          temp = value;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );

                          if (selected != null) {
                            setState(() {
                              dataNascita = selected;
                              controller.dataNascitaController.text =
                                  "${selected.day}/${selected.month}/${selected.year}";
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      //Numero
                      Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: AdaptiveTextField(
                              textInputAction: TextInputAction.next,
                              controller: controller.prefissoController,
                              readOnly: false,
                              keyboardType: TextInputType.phone,
                              placeholder: "+39",
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdaptiveTextField(
                              controller: controller.telefonoController,
                              placeholder: "Numero di telefono",
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      AdaptiveButton.child(
                        style: controller.passValid && controller.emailValid
                            ? AdaptiveButtonStyle.prominentGlass
                            : AdaptiveButtonStyle.glass,
                        enabled: controller.passValid && controller.emailValid,
                        onPressed: () async {
                          final ok = await controller.registerUser(context);
                          if (ok) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Text(
                          "Crea account",
                          style: TextStyle(color: AppTheme.sheetTextColor(context)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ),
        ),
        ),
      ),
    );

    // return CupertinoTheme(
    //   data: CupertinoThemeData(
    //     brightness: MediaQuery.of(context).platformBrightness,
    //   ),
    //   child:
    // );

    return isIOS
        ? CupertinoTheme(
            data: CupertinoThemeData(
              brightness: MediaQuery.of(context).platformBrightness,
            ),
            child: content,
          )
        : Material(color: Colors.transparent, child: content);
  }
}
