import 'package:material_ui/material_ui.dart';

class LocalSearchField extends StatelessWidget {
  const LocalSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120D1738),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Buscar local...',
          hintStyle: const TextStyle(color: Color(0xFF8A93A3), fontSize: 17),
          prefixIcon: const Icon(Icons.search_rounded, size: 30, color: Color(0xFF7D8798)),
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
          prefixIconConstraints: const BoxConstraints(minWidth: 58),
        ),
      ),
    );
  }
}
