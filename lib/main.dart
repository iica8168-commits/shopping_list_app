import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping List App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const ShoppingListPage(),
    );
  }
}

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  List<Map<String, dynamic>> _items = [];
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();

  // Kategori untuk shopping list
  final List<String> _categories = [
    'Makanan',
    'Minuman',
    'Elektronik',
    'Pakaian',
    'Lainnya'
  ];
  String _selectedCategory = 'Makanan';

  // Status filter
  String _filterStatus = 'Semua'; // Semua, Sudah dibeli, Belum dibeli

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  // Load items dari SharedPreferences
  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsString = prefs.getString('shopping_items');
    if (itemsString != null) {
      setState(() {
        _items = List<Map<String, dynamic>>.from(json.decode(itemsString));
      });
    }
  }

  // Save items ke SharedPreferences
  Future<void> _saveitems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopping_items', json.encode(_items));
  }

  // Tambah item baru
  void _addItem() {
    if (_itemController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama item tidak boleh kosong!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final jumlah = int.tryParse(_jumlahController.text) ?? 1;

    setState(() {
      _items.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': _itemController.text.trim(),
        'jumlah': jumlah,
        'category': _selectedCategory,
        'isPurchased': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
      _itemController.clear();
      _jumlahController.clear();
    });
    _saveitems();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Item berhasil ditambahkan!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }

  // Toggle status sudah dibeli/belum
  void _toggleItemStatus(int index) {
    setState(() {
      _items[index]['isPurchased'] = !_items[index]['isPurchased'];
    });
    _saveitems();
  }

  // Hapus item
  void _deleteItem(int index) {
    final itemName = _items[index]['name'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text('Apakah Anda yakin ingin menghapus "$itemName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items.removeAt(index);
              });
              _saveitems();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Item berhasil dihapus!'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 1),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // Filter items
  List<Map<String, dynamic>> get _filteredItems {
    if (_filterStatus == 'Sudah dibeli') {
      return _items.where((item) => item['isPurchased'] == true).toList();
    } else if (_filterStatus == 'Belum dibeli') {
      return _items.where((item) => item['isPurchased'] == false).toList();
    }
    return _items;
  }

  // Tampilkan form tambah item
  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Item Belanja'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _itemController,
                decoration: const InputDecoration(
                  labelText: 'Nama Item',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_bag),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _jumlahController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _itemController.clear();
              _jumlahController.clear();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _addItem();
              Navigator.pop(context);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  // Get category icon
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Makanan':
        return Icons.restaurant;
      case 'Minuman':
        return Icons.local_drink;
      case 'Elektronik':
        return Icons.devices;
      case 'Pakaian':
        return Icons.checkroom;
      default:
        return Icons.shopping_basket;
    }
  }

  // Get category color
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Makanan':
        return Colors.orange;
      case 'Minuman':
        return Colors.blue;
      case 'Elektronik':
        return Colors.purple;
      case 'Pakaian':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _filteredItems;
    final purchasedCount = _items.where((i) => i['isPurchased'] == true).length;
    final totalCount = _items.length;
    final totalItems = _items.fold<int>(0, (sum, item) => sum + (item['jumlah'] as int));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Tentang Aplikasi'),
                  content: const Text(
                    'Shopping List App dengan fitur:\n\n'
                        '• Daftar belanja dengan kategori\n'
                        '• Jumlah item\n'
                        '• Status (Sudah dibeli/Belum)\n'
                        '• Filter berdasarkan status\n'
                        '• Total item yang sudah/belum dibeli\n'
                        '• Data persisten',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green.shade50,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Total Item',
                      totalCount.toString(),
                      Colors.green,
                      Icons.shopping_cart,
                    ),
                    _buildStatItem(
                      'Total Barang',
                      totalItems.toString(),
                      Colors.blue,
                      Icons.inventory,
                    ),
                    _buildStatItem(
                      'Sudah Dibeli',
                      purchasedCount.toString(),
                      Colors.orange,
                      Icons.check_circle,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Progress Bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Progress Belanja',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${totalCount > 0 ? ((purchasedCount / totalCount) * 100).toStringAsFixed(0) : 0}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: totalCount > 0 ? purchasedCount / totalCount : 0,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.green.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text(
                  'Filter: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Semua',
                        label: Text('Semua'),
                        icon: Icon(Icons.list, size: 16),
                      ),
                      ButtonSegment(
                        value: 'Sudah dibeli',
                        label: Text('Sudah'),
                        icon: Icon(Icons.check, size: 16),
                      ),
                      ButtonSegment(
                        value: 'Belum dibeli',
                        label: Text('Belum'),
                        icon: Icon(Icons.close, size: 16),
                      ),
                    ],
                    selected: {_filterStatus},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _filterStatus = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Shopping List
          Expanded(
            child: filteredItems.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _filterStatus == 'Semua'
                        ? 'Belum ada item belanja'
                        : 'Tidak ada item $_filterStatus',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _showAddItemDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Item'),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                final isPurchased = item['isPurchased'] as bool;
                final category = item['category'] as String;
                final jumlah = item['jumlah'] as int;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: isPurchased,
                      onChanged: (_) {
                        final realIndex = _items.indexWhere(
                              (i) => i['id'] == item['id'],
                        );
                        _toggleItemStatus(realIndex);
                      },
                      activeColor: Colors.green,
                    ),
                    title: Text(
                      item['name'],
                      style: TextStyle(
                        decoration: isPurchased
                            ? TextDecoration.lineThrough
                            : null,
                        color: isPurchased
                            ? Colors.grey
                            : Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          size: 14,
                          color: _getCategoryColor(category),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          category,
                          style: TextStyle(
                            color: _getCategoryColor(category),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '• $jumlah item',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isPurchased
                                ? Colors.green.shade100
                                : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isPurchased ? 'Sudah' : 'Belum',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPurchased
                                  ? Colors.green.shade700
                                  : Colors.orange.shade700,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          onPressed: () {
                            final realIndex = _items.indexWhere(
                                  (i) => i['id'] == item['id'],
                            );
                            _deleteItem(realIndex);
                          },
                          color: Colors.red,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Tambah'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _itemController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }
}