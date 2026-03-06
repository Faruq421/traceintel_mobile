// lib/features/investigations/investigation_workspace_page.dart

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../entities/entity_list_tab.dart';
import '../graph/graph_visualization_tab.dart';

class InvestigationWorkspacePage extends StatefulWidget {
  final String investigationId;
  final String? title;

  const InvestigationWorkspacePage({
    super.key,
    required this.investigationId,
    this.title,
  });

  @override
  State<InvestigationWorkspacePage> createState() =>
      _InvestigationWorkspacePageState();
}

class _InvestigationWorkspacePageState extends State<InvestigationWorkspacePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title ?? 'Workspace',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(
              'Ruang Investigasi',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.hub_rounded, size: 18), text: 'Graph'),
            Tab(
              icon: Icon(Icons.people_alt_rounded, size: 18),
              text: 'Entitas',
            ),
            Tab(icon: Icon(Icons.folder_copy_rounded, size: 18), text: 'Bukti'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          GraphVisualizationTab(investigationId: widget.investigationId),
          EntityListTab(investigationId: widget.investigationId),
          _buildEvidencePlaceholder(),
        ],
      ),
    );
  }

  Widget _buildEvidencePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(color: AppColors.primary.withAlpha(60)),
            ),
            child: const Icon(
              Icons.folder_copy_outlined,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bukti (Segera Hadir)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Fasa berikutnya',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
