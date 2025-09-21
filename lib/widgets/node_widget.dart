import 'package:flutter/material.dart';
import '../models/node_model.dart';

class NodeWidget extends StatelessWidget {
  final NodeModel node;
  final bool isActive;
  final Animation<double>? animation;
  final VoidCallback? onTap;

  const NodeWidget({
    Key? key,
    required this.node,
    required this.isActive,
    this.animation,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation ?? const AlwaysStoppedAnimation(1.0),
      builder: (context, child) {
        double scale = animation?.value ?? 1.0;

        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.all(8),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Main node circle
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: isActive ? 70 : 60,
                    height: isActive ? 70 : 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: node.color,
                      border: isActive
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: node.color.withValues(alpha: isActive ? 0.4 : 0.2),
                          blurRadius: isActive ? 15 : 8,
                          spreadRadius: isActive ? 2 : 0,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        node.id.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isActive ? 20 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // Children count badge
                  if (node.children.isNotEmpty)
                    Positioned(
                      top: -5,
                      right: -5,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFF1F5F9),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          node.children.length.toString(),
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
