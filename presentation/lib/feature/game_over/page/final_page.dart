import 'package:domain/day/model/level_outcome.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/design/design_src.dart';
import 'package:presentation/extension/build_context_extension.dart';
import 'package:presentation/feature/game_over/bloc/game_over_bloc.dart';
import 'package:presentation/flow/app_flow_router/app_route.dart';
import 'package:presentation/generated/assets/assets.gen.dart';

class FinalPage extends StatefulWidget {
  final VoidCallback onRetry;

  const FinalPage._({required this.onRetry});

  static Widget withBloc({
    required GameLevel level,
    required VoidCallback onRetry,
  }) => BlocProvider(
    create: (_) => GameOverBloc(level: level)..add(const GameOverStarted()),
    child: FinalPage._(onRetry: onRetry),
  );

  @override
  State<FinalPage> createState() => _FinalPageState();
}

class _FinalPageState extends State<FinalPage> {
  static const _contentRight = 120.0;
  static const _contentBottom = 120.0;
  static const _spacing = 24.0;
  static const _actionSize = Size(
    320,
    192,
  );

  late final GameOverBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read();
  }

  @override
  Widget build(BuildContext context) {
    final (colors, typography) = context.colorsTypography;

    return BlocConsumer<GameOverBloc, GameOverState>(
      bloc: _bloc,
      listenWhen: (previous, current) => !previous.isCompleted && current.isCompleted,
      listener: (context, state) => AppRoute.start.go(context),
      builder: (context, state) {
        final result = state.result;
        if (result == null) {
          return const SizedBox.shrink();
        }
        final isWon = result.outcome == .won;

        return GestureDetector(
          behavior: .opaque,
          child: Stack(
            fit: .expand,
            children: [
              ColoredBox(color: colors.base.black),
              _image(
                context,
                isWon: isWon,
              ).image(fit: .cover),
              Positioned(
                right: _contentRight,
                bottom: _contentBottom,
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .end,
                  spacing: _spacing,
                  children: [
                    if (_reason(result.outcome) case final reason?)
                      Text(
                        reason,
                        textAlign: .end,
                        style: typography.banner.copyWith(color: colors.base.red),
                      ),
                    Row(
                      mainAxisSize: .min,
                      spacing: _spacing,
                      children: [
                        if (isWon)
                          _action(
                            'MENU',
                            () => _bloc.add(const GameOverContinueTapped()),
                          )
                        else ...[
                          _action(
                            'RETRY',
                            widget.onRetry,
                          ),
                          _action(
                            'MENU',
                            () => AppRoute.start.go(context),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _action(
    String text,
    VoidCallback onTap,
  ) => SizedBox.fromSize(
    size: _actionSize,
    child: AnswerButtonContainer(
      text: text,
      onTap: onTap,
    ),
  );

  static AssetGenImage _image(
    BuildContext context, {
    required bool isWon,
  }) => isWon ? context.images.imgWinFinalScreen : context.images.imgFailFinalScreen;

  static String? _reason(LevelOutcome outcome) => switch (outcome) {
    .won => null,
    .died => 'YOU DIED',
    .noTimeLeft => 'NO TIME LEFT',
  };
}
