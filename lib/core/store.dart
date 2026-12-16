import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Store extends ChangeNotifier {
  Store._();
  static final i = Store._();
  SharedPreferences? _p;
  Future<void> load() async => _p = await SharedPreferences.getInstance();

  String get name => _p?.getString('name') ?? 'Ученик Fluxor';
  String get goal => _p?.getString('goal') ?? '';
  int get questions => _p?.getInt('questions') ?? 0;
  int get tests => _p?.getInt('tests') ?? 0;
  int get correct => _p?.getInt('correct') ?? 0;
  int get total => _p?.getInt('total') ?? 0;
  bool get voice => _p?.getBool('voice') ?? true;
  double get rate => _p?.getDouble('rate') ?? 0.48;

  Future<void> set(String key, Object v) async {
    if (v is String) await _p?.setString(key, v);
    if (v is int) await _p?.setInt(key, v);
    if (v is bool) await _p?.setBool(key, v);
    if (v is double) await _p?.setDouble(key, v);
    notifyListeners();
  }
}
