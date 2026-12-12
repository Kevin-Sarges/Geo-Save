import 'package:material_ui/material_ui.dart';

class MapCoordinatesPanel extends StatelessWidget {
  const MapCoordinatesPanel({
    super.key,
    required this.compact,
    required this.latitude,
    required this.longitude,
    required this.onSave,
    required this.onUpdate,
    required this.onOpenList,
  });

  final bool compact;
  final double latitude;
  final double longitude;
  final VoidCallback onSave;
  final VoidCallback onUpdate;
  final VoidCallback onOpenList;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final dense = constraints.maxHeight < 390;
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
              BoxShadow(
                color: Color(0x180D1738),
                blurRadius: 22,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _PanelHandle(),
                SizedBox(height: compact ? 18 : (dense ? 18 : 30)),
                if (compact)
                  _CompactCoordinates(
                    latitude: latitude,
                    longitude: longitude,
                  )
                else
                  _WideCoordinates(
                    latitude: latitude,
                    longitude: longitude,
                    dense: dense,
                  ),
                SizedBox(height: compact ? 16 : (dense ? 14 : 26)),
                Row(
                  children: [
                    Expanded(
                      child: _PanelActionButton(
                        label: 'Salvar',
                        icon: Icons.near_me_rounded,
                        compact: smallControls,
                        outlined: true,
                        onPressed: onSave,
                      ),
                    ),
                    SizedBox(width: smallControls ? 8 : 14),
                    Expanded(
                      child: _PanelActionButton(
                        label: 'Atualizar',
                        icon: Icons.my_location_rounded,
                        compact: smallControls,
                        onPressed: onUpdate,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: smallControls ? 14 : 22),
                _LocationsListButton(
                  compact: smallControls,
                  onPressed: onOpenList,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PanelHandle extends StatelessWidget {
  const _PanelHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 9,
      decoration: BoxDecoration(
        color: const Color(0xFFE1E3EA),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _WideCoordinates extends StatelessWidget {
  const _WideCoordinates({
    required this.latitude,
    required this.longitude,
    required this.dense,
  });

  final double latitude;
  final double longitude;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CoordinateValue(
            icon: Icons.location_on_rounded,
            label: 'Latitude',
            value: latitude.toString(),
            dense: dense,
          ),
        ),
        Container(
          width: 1,
          height: dense ? 58 : 74,
          color: const Color(0xFFE2E5ED),
        ),
        Expanded(
          child: _CoordinateValue(
            icon: Icons.navigation_rounded,
            label: 'Longitude',
            value: longitude.toString(),
            dense: dense,
          ),
        ),
      ],
    );
  }
}

class _CompactCoordinates extends StatelessWidget {
  const _CompactCoordinates({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
      ],
    );
  }
}

class _CoordinateValue extends StatelessWidget {
  const _CoordinateValue({
    required this.icon,
    required this.label,
    required this.value,
    required this.dense,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final iconSize = dense ? 52.0 : 68.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dense ? 14 : 18),
      child: Row(
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F6EE),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: const Color(0xFF008B4C),
              size: dense ? 26 : 32,
            ),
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
                    style: const TextStyle(
                      color: Color(0xFF101936),
                      fontSize: 16,
                    ),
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
            child: Icon(
              icon,
              color: const Color(0xFF008B4C),
              size: 22,
            ),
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

class _PanelActionButton extends StatelessWidget {
  const _PanelActionButton({
    required this.label,
    required this.icon,
    required this.compact,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final IconData icon;
  final bool compact;
  final bool outlined;
  final VoidCallback onPressed;

  static const Color _green = Color(0xFF008B4C);

  @override
  Widget build(BuildContext context) {
    final buttonPadding = EdgeInsets.symmetric(horizontal: compact ? 6 : 16);
    final labelStyle = TextStyle(
      color: outlined ? _green : Colors.white,
      fontSize: compact ? 15 : 19,
      fontWeight: FontWeight.w700,
    );

    return outlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(compact ? 54 : 66),
              padding: buttonPadding,
              side: const BorderSide(color: _green, width: 1.6),
              shape: const StadiumBorder(),
            ),
            icon: Icon(icon, color: _green, size: compact ? 18 : 25),
            label: Text(label, style: labelStyle),
          )
        : ElevatedButton.icon(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: Size.fromHeight(compact ? 54 : 66),
              padding: buttonPadding,
              backgroundColor: _green,
              elevation: 5,
              shape: const StadiumBorder(),
            ),
            icon: Icon(icon, color: Colors.white, size: compact ? 18 : 25),
            label: Text(label, style: labelStyle),
          );
  }
}

class _LocationsListButton extends StatelessWidget {
  const _LocationsListButton({
    required this.compact,
    required this.onPressed,
  });

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F3F8),
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onPressed,
        child: SizedBox(
          height: compact ? 58 : 76,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 24),
            child: Row(
              children: [
                const Icon(Icons.map_outlined,
                    color: Color(0xFF526184), size: 30),
                SizedBox(width: compact ? 14 : 24),
                Expanded(
                  child: Text(
                    'Lista de Locais',
                    style: TextStyle(
                      fontSize: compact ? 16 : 19,
                      color: const Color(0xFF526184),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF526184),
                  size: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
