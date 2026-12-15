local SL_Common_ItemExchangeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ItemExchangeUI.value = {
  {
    SystemName = "SingleExchange",
    SystemPath = "/Module/CommonSubModule/SubModule_ItemExchangeUI/ModuleSystem/s_CSM_IEUI_SingleExchange"
  },
  {
    SystemName = "MultiExchange",
    SystemPath = "/Module/CommonSubModule/SubModule_ItemExchangeUI/ModuleSystem/s_CSM_IEUI_MultiExchange"
  },
  {
    SystemName = "TreasuresPurchase",
    SystemPath = "/Module/CommonSubModule/SubModule_ItemExchangeUI/ModuleSystem/s_CSM_IEUI_TreasuresPurchase"
  }
}
return SL_Common_ItemExchangeUI
