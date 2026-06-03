import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/transaction_service.dart';
import '../../models/transaction_model.dart';

class UserTransaction extends StatefulWidget {
  @override
  _UserTransactionState createState() => _UserTransactionState();
}

class _UserTransactionState extends State<UserTransaction> {
  List<TransactionModel> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  void loadTransactions() async {
    setState(() => isLoading = true);
    final result = await TransactionService.getTransactions();
    if (result['status'] == 200) {
      setState(() {
        transactions = (result['data'] as List)
            .map((e) => TransactionModel.fromJson(e))
            .toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Riwayat Transaksi",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : transactions.isEmpty
          ? Center(child: Text("Belum ada transaksi"))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      "Rp. ${tx.totalAmount}",
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 25),
                    ),
                    subtitle: Text(
                      "${tx.customerName ?? 'Umum'}",
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
