import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

// Oscillators and envelope from K3 sound(). PCM mono, 44.1 kHz.
void main() {
  const rate = 44100;
  for (final entry in {
    'tap': [620],
    'invalid': [210],
    'correct': [660, 880, 1100],
  }.entries) {
    final count = (rate * (.12 + .07 * (entry.value.length - 1))).ceil();
    final wave = ByteData(44 + count * 2);
    void u32(int at, int n) => wave.setUint32(at, n, Endian.little);
    void u16(int at, int n) => wave.setUint16(at, n, Endian.little);
    void tag(int at, String t) =>
        wave.buffer.asUint8List().setAll(at, t.codeUnits);
    tag(0, 'RIFF');
    u32(4, 36 + count * 2);
    tag(8, 'WAVEfmt ');
    u32(16, 16);
    u16(20, 1);
    u16(22, 1);
    u32(24, rate);
    u32(28, 2 * rate);
    u16(32, 2);
    u16(34, 16);
    tag(36, 'data');
    u32(40, count * 2);
    for (var i = 0; i < count; i++) {
      double amplitude = 0;
      for (final (j, hz) in entry.value.indexed) {
        final t = i / rate - .07 * j;
        if (t >= 0 && t < .12) {
          amplitude += .025 * pow(.04, min(t / .11, 1)) * sin(2 * pi * hz * t);
        }
      }
      wave.setInt16(44 + 2 * i, (32767 * amplitude).round(), Endian.little);
    }
    File(
      'assets/audio/sfx/${entry.key}.wav',
    ).writeAsBytesSync(wave.buffer.asUint8List());
  }
}
