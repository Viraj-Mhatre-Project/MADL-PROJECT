import 'package:flutter/material.dart';
import '../../core/models/simulator.dart';

class TapeView extends StatelessWidget {
  final Simulator sim;
  final bool showSummaryButton;

  const TapeView({
    super.key,
    required this.sim,
    this.showSummaryButton = false, // toggle summary button
  });

  void _showOverallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simulation Complete'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('✅ Final State: ${sim.currentState}'),
              const SizedBox(height: 8),
              Text('🧾 Final Tape: ${sim.tape.join()}'),
              const SizedBox(height: 8),
              Text('🔢 Total Transitions: ${sim.transitionHistory.length}'),
              const SizedBox(height: 12),
              const Text('Recent Transitions:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              ...sim.transitionHistory.take(5).map((l) => Text('• $l')).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/overallView', arguments: sim);
            },
            icon: const Icon(Icons.assessment),
            label: const Text('View Full TM'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final head = sim.head;
    final tape = sim.tape;
    final left = (head - 8).clamp(0, tape.length - 1);
    final right = (head + 8).clamp(0, tape.length - 1);
    final window = tape.sublist(left, right + 1);

    return SingleChildScrollView(
      // ✅ Makes the whole view vertically scrollable
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ✅ Scrollable Tape View
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(window.length, (i) {
                final tapeIndex = left + i;
                final symbol = window[i];
                final isHead = tapeIndex == head;

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.5),
                    color: isHead ? Colors.amberAccent : Colors.white,
                  ),
                  child: Column(
                    children: [
                      Text(
                        symbol,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      if (isHead)
                        const Icon(Icons.arrow_drop_up,
                            color: Colors.red, size: 24),
                    ],
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Transition log section
          Text(
            'Transition Log (latest first)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          Container(
            height: 200, // enough to scroll comfortably
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: sim.transitionHistory.isEmpty
                ? const Center(
                    child: Text(
                      'No transitions yet',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    itemCount: sim.transitionHistory.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        dense: true,
                        visualDensity:
                            const VisualDensity(horizontal: 0, vertical: -4),
                        title: Text(sim.transitionHistory[index]),
                      );
                    },
                  ),
          ),

          // ✅ Show summary button when simulation done
          if (showSummaryButton)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: ElevatedButton.icon(
                onPressed: () => _showOverallDialog(context),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Simulation Summary'),
              ),
            ),
        ],
      ),
    );
  }
}
