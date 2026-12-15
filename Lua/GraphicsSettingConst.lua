local GConst = {}
GConst.SS_DLSS = 1
GConst.SS_XESS = 2
GConst.SS_TSR = 3
GConst.SS_FSR = 4
GConst.QUALITY_HIGHEST = 1
GConst.QUALITY_MAX_PRESET = 5
GConst.QUALITY_CUSTOM = 6
GConst.VSYNC_ON = 1
GConst.VSYNC_OFF = 2
GConst.FG_OFF = 1
GConst.FG_DLSS = 2
GConst.FG_XESS = 3
GConst.FG_FSR = 4
GConst.FG_RATE_DYNAMIC = 1
GConst.FG_RATE_2X = 2
GConst.FG_RATE_3X = 3
GConst.FG_RATE_4X = 4
GConst.FG_RATE_5X = 5
GConst.FG_RATE_6X = 6
GConst.DISPLAY_WINDOWED_FULLSCREEN = 1
GConst.DISPLAY_WINDOWED = 2
GConst.FEATURE_OPT_MIN = 0
GConst.FEATURE_OPT_MAX = 6
GConst.DEFAULT_PC_TEXTURE_QUALITY = 17
GConst.DEFAULT_PC_DEVICE_ID = 0
GConst.DEFAULT_ANDROID_TEXTURE_QUALITY = 47
GConst.DEFAULT_ANDROID_DEVICE_ID = 20
GConst.DEFAULT_IOS_TEXTURE_QUALITY = 76
GConst.DEFAULT_IOS_DEVICE_ID = 10
GConst.DEFAULT_PS5_DEVICE_ID = 50
GConst.EDevicePerfLevel = {
  VeryLow = 1,
  Low = 2,
  Mid = 3,
  High = 4,
  VeryHigh = 5
}
GConst.DEVICE_PERF_LEVEL_BOUNDS = {
  10,
  15,
  20,
  25
}

function GConst.CalcPcDevicePerfLevel(mapping_level)
  if type(mapping_level) ~= "number" then
    return nil
  end
  local bounds = GConst.DEVICE_PERF_LEVEL_BOUNDS
  if mapping_level < bounds[1] then
    return GConst.EDevicePerfLevel.VeryLow
  end
  if mapping_level < bounds[2] then
    return GConst.EDevicePerfLevel.Low
  end
  if mapping_level < bounds[3] then
    return GConst.EDevicePerfLevel.Mid
  end
  if mapping_level < bounds[4] then
    return GConst.EDevicePerfLevel.High
  end
  return GConst.EDevicePerfLevel.VeryHigh
end

