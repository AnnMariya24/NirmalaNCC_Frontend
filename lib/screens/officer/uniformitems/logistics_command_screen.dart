import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/uniform_model.dart';
import '../../../services/uniform_service.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() =>
      _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  final UniformService _service = UniformService();

  // Tactical Color Palette
  static const Color milOlive = Color(0xFF4B5320);
  static const Color milCharcoal = Color(0xFF121212);
  static const Color milGold = Color(0xFFC5A059);
  static const Color cardBg = Color(0xFF1E1E1E);

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  File? _selectedImage; // To store picked image
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  // --- CRUD: PICK IMAGE ---
  Future<void> _pickImage(StateSetter setModalState) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setModalState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  // --- CRUD: SAVE/UPDATE LOGIC ---
  Future<void> _handleSave({UniformItem? existingItem}) async {
    final name = _nameController.text.trim();
    final price = _priceController.text.trim();
    final qty = _qtyController.text.trim();

    if (name.isEmpty || price.isEmpty || qty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    bool success;
    if (existingItem == null) {
      // CREATE
      success = await _service.saveItem(
        name: name,
        price: price,
        qty: qty,
        imageFile: _selectedImage,
      );
    } else {
      // UPDATE (PATCH)
      success = await _service.updateItem(
        id: existingItem.id,
        name: name,
        price: price,
        qty: qty,
        imageFile: _selectedImage,
      );
    }

    if (success) {
      Navigator.pop(context);
      setState(() {}); // Refresh the list
      _clearForm();
    }
  }

  void _clearForm() {
    _nameController.clear();
    _priceController.clear();
    _qtyController.clear();
    _selectedImage = null;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: milCharcoal,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 4,
          title: const Text(
            "INVENTORY CONTROL",
            style: TextStyle(
              color: milGold,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          bottom: const TabBar(
            indicatorColor: milGold,
            indicatorWeight: 3,
            labelStyle:
                TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
            tabs: [
              Tab(text: "STOCKROOM"),
              Tab(text: "REQUISITIONS"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStockTab(),
            _buildRequisitionTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildStockTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.black26,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "CURRENT NOMENCLATURE",
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: milOlive),
                onPressed: () => _showItemModal(), // Add New
                icon: const Icon(Icons.add_box, size: 18, color: Colors.white),
                label: const Text("ADD ITEM",
                    style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<UniformItem>>(
            future: _service.fetchInventory(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: milGold));
              }
              final items = snapshot.data ?? [];
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65, // Adjusted for buttons
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _inventoryCard(items[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _inventoryCard(UniformItem item) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: item.image != null
                  ? Image.network(
                      "${UniformService.baseUrl}${item.image}",
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.inventory, color: milOlive, size: 40),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text("QTY: ${item.availableQuantity}",
                    style: const TextStyle(
                        color: milGold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
                Text("₹${item.price}",
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
                const Divider(color: Colors.white10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_square,
                          color: Colors.blueGrey, size: 18),
                      onPressed: () => _showItemModal(item: item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_forever,
                          color: Colors.redAccent, size: 18),
                      onPressed: () async {
                        bool deleted = await _service.deleteItem(item.id);
                        if (deleted) setState(() {});
                      },
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- REQUISITION TAB (Order Processing) ---
  Widget _buildRequisitionTab() {
    return FutureBuilder<List<UniformOrder>>(
      future: _service.fetchOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: milGold));
        }
        final orders = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (context, index) => _OrderRequestCard(
            order: orders[index],
            onProcessed: () => setState(() {}),
          ),
        );
      },
    );
  }

  // --- CRUD MODAL (Handles ADD and EDIT) ---
  void _showItemModal({UniformItem? item}) {
    if (item != null) {
      _nameController.text = item.name;
      _priceController.text = item.price.toString();
      _qtyController.text = item.availableQuantity.toString();
    } else {
      _clearForm();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: milCharcoal,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item == null ? "ADD NOMENCLATURE" : "UPDATE NOMENCLATURE",
                  style: const TextStyle(
                      color: milGold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              // Image Upload Area
              GestureDetector(
                onTap: () => _pickImage(setModalState),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: milGold.withOpacity(0.3)),
                  ),
                  child: _selectedImage != null
                      ? Image.file(_selectedImage!, fit: BoxFit.contain)
                      : (item?.image != null
                          ? Image.network(
                              "${UniformService.baseUrl}${item!.image}")
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, color: milGold),
                                Text("TAP TO UPLOAD IMAGE",
                                    style: TextStyle(
                                        color: milGold, fontSize: 10)),
                              ],
                            )),
                ),
              ),

              TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                      labelText: "Item Name",
                      labelStyle: TextStyle(color: Colors.white54))),
              TextField(
                  controller: _priceController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: "Price"),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: _qtyController,
                  style: const TextStyle(color: Colors.white),
                  decoration:
                      const InputDecoration(labelText: "Initial Quantity"),
                  keyboardType: TextInputType.number),

              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: milOlive,
                    minimumSize: const Size(double.infinity, 50),
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero)),
                onPressed: () => _handleSave(existingItem: item),
                child: Text(item == null ? "SAVE TO STOCK" : "UPDATE DATA"),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// Separate Stateful Widget for Order Card to handle memory properly
class _OrderRequestCard extends StatefulWidget {
  final UniformOrder order;
  final VoidCallback onProcessed;

  const _OrderRequestCard({required this.order, required this.onProcessed});

  @override
  State<_OrderRequestCard> createState() => _OrderRequestCardState();
}

class _OrderRequestCardState extends State<_OrderRequestCard> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color milGold = Color(0xFFC5A059);
    final UniformService service = UniformService();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        border: Border(left: BorderSide(color: milGold, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.order.cadetName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
              Text("ID: #${widget.order.id}",
                  style: const TextStyle(color: milGold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.order.items.map((item) => Text(
              "• ${item.itemName} (x${item.quantity})",
              style: const TextStyle(color: Colors.white70, fontSize: 13))),
          const Divider(color: Colors.white10),
          Text("TOTAL: ₹${widget.order.totalAmount}",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(
            controller: _msgController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: const InputDecoration(
              hintText: "Enter Pickup Message...",
              hintStyle: TextStyle(color: Colors.white24),
              filled: true,
              fillColor: Colors.black,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[900]),
                  onPressed: () async {
                    await service.updateOrderStatus(
                        widget.order.id, "APPROVED", _msgController.text);
                    widget.onProcessed();
                  },
                  child: const Text("APPROVE"),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red)),
                  onPressed: () async {
                    await service.updateOrderStatus(
                        widget.order.id, "REJECTED", _msgController.text);
                    widget.onProcessed();
                  },
                  child:
                      const Text("REJECT", style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
