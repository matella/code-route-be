import 'dart:io';

import 'package:code_route_be/data/models/question.dart';
import 'package:code_route_be/ui/widgets/road_sign_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> expectedSignIds = <String>[
  // A — Danger (10)
  'A1a',
  'A7a',
  'A14',
  'A21',
  'A23',
  'A25',
  'A31',
  'A45',
  'A47',
  'A51',
  // B — Priority (8)
  'B1',
  'B5',
  'B9',
  'B11',
  'B15',
  'B17',
  'B19',
  'B21',
  // C — Prohibition (14)
  'C1',
  'C3',
  'C5',
  'C11',
  'C31a',
  'C31b',
  'C33',
  'C35',
  'C43_30',
  'C43_50',
  'C43_70',
  'C43_90',
  'C45',
  'C46',
  // D — Obligation (4)
  'D1',
  'D5',
  'D7',
  'D9',
  // E — Stopping & Parking (6)
  'E1',
  'E3',
  'E5',
  'E7',
  'E9a',
  'E9a_disc',
  // F — Indication (12)
  'F1a',
  'F3a',
  'F4a',
  'F4b',
  'F5',
  'F9',
  'F12a',
  'F17',
  'F19',
  'F49',
  'F111',
  'F117',
  // M / G / Xa — Supplementary sub-panels (4)
  'M2',
  'M3',
  'Xa_150m',
  'G_rain',
  // Expanded Belgian exam signs (10) -> 68 total
  'C21',
  'C23',
  'C25',
  'C27',
  'C29',
  'C39',
  'D10',
  'F45',
  'F99a',
  'B22',
];

const List<String> expectedDiagramIds = <String>[
  'agent_stop_front',
  'agent_stop_all',
  'agent_proceed',
  'prio_right_equal',
  'prio_tram_turns',
  'prio_roundabout',
  'prio_private_exit',
  'zipper_merge',
  'emergency_corridor',
  'overtake_solid_line',
  'parking_yellow_line',
  'traffic_light_green_arrow',
  'traffic_light_arrow_vs_circle',
  // Additional coverage diagrams (35) so 376/376 questions have a visual
  'motorway_merge_lane',
  'motorway_queue_lanes',
  'dual_carriageway_painted',
  'overtake_hill_triple',
  'tram_overtake_right',
  'towing_rope_car',
  'parking_reverse_cyclist',
  'tunnel_safety',
  'parking_curb_scenarios',
  'parking_driveway',
  'parking_disabled_bay',
  'parking_traffic_light_height',
  'priority_dirt_road',
  'priority_left_turn_oncoming',
  'pedestrian_zone_walk',
  'emergency_vehicle_siren',
  'phone_at_wheel',
  'alcohol_drugs_test',
  'seatbelt_child_seat',
  'accident_scene_pas',
  'escooter_rules',
  'car_lights_weather',
  'stopping_distance_physics',
  'traffic_light_red_amber',
  'tram_white_bar_signal',
  'cyclist_traffic_light',
  'painted_chevron_island',
  'agent_slow_night',
  'rules_hierarchy',
  'street_racing_danger',
  'vehicle_documents_kit',
  'tires_pressure_winter',
  'vehicle_load_trailer',
  'belgian_license_l_plate',
  'eco_driving_gauge',
  // Full Belgian Category B syllabus diagrams (12) -> 76 total
  'dashboard_warning_colors',
  'dashboard_red_oil_temp',
  'dashboard_abs_tpms',
  'engine_bay_checks',
  'spare_wheel_axle',
  'seatbelt_pregnant_headrest',
  'aquaplaning_water',
  'horn_flash_lights',
  'hazard_parking_lights',
  'truck_blind_spot',
  'cyclist_group_captain',
  'horses_blind_corteges',
  // Final syllabus scenario diagrams (8) -> 84 total
  'narrow_obstacle_slope',
  'moto_lane_splitting',
  'ev_charging_delivery_bay',
  'flashing_amber_yield',
  'rail_lunar_white_light',
  'winter_chains_wind',
  'trailer_braked_cable',
  'human_factor_fatigue_alcohol',
  'roundabout_two_lanes',
  'cyclist_crossing_b1',
  'cyclist_lateral_clearance',
  'bus_leaving_stop_city',
  'bus_leaving_stop_rural',
  'parking_distances_5m_15m',
  'parking_one_way_left',
  'parking_raised_verge',
  'priority_road_bend',
  'priority_narrow_b19_b21',
  'overtake_right_turn_left',
  'overtake_crosswalk_danger',
  'double_line_juxtaposed',
  'motorway_breakdown_100m',
  'rail_crossing_flashing',
  'cycle_box_sas_velo',
];

