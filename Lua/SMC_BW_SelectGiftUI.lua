local SMC_BW_SelectGiftUI = {}
SMC_BW_SelectGiftUI.WidgetPanelList = {
  {
    WidgetName = "UMG_SelectGift_Popup_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SelectGiftUI/UMG_SelectGift_Popup_Main.UMG_SelectGift_Popup_Main_C",
    ZOrder = 10,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SelectGiftUI/Controller/c_UMG_SelectGift_Popup_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SelectGiftUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_SelectGift_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SelectGiftUI/UMG_SelectGift_Popup.UMG_SelectGift_Popup_C",
    ZOrder = 10,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SelectGiftUI/Controller/c_UMG_SelectGift_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SelectGiftUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
SMC_BW_SelectGiftUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_SelectGift_ListCard_Character",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SelectGiftUI/UMG_SelectGift_ListCard_Character.UMG_SelectGift_ListCard_Character_C",
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SelectGiftUI/Controller/c_UMG_SelectGift_ListCard_Character"
  },
  {
    ControllerName = "UMG_SelectGift_ListCard_Weapon",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SelectGiftUI/UMG_SelectGift_ListCard_Weapon.UMG_SelectGift_ListCard_Weapon_C",
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SelectGiftUI/Controller/c_UMG_SelectGift_ListCard_Weapon"
  },
  {
    ControllerName = "UMG_SelectGift_Popup_ListItem",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SelectGiftUI/UMG_SelectGift_Popup_ListItem.UMG_SelectGift_Popup_ListItem_C",
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SelectGiftUI/Controller/c_UMG_SelectGift_Popup_ListItem"
  }
}
return SMC_BW_SelectGiftUI
