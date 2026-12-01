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
  static const _contentBottom = 120.0;
  static const _spacing = 24.0;
  static const _titleStroke = 10.0;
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
                left: 0,
                right: 0,
                bottom: _contentBottom,
                child: Column(
                  mainAxisSize: .min,
                  spacing: _spacing,
                  children: [
                    Stack(
                      children: [
                        if (isWon)
                          Text(
                            _title(result.outcome),
                            textAlign: .center,
                            style: typography.banner.copyWith(
                              foreground: Paint()
                                ..color = colors.base.black
                                ..style = .stroke
                                ..strokeWidth = _titleStroke,
                            ),
                          ),
                        Text(
                          _title(result.outcome),
                          textAlign: .center,
                          style: typography.banner.copyWith(color: isWon ? colors.base.white : colors.base.red),
                        ),
                      ],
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

  static String _title(LevelOutcome outcome) => switch (outcome) {
    .won => 'YOU WON!',
    .died => 'YOU DIED',
    .noTimeLeft => 'NO TIME LEFT',
  };
}