GConst.GPU_TIER_TOP_INDEX = 1
GConst.GPU_TIER_MID_INDEX = 2
GConst.GPU_TIER_LOW_INDEX = 3
GConst.GPU_TIER_NAMES = {
  "TOP",
  "MID",
  "LOW"
}
GConst.GPU_TIER_TFLOPS = {
  NVIDIA = {
    43.9,
    12,
    4.38
  },
  AMD = {
    61.4,
    11.3,
    7.19
  },
  Intel = {
    52.65,
    11.5,
    6.14
  }
}
GConst.GPU_TIER_ROW_ID = {
  1,
  0,
  2
}
GConst.GPU_TIER_TFLOPS_MAX = 1000
GConst.RT_PLATFORM = "Win64"
GConst.RT_VENDOR = "NVIDIA"
GConst.RT_MIN_VRAM_MB = 12288
GConst.RT_PERF_DIVISOR = 128
GConst.RT_PERF_THRESHOLD = 83430
GConst.PERF_TIER_CPU_MHZ = {24000, 19200}
GConst.PERF_TIER_MEM_GB = {
  IOS = {12, 8},
  Android = {16, 12}
}
GConst.CPU_CORE_MHZ_MIN = 100
GConst.CPU_CORE_MHZ_MAX = 10000
GConst.MOBILE_PERF_TIER_ROW_ID = {
  IOS = {
    11,
    10,
    12
  },
  Android = {
    21,
    20,
    22
  }
}
GConst.MOBILE_TIER_SOURCE = {
  FREQ = "freq",
  MEM_ANDROID = "mem_fallback",
  MEM_IOS = "mem_ios",
  UNKNOWN = "unknown"
}
GConst.FALLBACK_REASON = {
  NO_METRIC = "no_metric",
  NO_PREDICTOR = "no_predictor",
  DEVICE_INFO_UNREADY = "device_info_unready",
  PC_CPU_MATCH_MISS = "pc_cpu_match_miss",
  PC_CPU_MATCH_NO_CPU_STRING = "pc_cpu_match_no_cpu_string"
}
GConst.PAD_DIAGONAL_INCHES = 7.0
GConst.PAD_ASPECT_RATIO = 1.7777777777777777
GConst.SCREEN_ACCURACY_UNKNOWN = 0
GConst.SCREEN_ACCURACY_APPROXIMATION = 1
GConst.SCREEN_ACCURACY_TRUTH = 2
GConst.FrameRateList = {
  [1] = 30,
  [2] = 45,
  [3] = 60,
  [4] = 120
}
GConst.FRAME_RATE_UNLIMITED = 3
GConst.COLOR_BRIGHTNESS_MIN = 0.6
GConst.COLOR_BRIGHTNESS_MAX = 1.4
GConst.COLOR_SATURATION_MIN = 0.65
GConst.COLOR_SATURATION_MAX = 1.25
GConst.COLOR_SATURATION_MID = 50
GConst.COLOR_SATURATION_MID_CLAMP = 1
GConst.COLOR_CONTRAST_MIN = 0.7
GConst.COLOR_CONTRAST_MAX = 1.3
GConst.CVAR_VSYNC = "r.VSync"
GConst.CVAR_MAX_FPS = "t.MaxFPS"
GConst.CVAR_SCREEN_PERCENTAGE = "r.CustomScreenPercentage"
GConst.CVAR_OUTPUT_GAIN = "r.Color.OutputGain"
GConst.CVAR_OUTPUT_SATURATION = "r.Color.OutputSaturation"
GConst.CVAR_OUTPUT_CONTRAST = "r.Color.OutputContrast"
GConst.RESOLUTION_CONFIG_ROW_ID = 103
GConst.ScalabilityCommands = {
  "r.MotionBlurQuality",
  "r.Lumen.Reflections.HardwareRayTracing"
}
GConst.CacheInfo = {
  VERSION = 1,
  CONFLICT_ID = {}
}
GConst.DEFAULT_FALLBACK_QUALITY = 2
GConst.LOAD_DEFAULT_GREEN_MAX = 60
GConst.LOAD_DEFAULT_YELLOW_MAX = 85
GConst.EGraphicsLoadState = {
  Green = 0,
  Yellow = 1,
  Red = 2
}
GConst.LOAD_POPUP_TEXT_ID = {
  TITLE = 1010300376,
  YELLOW_CONTENT = 1010300425,
  RED_CONTENT = 1010300426,
  CONFIRM = 1000002001
}
GConst.ID_CUSTOM_MIN = 100101
GConst.ID_CUSTOM_MAX = 100199
GConst.ID_ADVANCE_MIN = 100201
GConst.ID_ADVANCE_MAX = 100299
GConst.ID_ADVANCE_MIN2 = 101001
GConst.ID_ADVANCE_MAX2 = 101099
GConst.ID_GRAPHICS_MIN = 100000
GConst.ID_GRAPHICS_MAX = 109999

function GConst.IsCustomID(id)
  return id >= GConst.ID_CUSTOM_MIN and id <= GConst.ID_CUSTOM_MAX
end

function GConst.IsAdvanceID(id)
  return id >= GConst.ID_ADVANCE_MIN and id <= GConst.ID_ADVANCE_MAX or id >= GConst.ID_ADVANCE_MIN2 and id <= GConst.ID_ADVANCE_MAX2
