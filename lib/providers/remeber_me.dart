import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kRememberMeKey = 'remember_me';

final rememberMeProvider = AsyncNotifierProvider<RememberMeNotifier, bool>(
  RememberMeNotifier.new,
);

class RememberMeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kRememberMeKey) ?? false;
  }

  Future<void> setValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRememberMeKey, value);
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
