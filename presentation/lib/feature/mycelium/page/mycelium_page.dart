import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/design/design_src.dart';
import 'package:presentation/extension/build_context_extension.dart';
import 'package:presentation/feature/mycelium/bloc/mycelium_bloc.dart';
import 'package:presentation/feature/mycelium/model/mycelium_config.dart';
import 'package:presentation/generated/assets/assets.gen.dart';

class MyceliumPage extends StatefulWidget {
  final double locationTop;

  const MyceliumPage._({required this.locationTop});

  static Widget withBloc({required double locationTop}) => BlocProvider(
    create: (_) => MyceliumBloc()..add(const MyceliumStarted()),
    child: MyceliumPage._(locationTop: locationTop),
  );

  @override
  State<MyceliumPage> createState() => _MyceliumPageState();
}

class _MyceliumPageState extends State<MyceliumPage> {
  static const _timerSize = 50.0;
  static const _timerOverlap = 20.0;

  late final MyceliumBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyceliumBloc, MyceliumState>(
      bloc: _bloc,
      builder: (context, state) => Stack(
        fit: .expand,
        children: [
          for (final (spot, block) in state.patch.blocks.indexed)
            if (block != null)
              ..._block(
                context,
                spot,
                block,
              ),
        ],
      ),
    );
  }

  List<Widget> _block(
    BuildContext context,
    int spot,
    MyceliumBlock block,
  ) {
    final rect = MyceliumConfig.spots[spot].translate(
      0,
      widget.locationTop,
    );
    return [
      Positioned.fromRect(
        rect: rect,
        child: _image(
          context,
          block,
        ).image(fit: .contain),
      ),
      Positioned.fromRect(
        rect: Rect.fromLTWH(
          rect.right - _timerSize + _timerOverlap,
          rect.top - _timerOverlap,
          _timerSize,
          _timerSize,
        ),
        child: TimerContainer(
          progress: block.progress,
          isDone: block.isReady,
        ),
      ),
      Positioned.fromRect(
        rect: rect,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: .opaque,
            onTap: () => _bloc.add(MyceliumBlockTapped(spot)),
          ),
        ),
      ),
    ];
  }

  static AssetGenImage _image(
    BuildContext context,
    MyceliumBlock block,
  ) => block.isReady ? context.images.imgMiceliumBlock : context.images.imgMiceliy;
}
