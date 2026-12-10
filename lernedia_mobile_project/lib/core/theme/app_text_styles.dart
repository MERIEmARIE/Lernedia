import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  // Headings: Lora
  static final TextStyle heading = GoogleFonts.lora(
    fontSize: 28,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  

  static final TextStyle title = GoogleFonts.lora(
    fontSize: 22,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  // Article reading: Lora
  static final TextStyle reader = GoogleFonts.lora(
    fontSize: 16,
    height: 1.75,
    color: AppColors.textPrimary,
  );

  // Body: Inter
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 15,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  // Supporting text: Inter
  static final TextStyle supporting = GoogleFonts.inter(
    fontSize: 13,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Buttons: Inter
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  // Small labels: Inter
  static final TextStyle label = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
    // Form labels: Inter
  static final TextStyle formLabel = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  //------------------------------------
  // Montserrat styles
  static final TextStyle montserratHeading = GoogleFonts.montserrat(
    fontSize: 28,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static final TextStyle montserratTitle = GoogleFonts.montserrat(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static final TextStyle montserratReader = GoogleFonts.montserrat(
    fontSize: 16,
    height: 1.75,
    color: AppColors.textPrimary,
  );

  static final TextStyle montserratBody = GoogleFonts.montserrat(
    fontSize: 15,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static final TextStyle montserratSupporting = GoogleFonts.montserrat(
    fontSize: 13,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static final TextStyle montserratButton = GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static final TextStyle montserratLabel = GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static final TextStyle montserratScore = GoogleFonts.montserrat(
    fontSize: 48,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  //------------------------------------


}

