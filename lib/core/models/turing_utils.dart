// lib/core/models/turing_utils.dart

import 'turing_machine.dart';
import 'transition.dart';

/// Returns a textual ASCII-style diagram listing each transition
/// in the format: q0 -- read,write,move --> q1
String asciiDiagramForTM(TuringMachine tm) {
  final lines = <String>[];
  for (var t in tm.transitions) {
    lines.add('${t.from} -- ${t.read},${t.write},${t.move} --> ${t.to}');
  }
  return lines.join('\n');
}
