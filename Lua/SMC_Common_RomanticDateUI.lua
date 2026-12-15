local SMC_Common_RomanticDateUI = {}
SMC_Common_RomanticDateUI.WidgetPanelList = {
  {
    WidgetName = "SubModule_AffinityU_Travel_Together_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/Common/SubModule_AffinityU_Travel_Together_Tips.SubModule_AffinityU_Travel_Together_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RomanticDateUI/Controller/C_SubModule_AffinityU_Travel_Together_Tips",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RomanticDateUI,
    InputBindingList = {
      {
        LogicKey = "LK_None",
        bListenRawPhysicalKey = true,
        bCutOffInput = true
      }
    }
  }
}
return SMC_Common_RomanticDateUI
