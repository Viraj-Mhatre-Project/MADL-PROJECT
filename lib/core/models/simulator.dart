// lib/core/models/simulator.dart

import 'turing_machine.dart';

class Simulator {
  late List<String> tape;
  int head = 0;
  String currentState;
  final TuringMachine tm;
  bool halted = false;
  bool accepted = false;
  int stepCount = 0;
  List<String> log = [];

  Simulator({required this.tm, required String input, int blankPad = 30})
      : currentState = tm.startState {
    final blank = '_';
    tape = List.filled(blankPad, blank) + input.split('') + List.filled(blankPad, blank);
    head = blankPad;
    halted = false;
    accepted = false;
    stepCount = 0;
    log = [];
  }

  String read() => tape[head];

  void step() {
    if (halted) return;
    final readSym = read();
    final tr = tm.findTransition(currentState, readSym);
    if (tr == null) {
      halted = true;
      accepted = tm.acceptStates.contains(currentState);
      _log('HALT (no transition). Accept=$accepted');
      return;
    }

    // apply transition
    tape[head] = tr.write;
    if (tr.move == 'R')
      head++;
    else
      head--;

    final prevState = currentState;
    currentState = tr.to;
    stepCount++;

    // NEW LOG FORMAT as requested:
    // Example: q0 -- a,X,R --> q1
    _log('t$stepCount: ${prevState} -- ${tr.read},${tr.write},${tr.move} --> ${tr.to}');

    // extend tape as needed
    if (head < 0) {
      tape.insert(0, '_');
      head = 0;
    } else if (head >= tape.length) {
      tape.add('_');
    }

    // treat reaching accept state as immediate accept/halt
    if (tm.acceptStates.contains(currentState)) {
      halted = true;
      accepted = true;
      _log('HALT: reached accept $currentState');
    }
  }

  void reset(String input, {int blankPad = 30}) {
    final blank = '_';
    tape = List.filled(blankPad, blank) + input.split('') + List.filled(blankPad, blank);
    head = blankPad;
    currentState = tm.startState;
    halted = false;
    accepted = false;
    stepCount = 0;
    log = [];
  }

  void _log(String s) {
    log.insert(0, s);
    if (log.length > 300) log = log.sublist(0, 300);
  }
  List<String> get transitionHistory => log;
}
