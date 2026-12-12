import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geosave/app/common/entity/local_entity.dart';
import 'package:geosave/app/common/routes/app_routes.dart';
import 'package:geosave/app/common/strings/images_app.dart';
import 'package:geosave/app/features/list_local/presenter/controller/list_local_cubit.dart';
import 'package:geosave/app/features/list_local/presenter/controller/list_local_state.dart';
import 'package:geosave/app/features/list_local/presenter/widgets/empty_locations_state.dart';
import 'package:geosave/app/features/list_local/presenter/widgets/local_container.dart';
import 'package:geosave/app/features/list_local/presenter/widgets/local_search_field.dart';
import 'package:get_it/get_it.dart';

class ListLocalScreen extends StatefulWidget {
  const ListLocalScreen({super.key});

  @override
  State<ListLocalScreen> createState() => _ListLocalScreenState();
}

class _ListLocalScreenState extends State<ListLocalScreen> {
  final ListLocalCubit _listLocalCubit = GetIt.I.get<ListLocalCubit>();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    unawaited(_listLocalCubit.getLocais());
  }

  @override
  void dispose() {
    _searchController.dispose();
    unawaited(_listLocalCubit.close());
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value.trim().toLowerCase());
  }

  void _openMap() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.map,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bannerHeight =
        (mediaQuery.size.width * 0.42).clamp(160.0, 260.0).toDouble();
    final headerContentTop =
        (mediaQuery.size.width * 0.43).clamp(110.0, 140.0).toDouble();

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF5F7FB)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: bannerHeight,
              child: Image.asset(
                ImagesApp.banner,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            Positioned.fill(
              child: RefreshIndicator(
                color: const Color(0xFF11994B),
                onRefresh: _listLocalCubit.getLocais,
                child: BlocBuilder<ListLocalCubit, ListLocalState>(
                  bloc: _listLocalCubit,
                  builder: (context, state) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        22,
                        headerContentTop,
                        22,
                        28 + mediaQuery.padding.bottom,
                      ),
                      children: [
                        Text(
                          'Localizações Salvas',
                          style: TextStyle(
                            color: const Color(0xFF14243D),
                            fontSize: mediaQuery.size.width < 360 ? 26 : 30,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Acesse rapidamente seus locais salvos no app.',
                          style: TextStyle(
                            color: Color(0xFF56647E),
                            fontSize: 17,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 24),
                        LocalSearchField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                        ),
                        const SizedBox(height: 18),
                        ..._buildLocationContent(state),
                      ],
                    );
                  },
                ),
              ),
            ),
            Positioned(
              top: mediaQuery.padding.top + 16,
              left: 20,
              child: _BackButton(onPressed: _openMap),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildLocationContent(ListLocalState state) {
    if (state is ListLocalCarregando || state is ListLocalInitial) {
      return const [
        SizedBox(
          height: 220,
          child: Center(
            child: CircularProgressIndicator(color: Color(0xFF11994B)),
          ),
        ),
      ];
    }

    if (state is ListLocalErro) {
      return [
        SizedBox(
          height: 220,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.erro.errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF56647E)),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => unawaited(_listLocalCubit.getLocais()),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    if (state is ListLocalSucesso) {
      final locations = _filterLocations(state.locais);
      if (locations.isEmpty) {
        return [
          EmptyLocationsState(searching: state.locais.isNotEmpty),
        ];
      }

      return locations.map((local) => LocalContainer(local: local)).toList();
    }

    return const <Widget>[];
  }

  List<LocalEntity> _filterLocations(List<LocalEntity> locations) {
    if (_searchQuery.isEmpty) return locations;

    return locations
        .where((local) => local.nomeLocal.toLowerCase().contains(_searchQuery))
        .toList();
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xF2FFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF087B3B),
            size: 26,
          ),
        ),
      ),
    );
  }
}
