import 'package:material_ui/material_ui.dart';
import 'package:geosave/app/common/entity/local_entity.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocalMapPreviewCard extends StatelessWidget {
  const LocalMapPreviewCard({
    super.key,
    required this.local,
    required this.onOpenFullMap,
  });

  final LocalEntity local;
  final VoidCallback onOpenFullMap;

  @override
  Widget build(BuildContext context) {
    final mapHeight = (MediaQuery.of(context).size.width * 0.68)
        .clamp(240.0, 310.0)
        .toDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140D1738),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.location_on_rounded,
                  color: Color(0xFF11994B), size: 34),
              SizedBox(width: 12),
              Text(
                'Visualização no Mapa',
                style: TextStyle(
                  color: Color(0xFF14243D),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: mapHeight,
              child: Stack(
                children: [
                  GoogleMap(
                    mapType: MapType.normal,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    compassEnabled: false,
                    mapToolbarEnabled: false,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(local.lat, local.lon),
                      zoom: 18,
                    ),
                    markers: {
                      Marker(
                        markerId: MarkerId(local.id),
                        position: LatLng(local.lat, local.lon),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueGreen,
                        ),
                        infoWindow: InfoWindow(title: local.nomeLocal),
                      ),
                    },
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: _ExpandMapButton(onPressed: onOpenFullMap),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandMapButton extends StatelessWidget {
  const _ExpandMapButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.fullscreen_rounded,
            size: 28,
            color: Color(0xFF075B38),
          ),
        ),
      ),
    );
  }
}
