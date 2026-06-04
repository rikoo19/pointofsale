import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/payment_method.dart';

class PaymentResult {
  final PaymentMethod method;
  final double? cashAmount;

  PaymentResult({required this.method, this.cashAmount});
}

class PaymentMethodDialog extends StatefulWidget {
  final double totalAmount;

  const PaymentMethodDialog({
    super.key,
    required this.totalAmount,
  });

  @override
  State<PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<PaymentMethodDialog> {
  PaymentMethod? _selectedMethod;
  double? _selectedCashAmount;
  final TextEditingController _manualAmountController = TextEditingController();
  bool _isManualAmount = false;

  @override
  void dispose() {
    _manualAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: screenHeight * 0.85, // 85% of screen height
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pilih Metode Pembayaran',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Total Amount
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    'Rp ${widget.totalAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Payment Methods
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            
            // Scrollable content area
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...PaymentMethod.values.expand((method) {
                      final isSelected = _selectedMethod == method;
                      final widgets = <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedMethod = method;
                                _selectedCashAmount = null;
                                _isManualAmount = false;
                                _manualAmountController.clear();
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                color: isSelected ? Colors.blue.shade50 : Colors.white,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getPaymentIcon(method),
                                    color: isSelected ? Colors.blue : Colors.grey.shade600,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      method.displayName,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                        color: isSelected ? Colors.blue : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.blue,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ];
                      
                      // If Cash is selected, show amount options immediately below it
                      if (method == PaymentMethod.cash && isSelected) {
                        widgets.addAll([
                          const SizedBox(height: 16),
                          const Text(
                            'Pilih Nominal Uang',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Predefined amount options
                          ..._getCashAmountOptions().map((amount) {
                            final isAmountSelected = _selectedCashAmount == amount && !_isManualAmount;
                            final currencyFormat = NumberFormat.currency(
                              locale: 'id_ID',
                              symbol: 'Rp ',
                              decimalDigits: 0,
                            );
                            final change = amount - widget.totalAmount;
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedCashAmount = amount;
                                    _isManualAmount = false;
                                    _manualAmountController.clear();
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isAmountSelected ? Colors.green : Colors.grey.shade300,
                                      width: isAmountSelected ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    color: isAmountSelected ? Colors.green.shade50 : Colors.white,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              currencyFormat.format(amount),
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: isAmountSelected ? FontWeight.w600 : FontWeight.normal,
                                                color: isAmountSelected ? Colors.green.shade700 : Colors.black87,
                                              ),
                                            ),
                                            if (change > 0)
                                              Text(
                                                'Kembalian: ${currencyFormat.format(change)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              )
                                            else
                                              Text(
                                                'Uang Pas',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.green.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isAmountSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                          // Manual input field
                          const SizedBox(height: 8),
                          TextField(
                            controller: _manualAmountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Masukkan Nominal Manual',
                              hintText: 'Contoh: 150000',
                              prefixIcon: const Icon(Icons.edit),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: _isManualAmount,
                              fillColor: _isManualAmount ? Colors.green.shade50 : Colors.white,
                            ),
                            onChanged: (value) {
                              final numericValue = double.tryParse(value.replaceAll('.', '').replaceAll(',', ''));
                              if (value.isNotEmpty && numericValue != null) {
                                setState(() {
                                  _selectedCashAmount = numericValue;
                                  _isManualAmount = true;
                                });
                              } else if (value.isEmpty) {
                                setState(() {
                                  _selectedCashAmount = null;
                                  _isManualAmount = false;
                                });
                              }
                            },
                            onTap: () {
                              setState(() {
                                _isManualAmount = true;
                              });
                            },
                          ),
                          if (_isManualAmount && _selectedCashAmount != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.green.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Kembalian: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(_selectedCashAmount! - widget.totalAmount)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ]);
                      }
                      
                      return widgets;
                    }).toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Confirm Button
            ElevatedButton(
              onPressed: _canConfirm()
                  ? () {
                      Navigator.pop(context, PaymentResult(
                        method: _selectedMethod!,
                        cashAmount: _selectedCashAmount,
                      ));
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: const Text(
                'Konfirmasi Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<double> _getCashAmountOptions() {
    final total = widget.totalAmount;
    final options = <double>[];
    
    // Option 1: Exact amount (uang pas)
    options.add(total);
    
    // Option 2 & 3: Round up to nearest 50k, 100k, 200k, etc.
    final roundedAmounts = [50000.0, 100000.0, 200000.0, 500000.0, 1000000.0];
    
    for (final amount in roundedAmounts) {
      if (amount > total && options.length < 3) {
        options.add(amount);
      }
      if (options.length >= 3) break;
    }
    
    // If total is very high and we don't have 3 options yet, add more
    if (options.length < 3) {
      final lastAmount = options.last;
      if (options.length == 2) {
        options.add(lastAmount + 500000);
      }
    }
    
    return options;
  }
  
  bool _canConfirm() {
    if (_selectedMethod == null) return false;
    
    // For cash payment, must select amount
    if (_selectedMethod == PaymentMethod.cash) {
      return _selectedCashAmount != null;
    }
    
    // For other methods, just need to select method
    return true;
  }

  IconData _getPaymentIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.payments;
      case PaymentMethod.qris:
        return Icons.qr_code_scanner;
      case PaymentMethod.shopeeFood:
        return Icons.shopping_bag;
      case PaymentMethod.goFood:
        return Icons.delivery_dining;
      case PaymentMethod.grabFood:
        return Icons.restaurant;
    }
  }
}
