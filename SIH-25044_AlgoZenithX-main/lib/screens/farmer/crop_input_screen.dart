import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../services/api_service.dart';
import '../../services/local_storage.dart';
import '../../services/offline_sync_service.dart';
import '../../theme/agricultural_colors.dart';
import '../../utils/translations.dart';
import '../../data/crop_recommendations.dart';
import '../../widgets/npk_gauge.dart';
import '../../widgets/voice_input_field.dart';

class CropInputScreen extends StatefulWidget {
  const CropInputScreen({super.key});

  @override
  State<CropInputScreen> createState() => _CropInputScreenState();
}

class _CropInputScreenState extends State<CropInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _irrigationController = TextEditingController();
  // NPK Text Controllers
  final TextEditingController _nTextController = TextEditingController();
  final TextEditingController _pTextController = TextEditingController();
  final TextEditingController _kTextController = TextEditingController();
  bool _isSubmitting = false;

  Map<String, dynamic>? _lastResult;
  Set<String> _checkedRecommendations = {};

  // NPK Values (using sliders)
  double _nValue = 60.0;
  double _pValue = 35.0;
  double _kValue = 40.0;

  // Area unit
  String _areaUnit = 'acres';

  // Crop types
  final List<String> _cropTypes = [
    "Paddy (Rice)", "Groundnut", "Potato", "Urad", "Sesame", "Maize",
    "Moong Dal", "Wheat", "Sugarcane", "Mustard", "Ragi", "Jute",
    "Horsegram", "Rapeseed"
  ];
  String? _selectedCrop;

  // Seasons
  final List<String> _seasons = [
    "Autumn (June-Oct)",
    "Winter (Nov-Feb)",
    "Summer (Feb-May)"
  ];
  String? _selectedSeason;

  // Districts
  final List<String> _districts = [
    "Angul", "Balangir", "Balasore", "Bargarh", "Bhadrak", "Boudh",
    "Cuttack", "Deogarh", "Dhenkanal", "Gajapati", "Ganjam", "Jagatsinghpur",
    "Jajpur", "Jharsuguda", "Kalahandi", "Kandhamal", "Kendrapara", "Kendujhar",
    "Khordha", "Koraput", "Malkangiri", "Mayurbhanj", "Nabarangpur", "Nayagarh",
    "Nuapada", "Puri", "Rayagada", "Sambalpur", "Subarnapur", "Sundargarh"
  ];
  String? _selectedDistrict;

  // Smart defaults for NPK based on crop
  Map<String, Map<String, double>> _cropDefaults = {
    "Paddy (Rice)": {"n": 80.0, "p": 40.0, "k": 40.0},
    "Wheat": {"n": 120.0, "p": 60.0, "k": 40.0},
    "Maize": {"n": 120.0, "p": 60.0, "k": 40.0},
    "Groundnut": {"n": 20.0, "p": 50.0, "k": 50.0},
    "Potato": {"n": 120.0, "p": 100.0, "k": 150.0},
    "Sugarcane": {"n": 200.0, "p": 60.0, "k": 100.0},
  };

  @override
  void initState() {
    super.initState();
    // Set default irrigation
    _irrigationController.text = "5";
    // Initialize NPK text controllers with current values
    _nTextController.text = _nValue.toStringAsFixed(0);
    _pTextController.text = _pValue.toStringAsFixed(0);
    _kTextController.text = _kValue.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _nTextController.dispose();
    _pTextController.dispose();
    _kTextController.dispose();
    super.dispose();
  }

  void _applySmartDefaults(String? crop) {
    if (crop != null && _cropDefaults.containsKey(crop)) {
      final defaults = _cropDefaults[crop]!;
      setState(() {
        _nValue = defaults["n"]!;
        _pValue = defaults["p"]!;
        _kValue = defaults["k"]!;
        // Update text controllers
        _nTextController.text = _nValue.toStringAsFixed(0);
        _pTextController.text = _pValue.toStringAsFixed(0);
        _kTextController.text = _kValue.toStringAsFixed(0);
      });
    }
  }

  double _convertAreaToAcres(double value, String unit) {
    switch (unit) {
      case 'hectares':
        return value * 2.47105; // 1 ha = 2.471 acres
      case 'bigha':
        return value * 0.619; // 1 bigha ≈ 0.619 acres (Odisha)
      default:
        return value; // Already in acres
    }
  }

  // Market prices per ton (for profit calculation)
  Map<String, double> _cropPrices = {
    "Paddy (Rice)": 2000.0,
    "Wheat": 2200.0,
    "Maize": 1800.0,
    "Groundnut": 6000.0,
    "Potato": 1500.0,
    "Sugarcane": 3000.0,
    "Moong Dal": 8000.0,
    "Urad": 7000.0,
    "Sesame": 10000.0,
    "Mustard": 5000.0,
    "Ragi": 3000.0,
    "Jute": 4000.0,
    "Horsegram": 5000.0,
    "Rapeseed": 5000.0,
  };

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final lang = appState.languageCode;

    return Scaffold(
      backgroundColor: AgriculturalColors.warmOffWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppTranslations.get(lang, 'farm_config'),
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: AgriculturalColors.deepForestGreen,
        elevation: 2,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppTranslations.get(lang, 'configure_farm'),
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  color: AgriculturalColors.mediumGrey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 35),

              // --- 1. CROP SELECTION ---
              _buildSectionLabel(AppTranslations.get(lang, 'crop_type')),
              _buildAnimatedDropdown(
                hint: AppTranslations.get(lang, 'select_crop'),
                value: _selectedCrop,
                items: _cropTypes,
                onChanged: (val) {
                  setState(() => _selectedCrop = val);
                  _applySmartDefaults(val);
                },
              ),
              const SizedBox(height: 25),

              // --- 2. SEASON SELECTION ---
              _buildSectionLabel(AppTranslations.get(lang, 'growing_season')),
              _buildAnimatedDropdown(
                hint: AppTranslations.get(lang, 'select_season'),
                value: _selectedSeason,
                items: _seasons,
                onChanged: (val) => setState(() => _selectedSeason = val),
              ),
              const SizedBox(height: 25),

              // --- 3. DISTRICT SELECTION ---
              _buildSectionLabel(AppTranslations.get(lang, 'district')),
              _buildAnimatedDropdown(
                hint: AppTranslations.get(lang, 'select_district'),
                value: _selectedDistrict,
                items: _districts,
                onChanged: (val) => setState(() => _selectedDistrict = val),
              ),
              const SizedBox(height: 25),

              // --- 4. LAND AREA WITH UNIT CONVERTER ---
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel(AppTranslations.get(lang, 'land_area')),
                        VoiceInputField(
                          controller: _areaController,
                          hintText: "e.g. 2.5",
                          decoration: _numberInputDecor("e.g. 2.5"),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel(AppTranslations.get(lang, 'area_unit')),
                        DropdownButtonFormField<String>(
                          value: _areaUnit,
                          decoration: _numberInputDecor(""),
                          items: [
                            DropdownMenuItem(
                              value: 'acres',
                              child: Text(AppTranslations.get(lang, 'acres')),
                            ),
                            DropdownMenuItem(
                              value: 'hectares',
                              child: Text(AppTranslations.get(lang, 'hectares')),
                            ),
                            DropdownMenuItem(
                              value: 'bigha',
                              child: Text(AppTranslations.get(lang, 'bigha')),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _areaUnit = val ?? 'acres'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // --- 5. IRRIGATION DAYS ---
              _buildSectionLabel(AppTranslations.get(lang, 'irrigation_period')),
              VoiceInputField(
                controller: _irrigationController,
                hintText: "e.g. 5",
                decoration: _numberInputDecor("e.g. 5"),
              ),

              const SizedBox(height: 30),

              // --- 6. NPK VALUES WITH SLIDERS AND GAUGES ---
              Text(
                "NPK Values (kg/ha)",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AgriculturalColors.soilGrey,
                ),
              ),
              const SizedBox(height: 16),

              // Nitrogen Slider
              _buildNPKSlider(
                label: AppTranslations.get(lang, 'nitrogen'),
                value: _nValue,
                min: 0,
                max: 200,
                optimalLow: 40,
                optimalHigh: 90,
                onChanged: (val) => setState(() => _nValue = val),
                textController: _nTextController,
              ),
              const SizedBox(height: 12),

              // Phosphorus Slider
              _buildNPKSlider(
                label: AppTranslations.get(lang, 'phosphorus'),
                value: _pValue,
                min: 0,
                max: 150,
                optimalLow: 20,
                optimalHigh: 60,
                onChanged: (val) => setState(() => _pValue = val),
                textController: _pTextController,
              ),
              const SizedBox(height: 12),

              // Potassium Slider
              _buildNPKSlider(
                label: AppTranslations.get(lang, 'potassium'),
                value: _kValue,
                min: 0,
                max: 150,
                optimalLow: 20,
                optimalHigh: 80,
                onChanged: (val) => setState(() => _kValue = val),
                textController: _kTextController,
              ),

              const SizedBox(height: 20),

              // NPK Gauges Row
              Row(
                children: [
                  Expanded(
                    child: NPKGaugeWidget(
                      label: "N",
                      value: _nValue,
                      min: 0,
                      max: 200,
                      optimalLow: 40,
                      optimalHigh: 90,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NPKGaugeWidget(
                      label: "P",
                      value: _pValue,
                      min: 0,
                      max: 150,
                      optimalLow: 20,
                      optimalHigh: 60,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NPKGaugeWidget(
                      label: "K",
                      value: _kValue,
                      min: 0,
                      max: 150,
                      optimalLow: 20,
                      optimalHigh: 80,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // --- SUBMIT BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AgriculturalColors.harvestAmber,
                    elevation: 8,
                    shadowColor: AgriculturalColors.harvestAmberDark.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submitForm,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          AppTranslations.get(lang, 'predict_yield'),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: AgriculturalColors.soilGrey,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 30),

              if (_lastResult != null) _buildResultCard(lang),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNPKSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required double optimalLow,
    required double optimalHigh,
    required ValueChanged<double> onChanged,
    required TextEditingController textController,
  }) {
    Color sliderColor = AgriculturalColors.healthyGreen;
    if (value < optimalLow) {
      sliderColor = AgriculturalColors.criticalRed;
    } else if (value > optimalHigh) {
      sliderColor = AgriculturalColors.warningOrange;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.openSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AgriculturalColors.soilGrey,
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: sliderColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sliderColor.withOpacity(0.3)),
              ),
              child: Text(
                "${value.toStringAsFixed(0)} kg/ha",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: sliderColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: sliderColor,
                  inactiveTrackColor: AgriculturalColors.lightGrey,
                  thumbColor: sliderColor,
                  overlayColor: sliderColor.withOpacity(0.2),
                  valueIndicatorColor: sliderColor,
                  trackHeight: 4,
                ),
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: ((max - min) / 5).round(),
                  label: value.toStringAsFixed(0),
                  onChanged: (newValue) {
                    onChanged(newValue);
                    // Update text controller when slider changes
                    textController.text = newValue.toStringAsFixed(0);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: sliderColor,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: sliderColor.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: sliderColor.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: sliderColor.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: sliderColor, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  suffixText: 'kg/ha',
                  suffixStyle: GoogleFonts.openSans(
                    fontSize: 10,
                    color: AgriculturalColors.mediumGrey,
                  ),
                ),
                onSubmitted: (val) {
                  final numVal = double.tryParse(val);
                  if (numVal != null) {
                    final clampedVal = numVal.clamp(min, max);
                    onChanged(clampedVal);
                    textController.text = clampedVal.toStringAsFixed(0);
                  } else {
                    textController.text = value.toStringAsFixed(0);
                  }
                },
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${min.toStringAsFixed(0)}",
              style: GoogleFonts.openSans(
                fontSize: 10,
                color: AgriculturalColors.mediumGrey,
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AgriculturalColors.healthyGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Optimal: ${optimalLow.toStringAsFixed(0)}-${optimalHigh.toStringAsFixed(0)}",
                style: GoogleFonts.openSans(
                  fontSize: 9,
                  color: AgriculturalColors.healthyGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              "${max.toStringAsFixed(0)}",
              style: GoogleFonts.openSans(
                fontSize: 10,
                color: AgriculturalColors.mediumGrey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCrop == null ||
        _selectedSeason == null ||
        _selectedDistrict == null) {
      final lang = Provider.of<AppState>(context, listen: false).languageCode;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Please select ${AppTranslations.get(lang, 'crop_type')}, ${AppTranslations.get(lang, 'growing_season')} and ${AppTranslations.get(lang, 'district')}'),
        ),
      );
      return;
    }

    final appState = Provider.of<AppState>(context, listen: false);
    final token = appState.accessToken;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login again – missing token')),
      );
      return;
    }

    final areaText = _areaController.text.trim();
    final area = double.tryParse(areaText);
    if (area == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid land area')),
      );
      return;
    }

    // Convert area to acres
    final areaInAcres = _convertAreaToAcres(area, _areaUnit);

    final irrigationText = _irrigationController.text.trim();
    final irrigationDays = int.tryParse(irrigationText);

    setState(() => _isSubmitting = true);
    try {
      final resp = await ApiService.simplePredict(
        accessToken: token,
        district: _normalizeDistrict(_selectedDistrict!),
        crop: _mapCropToDataset(_selectedCrop!),
        season: _mapSeasonToDataset(_selectedSeason!),
        areaAcres: areaInAcres,
        irrigationDays: irrigationDays,
        nKgPerHa: _nValue,
        pKgPerHa: _pValue,
        kKgPerHa: _kValue,
      );

      final yieldPerHa =
          (resp['predicted_yield_t_ha'] as num).toDouble();
      final totalTons = (resp['predicted_total_tons'] as num).toDouble();
      final accuracy = (resp['accuracy'] as num?)?.toDouble();

      appState.setFarmDetails(
        crop: _selectedCrop!,
        season: _selectedSeason!,
        district: _selectedDistrict!,
        area: areaText,
      );
      appState.setPrediction(
        yieldTonsPerHa: yieldPerHa,
        totalTons: totalTons,
      );
      appState.addPredictionHistory(
        crop: _selectedCrop!,
        season: _selectedSeason!,
        district: _selectedDistrict!,
        area: areaText,
        yieldTonsPerHa: yieldPerHa,
        totalTons: totalTons,
        accuracy: accuracy,
      );

      // Save to offline storage and sync queue
      try {
        await LocalStorage.savePrediction(
          crop: _selectedCrop!,
          season: _selectedSeason!,
          district: _selectedDistrict!,
          area: areaText,
          yieldTonsPerHa: yieldPerHa,
          totalTons: totalTons,
          accuracy: accuracy,
          irrigationDays: irrigationDays,
          nValue: _nValue,
          pValue: _pValue,
          kValue: _kValue,
        );
        // Also save to offline sync service
        await OfflineSyncService.savePredictionOffline(
          crop: _selectedCrop!,
          season: _selectedSeason!,
          district: _selectedDistrict!,
          area: areaText,
          yieldTonsPerHa: yieldPerHa,
          totalTons: totalTons,
          accuracy: accuracy,
          irrigationDays: irrigationDays,
          nValue: _nValue,
          pValue: _pValue,
          kValue: _kValue,
        );
        // Try to sync if online
        try {
          await OfflineSyncService.syncAll(accessToken: token);
        } catch (e) {
          // Silently fail - will sync later
          debugPrint('Background sync failed: $e');
        }
      } catch (e) {
        // Silently fail - offline storage is optional
        debugPrint('Failed to save to local storage: $e');
      }

      setState(() {
        _lastResult = resp;
        _checkedRecommendations.clear();
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get prediction: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0, left: 4),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.openSans(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: AgriculturalColors.mediumGrey,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  String _mapCropToDataset(String crop) {
    switch (crop) {
      case "Paddy (Rice)":
        return "rice";
      case "Groundnut":
        return "groundnut";
      case "Moong Dal":
        return "moong(green-gram)";
      case "Sesame":
        return "sesamum";
      case "Mustard":
        return "rapeseed & mustard";
      case "Horsegram":
        return "horse-gram";
      case "Potato":
        return "potato";
      case "Urad":
        return "urad";
      case "Maize":
        return "maize";
      case "Wheat":
        return "wheat";
      case "Sugarcane":
        return "sugarcane";
      case "Ragi":
        return "ragi";
      case "Jute":
        return "jute";
      case "Rapeseed":
        return "rapeseed & mustard";
      default:
        return crop.toLowerCase();
    }
  }

  String _mapSeasonToDataset(String season) {
    if (season.startsWith('Autumn')) return 'autumn';
    if (season.startsWith('Winter')) return 'winter';
    if (season.startsWith('Summer')) return 'summer';
    return season.toLowerCase();
  }

  String _normalizeDistrict(String district) {
    final name = district.trim().toLowerCase();
    switch (name) {
      case 'balasore':
        return 'baleshwar';
      case 'jajpur':
        return 'jajapur';
      case 'jagatsinghpur':
        return 'jagatsinghapur';
      case 'kendujhar':
        return 'keonjhar';
      default:
        return name;
    }
  }

  Widget _buildAnimatedDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      icon: const Icon(Icons.keyboard_arrow_down_rounded,
          color: AgriculturalColors.deepForestGreen),
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.openSans(color: AgriculturalColors.mediumGrey),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        fillColor: const Color(0xFFF8FAF8),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AgriculturalColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
        ),
      ),
      dropdownColor: AgriculturalColors.warmOffWhite,
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
      selectedItemBuilder: (BuildContext context) {
        return items.map<Widget>((String item) {
          return Text(
            item,
            style: GoogleFonts.openSans(
              color: AgriculturalColors.soilGrey,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
            overflow: TextOverflow.ellipsis,
          );
        }).toList();
      },
      items: items.asMap().entries.map((entry) {
        int idx = entry.key;
        String val = entry.value;
        Color bgColor = idx % 2 == 0
            ? AgriculturalColors.deepForestGreen.withOpacity(0.12)
            : AgriculturalColors.deepForestGreen.withOpacity(0.04);

        return DropdownMenuItem(
          value: val,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 3,
                  backgroundColor: AgriculturalColors.deepForestGreen.withOpacity(0.6),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    val,
                    style: GoogleFonts.openSans(
                      color: AgriculturalColors.soilGrey,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (val) => val == null ? "Required field" : null,
    );
  }

  InputDecoration _numberInputDecor(String hint) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      fillColor: const Color(0xFFF8FAF8),
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: AgriculturalColors.deepForestGreen, width: 1.5),
      ),
    );
  }

  Widget _buildResultCard(String lang) {
    final yieldPerHa =
        (_lastResult!['predicted_yield_t_ha'] as num).toDouble();
    final totalTons = (_lastResult!['predicted_total_tons'] as num).toDouble();
    final accuracy = (_lastResult!['accuracy'] as num?)?.toDouble();
    final recsFromApi = (_lastResult!['recommendations'] as List<dynamic>?)
            ?.cast<String>() ??
        [];
    // Merge AI-generated recommendations with static, crop-specific guidance
    final staticRecs = _selectedCrop != null
        ? CropRecommendations.forCrop(_selectedCrop!)
        : const <String>[];
    final recs = [...recsFromApi, ...staticRecs];

    // Calculate potential income
    final cropPrice = _cropPrices[_selectedCrop] ?? 2000.0;
    final potentialIncome = totalTons * cropPrice;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.get(lang, 'predicted_yield'),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AgriculturalColors.soilGrey,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${yieldPerHa.toStringAsFixed(2)} t/ha",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppTranslations.get(lang, 'per_hectare'),
                      style: GoogleFonts.openSans(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${totalTons.toStringAsFixed(2)} t",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppTranslations.get(lang, 'total_yield'),
                      style: GoogleFonts.openSans(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Profit Calculator
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.currency_rupee, color: Colors.green, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTranslations.get(lang, 'potential_income'),
                        style: GoogleFonts.openSans(
                          fontSize: 12,
                          color: AgriculturalColors.mediumGrey,
                        ),
                      ),
                      Text(
                        "₹${potentialIncome.toStringAsFixed(0)}",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (accuracy != null) ...[
            const SizedBox(height: 8),
            Text(
              "${AppTranslations.get(lang, 'estimated_accuracy')}: ${(accuracy * 100).toStringAsFixed(0)}%",
              style: GoogleFonts.openSans(
                fontSize: 12,
                color: AgriculturalColors.mediumGrey,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            AppTranslations.get(lang, 'recommendations'),
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (recs.isEmpty)
            Text(
              AppTranslations.get(lang, 'no_recommendations'),
              style: GoogleFonts.openSans(color: Colors.grey[600]),
            )
          else
            ...recs.map(
              (r) => CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  r,
                  style: GoogleFonts.openSans(
                      color: AgriculturalColors.soilGrey,
                    fontSize: 13,
                    decoration: _checkedRecommendations.contains(r)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                value: _checkedRecommendations.contains(r),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _checkedRecommendations.add(r);
                    } else {
                      _checkedRecommendations.remove(r);
                    }
                  });
                },
                activeColor: AgriculturalColors.deepForestGreen,
              ),
            ),
        ],
      ),
    );
  }
}

