import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tictacinfini/app/core/bindings/initial_binding.dart';
import 'package:tictacinfini/app/core/playables/playables_service.dart';
import 'package:tictacinfini/app/core/theme/theme_controller.dart';
import 'package:tictacinfini/app/core/widgets/app_viewport.dart';
import 'package:tictacinfini/app/routes/app_pages.dart';

import 'package:sizer/sizer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  // Configure global audio context for concurrent playback (mobile).
  // On web / Playables this is a no-op / best-effort.
  try {
    AudioPlayer.global.setAudioContext(AudioContext(
      android: const AudioContextAndroid(
        isSpeakerphoneOn: true,
        stayAwake: true,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {
          AVAudioSessionOptions.mixWithOthers,
          AVAudioSessionOptions.duckOthers,
        },
      ),
    ));
  } catch (_) {}

  // Load YouTube cloud save (if any) before other controllers read storage.
  final playables = await Get.putAsync(() async => PlayablesService().init(), permanent: true);
  playables.signalFirstFrameReady();

  InitialBinding().dependencies();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Signal interactivity after the first frame of the home screen.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<PlayablesService>()) {
        PlayablesService.to.signalGameReady();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
          title: 'Tic Tac Infini',
          debugShowCheckedModeBanner: false,
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
          theme: themeController.currentThemeData,
          // Clamp layout to a phone canvas, then let Sizer size against that —
          // prevents .w/.h/.sp from exploding on wide desktop / Playables viewports.
          builder: (context, child) {
            return AppViewport(
              child: Sizer(
                builder: (context, orientation, deviceType) {
                  return child ?? const SizedBox.shrink();
                },
              ),
            );
          },
        ));
  }
}
