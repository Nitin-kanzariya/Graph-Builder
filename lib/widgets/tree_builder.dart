import 'package:flutter/material.dart';
import '../models/node_model.dart';
import '../widgets/node_widget.dart';
import '../widgets/hierarchy_painter.dart';

class TreeBuilder extends StatelessWidget {
  final NodeModel root;
  final NodeModel? activeNode;
  final Map<int, AnimationController> nodeAnimations;
  final Animation<double> pulseAnimation;
  final Function(NodeModel) onNodeTap;

  const TreeBuilder({
    Key? key,
    required this.root,
    required this.activeNode,
    required this.nodeAnimations,
    required this.pulseAnimation,
    required this.onNodeTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(child: buildTree(root));
  }

  /// Recursively builds the tree structure with a clear hierarchy.
  Widget buildTree(NodeModel node, {int depth = 0}) {
    // If a node has no children, just return its widget.
    if (node.children.isEmpty) {
      return _buildNodeWithAnimation(node);
    }

    // If a node has children, stack the parent above them and draw connectors.
    Widget treeWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildNodeWithAnimation(node),
        // Use CustomPaint to draw the connecting lines to the children below.
        CustomPaint(
          painter: HierarchyPainter(
            childCount: node.children.length,
            color: node.color.withValues(alpha: 0.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: node.children
                .map(
                  (child) => Padding(
                    // Add vertical padding to create space for the lines to be drawn.
                    // Horizontal padding separates the child nodes.
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
                    child: buildTree(child, depth: depth + 1),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );

    // Center the root node (depth 0) for better visual alignment
    if (depth == 0) {
      return Center(child: treeWidget);
    }
    
    return treeWidget;
  }

  Widget _buildNodeWithAnimation(NodeModel node) {
    bool isActive = node == activeNode;
    final nodeAnimation = nodeAnimations[node.id];

    return NodeWidget(
      node: node,
      isActive: isActive,
      animation: isActive
          ? pulseAnimation
          : (nodeAnimation != null
              ? Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: nodeAnimation,
                    curve: Curves.elasticOut,
                  ),
                )
              : null),
      onTap: () => onNodeTap(node),
    );
  }
}
