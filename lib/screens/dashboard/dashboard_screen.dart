import 'package:flutter/material.dart';
import '../add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Map<String, dynamic>> transactions = [];

  double interestEarned = 0;
  double interestPaid = 0;
  double receivable = 0;
  double payable = 0;

  double _number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value
              .toString()
              .replaceAll('₹', '')
              .replaceAll(',', '')
              .trim(),
        ) ??
        0;
  }

  Future<void> _openAddTransaction() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );

    if (result != null && result is Map) {
      final data = Map<String, dynamic>.from(result);

      final amount = _number(data['amount']);
      final interest = _number(data['interest']);

      final type =
          (data['type'] ?? '').toString().toLowerCase();

      setState(() {
        transactions.insert(0, data);

        if (type == 'given') {
          receivable += amount;
          interestEarned += interest;
        } else if (type == 'taken') {
          payable += amount;
          interestPaid += interest;
        }
      });
    }
  }

  void _openTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionsScreen(
          transactions: transactions,
        ),
      ),
    );
  }

  void _openContacts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ContactsScreen(),
      ),
    );
  }

  void _openPayments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PaymentsScreen(),
      ),
    );
  }

  void _openAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalyticsScreen(
          interestEarned: interestEarned,
          interestPaid: interestPaid,
          receivable: receivable,
          payable: payable,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FA),
        elevation: 0,
        title: const Text(
          'SmartInterestX',
          style: TextStyle(
            color: Color(0xFF17202A),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF17202A),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Text(
              'Good morning 👋',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w700,
                color: Color(0xFF17202A),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Here is your financial overview.',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF667085),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Interest Earned',
                    amount:
                        '₹${interestEarned.toStringAsFixed(2)}',
                    icon: Icons.trending_up_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Interest Paid',
                    amount:
                        '₹${interestPaid.toStringAsFixed(2)}',
                    icon: Icons.trending_down_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Receivable',
                    amount:
                        '₹${receivable.toStringAsFixed(2)}',
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Payable',
                    amount:
                        '₹${payable.toStringAsFixed(2)}',
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF17202A),
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: QuickAction(
                    icon: Icons.add_circle_outline_rounded,
                    title: 'Add Transaction',
                    onTap: _openAddTransaction,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickAction(
                    icon: Icons.people_outline_rounded,
                    title: 'Contacts',
                    onTap: _openContacts,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: QuickAction(
                    icon: Icons.payments_outlined,
                    title: 'Payments',
                    onTap: _openPayments,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickAction(
                    icon: Icons.bar_chart_rounded,
                    title: 'Analytics',
                    onTap: _openAnalytics,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17202A),
                  ),
                ),
                TextButton(
                  onPressed: _openTransactions,
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            if (transactions.isEmpty)
              const EmptyTransactionsCard()
            else
              ...transactions.take(5).map((data) {
                final name =
                    (data['person'] ?? 'Unknown').toString();

                final type =
                    (data['type'] ?? 'Transaction').toString();

                final amount = _number(data['amount']);

                return TransactionCard(
                  name: name,
                  type: type,
                  amount: amount,
                );
              }),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: const Color(0xFF98A2B3),
        onTap: (index) {
          if (index == 1) {
            _openTransactions();
          } else if (index == 2) {
            _openContacts();
          } else if (index == 3) {
            _openAnalytics();
          } else if (index == 4) {
            _openSettings();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            label: 'Contacts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
// ======================================================
// SUMMARY CARD
// ======================================================

class SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE4E7EC),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF2563EB),
            size: 25,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF667085),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: Color(0xFF17202A),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// QUICK ACTION
// ======================================================

class QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const QuickAction({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 18,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE4E7EC),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF2563EB),
              size: 25,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF344054),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// EMPTY TRANSACTIONS
// ======================================================

class EmptyTransactionsCard extends StatelessWidget {
  const EmptyTransactionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE4E7EC),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 12),
          Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF344054),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Add your first transaction to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF667085),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TRANSACTION CARD
// ======================================================

class TransactionCard extends StatelessWidget {
  final String name;
  final String type;
  final double amount;

  const TransactionCard({
    super.key,
    required this.name,
    required this.type,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE4E7EC),
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE8F0FE),
            child: Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17202A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  type,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }
}
// ======================================================
// CONTACTS SCREEN
// ======================================================

// ======================================================
// CONTACTS SCREEN
// ======================================================

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final List<Map<String, String>> contacts = [];

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final mobileController = TextEditingController();
    final emailController = TextEditingController();

    String contactType = 'Borrower';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Add Contact',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: mobileController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: contactType,
                      decoration: const InputDecoration(
                        labelText: 'Contact Type',
                        prefixIcon: Icon(Icons.people_outline),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Borrower',
                          child: Text('Borrower'),
                        ),
                        DropdownMenuItem(
                          value: 'Lender',
                          child: Text('Lender'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            contactType = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty) {
                      return;
                    }

                    setState(() {
                      contacts.add({
                        'name': nameController.text.trim(),
                        'mobile':
                            mobileController.text.trim(),
                        'email':
                            emailController.text.trim(),
                        'type': contactType,
                      });
                    });

                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text(
          'Contacts',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: contacts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 70,
                    color: Color(0xFF98A2B3),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'No contacts yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Add a borrower or lender',
                    style: TextStyle(
                      color: Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor:
                            Color(0xFFE8F0FE),
                        child: Icon(
                          Icons.person,
                          color: Color(0xFF2563EB),
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact['name'] ?? '',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              contact['mobile'] ?? '',
                              style: const TextStyle(
                                color:
                                    Color(0xFF667085),
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              contact['type'] ?? '',
                              style: const TextStyle(
                                color:
                                    Color(0xFF2563EB),
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

      // PLUS BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddContactDialog,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ======================================================
// PAYMENTS SCREEN
// ======================================================

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Payments'),
      ),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Payment recording will be available here.',
                ),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Record Payment'),
        ),
      ),
    );
  }
}

