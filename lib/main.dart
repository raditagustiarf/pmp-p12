import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'REST API Flutter CRUD',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MahasiswaPage(),
    );
  }
}

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  // Base URL API dari modul
  final String apiUrl = 'https://api.atmaluhur.ac.id/pmp/mahasiswa';
  
  List _mahasiswaList = [];
  
  // Controller untuk mengambil data dari TextField
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  
  // Variable untuk melacak apakah sedang mode Edit atau Tambah
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _fetchData(); // Ambil data saat aplikasi pertama kali dibuka
  }

  // ==========================================
  // READ (GET) - Mengambil Data Mahasiswa
  // ==========================================
  Future<void> _fetchData() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          // Sesuaikan dengan struktur JSON dari API kampusmu
          // Asumsi API mengembalikan list data pada key 'data' atau langsung list
          _mahasiswaList = data is List ? data : data['data'] ?? [];
        });
      }
    } catch (e) {
      print('Error mengambil data: $e');
    }
  }

  // ==========================================
  // CREATE (POST) & UPDATE (PUT)
  // ==========================================
  Future<void> _simpanData() async {
    if (_nimController.text.isEmpty || _namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIM dan Nama tidak boleh kosong!')),
      );
      return;
    }

    try {
      if (_selectedId == null) {
        // JIKA ID KOSONG -> CREATE (POST)
        await http.post(
          Uri.parse(apiUrl),
          body: {
            'nim': _nimController.text,
            'nama': _namaController.text,
          },
        );
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil ditambahkan!')));
      } else {
        // JIKA ID ADA -> UPDATE (PUT) sesuai modul Hal 9
        await http.put(
          Uri.parse('$apiUrl/$_selectedId'),
          body: {
            'nim': _nimController.text,
            'nama': _namaController.text,
          },
        );
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil diubah!')));
      }

      // Bersihkan form dan refresh data
      _nimController.clear();
      _namaController.clear();
      setState(() {
        _selectedId = null; // Kembalikan ke mode tambah
      });
      _fetchData();

    } catch (e) {
      print('Error menyimpan data: $e');
    }
  }

  // ==========================================
  // DELETE (DELETE) - Menghapus Data
  // ==========================================
  // Sesuai dengan modul Hal 10
  Future<void> _deleteData(String id) async {
    try {
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      
      print('Status Code: ${response.statusCode}');
      print('Jawaban Server: ${response.body}');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perintah hapus terkirim!')),
      );
      _fetchData(); 
    } catch (e) {
      print('Error menghapus data: $e');
    }
  }

  // Fungsi saat tombol Edit (Pensil) diklik
  void _setEdit(Map data) {
    setState(() {
      // Mengisi form dengan data lama yang ingin diubah
      _selectedId = data['id'].toString(); 
      _nimController.text = data['nim'].toString();
      _namaController.text = data['nama'].toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REST API Flutter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Form NIM
            TextField(
              controller: _nimController,
              decoration: const InputDecoration(
                labelText: 'NIM',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            
            // Form Nama
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            
            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpanData,
                child: Text(_selectedId == null ? 'Simpan' : 'Update Data'),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(thickness: 2),
            
            Expanded(
              child: _mahasiswaList.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _mahasiswaList.length,
                      itemBuilder: (context, index) {
                        final data = _mahasiswaList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          elevation: 2,
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(data['id'].toString()),
                            ),
                            title: Text(
                              data['nama'].toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(data['nim'].toString()),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _setEdit(data),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteData(data['id'].toString()),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}