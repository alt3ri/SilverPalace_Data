local SMC_Common_ItemComposeUI = {}
SMC_Common_ItemComposeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ItemCompose",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemComposeUI/UMG_ItemCompose.UMG_ItemCompose_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemComposeUI/Controller/c_UMG_ItemCompose_New",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ItemComposeUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_MaterialChoice",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemComposeUI/UMG_MaterialChoice.UMG_MaterialChoice_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_ItemComposeUI/Controller/c_UMG_MaterialChoice",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_ItemComposeUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_CompositeOptions_Slider",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemComposeUI/UMG_CompositeOptions_Slider.UMG_CompositeOptions_Slider_C",
    LuaFile = "Module/CommonSubModule/SubModule_ItemComposeUI/Controller/c_UMG_CompositeOptions_Slider"
  },
  {
    ControllerName = "UMG_MaterialChoiceDisplay",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemComposeUI/UMG_MaterialChoiceDisplay.UMG_MaterialChoiceDisplay_C",
    LuaFile = "Module/CommonSubModule/SubModule_ItemComposeUI/Controller/c_UMG_MaterialChoiceDisplay"
  }
}
SMC_Common_ItemComposeUI.ECompositeState = {
  None = 0,
  CanSynthesized = 1,
  UnLocked = 2,
  LimitReached = 3,
  InsufficientMaterials = 4,
  InsufficientCurrency = 5,
  NotChosen = 6
}
SMC_Common_ItemComposeUI.ECompositeSimpleState = {
  None = 0,
  CanSynthesized = 1,
  UnSynthesized = 2,
  UnLocked = 3
}
return SMC_Common_ItemComposeUI
