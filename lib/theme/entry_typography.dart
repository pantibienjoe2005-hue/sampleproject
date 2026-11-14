import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FontPreset {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final double baseFontSize;
  final TextStyle Function({
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    Color? color,
    double? height,
  }) fontBuilder;

  const FontPreset({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    this.baseFontSize = 15.0,
    required this.fontBuilder,
  });
}

class EntryTypography {
  static final List<FontPreset> presets = [
    FontPreset(
      id: 'DM Sans',
      name: 'DM Sans',
      tagline: 'Modern & Clean',
      description: 'Contemporary sans-serif with excellent readability for daily thoughts.',
      baseFontSize: 15.0,
      fontBuilder: GoogleFonts.dmSans,
    ),
    FontPreset(
      id: 'Literata',
      name: 'Literata',
      tagline: 'Warm Cozy Serif',
      description: 'Original Tala Arawan book serif with warm curves and literary charm.',
      baseFontSize: 15.0,
      fontBuilder: GoogleFonts.literata,
    ),
    FontPreset(
      id: 'Caveat',
      name: 'Caveat',
      tagline: 'Handwritten Scrapbook',
      description: 'Authentic pen handwriting script for personal scrapbook entries.',
      baseFontSize: 18.0, // Caveat has a smaller x-height, so 18pt matches 15pt sans
      fontBuilder: GoogleFonts.caveat,
    ),
    FontPreset(
      id: 'Playfair Display',
      name: 'Playfair Display',
      tagline: 'Classic Editorial',
      description: 'Sophisticated, high-contrast serif for poetic and reflective pages.',
      baseFontSize: 15.0,
      fontBuilder: GoogleFonts.playfairDisplay,
    ),
  ];

  static FontPreset getPreset(String? id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => presets[0],
    );
  }

  static TextStyle getTextStyle(
    String? id, {
    double? fontSize,
    FontWeight fontWeight = FontWeight.normal,
    FontStyle fontStyle = FontStyle.normal,
    Color? color,
    double height = 1.6,
  }) {
    final preset = getPreset(id);
    final effectiveSize = fontSize ?? preset.baseFontSize;
    return preset.fontBuilder(
      fontSize: effectiveSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      color: color,
      height: height,
    );
  }
}

/// A specialized [TextEditingController] that formats markdown in real time:
/// - `***bold italic***` -> bold & italic
/// - `**bold**` -> bold
/// - `*italic*` -> italic
/// Asterisk syntax characters are subtly dimmed so they don't visually distract,
/// while maintaining strict character index parity so Flutter cursor positioning
/// and selections are 100% rock-solid and never jump.
class MarkdownTextEditingController extends TextEditingController {
  final TextStyle Function() baseStyleBuilder;

  MarkdownTextEditingController({
    super.text,
    required this.baseStyleBuilder,
  });

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? baseStyleBuilder();
    final rawText = text;

    if (rawText.isEmpty) {
      return TextSpan(text: '', style: baseStyle);
    }

    final children = <InlineSpan>[];
    // Regex matches bold-italic (***...***), bold (**...**), and italic (*...*)
    // We restrict content inside markers to [^*\n] to keep formatting within the same line
    final regex = RegExp(r'(\*\*\*[^*\n]+?\*\*\*|\*\*[^*\n]+?\*\*|\*[^*\n]+?\*)');
    int lastMatchEnd = 0;

    for (final match in regex.allMatches(rawText)) {
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: rawText.substring(lastMatchEnd, match.start),
          style: baseStyle,
        ));
      }

      final matchedString = match.group(0)!;
      final syntaxDimColor = (baseStyle.color ?? const Color(0xFF2C2523)).withValues(alpha: 0.32);

      if (matchedString.startsWith('***') &&
          matchedString.endsWith('***') &&
          matchedString.length >= 6) {
        final inner = matchedString.substring(3, matchedString.length - 3);
        children.add(TextSpan(
          text: '***',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontWeight: FontWeight.normal,
            fontStyle: FontStyle.normal,
          ),
        ));
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ));
        children.add(TextSpan(
          text: '***',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontWeight: FontWeight.normal,
            fontStyle: FontStyle.normal,
          ),
        ));
      } else if (matchedString.startsWith('**') &&
          matchedString.endsWith('**') &&
          matchedString.length >= 4) {
        final inner = matchedString.substring(2, matchedString.length - 2);
        children.add(TextSpan(
          text: '**',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontWeight: FontWeight.normal,
            fontStyle: FontStyle.normal,
          ),
        ));
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ));
        children.add(TextSpan(
          text: '**',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontWeight: FontWeight.normal,
            fontStyle: FontStyle.normal,
          ),
        ));
      } else if (matchedString.startsWith('*') &&
          matchedString.endsWith('*') &&
          matchedString.length >= 2) {
        final inner = matchedString.substring(1, matchedString.length - 1);
        children.add(TextSpan(
          text: '*',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontStyle: FontStyle.normal,
          ),
        ));
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ));
        children.add(TextSpan(
          text: '*',
          style: baseStyle.copyWith(
            color: syntaxDimColor,
            fontStyle: FontStyle.normal,
          ),
        ));
      }

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < rawText.length) {
      children.add(TextSpan(
        text: rawText.substring(lastMatchEnd),
        style: baseStyle,
      ));
    }

    return TextSpan(style: baseStyle, children: children);
  }
}

/// A read-only widget for preview cards (e.g., in Library and Calendar) that
/// strips raw markdown markers and renders the formatted bold & italic text
/// using the entry's custom font.
class FormattedMarkdownText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;
  final int? maxLines;
  final TextOverflow overflow;

  const FormattedMarkdownText({
    super.key,
    required this.text,
    required this.baseStyle,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return Text('', style: baseStyle);
    }

    final children = <InlineSpan>[];
    final regex = RegExp(r'(\*\*\*[^*\n]+?\*\*\*|\*\*[^*\n]+?\*\*|\*[^*\n]+?\*)');
    int lastMatchEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: baseStyle,
        ));
      }

      final matchedString = match.group(0)!;

      if (matchedString.startsWith('***') &&
          matchedString.endsWith('***') &&
          matchedString.length >= 6) {
        final inner = matchedString.substring(3, matchedString.length - 3);
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ));
      } else if (matchedString.startsWith('**') &&
          matchedString.endsWith('**') &&
          matchedString.length >= 4) {
        final inner = matchedString.substring(2, matchedString.length - 2);
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ));
      } else if (matchedString.startsWith('*') &&
          matchedString.endsWith('*') &&
          matchedString.length >= 2) {
        final inner = matchedString.substring(1, matchedString.length - 1);
        children.add(TextSpan(
          text: inner,
          style: baseStyle.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ));
      }

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      children.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: baseStyle,
      ));
    }

    return RichText(
      maxLines: maxLines,
      overflow: overflow,
      text: TextSpan(style: baseStyle, children: children),
    );
  }
}

