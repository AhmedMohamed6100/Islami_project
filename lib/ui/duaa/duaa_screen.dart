import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islami_app/data/local/app_database.dart';
import 'package:islami_app/theme/colors.dart';
import 'package:islami_app/theme/text_styles.dart';

/// صفحة الأدعية: بتقرأ من assets/data/duaa.json والمفضلة بتتحفظ في الـ DB.
class DuaaScreen extends StatefulWidget {
  static const String routeName = 'duaa';

  const DuaaScreen({super.key});

  @override
  State<DuaaScreen> createState() => _DuaaScreenState();
}

class _DuaaScreenState extends State<DuaaScreen> {
  static const String _favType = 'duaa';

  List<Map<String, dynamic>> duas = [];
  Set<String> favs = {};
  bool onlyFavs = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/duaa.json');
    final list = (jsonDecode(raw) as List)
        .map((e) => (e as Map).cast<String, dynamic>())
        .toList();
    final saved = await AppDatabase.instance.favorites(_favType);
    if (!mounted) return;
    setState(() {
      duas = list;
      favs = saved.toSet();
      loading = false;
    });
  }

  Future<void> _toggle(String id) async {
    final added = await AppDatabase.instance.toggleFavorite(_favType, id);
    if (!mounted) return;
    setState(() {
      if (added) {
        favs.add(id);
      } else {
        favs.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shown = onlyFavs
        ? duas.where((d) => favs.contains('${d['id']}')).toList()
        : duas;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        title: const Text("الأدعية"),
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.gold,
        actions: [
          IconButton(
            icon: Icon(
              onlyFavs ? Icons.favorite : Icons.favorite_border,
              color: AppColors.gold,
            ),
            onPressed: () => setState(() => onlyFavs = !onlyFavs),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
          : shown.isEmpty
              ? Center(
                  child: Text(
                    "لا يوجد أدعية في المفضلة",
                    style: TextStyles.labelLargeStyle(
                      color: AppColors.gold.withAlpha(128),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: shown.length,
                  itemBuilder: (context, index) {
                    final d = shown[index];
                    final id = '${d['id']}';
                    final isFav = favs.contains(id);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withAlpha(38),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppColors.gold, width: 1),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: AppColors.gold,
                                ),
                                onPressed: () => _toggle(id),
                              ),
                              Flexible(
                                child: Text(
                                  '${d['title']}',
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${d['text']}',
                            textAlign: TextAlign.center,
                            style: TextStyles.labelMediumStyle(
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
