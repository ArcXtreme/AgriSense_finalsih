import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../services/api_service.dart';
import '../../theme/agricultural_colors.dart';
import '../../utils/translations.dart';

class WeatherMapScreen extends StatefulWidget {
  const WeatherMapScreen({super.key});

  @override
  State<WeatherMapScreen> createState() => _WeatherMapScreenState();
}

class _WeatherMapScreenState extends State<WeatherMapScreen> {
  static final List<String> _districts = [
    "Angul",
    "Balangir",
    "Balasore",
    "Bargarh",
    "Bhadrak",
    "Boudh",
    "Cuttack",
    "Deogarh",
    "Dhenkanal",
    "Gajapati",
    "Ganjam",
    "Jagatsinghpur",
    "Jajpur",
    "Jharsuguda",
    "Kalahandi",
    "Kandhamal",
    "Kendrapara",
    "Kendujhar",
    "Khordha",
    "Koraput",
    "Malkangiri",
    "Mayurbhanj",
    "Nabarangpur",
    "Nayagarh",
    "Nuapada",
    "Puri",
    "Rayagada",
    "Sambalpur",
    "Subarnapur",
    "Sundargarh",
  ]..sort();

  String? _selectedDistrict;
  Future<List<_ForecastDay>>? _forecastFuture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<AppState>(context).languageCode;

    return Scaffold(
      backgroundColor: AgriculturalColors.warmOffWhite,
      appBar: AppBar(
        backgroundColor: AgriculturalColors.deepForestGreen,
        foregroundColor: Colors.white,
        title: Text(
          AppTranslations.get(lang, 'weather_map_title'),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTranslations.get(lang, 'weather_map_subtitle'),
              style: GoogleFonts.openSans(
                color: AgriculturalColors.mediumGrey,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDistrict,
              decoration: InputDecoration(
                labelText: AppTranslations.get(lang, 'weather_map_select_label'),
                labelStyle: GoogleFonts.openSans(
                  color: AgriculturalColors.mediumGrey,
                ),
                filled: true,
                fillColor: AgriculturalColors.warmOffWhiteAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AgriculturalColors.lightGrey,
                  ),
                ),
              ),
              items: _districts
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(d),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedDistrict = val;
                  _forecastFuture = _fetchForecast(val);
                });
              },
            ),
            const SizedBox(height: 24),
            if (_selectedDistrict == null)
              Center(
                child: Text(
                  AppTranslations.get(lang, 'weather_map_placeholder'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AgriculturalColors.mediumGrey,
                  ),
                ),
              )
            else
              Expanded(
                child: FutureBuilder<List<_ForecastDay>>(
                  future: _forecastFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AgriculturalColors.deepForestGreen,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          AppTranslations.get(lang, 'weather_map_fetch_error'),
                          style: const TextStyle(
                            color: AgriculturalColors.criticalRed,
                          ),
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Text(
                          AppTranslations.get(lang, 'weather_map_no_data'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AgriculturalColors.mediumGrey,
                          ),
                        ),
                      );
                    }

                    final data = snapshot.data!;
                    return ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (ctx, index) {
                        final day = data[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                          ),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AgriculturalColors.deepForestGreen
                                  .withOpacity(0.1),
                              child: Text(
                                day.dayLabel,
                                style: GoogleFonts.poppins(
                                  color: AgriculturalColors.deepForestGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              day.condition,
                              style: GoogleFonts.poppins(
                                color: AgriculturalColors.soilGrey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              "${day.dateLabel} • "
                              "${AppTranslations.get(lang, 'weather_map_min')}: ${day.minTemp} | "
                              "${AppTranslations.get(lang, 'weather_map_max')}: ${day.maxTemp} • "
                              "${AppTranslations.get(lang, 'weather_map_precip')}: ${day.precip} mm",
                              style: GoogleFonts.openSans(
                                color: AgriculturalColors.mediumGrey,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<List<_ForecastDay>> _fetchForecast(String district) async {
    final appState = Provider.of<AppState>(context, listen: false);
    final token = appState.accessToken;
    if (token == null || token.isEmpty) {
      throw Exception("Missing authentication token");
    }

    final data = await ApiService.fetchDistrictForecast(
      accessToken: token,
      district: district,
    );

    final List<dynamic> rawList = (data['forecast'] as List?) ?? [];
    final formatter = DateFormat('EEE, MMM d');

    return rawList.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value as Map<String, dynamic>;
      final dateStr = item['date'] as String? ?? '';
      DateTime? parsedDate;
      try {
        parsedDate = DateTime.parse(dateStr);
      } catch (_) {}

      final dateLabel = parsedDate != null ? formatter.format(parsedDate) : dateStr;
      return _ForecastDay(
        dayLabel: "D${idx + 1}",
        condition: (item['condition'] as String?) ?? "—",
        maxTemp:
            item['temp_max_c'] != null ? "${(item['temp_max_c'] as num).toStringAsFixed(1)}°C" : "—",
        minTemp:
            item['temp_min_c'] != null ? "${(item['temp_min_c'] as num).toStringAsFixed(1)}°C" : "—",
        dateLabel: dateLabel,
        precip: item['precipitation_mm'] != null
            ? (item['precipitation_mm']).toString()
            : "0",
      );
    }).toList();
  }
}

class _ForecastDay {
  final String dayLabel;
  final String condition;
  final String maxTemp;
  final String minTemp;
  final String dateLabel;
  final String precip;

  _ForecastDay({
    required this.dayLabel,
    required this.condition,
    required this.maxTemp,
    required this.minTemp,
    required this.dateLabel,
    required this.precip,
  });
}

