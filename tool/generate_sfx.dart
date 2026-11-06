// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final audioDir = Directory('assets/audio');
  if (!audioDir.existsSync()) {
    audioDir.createSync(recursive: true);
  }

  // 1. Pop (90ms bubble pop, descending pitch from 700Hz to 280Hz)
  final popBytes = _createWav(
    durationMs: 90,
    generator: (t, durationSec) {
      final progress = t / durationSec;
      final freq = 700.0 - (420.0 * progress);
      final envelope = math.exp(-6.0 * progress);
      return math.sin(2.0 * math.pi * freq * t) * envelope;
    },
  );
  File('assets/audio/pop.wav').writeAsBytesSync(popBytes);
  print('Generated assets/audio/pop.wav (${popBytes.length} bytes)');

  // 2. Chime (600ms triad chime: C5=523Hz, E5=659Hz, G5=784Hz)
  final chimeBytes = _createWav(
    durationMs: 650,
    generator: (t, durationSec) {
      final progress = t / durationSec;
      final envelope = math.exp(-3.5 * progress);
      final s1 = math.sin(2.0 * math.pi * 523.25 * t) * 0.45;
      final s2 = math.sin(2.0 * math.pi * 659.25 * t) * 0.35;
      final s3 = math.sin(2.0 * math.pi * 783.99 * t) * 0.25;
      return (s1 + s2 + s3) * envelope;
    },
  );
  File('assets/audio/chime.wav').writeAsBytesSync(chimeBytes);
  print('Generated assets/audio/chime.wav (${chimeBytes.length} bytes)');

  // 3. Star (500ms arpeggiated twinkle: 4 notes 880, 1174, 1567, 1760 Hz)
  final starBytes = _createWav(
    durationMs: 500,
    generator: (t, durationSec) {
      final noteDuration = durationSec / 4.0;
      final noteIdx = (t / noteDuration).floor().clamp(0, 3);
      final noteT = t - (noteIdx * noteDuration);
      final freqs = [880.0, 1174.66, 1567.98, 1760.0];
      final f = freqs[noteIdx];
      final envelope = math.exp(-4.0 * (noteT / noteDuration));
      final shimmer = 1.0 + 0.15 * math.sin(2.0 * math.pi * 30.0 * t);
      return math.sin(2.0 * math.pi * f * noteT) * envelope * shimmer * 0.8;
    },
  );
  File('assets/audio/star.wav').writeAsBytesSync(starBytes);
  print('Generated assets/audio/star.wav (${starBytes.length} bytes)');

  // 4. Swish (140ms whiteboard dry-erase soft wipe noise)
  final rand = math.Random(42);
  final swishBytes = _createWav(
    durationMs: 140,
    generator: (t, durationSec) {
      final progress = t / durationSec;
      // Parabolic soft envelope (smooth in, smooth out)
      final envelope = math.sin(math.pi * progress) * (1.0 - 0.4 * progress);
      final noise = (rand.nextDouble() * 2.0 - 1.0);
      return noise * envelope * 0.6;
    },
  );
  File('assets/audio/swish.wav').writeAsBytesSync(swishBytes);
  print('Generated assets/audio/swish.wav (${swishBytes.length} bytes)');

  print('All SFX audio assets generated successfully!');
}

Uint8List _createWav({
  required int durationMs,
  required double Function(double t, double durationSec) generator,
  int sampleRate = 44100,
}) {
  final numSamples = (sampleRate * (durationMs / 1000.0)).round();
  final durationSec = durationMs / 1000.0;
  final subchunk2Size = numSamples * 2; // 16-bit mono = 2 bytes per sample
  final chunkSize = 36 + subchunk2Size;

  final byteData = ByteData(44 + subchunk2Size);

  // RIFF Chunk
  _writeString(byteData, 0, 'RIFF');
  byteData.setUint32(4, chunkSize, Endian.little);
  _writeString(byteData, 8, 'WAVE');

  // fmt subchunk
  _writeString(byteData, 12, 'fmt ');
  byteData.setUint32(16, 16, Endian.little); // Subchunk1Size (16 for PCM)
  byteData.setUint16(20, 1, Endian.little); // AudioFormat 1 = PCM
  byteData.setUint16(22, 1, Endian.little); // NumChannels = 1 (Mono)
  byteData.setUint32(24, sampleRate, Endian.little); // SampleRate
  byteData.setUint32(28, sampleRate * 2, Endian.little); // ByteRate (SampleRate * NumChannels * BitsPerSample/8)
  byteData.setUint16(32, 2, Endian.little); // BlockAlign (NumChannels * BitsPerSample/8)
  byteData.setUint16(34, 16, Endian.little); // BitsPerSample = 16

  // data subchunk
  _writeString(byteData, 36, 'data');
  byteData.setUint32(40, subchunk2Size, Endian.little);

  // PCM samples
  int offset = 44;
  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate.toDouble();
    final sampleVal = generator(t, durationSec).clamp(-1.0, 1.0);
    final int16Val = (sampleVal * 32767.0).round().clamp(-32768, 32767);
    byteData.setInt16(offset, int16Val, Endian.little);
    offset += 2;
  }

  return byteData.buffer.asUint8List();
}

void _writeString(ByteData bd, int offset, String str) {
  for (int i = 0; i < str.length; i++) {
    bd.setUint8(offset + i, str.codeUnitAt(i));
  }
}
