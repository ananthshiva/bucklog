import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

class WrongPasswordException implements Exception {
  const WrongPasswordException();
  @override
  String toString() => 'Wrong password, or the file is damaged';
}

/// Password encryption for backup files: AES-256-GCM with a key derived from
/// the password by Argon2id (Architecture Plan, storage).
///
/// Layout (all authenticated; the header is the GCM associated data):
/// `"BKLG"` · version (1) · memory KiB (u32) · iterations (u32) ·
/// parallelism (u8) · salt (16) · nonce (12) · ciphertext · tag (16).
class BackupCodec {
  const BackupCodec({
    this.memoryKiB = 19 * 1024,
    this.iterations = 2,
    this.parallelism = 1,
  });

  /// OWASP's minimum Argon2id setting (19 MiB, 2 passes, 1 lane).
  final int memoryKiB;
  final int iterations;
  final int parallelism;

  static const _magic = [0x42, 0x4B, 0x4C, 0x47]; // BKLG
  static const _version = 1;
  static const _headerLength = 4 + 1 + 4 + 4 + 1 + 16 + 12;

  static Future<SecretKey> _derive(
    String password,
    List<int> salt, {
    required int memory,
    required int iterations,
    required int parallelism,
  }) =>
      Argon2id(
        parallelism: parallelism,
        memory: memory,
        iterations: iterations,
        hashLength: 32,
      ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);

  Future<Uint8List> encrypt(Uint8List clear, String password, {Random? random}) async {
    final r = random ?? Random.secure();
    final salt = List<int>.generate(16, (_) => r.nextInt(256));
    final nonce = List<int>.generate(12, (_) => r.nextInt(256));
    final header = BytesBuilder()
      ..add(_magic)
      ..addByte(_version)
      ..add(_u32(memoryKiB))
      ..add(_u32(iterations))
      ..addByte(parallelism)
      ..add(salt)
      ..add(nonce);
    final headerBytes = header.toBytes();
    final key = await _derive(
      password,
      salt,
      memory: memoryKiB,
      iterations: iterations,
      parallelism: parallelism,
    );
    final box = await AesGcm.with256bits().encrypt(
      clear,
      secretKey: key,
      nonce: nonce,
      aad: headerBytes,
    );
    return (BytesBuilder(copy: false)
          ..add(headerBytes)
          ..add(box.cipherText)
          ..add(box.mac.bytes))
        .toBytes();
  }

  /// Throws [BackupFormatException] or [WrongPasswordException].
  static Future<Uint8List> decrypt(Uint8List data, String password) async {
    if (data.length < _headerLength + 16) {
      throw const BackupFormatException('This isn\'t a Bucklog backup file');
    }
    for (var i = 0; i < 4; i++) {
      if (data[i] != _magic[i]) {
        throw const BackupFormatException('This isn\'t a Bucklog backup file');
      }
    }
    if (data[4] != _version) {
      throw const BackupFormatException('This backup was made by a newer Bucklog. Update the app first.');
    }
    final bd = ByteData.sublistView(data);
    final memory = bd.getUint32(5);
    final iterations = bd.getUint32(9);
    final parallelism = data[13];
    if (memory > 1024 * 1024 || iterations > 20 || parallelism == 0 || parallelism > 8) {
      throw const BackupFormatException('This backup file is damaged');
    }
    final salt = data.sublist(14, 30);
    final nonce = data.sublist(30, 42);
    final header = data.sublist(0, _headerLength);
    final cipher = data.sublist(_headerLength, data.length - 16);
    final mac = Mac(data.sublist(data.length - 16));
    final key = await _derive(
      password,
      salt,
      memory: memory,
      iterations: iterations,
      parallelism: parallelism,
    );
    try {
      final clear = await AesGcm.with256bits().decrypt(
        SecretBox(cipher, nonce: nonce, mac: mac),
        secretKey: key,
        aad: header,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const WrongPasswordException();
    }
  }

  static List<int> _u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();
}
