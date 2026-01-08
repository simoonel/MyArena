import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/controllers/login_controller.dart';
import 'package:prova_dart/controllers/app_theme.dart';
import 'package:prova_dart/screens/home_screen.dart';
// import 'package:prova_dart/screens/home_screen.dart';
// import 'package:prova_dart/sheets/reset_pass_sheet.dart';

class LoginSheet extends StatefulWidget {
  const LoginSheet({super.key});
  @override
  State<LoginSheet> createState() => _LoginSheetState();
}

class _LoginSheetState extends State<LoginSheet> {
  late final LoginController controller;
  late FocusNode emailFocus;
  // late FocusNode passFocus;
  bool _obscurePassword = true;
  @override
  void initState() {
    super.initState();
    controller = LoginController();
    emailFocus = FocusNode();
    // passFocus = FocusNode();

    controller.passController.addListener(() => setState(() {}));

    emailFocus.addListener(() {
      if (!emailFocus.hasFocus) {
        setState(() {}); // trigger ui update AFTER leaving field
      }
    });

    // passFocus.addListener(() {
    //   if (!passFocus.hasFocus) {
    //     setState(() {});
    //   }
    // });
  }

  @override
  void dispose() {
    controller.dispose();
    emailFocus.dispose();
    super.dispose();
  }

  // void _emailListener() {
  //   setState(() {});
  // }

  // Color get emailBorderColor {
  //   if (controller.emailController.text.isEmpty) return CupertinoColors.systemGrey4;
  //   return controller.emailRegex.hasMatch(controller.emailController.text)
  //       ? CupertinoColors.activeGreen
  //       : CupertinoColors.destructiveRed;
  // }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(
      context,
    ).viewInsets.bottom; //dimensioni tastiera


    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    final content=Align(
      //foglio attaccato alla tastiera
      alignment: Alignment.bottomCenter,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottom),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.sheetColor(context),
            // color:Color.fromARGB(255, 1, 138, 124),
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
                "Accedi",
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.w600,
                  color: AppTheme.sheetTextColor(context),
                ),
              ),
              const SizedBox(height: 20),

              AdaptiveTextField(
                placeholder: "Email",
                focusNode: emailFocus,
                controller: controller.emailController,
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
              const SizedBox(height: 24),
              AdaptiveButton.child(
                onPressed: () => controller.openReset(context),
                child: Text(
                  "Password Dimenticata",
                  style: TextStyle(color: AppTheme.sheetTextColor(context)),
                ),
                style: AdaptiveButtonStyle.glass,
              ),
              const SizedBox(height: 10),

              // ACCEDI
              AdaptiveButton.child(
                style: controller.passValid && controller.emailValid
                    ? AdaptiveButtonStyle.prominentGlass
                    : AdaptiveButtonStyle.glass,
                enabled: controller.passValid && controller.emailValid,
                onPressed: () async {
                  FocusScope.of(context).unfocus();
                  final ok = await controller.signIn(context);
                  if (ok && context.mounted) {
                    //Navigator.of(context).pop(); // chiude il bottom sheet
                    // Navigator.of(context).pushAndRemoveUntil(
                    //   MaterialPageRoute(builder: (context) => const HomeScreen()),
                    //   (Route<dynamic> route)=>false,
                    // );
                    Navigator.of(context, rootNavigator: true).pop();

                  }
                },
                child: Text(
                  "Entra",
                  style: TextStyle(color: AppTheme.sheetTextColor(context)),
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
    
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
