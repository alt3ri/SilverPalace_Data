local SL_Common_ItemsidePanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ItemsidePanel.value = {
  {
    SystemName = "NormalItemGet",
    SystemPath = "/Module/CommonSubModule/SubModule_ItemsidePanel/ModuleSystem/s_CSM_IP_NormalItemGet"
  },
  {
    SystemName = "PreciousItemGet",
    SystemPath = "/Module/CommonSubModule/SubModule_ItemsidePanel/ModuleSystem/s_CSM_IP_PreciousItemGet"
  }
}
return SL_Common_ItemsidePanel
