// lib/features/entities/entity_list_tab.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/entity.dart';
import '../../core/providers/entities_provider.dart';
import '../../core/theme/app_colors.dart';

class EntityListTab extends ConsumerWidget {
  final String investigationId;
  const EntityListTab({super.key, required this.investigationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitiesAsync = ref.watch(entitiesProvider(investigationId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: entitiesAsync.when(
        data: (entities) => entities.isEmpty
            ? _buildEmpty()
            : RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(entitiesProvider(investigationId)),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: entities.length,
                  itemBuilder: (ctx, i) =>
                      _buildEntityCard(ctx, ref, entities[i]),
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _buildError(ref, e.toString()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEntitySheet(context, ref),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
    );
  }

  Widget _buildEmpty() {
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
              Icons.people_outline_rounded,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada entitas',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambah orang, nomor, IP, atau website',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildError(WidgetRef ref, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 12),
          const Text(
            'Gagal memuat entitas',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => ref.invalidate(entitiesProvider(investigationId)),
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEntityCard(BuildContext context, WidgetRef ref, Entity entity) {
    final color = Entity.colorForType(entity.type);
    final IconData icon = _iconForType(entity.type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          title: Text(
            entity.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            entity.type.replaceAll('_', ' ').toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          trailing: entity.riskLevel != null
              ? _buildRiskBadge(entity.riskLevel!)
              : IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => ref
                      .read(entitiesProvider(investigationId).notifier)
                      .removeEntity(entity.id),
                ),
          onLongPress: () => ref
              .read(entitiesProvider(investigationId).notifier)
              .removeEntity(entity.id),
        ),
      ),
    );
  }

  Widget _buildRiskBadge(String risk) {
    final Map<String, Color> riskColors = {
      'critical': AppColors.error,
      'high': const Color(0xFFFF6B35),
      'medium': const Color(0xFFFFB800),
      'low': Colors.green,
    };
    final color = riskColors[risk.toLowerCase()] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        risk.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  void _showAddEntitySheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    String selectedType = 'person';
    String selectedRisk = 'low';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1D2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            left: 24,
            right: 24,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withAlpha(80),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tambah Entitas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  hintText: 'Nama, nomor, IP, atau URL...',
                  prefixIcon: Icon(
                    _iconForType(selectedType),
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipe Entitas',
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'person', child: Text('Person')),
                  DropdownMenuItem(
                    value: 'phone_number',
                    child: Text('Phone Number'),
                  ),
                  DropdownMenuItem(value: 'email', child: Text('Email')),
                  DropdownMenuItem(
                    value: 'ip_address',
                    child: Text('IP Address'),
                  ),
                  DropdownMenuItem(value: 'website', child: Text('Website')),
                  DropdownMenuItem(
                    value: 'organization',
                    child: Text('Organization'),
                  ),
                ],
                onChanged: (v) => setS(() => selectedType = v ?? 'person'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedRisk,
                decoration: const InputDecoration(
                  labelText: 'Level Risiko',
                  prefixIcon: Icon(
                    Icons.shield_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'low', child: Text('Low')),
                  DropdownMenuItem(value: 'medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'high', child: Text('High')),
                  DropdownMenuItem(value: 'critical', child: Text('Critical')),
                ],
                onChanged: (v) => setS(() => selectedRisk = v ?? 'low'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.isNotEmpty) {
                    await ref
                        .read(entitiesProvider(investigationId).notifier)
                        .addEntity(
                          name: nameCtrl.text.trim(),
                          type: selectedType,
                          riskLevel: selectedRisk,
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                child: const Text('TAMBAH ENTITAS'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'person':
        return Icons.person_rounded;
      case 'phone_number':
        return Icons.phone_rounded;
      case 'email':
        return Icons.email_rounded;
      case 'ip_address':
        return Icons.lan_rounded;
      case 'website':
        return Icons.language_rounded;
      case 'organization':
        return Icons.business_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}
