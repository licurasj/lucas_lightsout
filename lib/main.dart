import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const LightsOutApp());
}

/* =======================
   STATE
======================= */

class LightsOutState {
  final int count;
  final List<bool> lights;

  LightsOutState(this.count, this.lights);
}

/* =======================
   CUBIT
======================= */

class LightsOutCubit extends Cubit<LightsOutState> {
  LightsOutCubit() : super(LightsOutState(9, _randomLights(9)));

  static List<bool> _randomLights(int n) {
    final rng = Random();
    return List.generate(n, (_) => rng.nextBool());
  }

  void toggle(int index) {
    final lights = List<bool>.from(state.lights);

    for (int i = index - 1; i <= index + 1; i++) {
      if (i >= 0 && i < lights.length) {
        lights[i] = !lights[i];
      }
    }

    emit(LightsOutState(state.count, lights));
  }

  void increase() {
    if (state.count >= 15) return;
    emit(LightsOutState(
      state.count + 1,
      _randomLights(state.count + 1),
    ));
  }

  void decrease() {
    if (state.count <= 3) return;
    emit(LightsOutState(
      state.count - 1,
      _randomLights(state.count - 1),
    ));
  }

  bool allOff() => state.lights.every((l) => !l);
}

/* =======================
   APP
======================= */

class LightsOutApp extends StatelessWidget {
  const LightsOutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LightsOutCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const LightsOutPage(),
      ),
    );
  }
}

/* =======================
   UI
======================= */

class LightsOutPage extends StatelessWidget {
  const LightsOutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2FA),
      body: SafeArea(
        child: BlocBuilder<LightsOutCubit, LightsOutState>(
          builder: (context, state) {
            final cubit = context.read<LightsOutCubit>();

            return LayoutBuilder(
              builder: (context, constraints) {
                // Light width (used only for padding proportion)
                final lightWidth =
                    constraints.maxWidth / state.count;
                final sidePadding = lightWidth * 0.5;

                return Column(
                  children: [
                    const SizedBox(height: 20),

                    const Text(
                      'Lights Out - Lucas',
                      style: TextStyle(fontSize: 28),
                    ),

                    const SizedBox(height: 30),

                    /* LIGHTS + BUTTONS */
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: sidePadding,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(state.count, (i) {
                          return Expanded(
                            child: Column(
                              children: [
                                /* LIGHT */
                                GestureDetector(
                                  onTap: () => cubit.toggle(i),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      margin:
                                          const EdgeInsets.symmetric(
                                              horizontal: 4),
                                      decoration: BoxDecoration(
                                        color: state.lights[i]
                                            ? Colors.yellow
                                            : const Color(0xFF7A5546),
                                        border: Border.all(
                                          color: Colors.black,
                                          width: 4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                /* BUTTON (80% WIDTH, SQUARE) */
                                FractionallySizedBox(
                                  widthFactor: 0.8,
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Material(
                                      color:
                                          const Color(0xFFE8DDF5),
                                      borderRadius:
                                          BorderRadius.circular(18),
                                      elevation: 6,
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(18),
                                        onTap: () =>
                                            cubit.toggle(i),
                                        highlightColor:
                                            Colors.deepPurple
                                                .withOpacity(0.2),
                                        splashColor:
                                            Colors.deepPurple
                                                .withOpacity(0.25),
                                        child:
                                            const SizedBox.expand(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),

                    const Spacer(),

                    /* CONTROLS */
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: cubit.decrease,
                        ),
                        Text(
                          '${state.count}',
                          style:
                              const TextStyle(fontSize: 22),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: cubit.increase,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (cubit.allOff())
                      const Text(
                        '🎉 All lights out!',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    const SizedBox(height: 40),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
