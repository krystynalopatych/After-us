import 'package:domain/shelter/model/shelter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/design/design_src.dart';
import 'package:presentation/extension/build_context_extension.dart';
import 'package:presentation/feature/shelter/bloc/shelter_bloc.dart';
import 'package:presentation/feature/shelter/model/shelter_config.dart';
import 'package:presentation/generated/assets/assets.gen.dart';

class ShelterPage extends StatefulWidget {
  final double locationTop;

  const ShelterPage._({required this.locationTop});

  static Widget withBloc({required double locationTop}) => BlocProvider(
    create: (_) => ShelterBloc()..add(const ShelterStarted()),
    child: ShelterPage._(locationTop: locationTop),
  );

  @override
  State<ShelterPage> createState() => _ShelterPageState();
}

class _ShelterPageState extends State<ShelterPage> {
  static const _ghostOpacity = 0.4;
  static const _counterOffset = Offset(
    -90,
    -30,
  );

  late final ShelterBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShelterBloc, ShelterState>(
      bloc: _bloc,
      builder: (context, state) => Stack(
        fit: .expand,
        children: [
          for (final (site, shelter) in state.shelters.indexed)
            ..._site(
              context,
              site,
              shelter,
            ),
        ],
      ),
    );
  }

  List<Widget> _site(
    BuildContext context,
    int site,
    Shelter shelter,
  ) {
    final rect = ShelterConfig.sites[site].translate(
      0,
      widget.locationTop,
    );
    final images = context.images;
    return [
      if (shelter.isStarted) ...[
        _layer(
          rect,
          images.imgEcoShelter,
          isBuilt: shelter.hasWalls,
        ),
        if (shelter.hasWalls)
          _layer(
            rect,
            images.imgMiceliumRoof,
            isBuilt: shelter.hasRoof,
          ),
        if (shelter.hasRoof)
          _layer(
            rect,
            images.imgMoserLamp,
            isBuilt: shelter.isBuilt,
          ),
        if (!shelter.isBuilt)
          Positioned(
            left: rect.right + _counterOffset.dx,
            top: rect.top + _counterOffset.dy,
            child: LabelContainer(text: '${shelter.layerParts}/${shelter.layerPartsNeeded}'),
          ),
      ],
      Positioned.fromRect(
        rect: rect,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: .opaque,
            onTap: () => _bloc.add(ShelterSiteTapped(site)),
          ),
        ),
      ),
    ];
  }

  static Widget _layer(
    Rect rect,
    AssetGenImage image, {
    required bool isBuilt,
  }) => Positioned.fromRect(
    rect: rect,
    child: Opacity(
      opacity: isBuilt ? 1 : _ghostOpacity,
      child: image.image(fit: .contain),
    ),
  );
}
