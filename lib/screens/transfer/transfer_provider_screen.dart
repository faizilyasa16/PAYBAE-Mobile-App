import 'package:flutter/material.dart';
import 'transfer_amount_screen.dart';

class TransferProviderScreen extends StatefulWidget {
  final String type; // 'Bank', 'E-Wallet', or 'Virtual Account'
  const TransferProviderScreen({super.key, required this.type});

  @override
  State<TransferProviderScreen> createState() => _TransferProviderScreenState();
}

class _TransferProviderScreenState extends State<TransferProviderScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _banks = ['BCA', 'Mandiri', 'BNI', 'BRI', 'Jago', 'SeaBank'];
  final List<String> _ewallets = ['PAYBAE', 'GOPAY', 'SHOPEEPAY', 'OVO', 'DANA', 'LinkAja'];

  @override
  Widget build(BuildContext context) {
    final providers = widget.type == 'Bank' ? _banks : _ewallets;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: _buildHeader(context),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: _buildSearchBar(),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                itemCount: providers.length,
                itemBuilder: (context, index) {
                  return _buildProviderItem(context, providers[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
          ),
        ),
        const SizedBox(width: 16),
        Text('Transfer ${widget.type}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari ${widget.type} / Nama...',
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildProviderItem(BuildContext context, String provider) {
    return InkWell(
      onTap: () {
        // Direct to Amount Screen without name and account (will be inputted there)
        Navigator.push(context, MaterialPageRoute(builder: (context) => TransferAmountScreen(provider: provider)));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Center(
                child: Text(provider.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(provider, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
