import 'package:flutter/material.dart';
import '../../../models/uniform_model.dart';
import '../../../services/uniform_service.dart';

class CadetStoreScreen extends StatefulWidget {
  const CadetStoreScreen({super.key});

  @override
  State<CadetStoreScreen> createState() => _CadetStoreScreenState();
}

class _CadetStoreScreenState extends State<CadetStoreScreen> {
  final UniformService _service = UniformService();

  // Cart Logic: Map of <ItemID, Quantity>
  final Map<int, int> _cart = {};
  final List<UniformItem> availableQuantity = [];

  static const Color milOlive = Color(0xFF4B5320);
  static const Color milGold = Color(0xFFC5A059);
  //static const Color milCharcoal = Color(0xFF121212);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(143, 15, 14, 14),
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text("NCC SUPPLY DEPOT",
              style: TextStyle(
                  color: Color.fromARGB(255, 224, 220, 214),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          bottom: const TabBar(
            indicatorColor: milGold,
            tabs: [
              Tab(text: "SHOP"),
              Tab(text: "MY BILLS"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildShopTab(),
            _buildHistoryTab(),
          ],
        ),
        // Persistent Floating Cart Button
        floatingActionButton: _cart.isNotEmpty
            ? FloatingActionButton.extended(
                backgroundColor: milGold,
                onPressed: _showCartSummary,
                label: Text("VIEW CART (${_cart.length})",
                    style: const TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold)),
                icon: const Icon(Icons.shopping_cart_checkout,
                    color: Colors.black),
              )
            : null,
      ),
    );
  }

  // --- TAB 1: SHOPPING GALLERY ---
  Widget _buildShopTab() {
    return FutureBuilder<List<UniformItem>>(
      future: _service.fetchAvailableStock(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: milGold));
        }

        final items = snapshot.data ?? [];

        // FIX: Populate the class variable so the Cart can see the prices
        // We use addPostFrameCallback to avoid "setState during build" errors
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (availableQuantity.isEmpty && items.isNotEmpty) {
            setState(() {
              availableQuantity.addAll(items);
            });
          }
        });
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final inCart = _cart.containsKey(item.id);

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: inCart ? milGold : Colors.white10),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(10)),
                      child: Image.network(
                          "${UniformService.baseUrl}${item.image}",
                          fit: BoxFit.cover),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Text(item.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        Text("₹${item.price}",
                            style: const TextStyle(color: milGold)),
                        const SizedBox(height: 8),
                        if (!inCart)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: milOlive,
                                minimumSize: const Size(double.infinity, 30)),
                            onPressed: () => setState(() => _cart[item.id] = 1),
                            child: const Text("ADD TO CART",
                                style: TextStyle(fontSize: 11)),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                  onPressed: () => setState(() {
                                        if (_cart[item.id]! > 1) {
                                          _cart[item.id] = _cart[item.id]! - 1;
                                        } else {
                                          _cart.remove(item.id);
                                        }
                                      }),
                                  icon: const Icon(Icons.remove_circle_outline,
                                      color: Colors.white54)),
                              Text("${_cart[item.id]}",
                                  style: const TextStyle(color: Colors.white)),
                              IconButton(
                                  onPressed: () => setState(() =>
                                      _cart[item.id] = _cart[item.id]! + 1),
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: milGold)),
                            ],
                          )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- VIRTUAL BILL / CART SUMMARY MODAL ---
  void _showCartSummary() {
    double overallTotal = 0;
    List<Widget> billEntries = [];

    for (var entry in _cart.entries) {
      // Look up the item details from the local list we populated in the Shop Tab
      final item = availableQuantity.firstWhere(
        (i) => i.id == entry.key,
        orElse: () => UniformItem(
          id: -1,
          name: "Unknown Item",
          itemType: "N/A",
          price: 0.0,
          image: null,
          totalQuantity: 0,
          availableQuantity: 0,
        ),
      );

      if (item.id != -1) {
        final itemSubtotal = item.price * entry.value;
        overallTotal += itemSubtotal;

        billEntries.add(
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.name, style: const TextStyle(color: Colors.white)),
            subtitle: Text("₹${item.price} x ${entry.value}",
                style: const TextStyle(color: Colors.white54)),
            trailing: Text("₹$itemSubtotal",
                style: const TextStyle(
                    color: milGold, fontWeight: FontWeight.bold)),
          ),
        );
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("ORDER SUMMARY",
                  style: TextStyle(
                      color: milGold,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const Divider(color: Colors.white24, height: 30),

              // Flexible allows the list to scroll if there are many items
              Flexible(
                child: SingleChildScrollView(
                  child: Column(children: billEntries),
                ),
              ),

              const Divider(color: Colors.white24, height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("TOTAL AMOUNT",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  Text("₹$overallTotal",
                      style: const TextStyle(
                          color: milGold,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[800],
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () => _processOrder(context),
                child: const Text("PLACE ORDER",
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _processOrder(BuildContext context) async {
    List<Map<String, dynamic>> cartItems = _cart.entries
        .map((e) => {"item_id": e.key, "quantity": e.value})
        .toList();

    bool success =
        await _service.placeOrder(cartItems: cartItems, paymentMethod: "CASH");

    if (success) {
      setState(() => _cart.clear());
      Navigator.pop(context); // Close BottomSheet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Requisition Sent Successfully!"),
            backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Failed to place order."),
            backgroundColor: Colors.red),
      );
    }
  }

  // --- TAB 2: ORDER HISTORY ---
  Widget _buildHistoryTab() {
    return FutureBuilder<List<UniformOrder>>(
      future: _service.fetchMyBills(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        final bills = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bills.length,
          itemBuilder: (context, index) {
            final bill = bills[index];
            return Card(
              color: const Color(0xFF1E1E1E),
              child: ListTile(
                title: Text("Order #${bill.id}",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(
                    "Status: ${bill.status}\nNote: ${bill.officerNote ?? 'Awaiting Review'}",
                    style: TextStyle(
                        color: bill.status == 'APPROVED'
                            ? Colors.green
                            : milGold)),
                trailing: Text("₹${bill.totalAmount}",
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
            );
          },
        );
      },
    );
  }
}
