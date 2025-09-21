import 'package:flutter/material.dart';
import 'dart:math' as math;

class NodeModel {
  int id;
  List<NodeModel> children;
  Color color;

  NodeModel({required this.id, List<NodeModel>? children, Color? color})
      : children = children ?? [],
        color = color ?? _generateRandomColor();

  static Color _generateRandomColor() {
    final colors = [
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFFF59E0B), // Amber
      const Color(0xFFEF4444), // Red
      const Color(0xFF10B981), // Emerald
      const Color(0xFFF97316), // Orange
      const Color(0xFF6366F1), // Indigo
      const Color(0xFFEC4899), // Pink
      const Color(0xFF14B8A6), // Teal
    ];
    return colors[math.Random().nextInt(colors.length)];
  }

  /// Calculate the maximum depth of the tree starting from this node
  int calculateTreeDepth({int currentDepth = 0}) {
    if (children.isEmpty) {
      return currentDepth;
    }
    
    int maxChildDepth = currentDepth;
    for (var child in children) {
      int childDepth = child.calculateTreeDepth(currentDepth: currentDepth + 1);
      if (childDepth > maxChildDepth) {
        maxChildDepth = childDepth;
      }
    }
    
    return maxChildDepth;
  }

  /// Find the parent of a target node in this tree
  NodeModel? findParent(NodeModel target) {
    for (var child in children) {
      if (child == target) return this;
      var result = child.findParent(target);
      if (result != null) return result;
    }
    return null;
  }

  /// Create a copy of this node with new properties
  NodeModel copyWith({
    int? id,
    List<NodeModel>? children,
    Color? color,
  }) {
    return NodeModel(
      id: id ?? this.id,
      children: children ?? this.children,
      color: color ?? this.color,
    );
  }
}
