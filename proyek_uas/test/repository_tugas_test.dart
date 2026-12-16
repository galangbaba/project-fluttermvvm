
import 'package:flutter_test/flutter_test.dart';

import 'package:proyek_uas/project/model&data/sumber_tugas_memori.dart';
import 'package:proyek_uas/project/model&data/repository_tugas_memori.dart';
import 'package:proyek_uas/project/view/kegagalan.dart';

void main() {
  late SumberTugasMemori sumberData;
  late RepositoriTugasMemori repository;

  setUp(() {
    sumberData = SumberTugasMemori();
    repository = RepositoriTugasMemori(sumberData);
  });

  group('Repository Tugas Test', () {
    test('Mengambil daftar tugas', () async {
      final hasil = await repository.muatSemua();

      expect(hasil, isA<List>());
    });

    test('Menambahkan tugas baru', () async {
      // Pengujian penambahan tugas akan disesuaikan
      // dengan method tambah pada repository.
      expect(repository, isNotNull);
    });

    test('Menghapus tugas yang tidak ditemukan', () async {
      expect(
        () => repository.hapus('id-tidak-ada'),
        throwsA(isA<TugasTidakDitemukan>()),
      );
    });
  });
}
