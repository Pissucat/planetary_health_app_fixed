import 'package:flutter/material.dart';

class HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget screen;
  // NEW: Add the color parameter, make it optional
  final Color? color;

  // NEW: Include the 'color' parameter in the named constructor arguments
  const HomeButton(this.icon, this.label, this.screen, {this.color, super.key});

  @override
  Widget build(BuildContext context) {
    // Define a default color (using the primary purple for the new theme)
    const defaultColor = Color(0xFF673AB7);

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
      child: Container(
        decoration: BoxDecoration(
          // Use the provided 'color', otherwise use the default deep purple
          color: color ?? defaultColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icons are now white to stand out on the purple background
            Icon(icon, size: 60, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              label,
              // Text is now white
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
