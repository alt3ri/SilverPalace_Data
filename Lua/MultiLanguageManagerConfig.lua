local MultiLanguageManagerConfig = {}
MultiLanguageManagerConfig.LanguageType = {
  c_de = "c_de",
  c_en = "c_en",
  c_es = "c_es",
  c_fr = "c_fr",
  c_id = "c_id",
  c_ja = "c_ja",
  c_ko = "c_ko",
  c_pt = "c_pt",
  c_ru = "c_ru",
  c_th = "c_th",
  c_vi = "c_vi",
  c_zh = "c_zh",
  c_zhhk = "c_zhhk",
  c_zhtw = "c_zhtw"
}
MultiLanguageManagerConfig.Full2Short = {}
MultiLanguageManagerConfig.Full2Short.Chinese = MultiLanguageManagerConfig.LanguageType.c_zh
MultiLanguageManagerConfig.Full2Short.ChineseHK = MultiLanguageManagerConfig.LanguageType.c_zhhk
MultiLanguageManagerConfig.Full2Short.ChineseTW = MultiLanguageManagerConfig.LanguageType.c_zhtw
MultiLanguageManagerConfig.Full2Short.English = MultiLanguageManagerConfig.LanguageType.c_en
MultiLanguageManagerConfig.Full2Short.French = MultiLanguageManagerConfig.LanguageType.c_fr
MultiLanguageManagerConfig.Full2Short.German = MultiLanguageManagerConfig.LanguageType.c_de
MultiLanguageManagerConfig.Full2Short.Indonesian = MultiLanguageManagerConfig.LanguageType.c_id
MultiLanguageManagerConfig.Full2Short.Japanese = MultiLanguageManagerConfig.LanguageType.c_ja
MultiLanguageManagerConfig.Full2Short.Korean = MultiLanguageManagerConfig.LanguageType.c_ko
MultiLanguageManagerConfig.Full2Short.Portuguese = MultiLanguageManagerConfig.LanguageType.c_pt
MultiLanguageManagerConfig.Full2Short.Russian = MultiLanguageManagerConfig.LanguageType.c_ru
MultiLanguageManagerConfig.Full2Short.Spanish = MultiLanguageManagerConfig.LanguageType.c_es
MultiLanguageManagerConfig.Full2Short.Thai = MultiLanguageManagerConfig.LanguageType.c_th
MultiLanguageManagerConfig.Full2Short.Vietnamese = MultiLanguageManagerConfig.LanguageType.c_vi
MultiLanguageManagerConfig.Short2Full = {}
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_de] = "German"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_en] = "English"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_es] = "Spanish"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_fr] = "French"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_id] = "Indonesian"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_ja] = "Japanese"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_ko] = "Korean"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_pt] = "Portuguese"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_ru] = "Russian"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_th] = "Thai"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_vi] = "Vietnamese"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_zh] = "Chinese"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_zhhk] = "ChineseHK"
MultiLanguageManagerConfig.Short2Full[MultiLanguageManagerConfig.LanguageType.c_zhtw] = "ChineseTW"
MultiLanguageManagerConfig.ScenarioChapterTablePrefix = "c_scenario_chapter"
MultiLanguageManagerConfig.ScenarioChapterIds = {
  "000",
  "001",
  "002",
  "300",
  "400",
  "500",
  "600",
  "700",
  "702",
  "703",
  "800",
  "801",
  "802",
  "900",
  "999",
  "401",
  "701"
}
return MultiLanguageManagerConfig
