import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/services/auth_service.dart';

//?   AdaptiveCustomAlertDialog.show(
//?     context: context,
//?     type: AlertType.error,
//?     message: "Credenziali non valide.",
//?   );

enum AlertType { error, warning, success, confirm }

class AdaptiveCustomAlertDialog {
  static Future<void> show({
    required BuildContext context,
    required AlertType type,
    required String message,
    String? title,
    String? symbol,
    List<AlertAction>? actions,
  }) {
    final config = _configFor(type, title ?? "",symbol ?? "");

    return AdaptiveAlertDialog.show(
      context: _resolveContext(context),
      title: title ?? config.defaultTitle,
      message: message,
      icon: config.iosSymbol,
      actions:
          actions ??
          [
            AlertAction(
              title: "OK",
              style: AlertActionStyle.primary,
              onPressed: () {},
            ),
            if (type == AlertType.confirm)
              AlertAction(
                title: "No",
                style: AlertActionStyle.warning,
                onPressed: () {},
              ),
          ],
    );
  }

  static BuildContext _resolveContext(BuildContext context) {
    // 1. Prova root navigator overlay (più affidabile)
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    if (rootNavigator.overlay != null) {
      return rootNavigator.overlay!.context;
    }

    // 2. Fallback: usa semplicemente il context originale
    return context;
  }

  /// Config automatiche in base al tipo
  static _AlertConfig _configFor(AlertType type, String title, String symbolo) {
    switch (type) {
      case AlertType.error:
        return _AlertConfig(
          defaultTitle: title.isNotEmpty ? title :"Errore",
          iosSymbol: "xmark.octagon.fill", // errore
        );

      case AlertType.warning:
        return _AlertConfig(
          defaultTitle: title.isNotEmpty ? title :"Attenzione",
          iosSymbol: "exclamationmark.triangle.fill", // warning
        );

      case AlertType.success:
        return _AlertConfig(
          defaultTitle: title.isNotEmpty ? title :"Successo",
          iosSymbol: "checkmark.circle.fill", // successo
        );

      case AlertType.confirm:
        return _AlertConfig(
          defaultTitle: title.isNotEmpty ? title : "Esci",
          iosSymbol: symbolo.isNotEmpty ? symbolo :"xmark.octagon.fill", // errore
        );
    }
  }
}

/// Config per SF Symbols
class _AlertConfig {
  final String defaultTitle;
  final String iosSymbol;

  _AlertConfig({required this.defaultTitle, required this.iosSymbol});
}
