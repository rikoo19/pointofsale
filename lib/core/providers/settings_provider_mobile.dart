import 'package:flutter/foundation.dart';
import '../services/database_service.dart';

class SettingsProvider extends ChangeNotifier {
  double _taxRate = 0.1;
  bool _includeTaxInPrice = false;
  String _taxLabel = 'Pajak & Service';
  String _businessName = 'POS Mobile App';
  String _businessAddress = '';
  String _businessPhone = '';
  bool _isLoading = false;
  String? _errorMessage;

  double get taxRate => _taxRate;
  double get taxPercentage => _taxRate * 100;
  bool get includeTaxInPrice => _includeTaxInPrice;
  String get taxLabel => _taxLabel;
  String get businessName => _businessName;
  String get businessAddress => _businessAddress;
  String get businessPhone => _businessPhone;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadSettings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final db = await DatabaseService.instance.database;
      final result = await db.query('settings', limit: 1);
      if (result.isNotEmpty) {
        final s = result.first;
        _taxRate = (s['tax_rate'] as num?)?.toDouble() ?? 0.1;
        _includeTaxInPrice = (s['include_tax_in_price'] as int?) == 1;
        _taxLabel = s['tax_label'] as String? ?? 'Pajak & Service';
        _businessName = s['business_name'] as String? ?? 'POS Mobile App';
        _businessAddress = s['business_address'] as String? ?? '';
        _businessPhone = s['business_phone'] as String? ?? '';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTaxRate(double rate) async {
    try {
      _taxRate = rate;
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTaxLabel(String label) async {
    try {
      _taxLabel = label;
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateIncludeTaxInPrice(bool include) async {
    try {
      _includeTaxInPrice = include;
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateBusinessInfo({String? name, String? address, String? phone}) async {
    try {
      if (name != null) _businessName = name;
      if (address != null) _businessAddress = address;
      if (phone != null) _businessPhone = phone;
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> _saveSettings() async {
    final settings = {
      'tax_rate': _taxRate,
      'include_tax_in_price': _includeTaxInPrice ? 1 : 0,
      'tax_label': _taxLabel,
      'business_name': _businessName,
      'business_address': _businessAddress,
      'business_phone': _businessPhone,
      'updated_at': DateTime.now().toIso8601String(),
    };
    final db = await DatabaseService.instance.database;
    await db.delete('settings');
    await db.insert('settings', settings);
  }
}
