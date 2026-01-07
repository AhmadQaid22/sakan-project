import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class Balance extends StatefulWidget {
  const Balance({super.key});

  @override
  State<Balance> createState() => _BalanceState();
}
bool _isLoading = false;

class _BalanceState extends State<Balance> {





 @override
  void initState() {
    super.initState();
    // محاكاة تحميل بيانات لمدة 3 ثوانٍ
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildAppBar(),
              const SizedBox(height: 25),
              _buildBalanceCard(),
              const SizedBox(height: 25),
              _buildActionButtons(),
              const SizedBox(height: 30),
              _buildTransactionHeader(),
              const SizedBox(height: 15),
              _buildTransactionList(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}
  // --- مكونات الواجهة (Private Methods) ---

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black),
            ),
            const SizedBox(width: 15),
            const Text("Welcome back", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          ],
        ),
        const Icon(Icons.notifications_none_outlined, size: 28),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return _shimmerWrapper(
      isLoading: _isLoading,
      skeleton: Container(height: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25))),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
        child: Column(
          children: [
            Text("Account balance", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
            const SizedBox(height: 10),
            const Text("\$34,567.90", style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.copy, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 5),
                Text("1289440585", style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _quickActionItem(Icons.arrow_upward, "Send"),
        _quickActionItem(Icons.add, "Add funds"),
        _quickActionItem(Icons.arrow_downward, "Request"),
        _quickActionItem(Icons.more_horiz, "More"),
      ],
    );
  }

  Widget _quickActionItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Icon(icon, size: 24),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }

  Widget _buildTransactionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text("see all", style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildTransactionList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _isLoading ? 4 : 4, // عرض 4 عناصر وهمية أو حقيقية
      itemBuilder: (context, index) {
        if (_isLoading) return _buildTransactionSkeleton();
        return _buildTransactionItem(index);
      },
    );
  }

  Widget _buildTransactionItem(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: Color(0xFFF3F4F6), child: Icon(Icons.arrow_upward, size: 18, color: Colors.black)),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Ada Femi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text("Sent by you • Nov 12", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("\$1,923", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("\$129.45", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // هيكل التحميل (Skeleton) للحركات المالية
  Widget _buildTransactionSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 70,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  // أداة مساعدة لتغليف أي Widget بتأثير الـ Shimmer
  Widget _shimmerWrapper({required bool isLoading, required Widget skeleton, required Widget child}) {
    if (!isLoading) return child;
    return Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: skeleton);
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      currentIndex: 0,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), label: 'Analytics'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Setting'),
      ],
    );
  }
