class CropRecommendations {
  /// Static agronomic recommendations per crop.
  /// These are shown alongside AI-generated recommendations after a prediction.
  static final Map<String, List<String>> _byCrop = {
    "Paddy (Rice)": [
      "Apply 80:40:40 kg N:P:K per ha for high-yielding varieties under irrigated conditions.",
      "Sow in Kharif (June–July) for HYV rice; use dry nursery or direct seeding where suitable.",
      "Use recommended HYV seeds suited to your district; prefer certified seeds and proper seed treatment.",
      "Maintain 2–5 cm standing water during critical growth stages; drain water 10 days before harvest.",
      "Apply pre-emergence herbicide within 3 days of transplanting or sowing; follow label doses strictly.",
      "Split nitrogen in 3–4 equal doses: at transplanting/sowing, active tillering, panicle initiation, and heading.",
      "Monitor for pests like stem borer and leaf folder; use recommended IPM practices instead of blanket sprays.",
    ],
    "Groundnut": [
      "Apply 20:40:40 kg N:P:K per ha plus gypsum @ 250 kg/ha at pegging for bold, filled pods.",
      "Best sowing window is June–July in Kharif; use bold-seeded, disease-tolerant HYV varieties.",
      "Maintain optimum plant population with spacing as per variety; avoid waterlogging at any stage.",
      "Irrigate at critical stages: pegging, pod development, and pod filling, especially in light soils.",
      "Keep the field weed-free during first 40 days using one pre-emergence and timely hand weeding.",
      "Use seed treatment with fungicide/insecticide to manage seed and soil-borne diseases.",
    ],
    "Potato": [
      "Apply 150:80:120 kg N:P:K per ha as basal + top dress nitrogen in 2–3 splits for higher tuber yield.",
      "Plant certified, disease-free seed tubers of recommended varieties at proper spacing and depth.",
      "Maintain ridges and furrows properly for good drainage; avoid standing water to reduce rot.",
      "Give light but frequent irrigation during tuber initiation and bulking stages.",
      "Adopt preventive sprays for Late Blight and Early Blight as per local advisory when weather is favorable.",
      "Earth up the crop at 25–30 days after planting to support plants and encourage tuber development.",
    ],
    "Sugarcane": [
      "Apply about 250:100:100 kg N:P:K per ha in 3–4 splits; avoid heavy nitrogen after grand growth stage.",
      "Use recommended HYV/early maturing varieties for your zone; use healthy, disease‑free seed setts.",
      "Maintain proper spacing and timely gap filling to ensure an even stand of canes.",
      "Irrigate deeply at 7–10 day intervals during summer and 10–15 days in winter, avoiding waterlogging.",
      "Keep the field weed-free up to 90 days with pre- and post-emergence control plus intercultivation.",
      "Adopt trash mulching and propping in tall crops to reduce lodging and conserve soil moisture.",
    ],
    "Maize": [
      "Apply 120:60:60 kg N:P:K per ha for hybrids; split nitrogen into 3–4 doses up to tasseling.",
      "Sow during Kharif (June–July) or Rabi (Nov–Dec) using recommended hybrids/composites.",
      "Maintain optimum plant population with 60–75 cm row spacing; re-sow gaps early if needed.",
      "Irrigate at critical stages: knee‑high, tasseling, silking, and grain filling.",
      "Use pre-emergence herbicide within 2 days of sowing followed by one hand weeding at 25–30 DAS.",
    ],
    "Ragi": [
      "Apply 40:20:20 kg N:P:K per ha in rainfed areas and 60:30:30 kg N:P:K under irrigated conditions.",
      "Use line sowing or transplanting for better plant stand and easier weeding.",
      "Keep the crop weed‑free during first 30–35 days using one pre-emergence spray plus hand weeding.",
      "Irrigate at critical stages such as flowering and grain filling where irrigation is available.",
    ],
    "Urad": [
      "Apply about 20:40:20 kg N:P:K per ha; pulses also fix their own nitrogen, so avoid excess N.",
      "Use bold, disease‑tolerant HYV seeds and treat seeds with Rhizobium culture before sowing.",
      "Sow in Kharif (June–July) in well‑drained fields; avoid waterlogging, especially at flowering.",
      "Weed lightly within first 25–30 days to avoid competition; do not disturb root nodules later.",
    ],
    "Moong Dal": [
      "Apply roughly 20:40:20 kg N:P:K per ha; excess nitrogen is not needed because moong is a legume.",
      "Use short‑duration HYV varieties suited to your district and treat seed with Rhizobium + PSB.",
      "Maintain line sowing with recommended spacing to ease interculture and reduce disease.",
      "Avoid standing water; ensure quick drainage during heavy rains, especially at flowering and pod filling.",
    ],
    "Horsegram": [
      "Use low external N; apply around 20:20:0 kg N:P:K per ha mainly to support early growth.",
      "Sow under rainfed conditions on light to medium soils; avoid waterlogging.",
      "Keep early growth weed‑free by one or two hand weedings within 30 DAS.",
    ],
    "Rapeseed": [
      "Apply about 60:40:40 kg N:P:K per ha; place fertilizer below seed for better use efficiency.",
      "Sow in mid‑October to mid‑November in well‑drained light soils with optimal moisture.",
      "Use recommended rapeseed/mustard varieties; maintain optimum plant stand through gap filling.",
      "Irrigate at least once at pre‑flowering or flowering stage under limited water conditions.",
      "Control mustard aphid and other pests early using recommended IPM and need-based sprays.",
    ],
    "Mustard": [
      "Apply about 60:40:40 kg N:P:K per ha like rapeseed; avoid late, heavy nitrogen topdressing.",
      "Sow in mid‑October to mid‑November when temperature is favorable for germination.",
      "Maintain recommended spacing and thin crowded patches at 15–20 days after sowing.",
      "Protect crop from mustard aphid and white rust using timely monitoring and recommended sprays.",
    ],
    "Wheat": [
      "Apply 120:60:40 kg N:P:K per ha for irrigated wheat; split nitrogen into at least three doses.",
      "Sow from November to mid‑December using timely sown varieties; avoid very late sowing if possible.",
      "Use certified seed and seed treatment to control loose smut and seed‑borne diseases.",
      "Irrigate at critical stages: crown‑root initiation, tillering, jointing, flowering, and grain filling.",
      "Keep the crop weed‑free up to 45 days using pre‑emergence plus one post‑emergence herbicide or hand weeding.",
    ],
    "Sesame": [
      "Apply about 30:20:20 kg N:P:K per ha; avoid excess nitrogen which causes lodging and poor seed set.",
      "Use short‑duration, drought‑tolerant varieties and sow with onset of monsoon in light soils.",
      "Maintain optimum plant stand by thinning at 15–20 DAS; avoid dense planting.",
      "Irrigate lightly at flowering and capsule formation in dry spells where irrigation is available.",
    ],
    "Jute": [
      "Apply about 60:30:30 kg N:P:K per ha; split nitrogen into 2–3 doses for better fiber yield.",
      "Sow during March–April on well‑drained, fertile soils; avoid heavy waterlogging.",
      "Maintain uniform plant population by thinning at 15–20 DAS and timely gap filling.",
      "Keep the field weed‑free up to 30–35 days using hand weeding or suitable weedicides.",
      "Harvest at 120–130 days when pods start forming but before plants become too woody for better fibre quality.",
    ],
  };

  static List<String> forCrop(String cropName) {
    return _byCrop[cropName] ?? const [];
  }
}


