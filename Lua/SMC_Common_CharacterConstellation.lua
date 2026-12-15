local SMC_Common_CharacterConstellation = {}
SMC_Common_CharacterConstellation.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterConstellation",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterConstellation/UMG_CharacterConstellation.UMG_CharacterConstellation_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterConstellation/Controller/c_UMG_CharacterConstellation"
  },
  {
    WidgetName = "UMG_CharacterConstellation_DetailsScream",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterConstellation/UMG_CharacterConstellation_DetailsScream.UMG_CharacterConstellation_DetailsScream_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterConstellation/Controller/c_UMG_CharacterConstellation_DetailsScream",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
SMC_Common_CharacterConstellation.ActiveConstellationNumPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Constellation/Icon/T_Constellation_Activated_Num_%d.T_Constellation_Activated_Num_%d"
SMC_Common_CharacterConstellation.NotActiveConstellationNumPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Constellation/Icon/T_Constellation_NotActivated_Num_%d.T_Constellation_NotActivated_Num_%d"
SMC_Common_CharacterConstellation.ShadowConstellationNumPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Constellation/Icon/T_Constellation_Shadow_Num_%d.T_Constellation_Shadow_Num_%d"
SMC_Common_CharacterConstellation.ActiveConstellationIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Constellation/Icon/T_Constellation_Icon_Activated_%d.T_Constellation_Icon_Activated_%d"
SMC_Common_CharacterConstellation.NotActiveConstellationIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Constellation/Icon/T_Constellation_Icon_NotActivated_%d.T_Constellation_Icon_NotActivated_%d"
SMC_Common_CharacterConstellation.DataAssetConfigPath = "/Game/LogicRes/Configs/DataAsset/Constellation/DA_ConstellationConfig.DA_ConstellationConfig"
return SMC_Common_CharacterConstellation
