local SMC_Common_Popup = {}
SMC_Common_Popup.WidgetPanelList = {
  {
    WidgetName = "UMG_Popup_Dialog",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_Decision.UMG_Popup_Decision_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_Description",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Popup_Description_Download",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_Decision_Download.UMG_Popup_Decision_Download_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_Description_Download",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Popup_Description_PaymentDue",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_Decision_PaymentDue.UMG_Popup_Decision_PaymentDue_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_Description_PaymentDue",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Common_Popup_Details_Large",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_Popup_Details_Large.UMG_Common_Popup_Details_Large_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_Popup_Details_Large",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_DungeonsExitDialog",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Dungeon_FightExit.UMG_Dungeon_FightExit_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Dungeon_FightExit",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ExitDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Common_Toast",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_Toast.UMG_Common_Toast_C",
    ZOrder = 8,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_Toast",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonToast,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Common_ToastArea",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_ToastArea.UMG_Common_ToastArea_C",
    ZOrder = 8,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_ToastArea"
  },
  {
    WidgetName = "UMG_Popup_ReconnectUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_ReconnectTips.UMG_Common_ReconnectTips_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_ReconnectTips",
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_Popup_Compose",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_Compose.UMG_Popup_Compose_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_Compose"
  },
  {
    WidgetName = "UMG_StaminaCurrency",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_StaminaCurrency.UMG_StaminaCurrency_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_StaminaCurrency",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Popup_PropsTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_PropsTipsV2.UMG_Popup_PropsTipsV2_C",
    ZOrder = 5,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_PropsTipsV2",
    bExclusiveInput = true,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonPropsTips,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "WBP_Common_Strength_Tip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/WBP_Common_Strength_Tip.WBP_Common_Strength_Tip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_WBP_Common_Strength_Tip"
  },
  {
    WidgetName = "UMG_Popup_ReviveTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_ReviveTips.UMG_Popup_ReviveTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_ReviveTips",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PopupReviveTips,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Common_AnnotationPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_AnnotationPopup.UMG_Common_AnnotationPopup_C",
    ZOrder = 4,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_AnnotationPopup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AnnotationPopup,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_Common_GetAwayFromStuck",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Common_GetAwayFromStuck.UMG_Common_GetAwayFromStuck_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_GetAwayFromStuck",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GetAwayFromStuck
  },
  {
    WidgetName = "UMG_Common_ItemTooltip_Equipment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/ItemToolTip/UMG_Common_ItemTooltip_Equipment.UMG_Common_ItemTooltip_Equipment_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_ItemTooltip_Equipment"
  },
  {
    WidgetName = "UMG_Popup_GuideUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_GuideUI.UMG_Popup_GuideUI_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_GuideUI"
  },
  {
    WidgetName = "UMG_Popup_Confirm_Text",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_Confirm_Text.UMG_Popup_Confirm_Text_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_Confirm_Text"
  },
  {
    WidgetName = "UMG_Popup_CountSelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Popup/UMG_Popup_CountSelect.UMG_Popup_CountSelect_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_CountSelect",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonDialog,
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_Popup.CurrencyListPath = {
  UMG_Common_CurrencyList = {
    WidgetName = "UMG_Common_CurrencyList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_Common_CurrencyList.UMG_Common_CurrencyList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_CurrencyList",
    SystemName = "CurrencyList",
    bBindingDebug = true
  }
}
SMC_Common_Popup.ItemTooltipPath = {
  UMG_Common_ItemTooltip_Equipment = {
    WidgetName = "UMG_Common_ItemTooltip_Equipment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/ItemToolTip/UMG_Common_ItemTooltip_Equipment.UMG_Common_ItemTooltip_Equipment_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Common_ItemTooltip_Equipment"
  }
}
SMC_Common_Popup.ShowToastTime = 3
SMC_Common_Popup.ShowToastsTime = 1.5
SMC_Common_Popup.ScenarioOptionOutOption = 0.25
SMC_Common_Popup.AudioIDs = {14029}
SMC_Common_Popup.DefaultErrorCodeTransID = 1000012149
return SMC_Common_Popup
