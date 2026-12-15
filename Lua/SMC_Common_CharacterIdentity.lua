local SMC_Common_CharacterIdentity = {}
SMC_Common_CharacterIdentity.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterIdentity",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_V2.UMG_CharacterIdentity_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_V2"
  },
  {
    WidgetName = "UMG_CharacterIdentity_ViewPortrait",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_ViewPortrait.UMG_CharacterIdentity_ViewPortrait_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_ViewPortrait",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_CharacterIdentity_Enhance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_Enhance.UMG_CharacterIdentity_Enhance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_Enhance",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterIdentity_UpgradeUI",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CharacterIdentity_Ascend",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_Ascend.UMG_CharacterIdentity_Ascend_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_Ascend",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterIdentity_UpgradeUI",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CharacterIdentity_UpgradeUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_UpgradeUI.UMG_CharacterIdentity_UpgradeUI_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_UpgradeUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_CharacterIdentity_Popup_Upgrade",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_Popup_Upgrade.UMG_CharacterIdentity_Popup_Upgrade_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_Popup_Upgrade",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterTalent_ViewSkill",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterTalent_ViewSkill.UMG_CharacterTalent_ViewSkill_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterTalent_ViewSkill",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
return SMC_Common_CharacterIdentity
