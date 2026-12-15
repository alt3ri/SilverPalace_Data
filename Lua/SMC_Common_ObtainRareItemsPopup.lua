local SMC_Common_ObtainRareItemsPopup = {}
SMC_Common_ObtainRareItemsPopup.WidgetPanelList = {
  {
    WidgetName = "UMG_ObtainRareItem_Popup_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ObtainRareItem/UMG_ObtainRareItem_Popup_New.UMG_ObtainRareItem_Popup_New_C",
    ZOrder = 3,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ObtainRareItems,
    LuaFile = "Module/CommonSubModule/SubModule_ObtainRareItemsPopup/Controller/c_UMG_ObtainRareItem_Popup_New",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bExclusiveInput = true
  }
}
SMC_Common_ObtainRareItemsPopup.EItemLevelType = {
  R = 3,
  SR = 4,
  SSR = 5
}
SMC_Common_ObtainRareItemsPopup.LocID = {ConvertAward_View = 1970000014, ExtraAward_View = 1970000015}
SMC_Common_ObtainRareItemsPopup.AudioIDs = {Audio_Stop_AcquireBGM = 13007, Audio_Stop_OnClose = 120022}
SMC_Common_ObtainRareItemsPopup.AudioStateIDs = {Audio_Mix_On = 30309, Audio_Mix_Off = 30310}
SMC_Common_ObtainRareItemsPopup.AudioCharacterIDs = {Audio_Character_Min = 500001, Audio_Character_Max = 600000}
return SMC_Common_ObtainRareItemsPopup
