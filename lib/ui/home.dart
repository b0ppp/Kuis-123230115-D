import 'package:flutter/material.dart';
import '../models/menu_model.dart';
import 'detail.dart';

class HomePage extends StatefulWidget {
  final String username; // Menerima username dari LoginPage

  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controller untuk search
  final _searchController = TextEditingController();
  // Ambil data menu dari model
  final List<MenuModel> _allMenus = MenuModel.menuList;
  // List yang sudah difilter
  List<MenuModel> _filteredMenus = [];

  @override
  void initState() {
    super.initState();
    _filteredMenus = _allMenus; // Awalnya tampilkan semua
    // Listener untuk search: filter setiap kali text berubah
    _searchController.addListener(_filtermenus);
  }

  void _filtermenus() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMenus = _allMenus.where((menu) {
        return menu.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        title: Text('Welcome, ${widget.username}!'),
        automaticallyImplyLeading: false, // Hilangkan tombol back
      ),
      body: Column(
        children: [
          // Search TextField
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search menu...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // List Card menu
          Expanded(
            child: _filteredMenus.isEmpty
                ? const Center(
                    child: Text(
                      'No menus found :(',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredMenus.length,
                    itemBuilder: (context, index) {
                      final menu = _filteredMenus[index];
                      return _buildmenuCard(menu);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Widget card untuk setiap menu
Widget _buildmenuCard(MenuModel menu) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300, width: 1), 
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias, 
      child: InkWell(
        onTap: () {
          // Navigasi ke DetailPage, kirim data menu
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailPage(menu: menu)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Atas: Gambar menu Besar
            Image.network(
              menu.image,
              height: 200, 
              width: double.infinity, 
              fit: BoxFit.cover,
              // Placeholder saat loading
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 200,
                  width: double.infinity,
                  color: const Color(0xFF1B2838),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                );
              },
              /// Fallback jika gambar gagal dimuat
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  width: double.infinity,
                  color: const Color(0xFF1B2838),
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 50,
                  ),
                );
              },
            ),

            // Bagian Bawah: Informasi Text (Judul, Genre, Deskripsi)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Judul menu
                  Text(
                    menu.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),

                  /// Genre / Subtitle
                  Text(
                    'Total like : ${menu.totalLike} Likes', 
                    style: TextStyle(
                      fontSize: 14, 
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// Deskripsi Singkat menu
                  Text(
                    menu.desc,
                    maxLines: 2, // Batasi teks maksimal 2 baris
                    overflow: TextOverflow.ellipsis, // Teks ga muat, pakai (...)
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[800],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
