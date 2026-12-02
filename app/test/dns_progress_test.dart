import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y_node_desktop/app_state.dart';
import 'package:y_node_desktop/core_process.dart';
import 'package:y_node_desktop/models.dart';
import 'package:y_node_desktop/theme.dart';
import 'package:y_node_desktop/ui/settings_page.dart';
import 'package:y_node_desktop/ui/tunnel_page.dart';
import 'package:y_node_desktop/ui/widgets.dart';

/// The exit resolver downloads the Alfis chain on its first start. The app must
/// show that download instead of a broken DNS server: the percentage comes from
/// the exit status and reaches both the tunnel screen and the settings tile.
void main() {
  const resolver = '201:bd5a:efe4:92c:284c:bbcd:5b53:ea3b';

  AppState stateWith(String dnsState, int percent) {
    final state = AppState(CoreProcess());
    state.ready = true;
    state.state = TunnelState.fromJson({
      'running': true,
      'address': '201:2df4:1e5a:7a1f:9e42:6f39:1b23:4c56',
      'peersUp': 2,
      'peersTotal': 3,
      'exitEnabled': true,
      'exitInUse': true,
      'exitName': 'Finland',
      'exitState': 'online',
      'exitDns': resolver,
    });
    state.exits = [
      ExitProfile.fromJson({
        'id': '201:bd5a::1:1080',
        'name': 'Finland',
        'address': '201:bd5a::1',
        'dns': resolver,
      }),
    ];
    state.activeExitId = '201:bd5a::1:1080';
    state.exitEnabled = true;
    state.exitStatus = ExitStatus.fromJson({
      'enabled': true,
      'state': 'online',
      'activeId': '201:bd5a::1:1080',
      'profiles': [
        {
          'id': '201:bd5a::1:1080',
          'name': 'Finland',
          'state': 'online',
          'dnsAddress': resolver,
          'dnsPort': 53,
          'dnsState': dnsState,
          'dnsSyncPercent': percent,
        },
      ],
      'udp': {'enabled': true, 'state': 'idle'},
    });
    return state;
  }

  Widget wrap(AppState state, Widget page) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: AppScope(state: state, child: page)),
    );
  }

  testWidgets('the tunnel screen shows the chain percentage', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        stateWith('syncing', 42),
        TunnelPage(
          onOpenPeers: () {},
          onOpenExit: () {},
          onOpenSettings: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Exit DNS is loading the chain: 42%'), findsOneWidget);
  });

  testWidgets('a ready resolver shows no progress row', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        stateWith('ready', 100),
        TunnelPage(
          onOpenPeers: () {},
          onOpenExit: () {},
          onOpenSettings: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Exit DNS is loading'), findsNothing);
  });

  testWidgets('the settings DNS tile shows the percentage', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = stateWith('syncing', 42);
    // The tile replaces "Not working" only after a failed check, so the app
    // needs one: a resolver that is still loading answers nothing yet.
    state.dnsChecks = {
      resolver: const DnsCheck(server: resolver, ok: false),
    };
    await tester.pumpWidget(wrap(state, const SettingsPage()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Initializing: 42%'), findsOneWidget);
  });

  test('the model reads the core payload', () {
    final status = ExitProfileStatus.fromJson({
      'id': 'exit-1',
      'name': 'Finland',
      'address': '201:bd5a::1',
      'dnsAddress': resolver,
      'dnsPort': 53,
      'dnsState': 'syncing',
      'dnsSyncPercent': 42,
      'dnsSyncHave': 1000,
      'dnsSyncHeight': 24786,
    });

    expect(status.dnsStarting, isTrue);
    expect(status.dnsSyncPercent, 42);
  });
}
