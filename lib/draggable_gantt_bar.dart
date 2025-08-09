import 'package:flutter/material.dart';

class DraggableGanttBar extends StatefulWidget {
  final double width;
  final double height;
  final Color color;
  final bool isMilestone;
  final void Function(double dx) onDrag;
  final String label;

  const DraggableGanttBar({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    required this.isMilestone,
    required this.onDrag,
    required this.label,
  });

  @override
  State<DraggableGanttBar> createState() => _DraggableGanttBarState();
}

class _DraggableGanttBarState extends State<DraggableGanttBar> {
  double _dragOffset = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _dragOffset += details.delta.dx;
        });
      },
      onHorizontalDragEnd: (details) {
        widget.onDrag(_dragOffset);
        setState(() {
          _dragOffset = 0;
        });
      },
      child: Transform.translate(
        offset: Offset(_dragOffset, 0),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(widget.isMilestone ? widget.height / 2 : 6),
            border: Border.all(color: Colors.black26),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
