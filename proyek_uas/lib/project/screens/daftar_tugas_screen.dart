import 'package:flutter/material.dart';

import '../domain/tugas.dart';
import '../presentation/state_daftar_tugas.dart';
import '../presentation/view_model_daftar_tugas.dart';
import '../widgets/kartu_tugas.dart';

class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key, required this.viewModel});

  final ViewModelDaftarTugas viewModel;

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  final TextEditingController _judul = TextEditingController();
  final TextEditingController _mataKuliah = TextEditingController();
  final TextEditingController _pencarian = TextEditingController();
  String? _idSibuk;

  @override
  void initState() {
    super.initState();
    widget.viewModel.muat();
  }

  @override
  void dispose() {
    _judul.dispose();
    _mataKuliah.dispose();
    _pencarian.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_judul.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul tugas belum diisi.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final berhasil = await widget.viewModel.tambah(
      judul: _judul.text.trim(),
      mataKuliah: _mataKuliah.text.trim(),
    );
    if (!mounted) return;
    if (berhasil) {
      _judul.clear();
      _mataKuliah.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil ditambahkan.')),
      );
    }
  }

  Future<void> _ubahStatus(Tugas tugas) async {
    setState(() => _idSibuk = tugas.id);
    await widget.viewModel.ubahStatus(tugas);
    if (!mounted) return;
    setState(() => _idSibuk = null);
  }

  Future<void> _hapus(Tugas tugas) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${tugas.judul}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    setState(() => _idSibuk = tugas.id);
    await widget.viewModel.hapus(tugas.id);
    if (!mounted) return;
    setState(() => _idSibuk = null);
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: warna.surface,
        titleSpacing: 24,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: warna.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.school_rounded, color: warna.primary),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TaskFlow', style: TextStyle(fontWeight: FontWeight.w800)),
                Text('Manajemen tugas kuliah',
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: widget.viewModel.muat,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final state = widget.viewModel.state;
          final daftar = state.daftar.where((tugas) {
            final q = _pencarian.text.toLowerCase();
            return tugas.judul.toLowerCase().contains(q) ||
                tugas.mataKuliah.toLowerCase().contains(q);
          }).toList();
          final selesai = state.daftar.where((t) => t.selesai).length;
          final belum = state.daftar.length - selesai;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _HeaderDashboard(jumlah: state.daftar.length),
                  const SizedBox(height: 22),
                  LayoutBuilder(builder: (context, ukuran) {
                    final lebar = ukuran.maxWidth;
                    final kolom = lebar >= 760 ? 3 : (lebar >= 480 ? 2 : 1);
                    return GridView.count(
                      crossAxisCount: kolom,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: kolom == 1 ? 4.2 : 2.5,
                      children: [
                        _StatCard(
                          judul: 'Total Tugas',
                          angka: '${state.daftar.length}',
                          ikon: Icons.assignment_outlined,
                          warna: const Color(0xFF2563EB),
                        ),
                        _StatCard(
                          judul: 'Belum Selesai',
                          angka: '$belum',
                          ikon: Icons.pending_actions_rounded,
                          warna: const Color(0xFFD97706),
                        ),
                        _StatCard(
                          judul: 'Sudah Selesai',
                          angka: '$selesai',
                          ikon: Icons.task_alt_rounded,
                          warna: const Color(0xFF16A34A),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 22),
                  _FormTambah(
                    judul: _judul,
                    mataKuliah: _mataKuliah,
                    sedangMemuat: state.sedangMemuat,
                    onKirim: _kirim,
                  ),
                  if (state.pesanGagal != null)
                    _PesanGagal(
                      pesan: state.pesanGagal!,
                      onTutup: widget.viewModel.bersihkanPesanGagal,
                    ),
                  const SizedBox(height: 18),
                  _PanelDaftar(
                    pencarian: _pencarian,
                    daftar: daftar,
                    status: state.status,
                    pesanGagal: state.pesanGagal,
                    idSibuk: _idSibuk,
                    onCari: () => setState(() {}),
                    onMuat: widget.viewModel.muat,
                    onUbahStatus: _ubahStatus,
                    onHapus: _hapus,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeaderDashboard extends StatelessWidget {
  const _HeaderDashboard({required this.jumlah});
  final int jumlah;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF163B70), Color(0xFF2563EB)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DASHBOARD MAHASISWA',
                      style: TextStyle(
                          color: Color(0xFFBFDBFE),
                          fontSize: 11,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Kelola Tugas Kuliahmu',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Pantau progres dan atur tugas agar lebih terorganisir. $jumlah tugas tercatat.',
                      style: const TextStyle(color: Color(0xFFDBEAFE))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.auto_awesome_rounded,
                color: Color(0xFFBFDBFE), size: 54),
          ],
        ),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.judul, required this.angka, required this.ikon, required this.warna});
  final String judul;
  final String angka;
  final IconData ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE7ECF3)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: warna.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(ikon, color: warna, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(angka, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
              Text(judul, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ]),
          ),
        ]),
      );
}