end

function GConst.IsGraphicsSettingID(id)
  return id >= GConst.ID_GRAPHICS_MIN and id <= GConst.ID_GRAPHICS_MAX
end

function GConst.FeatureKey(one_based_val)
  return "Feature" .. one_based_val - 1
end

GConst.DebugNames_Common = {
  [100001] = "OverallQualityPreset",
  [100004] = "Brightness",
  [100005] = "Saturation",
  [100006] = "Contrast",
  [100105] = "VFXQuality",
  [100106] = "ShadowQuality",
  [100112] = "Bloom",
  [100115] = "SceneQuality",
  [100120] = "SceneDetail"
}
GConst.DebugNames_Mobile = {
  [100102] = "FrameRateCap",
  [100110] = "AntiAliasing",
  [100119] = "ReflectionQuality"
}
GConst.DebugNames_PC = {
  [100002] = "DisplayMode",
  [100003] = "Resolution",
  [100101] = "FrameRateCap",
  [100103] = "VSync",
  [100107] = "GlobalIlluminationQuality",
  [100108] = "AmbientOcclusion",
  [100109] = "SuperResolution",
  [100111] = "MotionBlur",
  [100114] = "RayTracing",
  [100116] = "VolumetricFog",
  [100117] = "VolumetricLight",
  [100118] = "ReflectionQuality",
  [100201] = "SuperResolutionQuality",
  [100202] = "FrameGeneration",
  [100206] = "FrameGenerationRate"
}
GConst.DebugNames = {}
for k, v in pairs(GConst.DebugNames_Common) do
  GConst.DebugNames[k] = v
end
for k, v in pairs(GConst.DebugNames_Mobile) do
  GConst.DebugNames[k] = v
end
for k, v in pairs(GConst.DebugNames_PC) do
  GConst.DebugNames[k] = v
end
GConst.DebugOptionNames = {
  [100001] = {
    "UltimateQuality",
    "QualityPriority",
    "Balanced",
    "PerformancePriority",
    "UltimatePerformance",
    "Custom"
  },
  [100002] = {"Fullscreen", "Windowed"},
  [100101] = {
    "30fps",
    "60fps",
    "Unlimited"
  },
  [100102] = {
    "30fps",
    "45fps",
    "60fps"
  },
  [100103] = {"On", "Off"},
  [100105] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low"
  },
  [100106] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low"
  },
  [100107] = {
    "High",
    "Medium",
    "Low"
  },
  [100108] = {"On", "Off"},
  [100109] = {
    "DLSS",
    "XeSS",
    "TSR",
    "FSR"
  },
  [100110] = {"TAA", "FXAA"},
  [100111] = {
    "VeryHigh",
    "High",
    "Low",
    "Off"
  },
  [100112] = {"On", "Off"},
  [100114] = {"On", "Off"},
  [100115] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low"
  },
  [100116] = {"On", "Off"},
  [100117] = {"On", "Off"},
  [100118] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low"
  },
  [100119] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low"
  },
  [100120] = {
    "VeryHigh",
    "High",
    "Medium",
    "Low",
    "VeryLow"
  },
  [100201] = {
    "UltraQuality",
    "Quality",
    "Balanced",
    "Performance",
    "UltraPerformance"
  },
  [100202] = {
    "Off",
    "DLSS",
    "XeSS",
    "FSR"
  },
  [100206] = {
    "Dynamic",
    "2X",
    "3X",
    "4X",
    "5X",
    "6X"
  }
}
GConst.DebugNames_Common_CN = {
  [100001] = "\229\155\190\229\131\143\232\180\168\233\135\143",
  [100004] = "\229\155\190\229\131\143\228\186\174\229\186\166",
  [100005] = "\233\165\177\229\146\140\229\186\166",
  [100006] = "\229\175\185\230\175\148\229\186\166",
  [100105] = "\231\137\185\230\149\136\232\180\168\233\135\143",
  [100106] = "\233\152\180\229\189\177\232\180\168\233\135\143",
  [100112] = "\230\179\155\229\133\137",
  [100115] = "\229\156\186\230\153\175\232\180\168\233\135\143",
  [100120] = "\229\156\186\230\153\175\231\187\134\232\138\130"
}
GConst.DebugNames_Mobile_CN = {
  [100102] = "\229\184\167\231\142\135\228\184\138\233\153\144",
  [100110] = "\230\138\151\233\148\175\233\189\191",
  [100119] = "\229\143\141\229\176\132\232\180\168\233\135\143"
}
GConst.DebugNames_PC_CN = {
  [100002] = "\230\152\190\231\164\186\230\168\161\229\188\143",
  [100003] = "\229\136\134\232\190\168\231\142\135",
  [100101] = "\229\184\167\231\142\135\228\184\138\233\153\144",
  [100103] = "\229\158\130\231\155\180\229\144\140\230\173\165",
  [100107] = "\229\133\168\229\177\128\229\133\137\231\133\167\232\180\168\233\135\143",
  [100108] = "\231\142\175\229\162\131\229\133\137\233\129\174\232\148\189",
  [100109] = "\232\182\133\229\136\134\232\190\168\231\142\135",
  [100111] = "\229\138\168\230\128\129\230\168\161\231\179\138",
  [100114] = "\229\133\137\232\191\189",
  [100116] = "\228\189\147\231\167\175\233\155\190",
  [100117] = "\228\189\147\231\167\175\229\133\137",
  [100118] = "\229\143\141\229\176\132\232\180\168\233\135\143",
  [100201] = "\232\182\133\229\136\134\232\180\168\233\135\143",
  [100202] = "\229\184\167\231\148\159\230\136\144"
}
GConst.DebugNames_CN = {}
for k, v in pairs(GConst.DebugNames_Common_CN) do
  GConst.DebugNames_CN[k] = v
