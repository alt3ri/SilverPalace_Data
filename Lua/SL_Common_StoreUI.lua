local SL_Common_StoreUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_StoreUI.value = {
  {
    SystemName = "CommonSys",
    SystemPath = "/Module/CommonSubModule/SubModule_StoreUI/ModuleSystem/s_CSM_SUI_StoreUI_Common"
  },
  {
    SystemName = "PopupGiftSys",
    SystemPath = "/Module/CommonSubModule/SubModule_StoreUI/ModuleSystem/s_CSM_SUI_PurchasePopupGift"
  },
  {
    SystemName = "PopUpExchangeSys",
    SystemPath = "/Module/CommonSubModule/SubModule_StoreUI/ModuleSystem/s_CSM_SUI_PurchasePopUpExchange"
  }
}
return SL_Common_StoreUI
