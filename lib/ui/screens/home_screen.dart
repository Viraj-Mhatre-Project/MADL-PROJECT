// lib/ui/screens/home_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/auth/firebase_auth_service.dart';
import '../../core/models/tm_builder.dart';
import '../../core/models/turing_machine.dart';
import '../../core/models/simulator.dart';
import '../../core/models/turing_utils.dart';
import '../widgets/control_panel.dart';
import '../widgets/tape_view.dart';

enum TMType { exactMatch, anbn }

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _ctrl = TextEditingController(text: 'aaabbb');
  TuringMachine? tm;
  Simulator? sim;
  Timer? _runner;
  bool running = false;
  int speedMs = 300;
  TMType selectedType = TMType.anbn;
  String asciiDiagram = '';
  final FirebaseAuthService _auth = FirebaseAuthService.instance;

  @override
  void initState() {
    super.initState();
    // Redirect to login if user is not signed in
    if (_auth.currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/');
      });
    }
  }

  @override
  void dispose() {
    _runner?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  /// Generate Turing Machine and Simulator
  void generate() {
    final input = _ctrl.text;
    if (selectedType == TMType.exactMatch) {
      tm = buildExactMatchTM(input);
    } else {
      tm = buildANbnTM();
    }
    sim = Simulator(tm: tm!, input: input);
    asciiDiagram = asciiDiagramForTM(tm!);
    running = false;
    _runner?.cancel();
    setState(() {});
  }

  /// Step simulation once
  void stepOnce() {
    if (sim == null) return;
    sim!.step();
    setState(() {});
  }

  /// Run simulation continuously
  void runContinuous() {
    if (sim == null || sim!.halted) return;
    running = true;
    _runner?.cancel();
    _runner = Timer.periodic(Duration(milliseconds: speedMs), (_) {
      if (sim == null) return;
      if (sim!.halted) {
        running = false;
        _runner?.cancel();
        setState(() {});
        return;
      }
      sim!.step();
      setState(() {});
    });
    setState(() {});
  }

  /// Pause simulation
  void pauseRun() {
    running = false;
    _runner?.cancel();
    setState(() {});
  }

  /// Reset simulation
  void resetSim() {
    if (tm == null) return;
    sim!.reset(_ctrl.text);
    running = false;
    _runner?.cancel();
    setState(() {});
  }

  /// Logout user
  Future<void> _logout() async {
    try {
      await _auth.signOut();
      Navigator.of(context).pushReplacementNamed('/');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  /// Tape view widget
  Widget tapeViewWidget() {
    if (sim == null) return const Center(child: Text('No machine generated'));
    // ✅ Show summary button when halted
    return TapeView(sim: sim!, showSummaryButton: sim!.halted);
  }

  /// Status row widget
  Widget statusRow() {
    if (sim == null) return const SizedBox();
    return Row(children: [
      Text('State: ${sim!.currentState}',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(width: 16),
      Text('Steps: ${sim!.stepCount}'),
      const SizedBox(width: 16),
      if (sim!.halted)
        Text(
          sim!.accepted ? 'ACCEPTED' : 'REJECTED',
          style: TextStyle(
            color: sim!.accepted ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = _auth.currentUser?.email ?? 'unknown';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Turing Quest — Simple UI'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: Text('User: $userEmail')),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),

      // ✅ Entire screen scrollable now
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input field + generate button
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(labelText: 'Input string'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: generate, child: const Text('Generate')),
              ]),
              const SizedBox(height: 8),

              // TM type + speed
              Row(children: [
                const Text('TM type:'),
                const SizedBox(width: 8),
                DropdownButton<TMType>(
                  value: selectedType,
                  items: const [
                    DropdownMenuItem(
                        value: TMType.exactMatch, child: Text('Exact-match (string)')),
                    DropdownMenuItem(value: TMType.anbn, child: Text('a^n b^n (marking)')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selectedType = v);
                  },
                ),
                const SizedBox(width: 24),
                const Text('Speed:'),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: speedMs,
                  items: [100, 200, 300, 500, 800, 1200]
                      .map((m) =>
                          DropdownMenuItem(value: m, child: Text('${m}ms')))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    speedMs = v;
                    if (running) {
                      runContinuous(); // restart with new speed
                    } else {
                      setState(() {});
                    }
                  },
                ),
              ]),
              const SizedBox(height: 10),

              // Control panel (step/run/pause/reset)
              ControlPanel(
                onStep: stepOnce,
                onRun: runContinuous,
                onPause: pauseRun,
                onReset: resetSim,
                running: running,
                enabled: sim != null && !sim!.halted,
              ),

              const SizedBox(height: 12),

              // Simulation status
              statusRow(),
              const SizedBox(height: 12),

              // Tape view
              Container(
                height: 140,
                decoration:
                    BoxDecoration(border: Border.all(color: Colors.grey[300]!)),
                child: tapeViewWidget(),
              ),

              const SizedBox(height: 12),

              // Transition log + ASCII diagram (scrollable area)
              Container(
                height: 400, // ✅ fixed height for smooth scroll
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration:
                    BoxDecoration(border: Border.all(color: Colors.grey[300]!)),
                child: sim == null
                    ? const Center(child: Text('No log'))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Transition log (latest first):',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ListView(
                              children:
                                  sim!.log.map((e) => Text(e)).toList(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Divider(),
                          const Text('TM Diagram (transitions):',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: SelectableText(
                                asciiDiagram,
                                style: const TextStyle(fontFamily: 'monospace'),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
