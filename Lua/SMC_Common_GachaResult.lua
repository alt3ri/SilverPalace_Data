local SMC_Common_GachaResult = {}
SMC_Common_GachaResult.WidgetPanelList = {
  {
    WidgetName = "UMG_GachaUI_ResultShow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/ResultShow/UMG_GachaUI_ResultShow.UMG_GachaUI_ResultShow_C",
    ZOrder = 1,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GachaResult,
    LuaFile = "Module/CommonSubModule/SubModule_GachaResult/Controller/c_UMG_GachaUI_ResultShow",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_GachaUI_CeremonyResultShow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/ResultShow/UMG_GachaUI_CeremonyResultShow.UMG_GachaUI_CeremonyResultShow_C",
    ZOrder = 1,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GachaResult,
    LuaFile = "Module/CommonSubModule/SubModule_GachaResult/Controller/c_UMG_GachaUI_CeremonyResultShow",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_GachaUI_ResultList_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GachaUI/ResultList/UMG_GachaUI_ResultList_New.UMG_GachaUI_ResultList_New_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_GachaResult/Controller/c_UMG_GachaUI_ResultList_New",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bExclusiveInput = true
  }
}
SMC_Common_GachaResult.EnmGachaResultState = {
  None = 0,
  PerformGachaCeremony = 1,
  PerformGachaResult = 2,
  ShowGachaCharacterMotiveList = 3,
  ShowGachaAllItemList = 4,
  EndPerformGacha = 5
}
SMC_Common_GachaResult.EDrawCountType = {Single = 1, Multi = 10}
SMC_Common_GachaResult.EItemLevelType = {
  R = 3,
  SR = 4,
  SSR = 5
}
SMC_Common_GachaResult.EnmGachaCeremonyMode = {Video = 1, Scenario = 2}
SMC_Common_GachaResult.EnmGachaCeremonyGMOverride = {
  FollowConfig = 0,
  ForceVideo = 1,
  ForceScenario = 2
}
SMC_Common_GachaResult.ScenarioCeremonyLoadTimeout = 30
SMC_Common_GachaResult.ResultItemQuality_R = "/Game/UI/Common/Atlas/Icon/GachaUI/ResultItemQuality/T_ResultItemQuality_03.T_ResultItemQuality_03"
SMC_Common_GachaResult.ResultItemQuality_SR = "/Game/UI/Common/Atlas/Icon/GachaUI/ResultItemQuality/T_ResultItemQuality_04.T_ResultItemQuality_04"
SMC_Common_GachaResult.ResultItemQuality_SSR = "/Game/UI/Common/Atlas/Icon/GachaUI/ResultItemQuality/T_ResultItemQuality_05.T_ResultItemQuality_05"
SMC_Common_GachaResult.AudioIDs = {
  Audio_Ceremony_SSR_Single = 30390,
  Audio_Ceremony_SSR_Multi = 30391,
  Audio_Ceremony_Single = 30323,
  Audio_Ceremony_Multi = 30324,
  Audio_Quality_R = 30325,
  Audio_Quality_SR = 30326,
  Audio_Quality_SSR = 30327
}
SMC_Common_GachaResult.AudioStateIDs = {Audio_Mix_On = 30311, Audio_Mix_Off = 30310}
return SMC_Common_GachaResult
