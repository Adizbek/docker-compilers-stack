import 'dart:io';

void main() {
  final v = stdin.readLineSync()!.split(' ').map(int.parse).toList();
  print(v[0] + v[1]);
  print('Salom ö ğ ş ç ʼ Привет');
}
