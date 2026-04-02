import 'package:flutter/material.dart';

enum VanishingType { opacity, blur, scale, desaturate }

class TileTheme {
  final Color backgroundColor;
  final Color textColorX;
  final Color textColorO;
  final BorderRadius borderRadius;
  final List<BoxShadow>? boxShadow;
  final Border? border;
  
  // New properties for Phase 9
  final Color boardColor;
  final Color gridColor;
  final dynamic pieceXIcon;
  final dynamic pieceOIcon;
  final String? backgroundImage;
  final String? homeBackgroundImage;
  final VanishingType vanishingType;
  final String soundPath;
  final Color accentColor;
  final int price;
  final String? fontFamily;
  final String? buttonImageAsset;
  final String? coinImageAsset;
  final String? coinIconAsset;
  final String? leaderboardIconAsset;
  final String? shopIconAsset;
  final String? winnerCardImage;
  final String? confettiSpriteSheet;
  final String? rewardIconAsset;

  TileTheme({
    required this.backgroundColor,
    required this.textColorX,
    required this.textColorO,
    required this.borderRadius,
    this.boxShadow,
    this.border,
    required this.boardColor,
    required this.gridColor,
    required this.pieceXIcon,
    required this.pieceOIcon,
    this.backgroundImage,
    this.homeBackgroundImage,
    required this.vanishingType,
    required this.soundPath,
    required this.accentColor,
    this.price = 0,
    this.fontFamily,
    this.buttonImageAsset,
    this.coinImageAsset,
    this.coinIconAsset,
    this.leaderboardIconAsset,
    this.shopIconAsset,
    this.winnerCardImage,
    this.confettiSpriteSheet,
    this.rewardIconAsset,
  });

  factory TileTheme.wood() => TileTheme(
        backgroundColor: Color(0xFFf4dfc8),
        textColorX: const Color(0xFF5D2906),
        textColorO: const Color(0xFFf4dfc8),
        borderRadius: BorderRadius.circular(20),
        border: null,
        boardColor: Colors.transparent,
        gridColor: Colors.transparent,
        pieceXIcon: 'assets/images/img_wood_X.png',
        pieceOIcon: 'assets/images/img_wood_O.png',
        backgroundImage: 'assets/images/img_wood_background.jpg',
        homeBackgroundImage: 'assets/images/img_wood_home_background.jpg',
        vanishingType: VanishingType.opacity,
        soundPath: 'assets/sounds/wood_click.mp3',
        accentColor: const Color(0xFF5D2906),
        price: 0,
        fontFamily: 'WoodFont',
        buttonImageAsset: 'assets/images/img_button_style.png',
        coinImageAsset: 'assets/images/img_wood_coin_background.png',
        coinIconAsset: 'assets/images/img_wooden_coin.png',
        leaderboardIconAsset: 'assets/images/img_leaderboard_wood_icon.png',
        shopIconAsset: 'assets/images/img_shop_wood_icon.png',
        confettiSpriteSheet: 'assets/images/sketch_confetti_sprites.png',
        rewardIconAsset: 'assets/images/wood_reward.png',
      );

  factory TileTheme.neon() => TileTheme(
        backgroundColor: Colors.black,
        textColorX: Colors.cyanAccent,
        textColorO: const Color(0xFFFF00FF),
        borderRadius: BorderRadius.circular(20),
        border: null,
        boxShadow: null,
        boardColor: Colors.transparent,
        gridColor: Colors.cyanAccent.withOpacity(0.1),
        pieceXIcon: 'assets/images/img_neon_X.png',
        pieceOIcon: 'assets/images/img_neon_O.png',
        backgroundImage: 'assets/images/img_neon_background.png',
        vanishingType: VanishingType.scale,
        soundPath: 'assets/sounds/neon_sound.mp3',
        accentColor: Colors.cyanAccent,
        price: 0,
        fontFamily: 'NeonFont',
        homeBackgroundImage: 'assets/images/img_neon_home_background.png',
        coinImageAsset: 'assets/images/img_neon_coin_background.png',
        buttonImageAsset: 'assets/images/img_neon_buttonstyle.png',
        coinIconAsset: 'assets/images/img_neon_coin.png',
        winnerCardImage: 'assets/images/img_neon_winner_card.png',
        confettiSpriteSheet: 'assets/images/neon_confetti_sprites.png',
        rewardIconAsset: 'assets/images/neon_reward.png',
      );

