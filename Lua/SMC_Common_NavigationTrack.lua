local SMC_Common_NavigationTrack = {}
SMC_Common_NavigationTrack.WidgetPanelList = {
  {
    WidgetName = "UMG_Navigation_TrackPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NavigationTrack/UMG_Navigation_TrackPanel.UMG_Navigation_TrackPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_Navigation_TrackPanel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.NavigationTrack
  }
}
SMC_Common_NavigationTrack.NavObjectType2TrackStateClass = {
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.FunctionalNPC] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Default"),
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.Puzzle] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Default"),
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.House] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_House"),
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.Teleport] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Teleport"),
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.UrbanMemory] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_UrbanMemory"),
  [_SP.DataManager.DataEnumTypeConfig.TrackStateType.Duct] = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Duct")
}
SMC_Common_NavigationTrack.AudioIDs = {14314}
SMC_Common_NavigationTrack.MediumPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RadarUI/T_ScreenTipsBg_Medium.T_ScreenTipsBg_Medium"
SMC_Common_NavigationTrack.SmallPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RadarUI/T_ScreenTipsBg_Small.T_ScreenTipsBg_Small"
SMC_Common_NavigationTrack.BigPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RadarUI/T_ScreenTipsBg.T_ScreenTipsBg"
return SMC_Common_NavigationTrack
