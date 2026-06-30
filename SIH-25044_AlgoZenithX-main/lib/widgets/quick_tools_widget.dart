import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_state.dart';
import '../theme/agricultural_colors.dart';
import '../screens/farmer/weather_map_screen.dart';
import '../screens/farmer/agri_news_screen.dart';
import '../utils/translations.dart';
import '../services/crop_disease_service.dart';

class QuickToolsWidget extends StatelessWidget {
  const QuickToolsWidget({super.key});

  static const _helplines = [
    {
      'titleKey': 'helpline_kisan_title',
      'descKey': 'helpline_kisan_desc',
      'phone': '18001801551',
    },
    {
      'titleKey': 'helpline_krushi_title',
      'descKey': 'helpline_krushi_desc',
      'phone': '155333',
    },
    {
      'titleKey': 'helpline_ps_title',
      'descKey': 'helpline_ps_desc',
      'phone': '06742391325',
    },
    {
      'titleKey': 'helpline_dir_agri_title',
      'descKey': 'helpline_dir_agri_desc',
      'phone': '06742395532',
    },
    {
      'titleKey': 'helpline_dir_horti_title',
      'descKey': 'helpline_dir_horti_desc',
      'phone': '06742391831',
    },
    {
      'titleKey': 'helpline_dir_soil_title',
      'descKey': 'helpline_dir_soil_desc',
      'phone': '06742391840',
    },
  ];

