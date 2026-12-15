local SMC_Common_CharacterEquipment = {}
SMC_Common_CharacterEquipment.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterEquipment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_New.UMG_CharacterEquipment_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment"
  },
  {
    WidgetName = "UMG_CharacterEquipment_Assembly",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Assembly.UMG_CharacterEquipment_Assembly_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Assembly",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipment_Enchant",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Enchant.UMG_CharacterEquipment_Enchant_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Enchant",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterEquipment_CraftMain"
  },
  {
    WidgetName = "UMG_CharacterEquipment_CraftMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_CraftMain.UMG_CharacterEquipment_CraftMain_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_CraftMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CharacterEquipment_Refine",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Refine.UMG_CharacterEquipment_Refine_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Refine",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    ParentWidgetName = "UMG_CharacterEquipment_CraftMain"
  },
  {
    WidgetName = "UMG_CharacterEquipment_Popup_Upgrade",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Popup_Upgrade.UMG_CharacterEquipment_Popup_Upgrade_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Popup_Upgrade",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipment_Popup_Refine",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Popup_Refine.UMG_CharacterEquipment_Popup_Refine_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Popup_Refine",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipment_Popup_InsRules",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Popup_InsRules.UMG_CharacterEquipment_Popup_InsRules_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Popup_InsRules",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipment_Enchant_CharSelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Enchant_CharSelect.UMG_CharacterEquipment_Enchant_CharSelect_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Enchant_CharSelect",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipment_AcquireEntry",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_AcquireEntry.UMG_CharacterEquipment_AcquireEntry_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_AcquireEntry"
  },
  {
    WidgetName = "UMG_CharacterEquipment_Popup_ReplaceEntry",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Popup_ReplaceEntry.UMG_CharacterEquipment_Popup_ReplaceEntry_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Popup_ReplaceEntry"
  }
}
SMC_Common_CharacterEquipment.DynamicWidgetList = {
  {
    ControllerName = "UMG_CharacterEquipment_Entry",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipment/UMG_CharacterEquipment_Entry.UMG_CharacterEquipment_Entry_C",
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipment/Controller/c_UMG_CharacterEquipment_Entry"
  }
}
SMC_Common_CharacterEquipment.EquipCraftTabEnum = {
  {
    Value = 1,
    LocalizationKey = 1011900004,
    IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Details.T_CharShow_Tab_Details",
    Name = "DETAIL"
  },
  {
    Value = 2,
    LocalizationKey = 1011900005,
    IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Refined.T_CharShow_Tab_Refined",
    Name = "REFINE"
  },
  {
    Value = 3,
    LocalizationKey = 1011900006,
    IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CharacterShow/Tab/T_CharShow_Tab_Enchant.T_CharShow_Tab_Enchant",
    Name = "ENHANCE"
  }
}
SMC_Common_CharacterEquipment.EquipEnhanceMatRareFilter = {
  {Rare = 4, KeyTran = 1011900033},
  {Rare = 3, KeyTran = 1011900034},
  {Rare = 2, KeyTran = 1011900035}
}
SMC_Common_CharacterEquipment.EquipInfoClass = "Module/CommonSubModule/SubModule_CharacterEquipment/EquipInfo/It_CSM_CE_EquipInfo"
SMC_Common_CharacterEquipment.EquipSlotClass = "Module/CommonSubModule/SubModule_CharacterEquipment/EquipInfo/It_CSM_CE_EquipSlot"
SMC_Common_CharacterEquipment.EquipMainClass = "Module/CommonSubModule/SubModule_CharacterEquipment/EquipInfo/It_CSM_CE_EquipMain"
SMC_Common_CharacterEquipment.IconPath = {
  AttributeIconPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"
}
SMC_Common_CharacterEquipment.RefineState = {
  UnRefine = 0,
  Refineing = 3,
  RefineMax = 5
}
return SMC_Common_CharacterEquipment