// ======================================================
// ANALYTICS SCREEN
// ======================================================

class AnalyticsScreen extends StatelessWidget {
  final double interestEarned;
  final double interestPaid;
  final double receivable;
  final double payable;

  const AnalyticsScreen({
    super.key,
    required this.interestEarned,
    required this.interestPaid,
    required this.receivable,
    required this.payable,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AnalyticsCard(
            title: 'Interest Earned',
            amount: interestEarned,
            icon: Icons.trending_up_rounded,
          ),
          const SizedBox(height: 12),
          AnalyticsCard(
            title: 'Interest Paid',
            amount: interestPaid,
            icon: Icons.trending_down_rounded,
          ),
          const SizedBox(height: 12),
          AnalyticsCard(
            title: 'Total Receivable',
            amount: receivable,
            icon: Icons.arrow_downward_rounded,
          ),
          const SizedBox(height: 12),
          AnalyticsCard(
            title: 'Total Payable',
            amount: payable,
            icon: Icons.arrow_upward_rounded,
          ),
        ],
      ),
    );
  }
}

// ======================================================
// ANALYTICS CARD
// ======================================================

class AnalyticsCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;

  const AnalyticsCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE4E7EC),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2563EB),
            size: 30,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TRANSACTIONS SCREEN
// ======================================================

// ======================================================
// TRANSACTIONS SCREEN
// ======================================================

class TransactionsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;

  const TransactionsScreen({
    super.key,
    required this.transactions,
  });

  @override
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState
    extends State<TransactionsScreen> {

  double _number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value
              .toString()
              .replaceAll('₹', '')
              .replaceAll(',', '')
              .trim(),
        ) ??
        0;
  }

  String _getName(Map<String, dynamic> data) {
    return (
      data['personName'] ??
      data['name'] ??
      data['person'] ??
      'Unknown'
    ).toString();
  }

  String _getType(Map<String, dynamic> data) {
    return (
      data['type'] ??
      data['transactionType'] ??
      data['direction'] ??
      'Transaction'
    ).toString();
  }

  void _openAddTransaction() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddTransactionScreen(),
      ),
    );

    if (result != null && result is Map) {
      setState(() {
        widget.transactions.insert(
          0,
          Map<String, dynamic>.from(result),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF17202A),
        elevation: 0,
      ),

      body: widget.transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 70,
                    color: Color(0xFF98A2B3),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'No transactions yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF344054),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Add your first transaction',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: widget.transactions.length,
              itemBuilder: (context, index) {
                final data =
                    widget.transactions[index];

                final name = _getName(data);
                final type = _getType(data);

                final amount = _number(
                  data['amount'] ??
                      data['Amount'] ??
                      data['principal'] ??
                      0,
                );

                final interest = _number(
                  data['interest'] ??
                      data['interestAmount'] ??
                      0,
                );

                final total = _number(
                  data['total'] ??
                      data['totalAmount'] ??
                      amount + interest,
                );

                return Container(
                  margin:
                      const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor:
                                Color(0xFFE8F0FE),
                            child: Icon(
                              Icons
                                  .receipt_long_rounded,
                              color:
                                  Color(0xFF2563EB),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  name,
                                  style:
                                      const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight
                                            .w700,
                                  ),
                                ),

                                const SizedBox(
                                    height: 4),

                                Text(
                                  type,
                                  style:
                                      const TextStyle(
                                    fontSize: 13,
                                    color:
                                        Color(
                                      0xFF667085,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            '₹${amount.toStringAsFixed(2)}',
                            style:
                                const TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w700,
                              color:
                                  Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      const Divider(),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                        children: [
                          const Text(
                            'Interest',
                            style: TextStyle(
                              color:
                                  Color(0xFF667085),
                            ),
                          ),

                          Text(
                            '₹${interest.toStringAsFixed(2)}',
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),

                          Text(
                            '₹${total.toStringAsFixed(2)}',
                            style:
                                const TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  Color(0xFF17202A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

      // PLUS BUTTON
      floatingActionButton:
          FloatingActionButton(
        onPressed: _openAddTransaction,
        backgroundColor:
            const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
// ======================================================
// SETTINGS SCREEN
// ======================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.notifications_outlined,
                    color: Color(0xFF2563EB),
                  ),
                  title: const Text('Notifications'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF2563EB),
                  ),
                  title: Text('About SmartInterestX'),
                  subtitle: Text(
                    'Loan and interest management',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}