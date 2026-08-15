import 'package:flutter/material.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _personController =
      TextEditingController();

  final TextEditingController _amountController =
      TextEditingController();

  final TextEditingController _interestController =
      TextEditingController();

  final TextEditingController _notesController =
      TextEditingController();

  String _transactionType = 'Given';
  String _interestPeriod = 'Yearly';

  DateTime _startDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(
    const Duration(days: 30),
  );

  double _interestAmount = 0;
  double _totalAmount = 0;

  @override
  void dispose() {
    _personController.dispose();
    _amountController.dispose();
    _interestController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateInterest() {
    final double amount =
        double.tryParse(_amountController.text) ?? 0;

    final double rate =
        double.tryParse(_interestController.text) ?? 0;

    final int days =
        _dueDate.difference(_startDate).inDays;

    if (amount <= 0 || rate < 0 || days <= 0) {
      setState(() {
        _interestAmount = 0;
        _totalAmount = amount;
      });
      return;
    }

    double interest;

    if (_interestPeriod == 'Yearly') {
      final double timeInYears = days / 365;
      interest = amount * rate * timeInYears / 100;
    } else {
      final double timeInMonths = days / 30;
      interest = amount * rate * timeInMonths / 100;
    }

    setState(() {
      _interestAmount = interest;
      _totalAmount = amount + interest;
    });
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;

        if (_dueDate.isBefore(_startDate)) {
          _dueDate = _startDate.add(
            const Duration(days: 30),
          );
        }
      });

      _calculateInterest();
    }
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate.isBefore(_startDate)
          ? _startDate
          : _dueDate,
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });

      _calculateInterest();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _calculateInterest();

    final double amount =
        double.parse(_amountController.text);

    final double rate =
        double.tryParse(_interestController.text) ?? 0;

    final transaction = {
      'type': _transactionType,
      'personName': _personController.text.trim(),
      'person': _personController.text.trim(),
      'amount': amount,
      'interestRate': rate,
      'interestPeriod': _interestPeriod,
      'interest': _interestAmount,
      'interestAmount': _interestAmount,
      'total': _totalAmount,
      'calculatedInterest': _interestAmount,
      'startDate': _startDate.toIso8601String(),
      'dueDate': _dueDate.toIso8601String(),
      'notes': _notesController.text.trim(),
    };

    Navigator.pop(context, transaction);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text(
          'Add Transaction',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF17202A),
        elevation: 0,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Transaction Type',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17202A),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _typeButton(
                        title: 'Given',
                        icon:
                            Icons.arrow_upward_rounded,
                        selected:
                            _transactionType == 'Given',
                        onTap: () {
                          setState(() {
                            _transactionType = 'Given';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _typeButton(
                        title: 'Taken',
                        icon:
                            Icons.arrow_downward_rounded,
                        selected:
                            _transactionType == 'Taken',
                        onTap: () {
                          setState(() {
                            _transactionType = 'Taken';
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Borrower / Lender Name',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _personController,
                  textInputAction:
                      TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'Enter person name',
                    icon:
                        Icons.person_outline_rounded,
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter a person name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Amount',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 8),

                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) {
                    _calculateInterest();
                  },
                  decoration: _inputDecoration(
                    hint: 'Enter amount',
                    icon:
                        Icons.currency_rupee_rounded,
                  ),
                  validator: (value) {
                    final amount =
                        double.tryParse(value ?? '');

                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Interest Rate (%)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _interestController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) {
                    _calculateInterest();
                  },
                  decoration: _inputDecoration(
                    hint: 'Example: 10',
                    icon: Icons.percent_rounded,
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter interest rate';
                    }

                    final rate =
                        double.tryParse(value);

                    if (rate == null || rate < 0) {
                      return 'Please enter a valid rate';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Interest Period',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _periodButton(
                        title: 'Monthly',
                        selected:
                            _interestPeriod == 'Monthly',
                        onTap: () {
                          setState(() {
                            _interestPeriod = 'Monthly';
                          });
                          _calculateInterest();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _periodButton(
                        title: 'Yearly',
                        selected:
                            _interestPeriod == 'Yearly',
                        onTap: () {
                          setState(() {
                            _interestPeriod = 'Yearly';
                          });
                          _calculateInterest();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                const Text(
                  'Transaction Dates',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _dateCard(
                        title: 'Start Date',
                        date: _startDate,
                        onTap: _selectStartDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _dateCard(
                        title: 'Due Date',
                        date: _dueDate,
                        onTap: _selectDueDate,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.calculate_rounded,
                            color: Color(0xFF2563EB),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Interest Summary',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _summaryRow(
                        'Interest Amount',
                        '₹${_interestAmount.toStringAsFixed(2)}',
                      ),

                      const Divider(height: 24),

                      _summaryRow(
                        'Total Amount',
                        '₹${_totalAmount.toStringAsFixed(2)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Notes / Description',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: _inputDecoration(
                    hint: 'Add notes (optional)',
                    icon: Icons.notes_rounded,
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _saveTransaction,
                    icon: const Icon(
                      Icons.save_rounded,
                    ),
                    label: const Text(
                      'Save Transaction',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _typeButton({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFE8F0FE)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE4E7EC),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF667085),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF344054),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFE8F0FE)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE4E7EC),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF344054),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateCard({
    required String title,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE4E7EC),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF667085),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDate(date),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF667085),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE4E7EC),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE4E7EC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFF2563EB),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF667085),
            fontWeight:
                bold
                    ? FontWeight.w700
                    : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 15,
            fontWeight:
                bold
                    ? FontWeight.w800
                    : FontWeight.w700,
            color: const Color(0xFF17202A),
          ),
        ),
      ],
    );
  }
}