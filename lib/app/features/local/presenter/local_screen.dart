import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geosave/app/common/entity/local_entity.dart';
import 'package:geosave/app/common/routes/app_routes.dart';
import 'package:geosave/app/common/strings/images_app.dart';
import 'package:geosave/app/features/local/presenter/controller/local_cubit.dart';
import 'package:geosave/app/features/local/presenter/controller/local_state.dart';
import 'package:geosave/app/features/local/presenter/full_map_local_screen.dart';
import 'package:geosave/app/features/local/presenter/widgets/local_coordinate_card.dart';
import 'package:geosave/app/features/local/presenter/widgets/local_map_preview_card.dart';
import 'package:get_it/get_it.dart';

class LocalScreen extends StatefulWidget {
  const LocalScreen({super.key, required this.local});

  final LocalEntity local;

  @override
  State<LocalScreen> createState() => _LocalScreenState();
}

class _LocalScreenState extends State<LocalScreen> {
  final LocalCubit _localCubit = GetIt.I.get<LocalCubit>();
  final TextEditingController _nameController = TextEditingController();

  bool _isEditingName = false;
  bool _isSavingName = false;
  bool _isDeleting = false;

  @override
  void dispose() {
    _nameController.dispose();
    unawaited(_localCubit.close());
    super.dispose();
  }

  void _beginNameEdit() {
    setState(() {
      _nameController.text = widget.local.nomeLocal;
      _isEditingName = true;
    });
  }

  void _saveName() {
    final newName = _nameController.text.trim();
    if (_isSavingName) return;
    if (newName.isEmpty) {
      _showMessage('Informe um nome para o local.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSavingName = true);
    unawaited(_localCubit.update(widget.local.id, newName));
  }

  void _showDeleteConfirmation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir local'),
        content: Text('Deseja excluir "${widget.local.nomeLocal}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _deleteLocal();
            },
            child: const Text(
              'Excluir',
              style: TextStyle(color: Color(0xFFE92720)),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteLocal() {
    setState(() => _isDeleting = true);
    unawaited(_localCubit.delete(widget.local.id));
  }

  void _handleLocalState(BuildContext context, LocalState state) {
    if (state is LocalErro) {
      setState(() {
        _isDeleting = false;
        _isSavingName = false;
      });
      _showMessage('Não foi possível atualizar o local. Tente novamente.');
      return;
    }

    if (state is UpdateLocalNome) {
      setState(() {
        widget.local.nomeLocal = _nameController.text.trim();
        _isEditingName = false;
        _isSavingName = false;
      });
      _showMessage('Nome do local atualizado.');
      return;
    }

    if (state is LocalSucesso) {
      _showMessage('Local excluído com sucesso.');
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.map,
        (_) => false,
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openFullMap() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullMapLocalScreen(
          lat: widget.local.lat,
          lon: widget.local.lon,
        ),
      ),
    );
  }

  void _goBack() {
    if (_isEditingName) {
      setState(() => _isEditingName = false);
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bannerHeight =
        (mediaQuery.size.width * 0.42).clamp(160.0, 260.0).toDouble();
    final headerContentTop =
        (mediaQuery.size.width * 0.43).clamp(110.0, 140.0).toDouble();

    return PopScope(
      canPop: !_isSavingName && !_isDeleting,
      child: Scaffold(
        body: BlocListener<LocalCubit, LocalState>(
          bloc: _localCubit,
          listener: _handleLocalState,
          child: Container(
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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      22,
                      headerContentTop,
                      22,
                      42 + mediaQuery.padding.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LocalTitle(
                          localName: widget.local.nomeLocal,
                          controller: _nameController,
                          isEditing: _isEditingName,
                          isSaving: _isSavingName,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Detalhes da localização salva',
                          style: TextStyle(
                            color: Color(0xFF707A8B),
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 24),
                        LocalMapPreviewCard(
                          local: widget.local,
                          onOpenFullMap: _openFullMap,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: LocalCoordinateCard(
                                icon: Icons.location_on_rounded,
                                label: 'Latitude',
                                value: widget.local.lat.toString(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: LocalCoordinateCard(
                                icon: Icons.navigation_rounded,
                                label: 'Longitude',
                                value: widget.local.lon.toString(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 38),
                        _DeleteButton(
                          isDeleting: _isDeleting,
                          onPressed: _showDeleteConfirmation,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: mediaQuery.padding.top + 16,
                  left: 20,
                  child: _RoundActionButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    isEnabled: !_isSavingName && !_isDeleting,
                    onPressed: _goBack,
                  ),
                ),
                Positioned(
                  top: mediaQuery.padding.top + 16,
                  right: 20,
                  child: _RoundActionButton(
                    icon: _isEditingName
                        ? Icons.check_rounded
                        : Icons.edit_outlined,
                    isEnabled: !_isSavingName && !_isDeleting,
                    onPressed: _isEditingName ? _saveName : _beginNameEdit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LocalTitle extends StatelessWidget {
  const _LocalTitle({
    required this.localName,
    required this.controller,
    required this.isEditing,
    required this.isSaving,
  });

  final String localName;
  final TextEditingController controller;
  final bool isEditing;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    if (isEditing) {
      return TextField(
        controller: controller,
        autofocus: true,
        enabled: !isSaving,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => FocusScope.of(context).unfocus(),
        style: const TextStyle(
          color: Color(0xFF14243D),
          fontSize: 27,
          fontWeight: FontWeight.w800,
        ),
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 4),
          border: InputBorder.none,
          hintText: 'Nome do local',
        ),
      );
    }

    return Text(
      localName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xFF14243D),
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.icon,
    required this.onPressed,
    this.isEnabled = true,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xF2FFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: isEnabled ? onPressed : null,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: const Color(0xFF075B38), size: 25),
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({
    required this.isDeleting,
    required this.onPressed,
  });

  final bool isDeleting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF52520), Color(0xFFE51D18)],
          ),
          borderRadius: BorderRadius.circular(40),
          boxShadow: const [
            BoxShadow(
              color: Color(0x30E51D18),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: isDeleting ? null : onPressed,
          icon: isDeleting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.delete_outline_rounded, size: 27),
          label: Text(isDeleting ? 'Excluindo...' : 'Excluir local'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(64),
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            textStyle:
                const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
            shape: const StadiumBorder(),
          ),
        ),
      ),
    );
  }
}