class _FormTambah extends StatelessWidget {
  const _FormTambah({required this.judul, required this.mataKuliah, required this.sedangMemuat, required this.onKirim});
  final TextEditingController judul;
  final TextEditingController mataKuliah;
  final bool sedangMemuat;
  final VoidCallback onKirim;

  @override
  Widget build(BuildContext context) => _Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _JudulPanel(ikon: Icons.add_task_rounded, judul: 'Tambah Tugas Baru', subjudul: 'Masukkan informasi tugas kuliah yang ingin dicatat.'),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, ukuran) {
            final lebar = ukuran.maxWidth;
            if (lebar < 600) {
              return Column(children: [
                TextField(controller: judul, decoration: const InputDecoration(labelText: 'Judul tugas', prefixIcon: Icon(Icons.edit_note_rounded))),
                const SizedBox(height: 10),
                TextField(controller: mataKuliah, decoration: const InputDecoration(labelText: 'Mata kuliah', prefixIcon: Icon(Icons.menu_book_rounded)), onSubmitted: (_) => onKirim()),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: sedangMemuat ? null : onKirim, icon: const Icon(Icons.add), label: const Text('Tambah Tugas'))),
              ]);
            }
            return Row(children: [
              Expanded(flex: 3, child: TextField(controller: judul, decoration: const InputDecoration(labelText: 'Judul tugas', prefixIcon: Icon(Icons.edit_note_rounded)))),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: TextField(controller: mataKuliah, decoration: const InputDecoration(labelText: 'Mata kuliah', prefixIcon: Icon(Icons.menu_book_rounded)), onSubmitted: (_) => onKirim())),
              const SizedBox(width: 12),
              FilledButton.icon(onPressed: sedangMemuat ? null : onKirim, icon: const Icon(Icons.add), label: const Text('Tambah')),
            ]);
          }),
        ]),
      );
}

class _PanelDaftar extends StatelessWidget {
  const _PanelDaftar({required this.pencarian, required this.daftar, required this.status, required this.pesanGagal, required this.idSibuk, required this.onCari, required this.onMuat, required this.onUbahStatus, required this.onHapus});
  final TextEditingController pencarian;
  final List<Tugas> daftar;
  final StatusMuat status;
  final String? pesanGagal;
  final String? idSibuk;
  final VoidCallback onCari;
  final VoidCallback onMuat;
  final ValueChanged<Tugas> onUbahStatus;
  final ValueChanged<Tugas> onHapus;