end
for k, v in pairs(GConst.DebugNames_Mobile_CN) do
  GConst.DebugNames_CN[k] = v
end
for k, v in pairs(GConst.DebugNames_PC_CN) do
  GConst.DebugNames_CN[k] = v
end
GConst.DebugOptionNames_CN = {
  [100001] = {
    "\230\158\129\232\135\180\231\148\187\232\180\168",
    "\231\148\187\232\180\168\228\188\152\229\133\136",
    "\229\157\135\232\161\161",
    "\230\128\167\232\131\189\228\188\152\229\133\136",
    "\230\158\129\232\135\180\230\128\167\232\131\189",
    "\232\135\170\229\174\154\228\185\137"
  },
  [100002] = {"\229\133\168\229\177\143", "\231\170\151\229\143\163\229\140\150"},
  [100101] = {
    "30\229\184\167",
    "60\229\184\167",
    "\230\151\160\233\153\144\229\136\182"
  },
  [100102] = {
    "30\229\184\167",
    "45\229\184\167",
    "60\229\184\167"
  },
  [100103] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100105] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100106] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100107] = {
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100108] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100109] = {
    "DLSS",
    "XeSS",
    "TSR",
    "FSR"
  },
  [100110] = {"TAA", "FXAA"},
  [100111] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\189\142",
    "\229\133\179\233\151\173"
  },
  [100112] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100114] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100115] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100116] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100117] = {"\229\188\128\229\144\175", "\229\133\179\233\151\173"},
  [100118] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100119] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142"
  },
  [100120] = {
    "\230\158\129\233\171\152",
    "\233\171\152",
    "\228\184\173",
    "\228\189\142",
    "\230\158\129\228\189\142"
  },
  [100201] = {
    "\232\182\133\233\171\152\229\147\129\232\180\168",
    "\229\147\129\232\180\168",
    "\229\157\135\232\161\161",
    "\230\128\167\232\131\189",
    "\232\182\133\233\171\152\230\128\167\232\131\189"
  },
  [100202] = {
    "\229\133\179\233\151\173",
    "DLSS",
    "XeSS",
    "FSR"
  }
}
return GConst
