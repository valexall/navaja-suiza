import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData categoryIcon;
  final List<CategoryTool> tools;

  const CategoryScreen({
    super.key,
    required this.title,
    required this.description,
    required this.categoryIcon,
    required this.tools,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Row(
              children: [
                // Back button
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A1A),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(width: 20),
                // Category icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryIcon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                // Title and description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.roboto(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tools grid
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                children: tools.map((tool) {
                  return SizedBox(
                    width: 320,
                    child: _buildToolCard(context, tool),
                  );
                }).toList(),
              ),
            ),
          ),
          // Footer
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '© 2024 ToolBox — La Navaja Suiza Digital',
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: Colors.white30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, CategoryTool tool) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tool.iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                tool.icon,
                color: tool.iconColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              tool.title,
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              tool.description,
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: Colors.white60,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            // Button
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => tool.screen),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Usar herramienta',
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: tool.iconColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    color: tool.iconColor,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryTool {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Widget screen;

  CategoryTool({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.screen,
  });
}
