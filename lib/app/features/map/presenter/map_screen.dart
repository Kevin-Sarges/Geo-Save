import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geosave/app/common/colors/colors_app.dart';
import 'package:geosave/app/common/routes/app_routes.dart';
import 'package:geosave/app/features/map/presenter/controller/map_cubit.dart';
import 'package:geosave/app/features/map/presenter/controller/map_state.dart';
import 'package:geosave/app/features/save/presenter/save_screen.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _cubit = GetIt.I.get<MapCubit>();
  GoogleMapController? _mapController;
  MapSucesso? _lastSuccessfulMap;

  static const _mapStyle = '''
  [
    {"elementType":"geometry","stylers":[{"color":"#f4f5fa"}]},
    {"elementType":"labels.text.fill","stylers":[{"color":"#667085"}]},
    {"elementType":"labels.text.stroke","stylers":[{"color":"#f8f9fc"}]},
    {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
    {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#e3e6ef"}]},
    {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#d9efd4"}]},
    {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#79ad75"}]},
    {"featureType":"water","elementType":"geometry","stylers":[{"color":"#dbe9f5"}]},
    {"featureType":"poi.business","stylers":[{"visibility":"off"}]},
    {"featureType":"transit","stylers":[{"visibility":"off"}]}
  ]
  ''';

  @override
  void initState() {
    super.initState();
    _cubit.localizacaoUsuario();
  }

  void _updateLocation() {
    _cubit.localizacaoUsuario();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    controller.setMapStyle(_mapStyle);
  }

  void _showMarkerDetails({
    required String name,
    required double latitude,
    required double longitude,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _LocationDetailsSheet(
        name: name,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isCompact = size.width < 360;
    final panelHeight = isCompact
        ? (size.height * .74).clamp(360.0, 440.0).toDouble() + bottomInset
        : (size.height * .34).clamp(350.0, 430.0).toDouble() + bottomInset;
    final isDense = panelHeight < 390;

    return Scaffold(
      body: BlocConsumer<MapCubit, MapState>(
        bloc: _cubit,
        listener: (context, state) {
          if (state is MapSucesso) {
            _lastSuccessfulMap = state;
            _mapController?.animateCamera(
              CameraUpdate.newLatLng(LatLng(state.lat, state.lon)),
            );
          }
        },
        builder: (context, state) {
          final visibleState = state is MapCarregando && _lastSuccessfulMap != null
              ? _lastSuccessfulMap!
              : state;
          if (visibleState is MapCarregando || visibleState is MapIntial) {
            return const Center(
              child: CircularProgressIndicator(color: ColorsApp.green100),
            );
          }
          if (visibleState is MapErro) {
            return Center(child: Text(visibleState.erroMap.errorMessage));
          }
          if (visibleState is ListaLocaisError) {
            return Center(child: Text(visibleState.erroLocal.errorMessage));
          }
          if (visibleState is! MapSucesso) {
            return const SizedBox.shrink();
          }

          final mapState = visibleState;
          final locations = mapState.local;
          return Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                mapType: MapType.normal,
                initialCameraPosition: CameraPosition(
                  target: LatLng(mapState.lat, mapState.lon),
                  zoom: 16,
                ),
                markers: locations.map((location) {
                  return Marker(
                    markerId: MarkerId(location.id),
                    position: LatLng(location.lat, location.lon),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueAzure,
                    ),
                    infoWindow: InfoWindow(title: location.nomeLocal),
                    onTap: () => _showMarkerDetails(
                      name: location.nomeLocal,
                      latitude: location.lat,
                      longitude: location.lon,
                    ),
                  );
                }).toSet(),
                onMapCreated: _onMapCreated,
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 20,
                left: 24,
                child: _RoundMapButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 20,
                right: 24,
                child: _RoundMapButton(
                  icon: Icons.my_location_rounded,
                  onPressed: _updateLocation,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: panelHeight,
                child: _CoordinatesPanel(
                  compact: isCompact,
                  dense: isDense,
                  latitude: mapState.lat,
                  longitude: mapState.lon,
                  onSave: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SaveScreen(lat: mapState.lat, lon: mapState.lon),
                    ),
                  ),
                  onUpdate: _updateLocation,
                  onOpenList: () => Navigator.pushNamed(context, AppRoutes.list),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 8,
      shadowColor: const Color(0x220D1738),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 62,
          height: 62,
          child: Icon(icon, color: const Color(0xFF101936), size: 26),
        ),
      ),
    );
  }
}

