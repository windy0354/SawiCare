import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../data/disease_guides_data.dart';
import '../models/detection_result.dart';
import '../models/disease_guide.dart';
import '../widgets/disease_info_card_widget.dart';
import 'disease_detail_screen.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key, required this.results});

  final List<DetectionResult> results;

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }


  void _openDetail(DiseaseGuide guide) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiseaseDetailScreen(guide: guide),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Informasi Penyakit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Hama'),
                Tab(text: 'Penyakit'),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab Hama
                  ListView.builder(
                    itemCount: kDiseaseGuides.where((g) => g.badge == 'Hama').length,
                    itemBuilder: (_, index) {
                      final items = kDiseaseGuides.where((g) => g.badge == 'Hama').toList();
                      final item = items[index];
                      return _GuideCard(
                        item: item,
                        onTap: () => _openDetail(item),
                      );
                    },
                  ),
                  // Tab Penyakit
                  ListView.builder(
                    itemCount: kDiseaseGuides.where((g) => g.badge == 'Penyakit').length,
                    itemBuilder: (_, index) {
                      final items = kDiseaseGuides.where((g) => g.badge == 'Penyakit').toList();
                      final item = items[index];
                      return _GuideCard(
                        item: item,
                        onTap: () => _openDetail(item),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.item, required this.onTap});

  final DiseaseGuide item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeColor = item.badge == 'Hama'
        ? AppColors.primary
        : AppColors.warning;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: AppColors.primary, size: 34),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTextStyles.heading2.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(height: 1.28),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.badge,
                        style: AppTextStyles.body.copyWith(
                          color: badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
