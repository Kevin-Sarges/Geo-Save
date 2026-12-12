import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geosave/app/common/colors/colors_app.dart';
import 'package:geosave/app/common/entity/local_entity.dart';
import 'package:geosave/app/common/routes/app_routes.dart';
import 'package:geosave/app/features/map/presenter/controller/map_cubit.dart';
import 'package:geosave/app/features/map/presenter/controller/map_state.dart';
import 'package:geosave/app/features/map/presenter/widgets/saved_location_marker_factory.dart';
import 'package:geosave/app/features/map/presenter/widgets/location_details_sheet.dart';
import 'package:geosave/app/features/map/presenter/widgets/map_coordinates_panel.dart';
import 'package:geosave/app/features/save/presenter/save_screen.dart';
import 'package:geosave/app/features/local/presenter/local_screen.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapCubit _mapCubit = GetIt.I.get<MapCubit>();
  final SavedLocationMarkerFactory _markerFactory =
      SavedLocationMarkerFactory();
  GoogleMapController? _mapController;
  MapSucesso? _lastSuccessfulMap;
  Map<String, BitmapDescriptor> _markerIcons = const {};
  int _markerIconGeneration = 0;

  static const String _mapStyle = '''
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
    _loadLocation();
  }

  void _loadLocation() {
    _mapCubit.localizacaoUsuario();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    controller.setMapStyle(_mapStyle);

    final mapState = _lastSuccessfulMap;
    if (mapState != null) {
      _focusSavedLocations(
        mapState.local,
        LatLng(mapState.lat, mapState.lon),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_mapCubit.close());
    super.dispose();
  }

  void _onMapStateChanged(BuildContext context, MapState state) {
    if (state is! MapSucesso) return;

    final shouldMoveCamera = _lastSuccessfulMap != null;
    _lastSuccessfulMap = state;
    _loadMarkerIcons(state.local);

    if (shouldMoveCamera) {
      _focusSavedLocations(state.local, LatLng(state.lat, state.lon));
    }
  }

  void _focusSavedLocations(
      List<LocalEntity> locations, LatLng currentPosition) {
    final controller = _mapController;
    if (controller == null) return;

    if (locations.isEmpty) {
      unawaited(
        controller
            .animateCamera(CameraUpdate.newLatLngZoom(currentPosition, 16)),
      );
      return;
    }

    if (locations.length == 1) {
      final location = locations.single;
      unawaited(
        controller.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(location.lat, location.lon), 16),
        ),
      );
      return;
    }

    var south = locations.first.lat;
    var north = south;
    var west = locations.first.lon;
    var east = west;

    for (final location in locations.skip(1)) {
      if (location.lat < south) south = location.lat;
      if (location.lat > north) north = location.lat;
      if (location.lon < west) west = location.lon;
      if (location.lon > east) east = location.lon;
    }

    if (south == north) {
      south -= 0.001;
      north += 0.001;
    }
    if (west == east) {
      west -= 0.001;
      east += 0.001;
    }

    unawaited(
      controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(south, west),
            northeast: LatLng(north, east),
          ),
          110,
        ),
      ),
    );
  }

  Future<void> _loadMarkerIcons(List<LocalEntity> locations) async {
    final generation = ++_markerIconGeneration;
    final markerEntries = await Future.wait(
      locations.map((location) async {
        try {
          return MapEntry(
            location.id,
            await _markerFactory.create(location.nomeLocal),
          );
        } catch (error) {
          debugPrint(
            'Falha ao carregar o marcador de "${location.nomeLocal}": $error',
          );
          return MapEntry(
            location.id,
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          );
        }
      }),
    );

    if (!mounted || generation != _markerIconGeneration) return;
    setState(() => _markerIcons = Map.fromEntries(markerEntries));
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isCompact = mediaQuery.size.width < 360;
    final panelHeight = _panelHeight(
      screenHeight: mediaQuery.size.height,
      bottomInset: mediaQuery.padding.bottom,
      isCompact: isCompact,
    );

    return Scaffold(
      body: BlocConsumer<MapCubit, MapState>(
        bloc: _mapCubit,
        listener: _onMapStateChanged,
        builder: (context, state) {
          final visibleState = _visibleState(state);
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

          return _MapContent(
            mapState: visibleState,
            markerIcons: _markerIcons,
            mapControllerCreated: _onMapCreated,
            panelHeight: panelHeight,
            isCompact: isCompact,
            onUpdateLocation: _loadLocation,
            onSaveLocation: () => _openSaveScreen(visibleState),
            onOpenLocations: () => Navigator.pushNamed(context, AppRoutes.list),
            onMarkerTap: _showMarkerDetails,
          );
        },
      ),
    );
  }

  MapState _visibleState(MapState state) {
    if (state is MapCarregando && _lastSuccessfulMap != null) {
      return _lastSuccessfulMap!;
    }
    return state;
  }

  double _panelHeight({
    required double screenHeight,
    required double bottomInset,
    required bool isCompact,
  }) {
    final panelSize = isCompact
        ? (screenHeight * 0.60).clamp(420.0, 550.0)
        : (screenHeight * 0.20).clamp(330.0, 410.0);
    return panelSize.toDouble() + bottomInset;
  }

  void _openSaveScreen(MapSucesso mapState) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SaveScreen(lat: mapState.lat, lon: mapState.lon),
      ),
    );
  }

  Future<void> _showMarkerDetails(LocalEntity local) async {
    final shouldOpenDetails = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => LocationDetailsSheet(
        local: local,
        onShowDetails: () => Navigator.of(modalContext).pop(true),
      ),
    );

    if (shouldOpenDetails != true || !mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LocalScreen(local: local),
      ),
    );
  }
}

class _MapContent extends StatelessWidget {
  const _MapContent({
    required this.mapState,
    required this.markerIcons,
    required this.mapControllerCreated,
    required this.panelHeight,
    required this.isCompact,
    required this.onUpdateLocation,
    required this.onSaveLocation,
    required this.onOpenLocations,
    required this.onMarkerTap,
  });

  final MapSucesso mapState;
  final Map<String, BitmapDescriptor> markerIcons;
  final ValueChanged<GoogleMapController> mapControllerCreated;
  final double panelHeight;
  final bool isCompact;
  final VoidCallback onUpdateLocation;
  final VoidCallback onSaveLocation;
  final VoidCallback onOpenLocations;
  final MarkerTapCallback onMarkerTap;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Stack(
      fit: StackFit.expand,
      children: [
        GoogleMap(
          padding: EdgeInsets.only(
            top: topInset + 16,
            bottom: panelHeight + 16,
          ),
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
          markers: mapState.local.map(_createMarker).toSet(),
          onMapCreated: mapControllerCreated,
        ),
        Positioned(
          top: topInset + 20,
          right: 24,
          child: _RoundMapButton(
            icon: Icons.my_location_rounded,
            onPressed: onUpdateLocation,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: panelHeight,
          child: MapCoordinatesPanel(
            compact: isCompact,
            latitude: mapState.lat,
            longitude: mapState.lon,
            onSave: onSaveLocation,
            onUpdate: onUpdateLocation,
            onOpenList: onOpenLocations,
          ),
        ),
      ],
    );
  }

  Marker _createMarker(LocalEntity location) {
    final customIcon = markerIcons[location.id];

    return Marker(
      markerId: MarkerId(location.id),
      position: LatLng(location.lat, location.lon),
      icon: customIcon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      anchor: customIcon == null
          ? const Offset(0.5, 1)
          : const Offset(0.141, 0.795),
      consumeTapEvents: true,
      infoWindow: InfoWindow(title: location.nomeLocal),
      onTap: () => onMarkerTap(location),
    );
  }
}

typedef MarkerTapCallback = void Function(LocalEntity local);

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
