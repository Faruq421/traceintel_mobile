// lib/features/graph/graph_visualization_tab.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphview/graphview.dart';
import '../../core/models/entity.dart';
import '../../core/models/relation.dart';
import '../../core/providers/entities_provider.dart';
import '../../core/providers/relations_provider.dart';
import '../../core/theme/app_colors.dart';

class GraphVisualizationTab extends ConsumerStatefulWidget {
  final String investigationId;

  const GraphVisualizationTab({super.key, required this.investigationId});

  @override
  ConsumerState<GraphVisualizationTab> createState() =>
      _GraphVisualizationTabState();
}

class _GraphVisualizationTabState extends ConsumerState<GraphVisualizationTab> {
  final Graph graph = Graph()..isTree = false;
  final BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration();

  @override
  void initState() {
    super.initState();
    builder
      ..siblingSeparation = (100)
      ..levelSeparation = (150)
      ..subtreeSeparation = (150)
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;
  }

  @override
  Widget build(BuildContext context) {
    final entitiesAsync = ref.watch(entitiesProvider(widget.investigationId));
    final relationsAsync = ref.watch(relationsProvider(widget.investigationId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: entitiesAsync.when(
        data: (entities) => relationsAsync.when(
          data: (relations) {
            _updateGraph(entities, relations);
            return InteractiveViewer(
              constrained: false,
              boundaryMargin: const EdgeInsets.all(100),
              minScale: 0.01,
              maxScale: 5.6,
              child: GraphView(
                graph: graph,
                algorithm: BuchheimWalkerAlgorithm(
                  builder,
                  TreeEdgeRenderer(builder),
                ),
                paint: Paint()
                  ..color = Colors.green
                  ..strokeWidth = 1
                  ..style = PaintingStyle.stroke,
                builder: (Node node) {
                  var entityId = node.key!.value as String;
                  var entity = entities.firstWhere((e) => e.id == entityId);
                  return _buildNodeWidget(entity);
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error Relations: $err')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error Entities: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showAddRelationDialog(context, ref, entitiesAsync.value ?? []),
        child: const Icon(Icons.add_link),
      ),
    );
  }

  void _showAddRelationDialog(
    BuildContext context,
    WidgetRef ref,
    List<Entity> entities,
  ) {
    if (entities.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Butuh setidaknya 2 entitas untuk membuat relasi.'),
        ),
      );
      return;
    }

    String? fromId = entities.first.id;
    String? toId = entities.last.id;
    String type = 'knows';
    int strength = 50;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Relasi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: fromId,
                items: entities
                    .map(
                      (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
                    )
                    .toList(),
                onChanged: (val) => setDialogState(() => fromId = val),
                decoration: const InputDecoration(labelText: 'Dari Entitas'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: toId,
                items: entities
                    .map(
                      (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
                    )
                    .toList(),
                onChanged: (val) => setDialogState(() => toId = val),
                decoration: const InputDecoration(labelText: 'Ke Entitas'),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Tipe Relasi (misal: teman, pemilik, dll.)',
                ),
                onChanged: (val) => type = val,
              ),
              const SizedBox(height: 16),
              const Text('Kekuatan Hubungan'),
              Slider(
                value: strength.toDouble(),
                min: 0,
                max: 100,
                onChanged: (val) =>
                    setDialogState(() => strength = val.toInt()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (fromId != null && toId != null && fromId != toId) {
                  await ref
                      .read(relationsProvider(widget.investigationId).notifier)
                      .addRelation(
                        fromEntityId: fromId!,
                        toEntityId: toId!,
                        type: type,
                        strength: strength,
                      );
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('SIMPAN'),
            ),
          ],
        ),
      ),
    );
  }

  void _updateGraph(List<Entity> entities, List<Relation> relations) {
    graph.nodes.clear();
    graph.edges.clear();

    final nodeMap = <String, Node>{};

    for (var entity in entities) {
      var node = Node.Id(entity.id);
      nodeMap[entity.id] = node;
      graph.addNode(node);
    }

    for (var rel in relations) {
      if (nodeMap.containsKey(rel.fromEntityId) &&
          nodeMap.containsKey(rel.toEntityId)) {
        graph.addEdge(
          nodeMap[rel.fromEntityId]!,
          nodeMap[rel.toEntityId]!,
          paint: Paint()
            ..color = rel.edgeColor
            ..strokeWidth = rel.edgeWidth
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  Widget _buildNodeWidget(Entity entity) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: Entity.colorForType(entity.type), width: 2),
        boxShadow: [
          BoxShadow(
            color: Entity.colorForType(entity.type).withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIconForType(entity.type),
            color: Entity.colorForType(entity.type),
            size: 30,
          ),
          const SizedBox(height: 4),
          Text(
            entity.name,
            style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'person':
        return Icons.person;
      case 'phone_number':
        return Icons.phone;
      case 'email':
        return Icons.email;
      case 'ip_address':
        return Icons.lan;
      case 'website':
        return Icons.language;
      default:
        return Icons.help_outline;
    }
  }
}
