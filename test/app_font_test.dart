import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:symmetry_establishment/app/resources/font_manager.dart';

/// Set SHOT_DIR to save a PNG of the weight ladder.
final _shotDir = Platform.environment['SHOT_DIR'];

/// Loads the bundled Fira Sans files (assets/fonts, declared in pubspec.yaml)
/// under [AppFont.family], the way the app gets them.
Future<void> _loadAppFont() async {
  final loader = FontLoader(AppFont.family);
  for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
    if (f.path.endsWith('.ttf')) loader.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
  }
  await loader.load();
}

double _width(String text, FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontFamily: AppFont.family, fontSize: 20, fontWeight: weight)),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  setUpAll(_loadAppFont);

  test('pubspec bundles every Fira Sans weight under AppFont.family', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- family: ${AppFont.family}'));
    for (final w in ['ExtraLight', 'Light', 'Regular', 'Italic', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      expect(pubspec, contains('assets/fonts/FiraSans-$w.ttf'));
      expect(File('assets/fonts/FiraSans-$w.ttf').existsSync(), isTrue, reason: w);
    }
  });

  testWidgets('bold weights draw with their own, wider faces', (tester) async {
    // Each Fira Sans weight is its own face with wider glyphs. If only the
    // regular face were loaded (the old GoogleFonts.firaSans() theme), every
    // weight would measure the same.
    const sample = 'Company Identity Offices';
    final widths = [for (final w in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700, FontWeight.w800]) _width(sample, w)];
    for (var i = 1; i < widths.length; i++) {
      expect(widths[i], greaterThan(widths[i - 1]), reason: 'weight ${400 + i * 100} vs ${300 + i * 100}: $widths');
    }

    final key = GlobalKey();
    tester.view.physicalSize = const Size(900, 560);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: AppFont.family, useMaterial3: false),
      home: Scaffold(
        backgroundColor: Colors.white,
        body: RepaintBoundary(
          key: key,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Establishment · theme font = AppFont.family', style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 8),
                for (final w in [FontWeight.w200, FontWeight.w300, FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700, FontWeight.w800])
                  Text('w${w.value} — $sample', style: TextStyle(fontSize: 22, fontWeight: w)),
                Text('w400 italic — $sample', style: TextStyle(fontSize: 22, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
      ),
    ));
    if (_shotDir == null) return;
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shotDir/establishment_font_weights.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
