import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/controllers/login_controller.dart';
import 'package:prova_dart/controllers/app_theme.dart';
import '../sheets/alert_dialog.dart';

class ResetPassSheet extends StatefulWidget {
  const ResetPassSheet({super.key});
  @override
  State<ResetPassSheet> createState() => _ResetPassSheet();
}

class _ResetPassSheet extends State<ResetPassSheet> {
  late final LoginController controller;
  @override
  void initState() {
    super.initState();
    controller = LoginController();
    controller.emailController.addListener(() => setState(() {}));
    // controller.passController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _emailListener() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(
      context,
    ).viewInsets.bottom; //dimensioni tastiera

    return CupertinoTheme(
      data: CupertinoThemeData(
        brightness: MediaQuery.of(context).platformBrightness,
      ),
      child: Align(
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
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            padding: const EdgeInsets.all(30),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              behavior: HitTestBehavior.opaque,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Reimposta password",
                  style: TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.w600,
                    color: AppTheme.sheetTextColor(context),
                  ),
                ),
                const SizedBox(height: 20),

                AdaptiveTextField(
                  placeholder: "Email",
                  controller: controller.emailController,
                  onTap: () {
                    controller.emailController.removeListener(_emailListener);
                    print("rimosso");
                  },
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

                //reset password
                AdaptiveButton.child(
                  style: controller.emailValid
                      ? AdaptiveButtonStyle.prominentGlass
                      : AdaptiveButtonStyle.glass,
                  enabled: controller.emailValid,
                  onPressed: () async {
                    final ok = await controller.resetPassword(context);
                    if (ok) {
                      Navigator.of(context).pop(); // chiude il bottom sheet
                      AdaptiveCustomAlertDialog.show(
                        context: context,
                        type: AlertType.success,
                        message: "Email inviata correttamente!",
                      );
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
      ),
    );
  }
}