  static const _schemes = [
    {
      'icon': Icons.check_circle,
      'color': AgriculturalColors.healthyGreen,
      'titleKey': 'scheme_kalia_title',
      'descKey': 'scheme_kalia_desc',
    },
    {
      'icon': Icons.health_and_safety,
      'color': AgriculturalColors.harvestAmberDark,
      'titleKey': 'scheme_bkky_title',
      'descKey': 'scheme_bkky_desc',
    },
    {
      'icon': Icons.shield,
      'color': AgriculturalColors.warningOrange,
      'titleKey': 'scheme_pmfboy_title',
      'descKey': 'scheme_pmfboy_desc',
    },
    {
      'icon': Icons.water_drop,
      'color': AgriculturalColors.leafGreen,
      'titleKey': 'scheme_jaljeevan_title',
      'descKey': 'scheme_jaljeevan_desc',
    },
    {
      'icon': Icons.grain,
      'color': AgriculturalColors.healthyGreen,
      'titleKey': 'scheme_millet_title',
      'descKey': 'scheme_millet_desc',
    },
    {
      'icon': Icons.biotech,
      'color': AgriculturalColors.leafGreen,
      'titleKey': 'scheme_soil_title',
      'descKey': 'scheme_soil_desc',
    },
    {
      'icon': Icons.account_balance,
      'color': AgriculturalColors.warningOrange,
      'titleKey': 'scheme_crop_loan_title',
      'descKey': 'scheme_crop_loan_desc',
    },
    {
      'icon': Icons.factory,
      'color': AgriculturalColors.deepForestGreen,
      'titleKey': 'scheme_mkuy_title',
      'descKey': 'scheme_mkuy_desc',
    },
    {
      'icon': Icons.set_meal,
      'color': AgriculturalColors.leafGreen,
      'titleKey': 'scheme_matsya_title',
      'descKey': 'scheme_matsya_desc',
    },
    {
      'icon': Icons.house,
      'color': AgriculturalColors.harvestAmber,
      'titleKey': 'scheme_rural_house_title',
      'descKey': 'scheme_rural_house_desc',
    },
    {
      'icon': Icons.groups,
      'color': AgriculturalColors.deepForestGreen,
      'titleKey': 'scheme_fpo_title',
      'descKey': 'scheme_fpo_desc',
    },
    {
      'icon': Icons.woman,
      'color': AgriculturalColors.criticalRed,
      'titleKey': 'scheme_mission_shakti_title',
      'descKey': 'scheme_mission_shakti_desc',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppState>(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, // <--- Added to prevent forcing infinite height
      children: [
        Text(
          AppTranslations.get(lang, 'quick_tools'), 
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
        ),
        const SizedBox(height: 12),
        
        // Use SingleChildScrollView + Row for horizontal scrolling (Better for "Quick Tools")
        // OR Keep Wrap if you want multiple rows. 
        // I will keep Wrap but ensure it fits.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.start, // Left align
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildToolCard(
                context,
                FontAwesomeIcons.cloudRain,
                AppTranslations.get(lang, 'weather_map'),
                AgriculturalColors.leafGreen,
                () => _openWeatherMap(context),
              ),
              _buildToolCard(
                context,
                FontAwesomeIcons.phone,
                AppTranslations.get(lang, 'helpline'),
                AgriculturalColors.healthyGreen,
                () => _callHelpline(context),
              ),
              _buildToolCard(
                context,
                FontAwesomeIcons.fileContract,
                AppTranslations.get(lang, 'schemes_tool'),
                AgriculturalColors.warningOrange,
                () => _showSchemesList(context),
              ),
              _buildToolCard(
                context,
                FontAwesomeIcons.camera,
                AppTranslations.get(lang, 'scan_crop'),
                AgriculturalColors.deepForestGreen,
                () => _openCameraSimulation(context),
              ),
              _buildToolCard(
                context,
                FontAwesomeIcons.newspaper,
                AppTranslations.get(lang, 'news'),
                AgriculturalColors.harvestAmber,
                () => _openNews(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- POPUP HELPERS ---

  void _openCameraSimulation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Crop Disease Detection",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AgriculturalColors.soilGrey,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  ctx,
                  icon: Icons.camera_alt,
                  label: "Camera",
                  onTap: () => _pickImage(ctx, ImageSource.camera),
                ),
                _buildImageSourceOption(
                  ctx,
                  icon: Icons.photo_library,
                  label: "Gallery",
                  onTap: () => _pickImage(ctx, ImageSource.gallery),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AgriculturalColors.warmOffWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AgriculturalColors.lightGrey),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: AgriculturalColors.deepForestGreen),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.openSans(
                fontWeight: FontWeight.w600,
                color: AgriculturalColors.soilGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image == null) {
      Navigator.pop(context);
      return;
    }

    Navigator.pop(context);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              "Analyzing crop image...",
              style: GoogleFonts.openSans(),
            ),
          ],
        ),
      ),
    );

    try {
      final imageFile = File(image.path);
      final result = await CropDiseaseService.detectDisease(imageFile);

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        _showDiseaseResult(context, result, imageFile);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error analyzing image: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDiseaseResult(
    BuildContext context,
    DiseaseDetectionResult result,
    File imageFile,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 600),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with image
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    color: AgriculturalColors.deepForestGreen,
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.file(
                      imageFile,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Disease name and confidence
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              result.disease,
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: result.isHealthy
                                    ? AgriculturalColors.healthyGreen
                                    : AgriculturalColors.criticalRed,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: result.isHealthy
                                  ? AgriculturalColors.healthyGreen
                                      .withOpacity(0.1)
                                  : AgriculturalColors.criticalRed
                                      .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${(result.confidence * 100).toStringAsFixed(0)}%",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: result.isHealthy
                                    ? AgriculturalColors.healthyGreen
                                    : AgriculturalColors.criticalRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (result.crop != 'Unknown') ...[
                        const SizedBox(height: 8),
                        Text(
                          "Crop: ${result.crop}",
                          style: GoogleFonts.openSans(
                            fontSize: 14,
                            color: AgriculturalColors.mediumGrey,
                          ),
                        ),
                      ],
                      if (!result.isHealthy) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AgriculturalColors.warningOrange
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "Severity: ${result.severity}",
                            style: GoogleFonts.openSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AgriculturalColors.warningOrange,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      // Treatment recommendations
                      if (result.treatment.isNotEmpty) ...[
                        Text(
                          "Treatment:",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AgriculturalColors.soilGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...result.treatment.map((treatment) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    size: 16,
                                    color: AgriculturalColors.healthyGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      treatment,
                                      style: GoogleFonts.openSans(
                                        fontSize: 13,
                                        color: AgriculturalColors.soilGrey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        const SizedBox(height: 16),
                      ],
                      // Prevention tips
                      if (result.prevention.isNotEmpty) ...[
                        Text(
                          "Prevention:",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AgriculturalColors.soilGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...result.prevention.map((prevention) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.lightbulb_outline,
                                    size: 16,
                                    color: AgriculturalColors.harvestAmber,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      prevention,
                                      style: GoogleFonts.openSans(
                                        fontSize: 13,
                                        color: AgriculturalColors.soilGrey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                      const SizedBox(height: 20),
                      // Close button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AgriculturalColors.deepForestGreen,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Close",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openWeatherMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const WeatherMapScreen(),
      ),
    );
  }

  void _callHelpline(BuildContext context) {
    final lang = Provider.of<AppState>(context, listen: false).languageCode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to take full height if needed
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet( // Makes it draggable and resizeable
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            color: Colors.white,
          ),
          child: ListView( // Use ListView inside bottom sheet
            controller: controller,
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                AppTranslations.get(lang, 'helpline_sheet_title'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AgriculturalColors.soilGrey,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in _helplines)
                _helplineTile(
                  context,
                  title: AppTranslations.get(lang, item['titleKey'] as String),
                  number: item['phone'] as String,
                  description:
                      AppTranslations.get(lang, item['descKey'] as String),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _helplineTile(
    BuildContext context, {
    required String title,
    required String number,
    required String description,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.phone_in_talk, color: AgriculturalColors.healthyGreen),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AgriculturalColors.soilGrey,
        ),
      ),
      subtitle: Text(
        "$number\n$description",
        style: const TextStyle(
          fontSize: 12,
          color: AgriculturalColors.mediumGrey,
        ),
      ),
      isThreeLine: true,
      trailing: IconButton(
        icon: const Icon(Icons.call, color: AgriculturalColors.deepForestGreen),
        onPressed: () async {
          final uri = Uri(scheme: 'tel', path: number);
          try {
            if (await launcher.canLaunchUrl(uri)) {
              await launcher.launchUrl(uri);
            } else {
              if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Cannot open dialer on this device."),
                  ),
                );
              }
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Unable to launch phone dialer."),
                ),
              );
            }
          }
        },
      ),
    );
  }

  void _showSchemesList(BuildContext context) {
    final lang = Provider.of<AppState>(context, listen: false).languageCode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
             color: Colors.white
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                AppTranslations.get(lang, 'schemes'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AgriculturalColors.deepForestGreen),
              ),
              const SizedBox(height: 16),
              for (final scheme in _schemes)
                ListTile(
                  leading: Icon(scheme['icon'] as IconData, color: scheme['color'] as Color),
                  title: Text(AppTranslations.get(lang, scheme['titleKey'] as String)),
                  subtitle: Text(AppTranslations.get(lang, scheme['descKey'] as String)),
                ),
            ],
          ),
        ),
      )
    );
  }

  void _openNews(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AgriNewsScreen(),
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    final cardWidth = (MediaQuery.of(context).size.width - 60) / 2;
    return SizedBox(
      width: cardWidth,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: AgriculturalColors.warmOffWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AgriculturalColors.lightGrey),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
