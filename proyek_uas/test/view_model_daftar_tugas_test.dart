
import 'package:flutter_test/flutter_test.dart';
import 'package:proyek_uas/project/model&data/fake_repository_tugas.dart';
import 'package:proyek_uas/project/view model/state_daftar_tugas.dart';
import 'package:proyek_uas/project/view model/view_model_daftar_tugas.dart';

void main() {
  group('ViewModelDaftarTugas', () {
    late FakeRepositoriTugas repository;
    late ViewModelDaftarTugas viewModel;

    setUp(() {
      repository = FakeRepositoriTugas();
      viewModel = ViewModelDaftarTugas(repository);
    });

    test('ViewModel berhasil dibuat', () {
      expect(viewModel, isNotNull);
    });

    test('State awal ViewModel tersedia', () {
      expect(viewModel.state, isA<StateDaftarTugas>());
    });
  });
}
