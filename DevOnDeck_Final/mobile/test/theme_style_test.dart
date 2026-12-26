import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/theme/app_theme.dart';

void main() {
  test('le thème Flutter reprend la palette de Projet_DevOnDeck', () {
    expect(AppColors.violetFonce, const Color(0xFF2A1450));
    expect(AppColors.violet, const Color(0xFF5B2D8E));
    expect(AppColors.violetVif, const Color(0xFF7B2D8E));
    expect(AppColors.corail, const Color(0xFFC0394F));
    expect(AppColors.peche, const Color(0xFFFF9E8A));
    expect(AppColors.nuit, const Color(0xFF1E1B2E));
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lavande);
  });
}