  factory TileTheme.sketchbook() => TileTheme(
        backgroundColor: Colors.white30,
        textColorX: Colors.black,
        textColorO: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: null,
        boardColor: Colors.transparent,
        gridColor: Colors.transparent,
        fontFamily: 'SketchFont',
        pieceXIcon: 'assets/images/img_sketch_X.png',
        pieceOIcon: 'assets/images/img_sketch_O.png',
        homeBackgroundImage: "assets/images/img_sketch_home_background.png",
        backgroundImage: 'assets/images/img_sketch_background.png',
        vanishingType: VanishingType.desaturate,
        soundPath: 'assets/sounds/sketch_sound.mp3',
        accentColor: Colors.black,
        price: 30,
        coinIconAsset: 'assets/images/img_sketch_coin.png',
        coinImageAsset: 'assets/images/img_sketch_coin_background.png',
        buttonImageAsset: 'assets/images/img_sketch_buttonstyle.png',
        leaderboardIconAsset: 'assets/images/img_leaderboard_sketch_icon.png',
        shopIconAsset: 'assets/images/img_shop_sketch_icon.png',
        confettiSpriteSheet: 'assets/images/wood_confetti_sprites.png',
        rewardIconAsset: 'assets/images/sketch_reward.png',
      );

  factory TileTheme.space() => TileTheme(
        backgroundColor: const Color(0xFF0B0D17),
        textColorX: Colors.indigoAccent,
        textColorO: Colors.amberAccent,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.indigo.withOpacity(0.5), blurRadius: 20),
        ],
        boardColor: const Color(0xFF0B0D17),
        gridColor: Colors.white10,
        pieceXIcon: Icons.rocket_launch,
        pieceOIcon: Icons.wb_sunny,
        vanishingType: VanishingType.blur,
        soundPath: 'assets/sounds/space_echo.mp3',
        accentColor: Colors.indigoAccent,
        price: 100,
      );

  factory TileTheme.retro() => TileTheme(
        backgroundColor: const Color(0xFF2C003E),
        textColorX: Colors.greenAccent,
        textColorO: Colors.yellowAccent,
        borderRadius: BorderRadius.zero,
        border: Border.all(color: Colors.greenAccent, width: 2),
        boardColor: const Color(0xFF2C003E),
        gridColor: Colors.greenAccent.withOpacity(0.3),
        pieceXIcon: Icons.videogame_asset,
        pieceOIcon: Icons.pix,
        vanishingType: VanishingType.opacity,
        soundPath: 'assets/sounds/synth_beep.mp3',
        accentColor: Colors.greenAccent,
        price: 75,
      );

  factory TileTheme.stone() => TileTheme(
        backgroundColor: Colors.grey[800]!,
        textColorX: Colors.white70,
        textColorO: Colors.brown[300]!,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black54, width: 4),
        boardColor: Colors.grey[900]!,
        gridColor: Colors.white12,
        pieceXIcon: Icons.architecture,
        pieceOIcon: Icons.brightness_1,
        vanishingType: VanishingType.blur,
        soundPath: 'assets/sounds/stone_carve.wav',
        accentColor: Colors.grey,
        price: 60,
      );

  factory TileTheme.jelly() => TileTheme(
        backgroundColor: Colors.pink[100]!,
        textColorX: Colors.pinkAccent,
        textColorO: Colors.deepPurpleAccent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.pink.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5)),
        ],
        boardColor: Colors.pink[50]!,
        gridColor: Colors.pink[200]!,
        pieceXIcon: Icons.bubble_chart,
        pieceOIcon: Icons.water_drop,
        vanishingType: VanishingType.scale,
        soundPath: 'assets/sounds/jelly_pop.mp3',
        accentColor: Colors.pinkAccent,
        price: 40,
      );
}

enum ThemeType { classicWood, neonOLED, sketchbook, space, retroArcade, stoneTemple, liquidJelly }
