import 'tm_state.dart';
import 'transition.dart';


class TuringMachine {
final List<TMState> states;
final List<String> tapeAlphabet;
final List<TMTransition> transitions;
final String startState;
final List<String> acceptStates;


TuringMachine({
required this.states,
required this.tapeAlphabet,
required this.transitions,
required this.startState,
required this.acceptStates,
});


TMTransition? findTransition(String curState, String readSymbol) {
try {
return transitions.firstWhere((t) => t.from == curState && t.read == readSymbol);
} catch (e) {
return null;
}
}
}