import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StockHomeScreen extends StatefulWidget {
  const StockHomeScreen({super.key});

  @override
  State<StockHomeScreen> createState() => _StockHomeScreenState();
}

class _StockHomeScreenState extends State<StockHomeScreen> {
  final supabase = Supabase.instance.client;
  final preferences = SharedPreferencesAsync();

  int selectedTab = 0;
  bool darkMode = false;
  bool isLoading = true;
  String? loadError;
  List<Map<String, dynamic>> stockItems = [];

  static const red = Color(0xFF8E1B2C);
  static const darkInk = Color(0xFF19151A);

  String get selectedCategory => ['Bike', 'Car', 'Home'][selectedTab];
  Color get ink => darkMode ? Colors.white : darkInk;

  @override
  void initState() {
    super.initState();
    loadSavedTheme();
    loadStock();
  }

  Future<void> loadSavedTheme() async {
    final savedTheme = await preferences.getBool('power_world_dark_mode');

    if (mounted && savedTheme != null) {
      setState(() => darkMode = savedTheme);
    }
  }

  Future<void> changeTheme(bool value) async {
    setState(() => darkMode = value);
    await preferences.setBool('power_world_dark_mode', value);
  }

  Future<void> loadStock() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final rows = await supabase
          .from('battery_stock')
          .select()
          .eq('category', selectedCategory)
          .order('battery_name');

      if (!mounted) return;

