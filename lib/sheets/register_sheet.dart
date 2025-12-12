import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/controllers/register_controller.dart';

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

    /*emailFocus.addListener(() {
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
    });*/

    controller.emailController.addListener(() {setState((){});});
    controller.passController.addListener(() {setState((){});});
    controller.passController.addListener(() {setState((){});});

  }
  

  @override
  void dispose() {
    //controller.dataNascitaController.dispose();
    emailFocus.dispose();
    passFocus.dispose();
    confirmFocus.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    final content =Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: bottom),
          child: Container(
            decoration: BoxDecoration(
              color: CupertinoColors.systemGroupedBackground,
              // color:Color.fromARGB(255, 1, 138, 124),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Registrati",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),

                //foto profilo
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
                // if (controller.passController.text.isNotEmpty &&
                //     !controller.passRegex.hasMatch(
                //       controller.passController.text,
                //     ))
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

                //Nascita
                AdaptiveTextField(
                  placeholder: "Data di nascita",
                  controller: controller.dataNascitaController,
                  readOnly: true,
                  onTap: () async {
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
                    // PREFISSO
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

                    // NUMERO DI TELEFONO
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
                  onPressed: () async{
                    final success=await controller.createUser(context);
                    if(success && context.mounted)
                      Navigator.of(context).pop();
                  },
                  child: const Text("Crea account"),
                ),
              ],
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
    : Material(
        color: Colors.transparent,
        child: content,
      );

  }
}
