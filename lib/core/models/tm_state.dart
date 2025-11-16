class TMState {
  final String name;
  final bool isStart;
  final bool isAccept;

  TMState(this.name, {this.isStart = false, this.isAccept = false});

  @override
  String toString() => name;
}