  @override
  Widget build(BuildContext context) => _Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: _JudulPanel(ikon: Icons.view_list_rounded, judul: 'Daftar Tugas', subjudul: 'Lihat dan pantau seluruh tugas kuliahmu.')),
            Chip(label: Text('${daftar.length} tugas')),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: pencarian,
            onChanged: (_) => onCari(),
            decoration: InputDecoration(
              hintText: 'Cari judul atau mata kuliah...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: pencarian.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () { pencarian.clear(); onCari(); }),
              filled: true,
              fillColor: const Color(0xFFF7F9FC),
            ),
          ),
          const SizedBox(height: 14),
          if (status == StatusMuat.memuat || status == StatusMuat.awal)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (status == StatusMuat.gagal)
            Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.cloud_off, size: 40), Text(pesanGagal ?? 'Gagal memuat tugas.'), TextButton.icon(onPressed: onMuat, icon: const Icon(Icons.refresh), label: const Text('Coba lagi'))])))
          else if (daftar.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(children: [Icon(Icons.inbox_outlined, size: 44, color: Colors.blueGrey), SizedBox(height: 8), Text('Tugas tidak ditemukan', style: TextStyle(fontWeight: FontWeight.bold)), Text('Tambahkan tugas baru atau ubah kata pencarian.', style: TextStyle(color: Colors.grey))])))
          else
            LayoutBuilder(builder: (context, ukuran) {
              if (ukuran.maxWidth < 680) {
                return Column(children: daftar.map((tugas) => KartuTugas(
                  tugas: tugas,
                  sedangSibuk: idSibuk == tugas.id,
                  onUbahStatus: () => onUbahStatus(tugas),
                  onHapus: () => onHapus(tugas),
                )).toList());
              }
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF0F5FC)),
                    dataRowMinHeight: 64,
                    dataRowMaxHeight: 72,
                    columns: const [
                      DataColumn(label: Text('NO')),
                      DataColumn(label: Text('JUDUL TUGAS')),
                      DataColumn(label: Text('MATA KULIAH')),
                      DataColumn(label: Text('PRIORITAS')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('AKSI')),
                    ],
                    rows: [
                      for (var i = 0; i < daftar.length; i++)
                        _barisTugas(daftar[i], i + 1, context),
                    ],
                  ),
                ),
              );
            }),
        ]),
      );

  DataRow _barisTugas(Tugas tugas, int nomor, BuildContext context) => DataRow(cells: [
        DataCell(Text('$nomor')),
        DataCell(SizedBox(width: 190, child: Text(tugas.judul, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, decoration: tugas.selesai ? TextDecoration.lineThrough : null, color: tugas.selesai ? Colors.grey : null)))),
        DataCell(Text(tugas.mataKuliah.isEmpty ? '-' : tugas.mataKuliah)),
        DataCell(_LencanaTeks(teks: Tugas.labelPrioritas(tugas.prioritas), warna: tugas.prioritas == 1 ? Colors.red : (tugas.prioritas == 3 ? Colors.blueGrey : Colors.blue))),
        DataCell(_LencanaTeks(teks: tugas.selesai ? 'Selesai' : 'Belum selesai', warna: tugas.selesai ? Colors.green : Colors.orange)),
        DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(tooltip: tugas.selesai ? 'Tandai belum selesai' : 'Tandai selesai', onPressed: idSibuk == tugas.id ? null : () => onUbahStatus(tugas), icon: Icon(tugas.selesai ? Icons.undo_rounded : Icons.check_circle_outline_rounded, color: Colors.green)),
          IconButton(tooltip: 'Hapus tugas', onPressed: idSibuk == tugas.id ? null : () => onHapus(tugas), icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent)),
        ])),
      ]);
}

class _LencanaTeks extends StatelessWidget {
  const _LencanaTeks({required this.teks, required this.warna});
  final String teks;
  final Color warna;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: warna.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
        child: Text(teks, style: TextStyle(color: warna, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7ECF3)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .025), blurRadius: 14, offset: const Offset(0, 4))]),
        child: child,
      );
}

class _JudulPanel extends StatelessWidget {
  const _JudulPanel({required this.ikon, required this.judul, required this.subjudul});
  final IconData ikon;
  final String judul;
  final String subjudul;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(ikon, color: Theme.of(context).colorScheme.primary, size: 23),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(judul, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          Text(subjudul, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ])),
      ]);
}

class _PesanGagal extends StatelessWidget {
  const _PesanGagal({required this.pesan, required this.onTutup});
  final String pesan;
  final VoidCallback onTutup;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [Icon(Icons.error_outline, color: Colors.red.shade700), const SizedBox(width: 8), Expanded(child: Text(pesan, style: TextStyle(color: Colors.red.shade900))), IconButton(onPressed: onTutup, icon: const Icon(Icons.close))]),
      );
}
