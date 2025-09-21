import 'package:flutter/material.dart';
import '../models/node_model.dart';
import '../services/tree_service.dart';
import '../widgets/tree_builder.dart';

class GraphBuilderScreen extends StatefulWidget {
  const GraphBuilderScreen({Key? key}) : super(key: key);

  @override
  State<GraphBuilderScreen> createState() => _GraphBuilderScreenState();
}

class _GraphBuilderScreenState extends State<GraphBuilderScreen>
    with TickerProviderStateMixin {
  late NodeModel root;
  NodeModel? activeNode;
  int counter = 1;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final Map<int, AnimationController> _nodeAnimations = {};

  @override
  void initState() {
    super.initState();
    root = TreeService.instance.resetTree(1);
    activeNode = root;

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    for (var controller in _nodeAnimations.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void addChild() {
    if (activeNode == null) return;

    setState(() {
      counter++;
      TreeService.instance.addChild(activeNode!, counter);

      // Create animation for new node
      final animController = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );
      _nodeAnimations[counter] = animController;
      animController.forward();
    });
  }

  void deleteActiveNode() {
    if (activeNode == null || activeNode == root) return;

    setState(() {
      if (TreeService.instance.removeNode(root, activeNode!)) {
        _nodeAnimations[activeNode!.id]?.dispose();
        _nodeAnimations.remove(activeNode!.id);
        activeNode = root;
      }
    });
  }

  void resetGraph() {
    setState(() {
      // Dispose all node animations
      for (var controller in _nodeAnimations.values) {
        controller.dispose();
      }
      _nodeAnimations.clear();

      root = TreeService.instance.resetTree(1);
      activeNode = root;
      counter = 1;
    });
  }

  void onNodeTap(NodeModel node) {
    setState(() {
      activeNode = node;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_tree, color: Color(0xFF3B82F6)),
            SizedBox(width: 12),
            Text(
              "Graph Builder",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ],
        ),
        actions: [
          // Tree Depth Display
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF10B981),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.layers,
                  color: const Color(0xFF10B981),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  "Depth: ${root.calculateTreeDepth()}",
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Active Node Display
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: activeNode?.color.withValues(alpha: 0.1) ??
                  const Color(0xFF3B82F6).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: activeNode?.color ?? const Color(0xFF3B82F6),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.radio_button_checked,
                  color: activeNode?.color ?? const Color(0xFF3B82F6),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  "Active: ${activeNode?.id ?? '-'}",
                  style: TextStyle(
                    color: activeNode?.color ?? const Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: InteractiveViewer(
        boundaryMargin: const EdgeInsets.all(100),
        minScale: 0.3,
        maxScale: 2.0,
        constrained: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Container(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width,
              ),
              padding: const EdgeInsets.all(40),
              child: TreeBuilder(
                root: root,
                activeNode: activeNode,
                nodeAnimations: _nodeAnimations,
                pulseAnimation: _pulseAnimation,
                onNodeTap: onNodeTap,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Reset button
          FloatingActionButton(
            heroTag: "reset",
            onPressed: resetGraph,
            backgroundColor: const Color(0xFF64748B),
            foregroundColor: Colors.white,
            child: const Icon(Icons.refresh),
          ),
          const SizedBox(height: 12),

          // Add button
          FloatingActionButton.extended(
            heroTag: "add",
            onPressed: addChild,
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text(
              "Add Node",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),

          // Delete button
          FloatingActionButton.extended(
            heroTag: "delete",
            onPressed: activeNode == root ? null : deleteActiveNode,
            backgroundColor: activeNode == root
                ? const Color(0xFF94A3B8)
                : const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.remove_circle_outline),
            label: const Text(
              "Delete",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
