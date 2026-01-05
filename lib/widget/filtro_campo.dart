import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FiltroCampo extends StatelessWidget {
  final String label;
  final String assetPath;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const FiltroCampo({
    super.key,
    required this.label,
    required this.assetPath,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Determina se siamo in dark mode per gestire l'opacità dello sfondo non selezionato
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Colore di sfondo:
    // - Se selezionato: colore pieno
    // - Se non selezionato: colore con bassa opacità (più visibile in dark mode)
    final backgroundColor = selected 
        ? color 
        : color.withOpacity(isDark ? 0.2 : 0.1);
        
    // Colore contenuto (icona/testo):
    // - Se selezionato: Bianco
    // - Se non selezionato: colore pieno (o leggermente più chiaro in dark mode se necessario)
    final contentColor = selected ? Colors.white : color;

    // Colore bordo:
    // - Se selezionato: stesso del bg
    // - Se non selezionato: un po' più marcato del bg
    final borderColor = selected 
        ? color 
        : color.withOpacity(0.3);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Height increased
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              assetPath,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(contentColor, BlendMode.srcIn),
              // width: 24, // Slightly increased size for better visibility
              // height: 24,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: contentColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
