local SMC_Common_Map = {}
SMC_Common_Map.MapStatusClass = _SP.MakeClass("/Module/CommonSubModule/SubModule_Map/ModuleSystem/lt_Common_Map_MapStatus")
SMC_Common_Map.FixedSystemIndex = -1
SMC_Common_Map.TrackType2Class = {
  [_SP.DataManager.DataEnumTypeConfig.MapTrackType.MapTag] = _SP.MakeClass("Module/CommonSubModule/SubModule_Map/ModuleSystem/Track/lt_Common_Map_NetTrack"),
  [_SP.DataManager.DataEnumTypeConfig.MapTrackType.Task] = _SP.MakeClass("Module/CommonSubModule/SubModule_Map/ModuleSystem/Track/lt_Common_Map_TrackBase"),
  [_SP.DataManager.DataEnumTypeConfig.MapTrackType.NPC] = _SP.MakeClass("Module/CommonSubModule/SubModule_Map/ModuleSystem/Track/lt_Common_Map_TrackBase")
}
SMC_Common_Map.NoUseMiniGridLayers = {
  [_SP.DataManager.DataEnumTypeConfig.MapLayerType.Monster] = true
}
return SMC_Common_Map
