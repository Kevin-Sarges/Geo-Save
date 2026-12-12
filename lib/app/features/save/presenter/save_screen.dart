import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geosave/app/common/model/local_model.dart';
import 'package:geosave/app/common/routes/app_routes.dart';
import 'package:geosave/app/common/strings/images_app.dart';
import 'package:geosave/app/features/save/presenter/controller/save_cubit.dart';
import 'package:geosave/app/features/save/presenter/controller/save_state.dart';
import 'package:geosave/app/features/save/presenter/widget/input_widget.dart';
import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';

class SaveScreen extends StatefulWidget {
  const SaveScreen({
    super.key,
    required this.lat,
    required this.lon,
  });

  final double lat;
  final double lon;

  @override
  State<SaveScreen> createState() => _SaveScreenState();
}

class _SaveScreenState extends State<SaveScreen> {
  final SaveCubit _saveCubit = GetIt.I.get<SaveCubit>();
  final TextEditingController _nameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    unawaited(_saveCubit.close());
    super.dispose();
  }

  void _saveLocation() {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    unawaited(_saveCubit.saveLocal(
      LocalModel(
        id: _uuid.v4(),
        lat: widget.lat,
        lon: widget.lon,
        nomeLocal: _nameController.text.trim(),
      ),
    ));
  }

  void _handleSaveState(BuildContext context, SaveState state) {
    if (state is SaveErro) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar o local 🤔')),
      );
      return;
    }

    if (state is SaveSucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local salvo com sucesso 🙂')),
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.list,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bannerHeight =
        (mediaQuery.size.width * 0.42).clamp(160.0, 260.0).toDouble();

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        body: BlocListener<SaveCubit, SaveState>(
        bloc: _saveCubit,
        listener: _handleSaveState,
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
                  padding: EdgeInsets.only(
                    top: bannerHeight + 8,
                    bottom: 120 + mediaQuery.padding.bottom,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Salvar Localização',
                          style: TextStyle(
                            color: Color(0xFF10252A),
                            fontSize: 30,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Informe o nome do local para salvar sua localização no app.',
                          style: TextStyle(
                            color: Color(0xFF7B8492),
                            fontSize: 18,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 26),
                        _LocationNameCard(
                          formKey: _formKey,
                          controller: _nameController,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: mediaQuery.padding.top + 16,
                left: 20,
                child: _BackButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).maybePop(),
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                bottom: mediaQuery.padding.bottom + 24,
                child: _SaveButton(
                  isSaving: _isSaving,
                  onPressed: _saveLocation,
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

class _LocationNameCard extends StatelessWidget {
  const _LocationNameCard({
    required this.formKey,
    required this.controller,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160D1738),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.location_on_rounded, color: Color(0xFF16A34A), size: 30),
                SizedBox(width: 10),
                Text(
                  'Nome do Local',
                  style: TextStyle(
                    color: Color(0xFF169B45),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InputWidget(
              controller: controller,
              hintText: 'Ex: Minha Casa',
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback? onPressed;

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
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.isSaving,
    required this.onPressed,
  });

  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2DB54A), Color(0xFF008C4D)],
        ),
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Color(0x30008C4D),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: isSaving ? null : onPressed,
        icon: isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_rounded, size: 27),
        label: Text(isSaving ? 'Salvando...' : 'Salvar'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
