/// The bar: a short scene where A and B meet. Neither expected it; it is
/// sudden, a little explosive, and it feels right.
enum Who { narrator, a, b }

enum Cue { none, lookAtB, wave, slideGlass, bTurns, quake, spark, end }

class BarLine {
  const BarLine(this.who, this.text, [this.cue = Cue.none]);
  final Who who;
  final String text;

  /// What happens on stage as the line starts.
  final Cue cue;
}

const List<BarLine> barScript = [
  BarLine(Who.narrator, 'A bar at the edge of the launch district. The sky has been orange for a week.'),
  BarLine(Who.narrator, 'Neither of them came here to meet anyone.'),
  BarLine(Who.b, 'Nu, one more. Then I go home.'),
  BarLine(Who.a, 'Madonna... who is that?', Cue.lookAtB),
  BarLine(Who.a, 'Ehi! Ciao! Over here!', Cue.wave),
  BarLine(Who.narrator, 'He does not look up.'),
  BarLine(Who.a, 'Allora. One more try...', Cue.slideGlass),
  BarLine(Who.b, 'Oh. Privet.', Cue.bTurns),
  BarLine(Who.a, 'Ciao.'),
  BarLine(Who.narrator, 'The ground shakes. Somewhere, a rocket tears into the sky.', Cue.quake),
  BarLine(Who.b, 'Is strange. I feel like I know you.', Cue.spark),
  BarLine(Who.a, 'Me too. It makes no sense.'),
  BarLine(Who.narrator, 'It was sudden, and too fast, and it felt right.', Cue.end),
];
