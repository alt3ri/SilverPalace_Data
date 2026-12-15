local SL_Common_Shop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Shop.value = {
  {
    SystemName = "MainShopSystem",
    SystemPath = "Module/CommonSubModule/SubModule_Shop/ModuleSystem/s_Common_ShopMain"
  },
  {
    SystemName = "ShopSequencePlayer",
    SystemPath = "/Module/CommonSubModule/SubModule_Shop/ModuleSystem/s_CSM_S_ShopSequencePlayer"
  }
}
return SL_Common_Shop