class _CoordinatesPanel extends StatelessWidget {
  const _CoordinatesPanel({
    required this.compact,
    required this.dense,
    required this.latitude,
    required this.longitude,
    required this.onSave,
    required this.onUpdate,
    required this.onOpenList,
  });

  final bool compact;
  final bool dense;
  final double latitude;
  final double longitude;
  final VoidCallback onSave;
  final VoidCallback onUpdate;
  final VoidCallback onOpenList;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final smallControls = compact || dense;
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 18 : 24,
        14,
        compact ? 18 : 24,
        (compact ? 16 : 22) + bottomInset,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        boxShadow: [
          BoxShadow(color: Color(0x180D1738), blurRadius: 22, offset: Offset(0, -5)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 9,
            decoration: BoxDecoration(
              color: const Color(0xFFE1E3EA),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          SizedBox(height: compact ? 18 : (dense ? 18 : 30)),
          if (compact) ...[
            _CompactCoordinateValue(
              icon: Icons.location_on_rounded,
              label: 'Latitude',
              value: latitude.toString(),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 7),
              child: Divider(height: 1, color: Color(0xFFE2E5ED)),
            ),
            _CompactCoordinateValue(
              icon: Icons.navigation_rounded,
              label: 'Longitude',
              value: longitude.toString(),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: _CoordinateValue(
                    icon: Icons.location_on_rounded,
                    label: 'Latitude',
                    value: latitude.toString(),
                    dense: dense,
                  ),
                ),
                Container(width: 1, height: 74, color: const Color(0xFFE2E5ED)),
                Expanded(
                  child: _CoordinateValue(
                    icon: Icons.navigation_rounded,
                    label: 'Longitude',
                    value: longitude.toString(),
                    dense: dense,
                  ),
                ),
              ],
            ),
          SizedBox(height: compact ? 16 : (dense ? 14 : 26)),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  compact: smallControls,
                  label: 'Salvar',
                  icon: Icons.near_me_rounded,
                  outlined: true,
                  onPressed: onSave,
                ),
              ),
              SizedBox(width: smallControls ? 8 : 14),
              Expanded(
                child: _ActionButton(
                  compact: smallControls,
                  label: 'Atualizar',
                  icon: Icons.my_location_rounded,
                  onPressed: onUpdate,
                ),
              ),
            ],
          ),
          SizedBox(height: smallControls ? 14 : 22),
          Material(
            color: const Color(0xFFF2F3F8),
            borderRadius: BorderRadius.circular(26),
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: onOpenList,
              child: SizedBox(
                height: smallControls ? 58 : 76,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: smallControls ? 16 : 24),
                  child: Row(
                    children: [
                      const Icon(Icons.map_outlined, color: Color(0xFF526184), size: 30),
                      SizedBox(width: smallControls ? 14 : 24),
                      Expanded(
                        child: Text(
                          'Lista de Locais',
                          style: TextStyle(
                            fontSize: smallControls ? 16 : 19,
                            color: const Color(0xFF526184),
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF526184), size: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordinateValue extends StatelessWidget {
  const _CoordinateValue({
    required this.icon,
    required this.label,
    required this.value,
    this.dense = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dense ? 4 : 8),
      child: Row(
        children: [
          Container(
            width: dense ? 52 : 68,
            height: dense ? 52 : 68,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F6EE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF008B4C), size: dense ? 26 : 32),
          ),
          SizedBox(width: dense ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF101936),
                    fontSize: dense ? 16 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: const TextStyle(color: Color(0xFF101936), fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactCoordinateValue extends StatelessWidget {
  const _CompactCoordinateValue({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F6EE),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF008B4C), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF101936),
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF101936),
                    fontSize: 13,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.compact,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.outlined = false,
  });

  final bool compact;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF008B4C);

    return SizedBox(
      height: compact ? 54 : 66,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: color, size: compact ? 18 : 25),
              label: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 15 : 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color, width: 1.6),
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 16),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: Colors.white, size: compact ? 18 : 25),
              label: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 15 : 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                elevation: 5,
                shadowColor: const Color(0x33008B4C),
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 16),
              ),
            ),
    );
  }
}

class _LocationDetailsSheet extends StatelessWidget {
  const _LocationDetailsSheet({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          Text('Latitude: $latitude'),
          const SizedBox(height: 8),
          Text('Longitude: $longitude'),
        ],
      ),
    );
  }
}
