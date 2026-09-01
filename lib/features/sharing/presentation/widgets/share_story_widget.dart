import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ShareStoryWidget extends StatelessWidget {
  final String quote;
  final String backgroundUrl;
  final String? lifeRegained;
  final String willpowerLevel;
  
  const ShareStoryWidget({
    super.key, 
    required this.quote, 
    required this.backgroundUrl,
    this.lifeRegained,
    this.willpowerLevel = "Çırak",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        image: DecorationImage(
          image: NetworkImage(backgroundUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.8)],
          ),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.auto_awesome_rounded, color: Colors.amberAccent, size: 40),
                const SizedBox(height: 16),
                Text(
                  quote,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                if (lifeRegained != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amberAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
                    ),
                    child: Text(
                      "+$lifeRegained Hayat Kazanıldı",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.amberAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Column(
                  children: [
                    Text(
                      "ZeroSmoke",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      "Özgürlüğüne Kavuş",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              top: -10,
              right: -10,
              child: _buildWillpowerSeal(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWillpowerSeal() {
    return Transform.rotate(
      angle: -0.2,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.amberAccent.withOpacity(0.5), width: 2),
          color: Colors.black.withOpacity(0.5),
          boxShadow: [
            BoxShadow(color: Colors.amberAccent.withOpacity(0.2), blurRadius: 10),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded, color: Colors.amberAccent, size: 14),
            Text(
              willpowerLevel.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.amberAccent,
                fontSize: 8,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              "MÜHÜR",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white38,
                fontSize: 6,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShareBackgroundPicker extends StatelessWidget {
  final Function(String) onSelected;
  final String currentUrl;

  const ShareBackgroundPicker({
    super.key,
    required this.onSelected,
    required this.currentUrl,
  });

  static const Map<String, String> backgrounds = {
    "Dağ": "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=400&q=80",
    "Deniz": "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=400&q=80",
    "Orman": "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=400&q=80",
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: backgrounds.entries.map((e) {
        final isSelected = e.value == currentUrl;
        return GestureDetector(
          onTap: () => onSelected(e.value),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.amberAccent : Colors.transparent,
                    width: 2,
                  ),
                  image: DecorationImage(
                    image: NetworkImage(e.value),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                e.key,
                style: GoogleFonts.plusJakartaSans(
                  color: isSelected ? Colors.amberAccent : Colors.white70,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
