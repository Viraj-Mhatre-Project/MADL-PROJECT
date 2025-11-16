// lib/core/models/tm_builder.dart

import 'tm_state.dart';
import 'transition.dart';
import 'turing_machine.dart';

/// Build a simple exact-match TM: q0 --a--> q1 --b--> q2 ... qn (accept)
TuringMachine buildExactMatchTM(String input) {
  final n = input.length;
  final states = <TMState>[];
  for (var i = 0; i <= n; i++) {
    states.add(TMState('q$i', isStart: i == 0, isAccept: i == n));
  }
  final transitions = <TMTransition>[];
  for (var i = 0; i < n; i++) {
    final from = 'q$i';
    final to = 'q${i + 1}';
    final sym = input[i];
    transitions.add(TMTransition(from, sym, to, sym, 'R'));
  }
  final alphabet = (input.split('')..add('_')).toSet().toList();
  return TuringMachine(
    states: states,
    tapeAlphabet: alphabet,
    transitions: transitions,
    startState: 'q0',
    acceptStates: ['q$n'],
  );
}

/// Build a TM that recognizes a^n b^n using marking:
/// - replace leftmost 'a' with 'X', move right to find first unmarked 'b', replace with 'Y',
/// - return left to find next 'a', repeat.
/// - after no 'a' left, verify only Y's remain and accept.
/// This is a conventional marking TM for a^n b^n (simple and not fully optimized).
TuringMachine buildANbnTM() {
  final states = [
    TMState('q0', isStart: true, isAccept: false),
    TMState('q1'),
    TMState('q2'),
    TMState('q3'),
    TMState('q_acc', isAccept: true),
    TMState('q_rej'),
  ];

  final trans = <TMTransition>[];

  // q0: find leftmost unmarked 'a'
  trans.add(TMTransition('q0', 'a', 'q1', 'X', 'R')); // mark a -> X, go search b
  trans.add(TMTransition('q0', 'X', 'q0', 'X', 'R')); // skip marked a X
  trans.add(TMTransition('q0', 'Y', 'q0', 'Y', 'R')); // skip marked b Y
  trans.add(TMTransition('q0', 'b', 'q_rej', 'b', 'R')); // b before done -> reject
  trans.add(TMTransition('q0', '_', 'q3', '_', 'R')); // maybe finished -> verify

  // q1: move right searching for first unmarked b
  trans.add(TMTransition('q1', 'a', 'q1', 'a', 'R'));
  trans.add(TMTransition('q1', 'X', 'q1', 'X', 'R'));
  trans.add(TMTransition('q1', 'Y', 'q1', 'Y', 'R'));
  trans.add(TMTransition('q1', 'b', 'q2', 'Y', 'L')); // found b -> mark Y, go back
  trans.add(TMTransition('q1', '_', 'q_rej', '_', 'R')); // no b found -> reject

  // q2: return left to start to look for next 'a'
  trans.add(TMTransition('q2', 'a', 'q2', 'a', 'L'));
  trans.add(TMTransition('q2', 'b', 'q2', 'b', 'L'));
  trans.add(TMTransition('q2', 'Y', 'q2', 'Y', 'L'));
  trans.add(TMTransition('q2', 'X', 'q0', 'X', 'R')); // when hit X, move right and resume q0
  trans.add(TMTransition('q2', '_', 'q0', '_', 'R')); // hit left blank -> go q0

  // q3: verification: ensure no unmarked a/b remain; only Y and blanks should remain
  trans.add(TMTransition('q3', 'Y', 'q3', 'Y', 'R'));
  trans.add(TMTransition('q3', '_', 'q_acc', '_', 'R')); // reached blank after Ys -> accept
  trans.add(TMTransition('q3', 'a', 'q_rej', 'a', 'R'));
  trans.add(TMTransition('q3', 'b', 'q_rej', 'b', 'R'));

  // q_rej: halting reject (no transitions)

  final alphabet = ['a', 'b', 'X', 'Y', '_'];

  return TuringMachine(
    states: states,
    tapeAlphabet: alphabet,
    transitions: trans,
    startState: 'q0',
    acceptStates: ['q_acc'],
  );
}