      setState(() {
        stockItems = List<Map<String, dynamic>>.from(rows);
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loadError = error.toString();
        isLoading = false;
      });
    }
  }

  Future<void> selectTab(int index) async {
    setState(() => selectedTab = index);

    if (index < 3) {
      await loadStock();
    }
  }

  Future<void> addBattery() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddBatteryScreen(initialCategory: selectedCategory),
      ),
    );

    if (added == true) {
      await loadStock();
    }
  }

  Future<void> markOutOfStock(Map<String, dynamic> item) async {
    if ((item['quantity'] as int) == 0) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Do you want me to set this to out of stock?'),
        content: Text('${item['battery_name']}-inte quantity zero aakkum.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Out of stock'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase
          .from('battery_stock')
          .update({'quantity': 0})
          .eq('id', item['id']);

      await loadStock();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update cheyyan pattiyilla: $error')),
      );
    }
  }

  Future<void> removeBattery(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('You want remove a battery?'),
        content: Text('${item['battery_name']} list-il ninnu remove aakum.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove', style: TextStyle(color: red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase.from('battery_stock').delete().eq('id', item['id']);

      await loadStock();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('cannot remove: $error')));
    }
  }

  Color brandColor(String brand) {
    final name = brand.toLowerCase();

    if (name.contains('exide')) return const Color(0xFFD62828);
    if (name.contains('amaron')) return const Color(0xFF168447);
    if (name.contains('tata')) return const Color(0xFF242424);
    if (name.contains('sf')) return const Color(0xFF1976D2);

    return const Color(0xFF7B5EA7);
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout cheyyano?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final totalQuantity = stockItems.fold<int>(
      0,
      (sum, item) => sum + (item['quantity'] as int),
    );

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFE8DDF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF481825),
        foregroundColor: Colors.white,
        titleSpacing: 12,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withAlpha(130)),
              ),
              child: const Text(
                'P',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Power World',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                Text(
                  'BATTERY & POWER',
                  style: TextStyle(
                    color: Color(0xFFDCC8CE),
                    fontSize: 9,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Light / dark mode',
            onPressed: () => changeTheme(!darkMode),
            icon: Icon(
              darkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          if (selectedTab < 3)
            IconButton(
              tooltip: 'Refresh',
              onPressed: loadStock,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      floatingActionButton: selectedTab < 3
          ? FloatingActionButton.extended(
              onPressed: addBattery,
              backgroundColor: const Color(0xFF481825),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add battery'),
            )
          : null,
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            height: 78,
            color: darkMode
                ? Colors.black.withAlpha(155)
                : Colors.white.withAlpha(155),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  _navItem(0, 'Bike', Icons.two_wheeler),
                  _navItem(1, 'Car', Icons.directions_car_filled_rounded),
                  _navItem(2, 'Home', Icons.home_rounded),
                  _navItem(3, 'Account', Icons.person_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: darkMode
                      ? const [
                          Color(0xFF111319),
                          Color(0xFF251A27),
                          Color(0xFF102A35),
                        ]
                      : const [
                          Color(0xFFF2EDE5),
                          Color(0xFFE6E9F3),
                          Color(0xFFF4E3DD),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned(
            top: 35,
            right: -70,
            child: _circle(220, Colors.white.withAlpha(darkMode ? 18 : 95)),
          ),
          Positioned(
            bottom: 70,
            left: -75,
            child: _circle(
              240,
              const Color(0xFFDB8791).withAlpha(darkMode ? 35 : 80),
            ),
          ),
          selectedTab == 3 ? _accountContent() : _stockContent(totalQuantity),
        ],
      ),
    );
  }

  Widget _navItem(int index, String label, IconData icon) {
    final selected = selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () => selectTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? red : ink.withAlpha(170)),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: ink,
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stockContent(int totalQuantity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: _premiumPanel(
            child: Row(
              children: [
                Icon(Icons.inventory_2_outlined, color: ink, size: 27),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$selectedCategory battery stock',
                    style: TextStyle(
                      color: ink,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$totalQuantity',
                  style: TextStyle(
                    color: ink,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Text(
            'Battery list',
            style: TextStyle(
              color: ink,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(child: _stockList()),
      ],
    );
  }

  Widget _accountContent() {
    final user = supabase.auth.currentUser;
    final metadata = user?.userMetadata ?? {};
    final displayName =
        metadata['full_name'] ?? metadata['name'] ?? 'Power World user';

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 14),
        _premiumPanel(
          child: Column(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: const Color(0xFFEDE6F0),
                child: Icon(Icons.person, size: 42, color: ink),
              ),
              const SizedBox(height: 14),
              Text(
                '$displayName',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                user?.email ?? '  Not Logined ',
                style: TextStyle(color: ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _premiumPanel(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Dark mode', style: TextStyle(color: ink)),
            secondary: Icon(
              darkMode ? Icons.dark_mode : Icons.light_mode,
              color: ink,
            ),
            value: darkMode,
            onChanged: changeTheme,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF481825),
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stockList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: red));
    }

    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Stock load aayilla:\n$loadError',
            style: TextStyle(color: ink),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (stockItems.isEmpty) {
      return Center(
        child: _premiumPanel(
          child: Text(
            '$selectedCategory Stock out.',
            style: TextStyle(color: ink),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadStock,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
        itemCount: stockItems.length,
        itemBuilder: (context, index) {
          final item = stockItems[index];
          final quantity = item['quantity'] as int;
          final price = (item['price'] as num).toDouble();
          final productColor = brandColor(item['brand'] as String);

          return TweenAnimationBuilder<double>(
            key: ValueKey(item['id']),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: darkMode
                    ? const Color(0xFF24252D)
                    : const Color(0xFFFFFEFC),
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => markOutOfStock(item),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: productColor.withAlpha(100),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: productColor.withAlpha(25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 70,
                          decoration: BoxDecoration(
                            color: productColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 11),
                        CircleAvatar(
                          backgroundColor: productColor.withAlpha(28),
                          child: Icon(
                            selectedCategory == 'Bike'
                                ? Icons.two_wheeler
                                : selectedCategory == 'Car'
                                ? Icons.directions_car_filled_rounded
                                : Icons.home_rounded,
                            color: productColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['battery_name'] as String,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Brand: ${item['brand']}',
                                style: TextStyle(color: ink),
                              ),
                              Text(
                                'Price: ₹${price.toStringAsFixed(2)}',
                                style: TextStyle(color: ink),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              quantity == 0 ? 'OUT' : 'Qty $quantity',
                              style: TextStyle(
                                color: quantity == 0 ? red : productColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove battery',
                              onPressed: () => removeBattery(item),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _premiumPanel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: darkMode ? const Color(0xFF24252D) : const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: darkMode
              ? Colors.white.withAlpha(25)
              : const Color(0xFFE4DDD4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(darkMode ? 35 : 15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class AddBatteryScreen extends StatefulWidget {
  const AddBatteryScreen({super.key, required this.initialCategory});

  final String initialCategory;

  @override
  State<AddBatteryScreen> createState() => _AddBatteryScreenState();
}

class _AddBatteryScreenState extends State<AddBatteryScreen> {
  final supabase = Supabase.instance.client;
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final brandController = TextEditingController();
  final quantityController = TextEditingController();
  final priceController = TextEditingController();

  late String category;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    category = widget.initialCategory;
  }

  @override
  void dispose() {
    nameController.dispose();
    brandController.dispose();
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> saveBattery() async {
    if (!formKey.currentState!.validate()) return;

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PLease Login first')));
      return;
    }

    setState(() => isSaving = true);

    try {
      await supabase.from('battery_stock').insert({
        'user_id': user.id,
        'category': category,
        'battery_name': nameController.text.trim(),
        'brand': brandController.text.trim(),
        'quantity': int.parse(quantityController.text.trim()),
        'price': double.parse(priceController.text.trim()),
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('cannot saving possible: $error')));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add battery stock'),
        backgroundColor: const Color(0xFF481825),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF2EDE5), Color(0xFFE6E9F3), Color(0xFFF4E3DD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<String>(
                value: category,
                decoration: _decoration('Battery category'),
                items: const [
                  DropdownMenuItem(value: 'Bike', child: Text('Bike')),
                  DropdownMenuItem(value: 'Car', child: Text('Car')),
                  DropdownMenuItem(value: 'Home', child: Text('Home')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => category = value);
                },
              ),
              const SizedBox(height: 16),
              _field(nameController, 'Battery name / model (e.g. Z4)'),
              const SizedBox(height: 16),
              _field(brandController, 'Brand'),
              const SizedBox(height: 16),
              _field(
                quantityController,
                'Quantity',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              _field(
                priceController,
                'Price (₹)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveBattery,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF481825),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isSaving ? 'Saving...' : 'Save battery'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _decoration(label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'please fill ';
        }

        if (label == 'Quantity') {
          final number = int.tryParse(value.trim());
          if (number == null || number < 0) {
            return 'Enter valid number';
          }
        }

        if (label == 'Price (₹)') {
          final amount = double.tryParse(value.trim());
          if (amount == null || amount < 0) {
            return 'enter valid price';
          }
        }

        return null;
      },
    );
  }
}