void main() {
  group('SVG Asset Inventory & flutter_svg Compatibility', () {
    test('all 68 Belgian road signs exist, have clean inline SVG markup, and no .gitkeep remains', () async {
      expect(expectedSignIds, hasLength(68));
      expect(File('assets/signs/.gitkeep').existsSync(), isFalse);
      final actualSigns = Directory('assets/signs')
          .listSync()
          .whereType<File>()
          .toList();
      expect(actualSigns, hasLength(68));

      for (final id in expectedSignIds) {
        final file = File('assets/signs/$id.svg');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Missing sign SVG: ${file.path}',
        );
        final content = file.readAsStringSync().trim();
        expect(content, isNotEmpty, reason: 'Empty sign SVG: ${file.path}');
        expect(
          content,
          contains('<svg'),
          reason: 'Missing <svg> in ${file.path}',
        );
        expect(
          content,
          contains('xmlns="http://www.w3.org/2000/svg"'),
          reason: 'Missing xmlns in ${file.path}',
        );
        expect(
          content,
          contains('viewBox="'),
          reason: 'Missing viewBox in ${file.path}',
        );
        expect(
          content,
          contains('</svg>'),
          reason: 'Missing </svg> in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<style')),
          reason: 'Forbidden <style> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<filter')),
          reason: 'Forbidden <filter> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<foreignobject')),
          reason: 'Forbidden <foreignObject> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<marker')),
          reason: 'Forbidden <marker> tag in ${file.path}',
        );

        // Compile and decode via flutter_svg to ensure full cross-platform compatibility.
        final pictureInfo = await vg.loadPicture(
          SvgStringLoader(content),
          null,
        );
        expect(
          pictureInfo.size.width,
          greaterThan(0),
          reason: 'Invalid decoded width for ${file.path}',
        );
        expect(
          pictureInfo.size.height,
          greaterThan(0),
          reason: 'Invalid decoded height for ${file.path}',
        );
        pictureInfo.picture.dispose();
      }
    });

    test('all 84 traffic and agent diagrams exist, use 320x200 viewBox, and compile cleanly', () async {
      expect(expectedDiagramIds, hasLength(84));
      expect(File('assets/diagrams/.gitkeep').existsSync(), isFalse);
      final actualDiagrams = Directory('assets/diagrams')
          .listSync()
          .whereType<File>()
          .toList();
      expect(actualDiagrams, hasLength(84));

      for (final id in expectedDiagramIds) {
        final file = File('assets/diagrams/$id.svg');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Missing diagram SVG: ${file.path}',
        );
        final content = file.readAsStringSync().trim();
        expect(content, isNotEmpty, reason: 'Empty diagram SVG: ${file.path}');
        expect(
          content,
          contains('<svg'),
          reason: 'Missing <svg> in ${file.path}',
        );
        expect(
          content,
          contains('xmlns="http://www.w3.org/2000/svg"'),
          reason: 'Missing xmlns in ${file.path}',
        );
        expect(
          content,
          contains('viewBox="0 0 320 200"'),
          reason: 'Expected viewBox="0 0 320 200" in ${file.path}',
        );
        expect(
          content,
          contains('</svg>'),
          reason: 'Missing </svg> in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<style')),
          reason: 'Forbidden <style> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<filter')),
          reason: 'Forbidden <filter> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<foreignobject')),
          reason: 'Forbidden <foreignObject> tag in ${file.path}',
        );
        expect(
          content.toLowerCase(),
          isNot(contains('<marker')),
          reason: 'Forbidden <marker> tag in ${file.path}',
        );

        final pictureInfo = await vg.loadPicture(
          SvgStringLoader(content),
          null,
        );
        expect(
          pictureInfo.size.width,
          320,
          reason: 'Invalid decoded width for ${file.path}',
        );
        expect(
          pictureInfo.size.height,
          200,
          reason: 'Invalid decoded height for ${file.path}',
        );
        pictureInfo.picture.dispose();
      }
    });
  });

  group('RoadSignView Widget', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        home: Scaffold(body: Center(child: child)),
      );
    }

    testWidgets(
      'renders single Belgian sign (B5) via SvgPicture without error',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(type: VisualType.sign, refs: <String>['B5']),
              locale: AppLocale.fr,
              height: 150,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.byType(FittedBox), findsOneWidget);
        expect(find.text('B5'), findsNothing);
      },
    );

    testWidgets(
      'renders signGroup (C1 + M2) with main sign stacked above smaller supplementary panel',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(
                type: VisualType.signGroup,
                refs: <String>['C1', 'M2'],
              ),
              locale: AppLocale.fr,
              height: 160,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final svgFinder = find.byType(SvgPicture);
        expect(svgFinder, findsNWidgets(2));
        expect(find.byType(FittedBox), findsNWidgets(2));

        final mainRect = tester.getRect(svgFinder.at(0));
        final subPanelRect = tester.getRect(svgFinder.at(1));
        expect(mainRect.top, lessThan(subPanelRect.top));
        expect(mainRect.height, greaterThan(subPanelRect.height));
      },
    );

    testWidgets(
      'renders traffic diagram (prio_right_equal and agent_proceed) via SvgPicture without error',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(
                type: VisualType.diagram,
                refs: <String>['prio_right_equal'],
              ),
              locale: AppLocale.nl,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.byType(FittedBox), findsOneWidget);

        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(
                type: VisualType.diagram,
                refs: <String>['agent_proceed'],
              ),
              locale: AppLocale.fr,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.byType(FittedBox), findsOneWidget);
      },
    );

    testWidgets(
      'renders localized caption underneath in FR and NL when provided',
      (tester) async {
        const visualWithCaption = VisualRef(
          type: VisualType.signGroup,
          refs: <String>['C1', 'M2'],
          caption: LocalizedText(
            fr: 'Sens interdit sauf cyclistes',
            nl: 'Verboden richting uitgezonderd fietsers',
          ),
        );

        await tester.pumpWidget(
          wrap(
            const RoadSignView(visual: visualWithCaption, locale: AppLocale.fr),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sens interdit sauf cyclistes'), findsOneWidget);
        expect(
          find.text('Verboden richting uitgezonderd fietsers'),
          findsNothing,
        );

        await tester.pumpWidget(
          wrap(
            const RoadSignView(visual: visualWithCaption, locale: AppLocale.nl),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Verboden richting uitgezonderd fietsers'),
          findsOneWidget,
        );
        expect(find.text('Sens interdit sauf cyclistes'), findsNothing);
      },
    );

    testWidgets(
      'renders safe fallback placeholder with ref code on invalid asset ref',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(
                type: VisualType.sign,
                refs: <String>['INVALID_REF_999'],
              ),
              locale: AppLocale.fr,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('INVALID_REF_999'), findsOneWidget);
        expect(find.byType(Icon), findsOneWidget);
      },
    );

    testWidgets('exposes accessible localized Semantics label', (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          wrap(
            const RoadSignView(
              visual: VisualRef(type: VisualType.sign, refs: <String>['B1']),
              locale: AppLocale.fr,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(RegExp(r'Illustration routière.*B1')),
          findsOneWidget,
        );
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets(
      'wraps road signs in a light matte contrast plate in dark mode',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            home: const Scaffold(
              body: Center(
                child: RoadSignView(
                  visual: VisualRef(
                    type: VisualType.sign,
                    refs: <String>['C45'],
                  ),
                  locale: AppLocale.fr,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey<String>('road_sign_dark_plate')),
          findsOneWidget,
        );

        // Diagrams are already color-framed and do not get an extra white plate.
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            home: const Scaffold(
              body: Center(
                child: RoadSignView(
                  visual: VisualRef(
                    type: VisualType.diagram,
                    refs: <String>['prio_right_equal'],
                  ),
                  locale: AppLocale.fr,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('road_sign_dark_plate')),
          findsNothing,
        );
      },
    );
  });
}
