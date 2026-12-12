import 'package:material_ui/material_ui.dart';
import 'package:geosave/app/common/strings/images_app.dart';

class EmptyLocationsState extends StatelessWidget {
  const EmptyLocationsState({
    super.key,
    this.searching = false,
  });

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final topSpacing = searching ? 48.0 : 100.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, topSpacing, 12, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: 0.72,
            child: Image.asset(
              ImagesApp.mapComPin,
              width: 230,
              height: 174,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            searching ? 'Nenhum local encontrado' : 'Nenhum local salvo ainda',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF14243D),
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            searching
                ? 'Tente buscar por outro nome.'
                : 'Salve seus locais favoritos para acessá-los rapidamente.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF56647E),
              fontSize: 17,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
