local SMC_Common_MapUI = {}
SMC_Common_MapUI.TransmitMaxDistance = 30000
SMC_Common_MapUI.TextID_TeleportNotFound = 1010700148
SMC_Common_MapUI.IndoorUIMgrClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_IndoorUIMgr")
SMC_Common_MapUI.MiniMapMgrClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_MiniMapMgr")
SMC_Common_MapUI.MapViewMgrClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MapUI_MapViewMgr")
SMC_Common_MapUI.MapTileMgrClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_MapTileMgr")
SMC_Common_MapUI.MapDuctMgrClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_MapDuctMgr")
SMC_Common_MapUI.TweenClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/lt_Common_MUI_Tween")
SMC_Common_MapUI.IconType2Class = {
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Icon] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Default"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.ViewIcon] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_ViewIcon"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.WantedNPC] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_WantedNPC"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Indoor] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Indoor"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Region] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Region"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.SubRegion] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_SubRegion"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.BorderMask] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_BorderMask"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Monster] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Monster"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.CircleRange] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_CircleRange"),
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Landmark] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Landmark")
}
SMC_Common_MapUI.TagWidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SmallMap_2K/UMG_MiniMap_Icon.UMG_MiniMap_Icon_C"
SMC_Common_MapUI.ViewIconWidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SmallMap_2K/UMG_Map_ViewIcon.UMG_Map_ViewIcon_C"
SMC_Common_MapUI.WantedNPCPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterMap/UMG_WP_WPRP_Map_PT.UMG_WP_WPRP_Map_PT_C"
SMC_Common_MapUI.RegionWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Name.UMG_BigMap_Name_C"
SMC_Common_MapUI.SubRegionWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Explore.UMG_BigMap_Explore_C"
SMC_Common_MapUI.MaskWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Mask.UMG_BigMap_Mask_C"
SMC_Common_MapUI.IndoorWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Indoor.UMG_BigMap_Indoor_C"
SMC_Common_MapUI.MonsterWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleRadarUI/UMG_BattleRadarUI_Point.UMG_BattleRadarUI_Point_C"
SMC_Common_MapUI.DuctLineWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MapUI/UMG_MapSpline.UMG_MapSpline_C"
SMC_Common_MapUI.CircleRangeWidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SmallMap_2K/UMG_MiniMap_Range.UMG_MiniMap_Range_C"
SMC_Common_MapUI.LandmarkWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_PlaceName.UMG_BigMap_PlaceName_C"
SMC_Common_MapUI.IconType2BPPath = {
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Icon] = SMC_Common_MapUI.TagWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.ViewIcon] = SMC_Common_MapUI.ViewIconWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.WantedNPC] = SMC_Common_MapUI.WantedNPCPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Indoor] = SMC_Common_MapUI.IndoorWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Region] = SMC_Common_MapUI.RegionWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.SubRegion] = SMC_Common_MapUI.SubRegionWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.BorderMask] = SMC_Common_MapUI.MaskWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Monster] = SMC_Common_MapUI.MonsterWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.CircleRange] = SMC_Common_MapUI.CircleRangeWidgetPath,
  [_SP.DataManager.DataEnumTypeConfig.TagIconType.Landmark] = SMC_Common_MapUI.LandmarkWidgetPath
}
SMC_Common_MapUI.ModuleType2IconPoolNumTable_BigMap = {
  [_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld] = {
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Icon] = 40,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.ViewIcon] = 5,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Indoor] = 2,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Region] = 5,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.SubRegion] = 10,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.BorderMask] = 2,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.CircleRange] = 1,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Landmark] = 4
  },
  [_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.WantedPoster] = {
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.WantedNPC] = 15
  }
}
SMC_Common_MapUI.ModuleType2IconPoolNumTable_MiniMap = {
  [_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld] = {
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Icon] = 15,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.ViewIcon] = 5,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Indoor] = 2,
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.CircleRange] = 1
  },
  [_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.WantedPoster] = {
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.WantedNPC] = 15
  }
}
SMC_Common_MapUI.ModuleType2IconPoolNumTable_BattleRadar = {
  [_SP.DataManager.DataEnumTypeConfig.GameLuaModuleType.BigWorld] = {
    [_SP.DataManager.DataEnumTypeConfig.TagIconType.Monster] = 15
  }
}
SMC_Common_MapUI.TagState2Class = {
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.Default] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Default"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.Teleport] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Teleport"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.WantedNPC] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_WantedNPC"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.House] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_House"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.SurroundHouse] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_SurroundHouse"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.LandmarkHouse] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_House"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.IntelHouse] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_House"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.InteriorHouse] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_House"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.UrbanMemory] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_UrbanMemory"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.Duct] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Duct"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.POITask] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_POITask"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.NPC] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_NPC"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.CollectionRegion] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_CollectionRegion"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.BigWorldEnemy] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_BigWorldEnemy"),
  [_SP.DataManager.DataEnumTypeConfig.TagStateType.IntelExpose] = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_IntelExpose")
}
SMC_Common_MapUI.ViewIconStateClass = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_ViewIcon")
SMC_Common_MapUI.MiniMapDataMode = {NormalMiniMap = 1, BattleRadar = 2}
return SMC_Common_MapUI
