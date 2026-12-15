local SMC_Common_CommonMaskingUI = {}
SMC_Common_CommonMaskingUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_Bg",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_Common_Bg_Loading.UMG_Common_Bg_Loading_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CommonMaskingUI/Controller/c_UMG_Common_Bg",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CommonMaskingUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block
  }
}
return SMC_Common_CommonMaskingUI
