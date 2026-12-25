import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../providers/users_provider.dart';

class UserSearchBar extends ConsumerStatefulWidget {
  const UserSearchBar({super.key});

  @override
  ConsumerState<UserSearchBar> createState() => _UserSearchBarState();
}

class _UserSearchBarState extends ConsumerState<UserSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchProvider);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF5F5F5), Color(0xFFFAFAFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search type selector
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: SearchType.values.map((type) {
                final selected = search.type == type;
                return Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(searchProvider.notifier).updateType(type),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        gradient: selected ? kPrimaryGradient : null,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: kPrimary.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          _typeLabel(type),
                          style: TextStyle(
                            color: selected ? Colors.white : kTextSecondary,
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 4),

          // Search input
          TextField(
            controller: _controller,
            onChanged: (v) =>
                ref.read(searchProvider.notifier).updateQuery(v),
            style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 15),
            decoration: InputDecoration(
              hintText: _hintFor(search.type),
              hintStyle:
                  const TextStyle(color: Color(0xFF999999), fontSize: 14),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: Color(0xFF999999), size: 22),
              suffixIcon: _controller.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _controller.clear();
                        ref.read(searchProvider.notifier).updateQuery('');
                      },
                      child: const Icon(Icons.close_rounded,
                          color: Color(0xFF999999), size: 20),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _typeLabel(SearchType t) {
    switch (t) {
      case SearchType.name:
        return 'By Name';
      case SearchType.email:
        return 'By Email';
      case SearchType.id:
        return 'By ID';
    }
  }

  String _hintFor(SearchType t) {
    switch (t) {
      case SearchType.name:
        return 'Search by first or last name...';
      case SearchType.email:
        return 'Search by email address...';
      case SearchType.id:
        return 'Search by user ID or university ID...';
    }
  }
}
