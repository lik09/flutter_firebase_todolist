import 'package:flutter/material.dart';

class BuildRowDetileProfileWidget extends StatefulWidget {
  final String title;
  final String resultTitle;
  const BuildRowDetileProfileWidget({
    super.key,
    required this.title,
    required this.resultTitle,
  });

  @override
  State<BuildRowDetileProfileWidget> createState() =>
      _BuildRowDetileProfileWidgetState();
}

class _BuildRowDetileProfileWidgetState
    extends State<BuildRowDetileProfileWidget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "${widget.title}  : ",
          style: const TextStyle(color: Colors.black, fontSize: 20),
        ),
        Text(
          widget.resultTitle,
          style: const TextStyle(color: Colors.black, fontSize: 20),
        ),
      ],
    );
  }
}
