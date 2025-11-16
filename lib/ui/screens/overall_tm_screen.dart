import 'package:flutter/material.dart';
import '../../core/models/simulator.dart';

class OverallTMScreen extends StatelessWidget {
  final Simulator sim;
  const OverallTMScreen({super.key, required this.sim});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Overall TM View')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('Final Tape: ${sim.tape.join()}'),
            const SizedBox(height: 12),
            Text('Final State: ${sim.currentState}'),
            const Divider(height: 20),
            const Text('Transitions:'),
            const SizedBox(height: 8),
            ...sim.transitionHistory.map(
              (t) => ListTile(
                dense: true,
                title: Text(t, style: const TextStyle(fontFamily: 'monospace')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
