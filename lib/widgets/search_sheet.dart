import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/map_service.dart';

class SearchSheet extends StatefulWidget {
  final ValueChanged<AirportPlace> onPlaceSelected;
  final String? initialCategory;

  const SearchSheet({
    super.key,
    required this.onPlaceSelected,
    this.initialCategory,
  });

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<SearchSheet> {
  final TextEditingController _controller = TextEditingController();
  List<AirportPlace> _results = [];
  bool _loading = true;

  static const List<(String, String, IconData)> _quickFilters = [
    ('البوابات', 'gate', Icons.door_sliding_outlined),
    ('حمامات', 'restroom', Icons.wc),
    ('مصلى', 'prayer', Icons.mosque_outlined),
    ('أكل وكافيه', 'food', Icons.local_cafe_outlined),
    ('أسانسير', 'elevator', Icons.elevator_outlined),
    ('استعلامات', 'info', Icons.help_outline),
    ('السوق الحرة', 'shop', Icons.shopping_bag_outlined),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _controller.text = widget.initialCategory!;
    }
    _performSearch(_controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    setState(() => _loading = true);
    final places = await MapService.searchPlaces(query);
    if (mounted) {
      setState(() {
        _results = places;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Search Header Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _performSearch,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'دوّر على بوابة، حمام، مطعم...',
                  hintStyle: const TextStyle(color: Color(0xFF8A9AA3), fontSize: 15),
                  prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.muted),
                          onPressed: () {
                            _controller.clear();
                            _performSearch('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Quick Category Filters (Horizontal Scroll)
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _quickFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _quickFilters[index];
                  final isSelected = _controller.text == filter.$1 || _controller.text == filter.$2;
                  return ActionChip(
                    avatar: Icon(filter.$3, size: 16, color: isSelected ? Colors.white : AppColors.navy),
                    label: Text(
                      filter.$1,
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Colors.white : AppColors.navy,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      ),
                    ),
                    backgroundColor: isSelected ? AppColors.navy : Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onPressed: () {
                      _controller.text = filter.$1;
                      _performSearch(filter.$1);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.border),

            // Search Results List
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
                  : _results.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: _results.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final place = _results[index];
                            return _buildResultTile(context, place);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultTile(BuildContext context, AirportPlace place) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.onPlaceSelected(place);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(place.icon, color: AppColors.navy, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'مبنى ٢ · ${place.floorLabel} · ${place.typeLabel}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Text(
                    'خريطة',
                    style: TextStyle(
                      color: AppColors.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.teal, size: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 48, color: AppColors.muted),
          const SizedBox(height: 12),
          const Text(
            'مفيش نتائج للبحث دا',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy),
          ),
          const SizedBox(height: 4),
          const Text(
            'جرب تبحث عن (بوابة، حمام، مطعم، مصلى...)',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

void showSearchSheet(BuildContext context, {required ValueChanged<AirportPlace> onPlaceSelected, String? initialCategory}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SearchSheet(
      onPlaceSelected: onPlaceSelected,
      initialCategory: initialCategory,
    ),
  );
}
