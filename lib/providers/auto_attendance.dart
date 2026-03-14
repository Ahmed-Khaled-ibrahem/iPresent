import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _autoAttendanceKey = 'auto_attendance';

final autoAttendanceProvider = AsyncNotifierProvider<AutoAttendance, bool>(
  AutoAttendance.new,
);

class AutoAttendance extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoAttendanceKey) ?? false;
  }

  Future<void> setValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoAttendanceKey, value);
    state = AsyncData(value);
  }
  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    final value = !(prefs.getBool(_autoAttendanceKey) ?? false);
    await prefs.setBool(_autoAttendanceKey, value);
    state = AsyncData(value);
  }
}

// // Shows loading/error states automatically
// final rememberMe = ref.watch(rememberMeProvider);
//
// rememberMe.when(
// data: (value) => Checkbox(value: value, onChanged: ...),
// loading: () => const CircularProgressIndicator(),
// error: (e, _) => const SizedBox(),
// );

// ref.read(rememberMeProvider.notifier).setValue(true);
