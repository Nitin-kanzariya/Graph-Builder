import 'package:flutter/material.dart';  // Add this import
import '../models/node_model.dart';

class TreeService {
  static TreeService? _instance;
  static TreeService get instance => _instance ??= TreeService._();
  
  TreeService._();

  /// Add a child node to the specified parent
  NodeModel addChild(NodeModel parent, int newId) {
    final newNode = NodeModel(id: newId);
    parent.children.add(newNode);
    return newNode;
  }

  /// Remove a node from the tree
  bool removeNode(NodeModel root, NodeModel targetNode) {
    if (targetNode == root) return false; // Cannot remove root
    
    NodeModel? parent = root.findParent(targetNode);
    if (parent != null) {
      parent.children.remove(targetNode);
      return true;
    }
    return false;
  }

  /// Reset the tree to have only a root node
  NodeModel resetTree(int rootId) {
    return NodeModel(id: rootId, color: Color(0xFF3B82F6));  // Now works with Color
  }

  /// Get all nodes in the tree as a flat list
  List<NodeModel> getAllNodes(NodeModel root) {
    List<NodeModel> nodes = [root];
    for (var child in root.children) {
      nodes.addAll(getAllNodes(child));
    }
    return nodes;
  }

  /// Get the total number of nodes in the tree
  int getTotalNodeCount(NodeModel root) {
    return getAllNodes(root).length;
  }

  /// Check if a node is a leaf (has no children)
  bool isLeaf(NodeModel node) {
    return node.children.isEmpty;
  }

  /// Get all leaf nodes in the tree
  List<NodeModel> getLeafNodes(NodeModel root) {
    List<NodeModel> leafNodes = [];
    if (isLeaf(root)) {
      leafNodes.add(root);
    } else {
      for (var child in root.children) {
        leafNodes.addAll(getLeafNodes(child));
      }
    }
    return leafNodes;
  }
}
