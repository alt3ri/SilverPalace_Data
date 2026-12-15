local SL_BW_UrbanMemoryUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_UrbanMemoryUI.value = {
  {
    SystemName = "UrbanMemorySubmitSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/ModuleSystem/s_BW_CUI_UrbanMemorySubmitSystem"
  },
  {
    SystemName = "UrbanMemoryObtainItemsUISystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/ModuleSystem/s_BW_UMUI_UrbanMemoryObtainItemsUISystem"
  }
}
return SL_BW_UrbanMemoryUI
