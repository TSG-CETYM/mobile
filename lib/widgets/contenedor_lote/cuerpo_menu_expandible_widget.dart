import 'package:flutter/material.dart';
class CuerpoMenuExpandibleWidget extends StatelessWidget {
  const CuerpoMenuExpandibleWidget({
    super.key,
    required this.lstItems,
  });
  final List<Widget> lstItems;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Column(
        children: [
          const SizedBox(height: 5),
          ...lstItems,
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
