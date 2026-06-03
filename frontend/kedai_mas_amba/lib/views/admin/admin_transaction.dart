import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/transaction_service.dart';
import '../../models/transaction_model.dart';

class AdminTransaction extends StatefulWidget {
  @override
  _AdminTransactionState createState() => _AdminTransactionState();
}

class _AdminTransactionState extends State<AdminTransaction> {
  List<TransactionModel> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  void loadTransactions() async {
    setState(() => isLoading = true);
    try {
      final result = await TransactionService.getTransactions();
      print('Transaction result: $result'); // debug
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
    } catch (e) {
      print('Transaction error: $e'); // debug
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Transaksi",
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
                  color: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey, width: 1),
                  ),
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      "Rp. ${tx.totalAmount}",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 25,
                        color: Colors.black,
                      ),
                    ),
                    subtitle: Text(
                      "Nama Costumer : ${tx.customerName ?? 'Umum'}\nUsername : ${tx.userName ?? ''}",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
