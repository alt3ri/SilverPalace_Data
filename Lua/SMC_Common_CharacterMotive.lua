local SMC_Common_CharacterMotive = {}
SMC_Common_CharacterMotive.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterMotive",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive.UMG_CharacterMotive_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false
  },
  {
    WidgetName = "UMG_CharacterMotive_Main",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Main.UMG_CharacterMotive_Main_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Main",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_Popup_InsRules",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Popup_InsRules.UMG_CharacterMotive_Popup_InsRules_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Popup_InsRules",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_UpgradeUI",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_UpgradeUI.UMG_CharacterMotive_UpgradeUI_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_UpgradeUI",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_Ascend",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Ascend.UMG_CharacterMotive_Ascend_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Ascend",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterMotive_UpgradeUI"
  },
  {
    WidgetName = "UMG_CharacterMotive_SpecialTraining",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_SpecialTraining.UMG_CharacterMotive_SpecialTraining_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_SpecialTraining",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterMotive_UpgradeUI"
  },
  {
    WidgetName = "UMG_CharacterMotive_EmpathyLink",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_EmpathyLink.UMG_CharacterMotive_EmpathyLink_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_EmpathyLink",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterMotive_UpgradeUI"
  },
  {
    WidgetName = "UMG_CharacterMotive_Enhance",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Enhance.UMG_CharacterMotive_Enhance_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Enhance",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterMotive_UpgradeUI"
  },
  {
    WidgetName = "UMG_CharacterMotive_Popup_Upgrade",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Popup_Upgrade.UMG_CharacterMotive_Popup_Upgrade_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Popup_Upgrade",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_Popup_EmpathyLink",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Popup_EmpathyLink.UMG_CharacterMotive_Popup_EmpathyLink_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Popup_EmpathyLink",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_Popup_SpecialTraining",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_Popup_SpecialTraining.UMG_CharacterMotive_Popup_SpecialTraining_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_Popup_SpecialTraining",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterMotive_ShowCard",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterMotive/UMG_CharacterMotive_ShowCard.UMG_CharacterMotive_ShowCard_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterMotive/Controller/c_UMG_CharacterMotive_ShowCard",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
SMC_Common_CharacterMotive.MotiveInfoClass = "Module/CommonSubModule/SubModule_CharacterMotive/MotiveInfo/It_CSM_CM_MotiveInfo"
SMC_Common_CharacterMotive.MotiveCardClass = "Module/CommonSubModule/SubModule_CharacterMotive/MotiveInfo/It_CSM_CM_MotiveCard"
SMC_Common_CharacterMotive.EnhanceMatRareFilter = {
  {Rare = 5, KeyTran = 1010900132},
  {Rare = 4, KeyTran = 1010900125},
  {Rare = 3, KeyTran = 1010900126},
  {Rare = 2, KeyTran = 1010900127}
}
SMC_Common_CharacterMotive.MotiveUpgradeTabConfig = {
  [1] = {
    LocalizationKey = 1010900018,
    IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Enhance.T_CharShow_Tab_Enhance"
  },
  [2] = {
    LocalizationKey = 1010900039,
    IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Superimposition.T_CharShow_Tab_Superimposition"
  }
}
return SMC_Common_CharacterMotive
