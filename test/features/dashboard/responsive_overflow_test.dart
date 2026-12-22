import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/bento_card.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/next_milestone_strip.dart';

void main() {
  testWidgets('BentoCard 2x2 grid renders without overflow on narrow 360px screen with 1.3x text scale', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(360, 740),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            backgroundColor: Color(0xFF0B0E14),
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                height: 220,
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: BentoCard(
                              title: 'TOPLAM TASARRUF',
                              value: '237.381,37 ₺',
                              icon: Icons.savings_rounded,
                              subtitle: '1826 paket tasarruf',
                              accentColor: Color(0xFF10B981),
                            ),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: BentoCard(
                              title: 'ÖMÜR KAZANCI',
                              value: '+279,0 GÜN',
                              icon: Icons.favorite_rounded,
                              subtitle: 'Sağlıklı ömür',
                              accentColor: Color(0xFFFF2A6D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6),
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: BentoCard(
                              title: 'DUMANSIZ SİGARA',
                              value: '36.520 Adet',
                              icon: Icons.smoke_free_rounded,
                              subtitle: 'Dumansız zafer',
                              accentColor: Color(0xFF00E5FF),
                            ),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: BentoCard(
                              title: 'TEMİZ NEFES',
                              value: '18.260 L',
                              icon: Icons.air_rounded,
                              subtitle: 'Arınmış hava',
                              accentColor: Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('TOPLAM TASARRUF'), findsOneWidget);
    expect(find.text('+279,0 GÜN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NextMilestoneStrip renders without overflow on narrow 360px screen with 1.3x text scale', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 740),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            backgroundColor: const Color(0xFF0B0E14),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: NextMilestoneStrip(
                duration: const Duration(minutes: 5),
                accentColor: const Color(0xFF10B981),
                langCode: 'tr',
                onTapMilestone: (_, __) {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
