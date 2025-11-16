import 'package:flutter/material.dart';


class ControlPanel extends StatelessWidget {
final VoidCallback onStep, onRun, onPause, onReset;
final bool running;
final bool enabled;
ControlPanel({required this.onStep, required this.onRun, required this.onPause, required this.onReset, this.running = false, this.enabled = true});


@override
Widget build(BuildContext context) {
return Row(children: [
ElevatedButton(onPressed: enabled ? onStep : null, child: Text('Step')),
SizedBox(width: 8),
ElevatedButton(onPressed: enabled && !running ? onRun : null, child: Text('Run')),
SizedBox(width: 8),
ElevatedButton(onPressed: running ? onPause : null, child: Text('Pause')),
SizedBox(width: 8),
ElevatedButton(onPressed: onReset, child: Text('Reset')),
]);
}
}