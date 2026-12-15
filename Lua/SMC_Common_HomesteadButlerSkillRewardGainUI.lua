local SMC_Common_HomesteadButlerSkillRewardGainUI = {}
SMC_Common_HomesteadButlerSkillRewardGainUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Benefits_Reward_Claim_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/ButlerSk_Benefits/UMG_Benefits_Reward_Claim_Panel.UMG_Benefits_Reward_Claim_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillRewardGainUI/Controller/c_UMG_Benefits_Reward_Claim_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadButlerSkillRewardGainUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ButlerRewardSweepMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/Main/UMG_DetectiveGuideUI_MainPanel_V2.UMG_DetectiveGuideUI_MainPanel_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillRewardGainUI/Controller/c_UMG_ButlerRewardSweepMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_ButlerRewardSweepTab",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/CharacterGuideBook/UMG_DetectiveGuideUI_CharacterGuideBook.UMG_DetectiveGuideUI_CharacterGuideBook_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillRewardGainUI/Controller/c_UMG_ButlerRewardSweepTab"
  },
  {
    WidgetName = "UMG_ButlerRewardSweepList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/Common/UMG_DetectiveGuideUI_Common_List_V2.UMG_DetectiveGuideUI_Common_List_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillRewardGainUI/Controller/c_UMG_ButlerRewardSweepList"
  },
  {
    WidgetName = "UMG_HouseWeeklyDetails",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/ButlerSk_Benefits/UMG_DungeonLevelSelectUI_Main_Realty.UMG_DungeonLevelSelectUI_Main_Realty_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillRewardGainUI/Controller/c_UMG_ButlerWeeklyDetails",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  }
}
return SMC_Common_HomesteadButlerSkillRewardGainUI
