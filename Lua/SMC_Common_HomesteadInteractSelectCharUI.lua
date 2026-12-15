local SMC_Common_HomesteadInteractSelectCharUI = {}
SMC_Common_HomesteadInteractSelectCharUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BigWorld_InteractingObject_MultiList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InteractingObject_2K/UMG_BigWorld_InteractingObject_MultiList.UMG_BigWorld_InteractingObject_MultiList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadDecorationUI/SubModule_HomesteadInteractSelectCharUI/Controller/c_UMG_RealtySystem_CharacterSelect_InteractList",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadInteractSelectCharUI,
    InputBindingList = {
      {
        LogicKey = "LK_Key_MouseWheel"
      },
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_HomesteadInteractSelectCharUI.Stage2RichText = {
  [1] = "icon_affinitylvl_low",
  [2] = "icon_affinitylvl_mid",
  [3] = "icon_affinitylvl_high"
}
return SMC_Common_HomesteadInteractSelectCharUI
