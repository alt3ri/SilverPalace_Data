local SL_Common_ObtainRareItemsPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_ObtainRareItemsPopup.value = {
  {
    SystemName = "RareItemsSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_ObtainRareItemsPopup/ModuleSystem/s_CSM_ORIP_RareItemsSystem"
  },
  {
    SystemName = "SequencePlayer",
    SystemPath = "/Module/CommonSubModule/SubModule_ObtainRareItemsPopup/ModuleSystem/s_CSM_ORIP_SequencePlayer"
  }
}
return SL_Common_ObtainRareItemsPopup
