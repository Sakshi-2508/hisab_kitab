
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'sms_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Using addPostFrameCallback to ensure the context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Accessing the provider without listening to it in initState
      Provider.of<SmsProvider>(context, listen: false).fetchSms();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hisab Kitab'),
      ),
      body: Consumer<SmsProvider>(
        builder: (context, smsProvider, child) {
          if (smsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (smsProvider.error != null) {
            return Center(child: Text('Error: ${smsProvider.error}'));
          }

          if (smsProvider.transactions.isEmpty) {
            return const Center(child: Text('No transactions found.'));
          }

          return ListView.builder(
            itemCount: smsProvider.transactions.length,
            itemBuilder: (context, index) {
              final transaction = smsProvider.transactions[index];
              return ListTile(
                leading: const Icon(Icons.monetization_on_outlined),
                title: Text('Rs. ${transaction.amount?.toStringAsFixed(2) ?? 'N/A'}'),
                subtitle: Text(transaction.sender),
                trailing: Text(transaction.date?.toString() ?? ''),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Provider.of<SmsProvider>(context, listen: false).fetchSms();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
