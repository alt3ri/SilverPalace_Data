local SMC_BW_HuntSettlementUI = {}
SMC_BW_HuntSettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HuntFlowUI_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntFlowUI/UMG_HuntFlowUI_Settlement.UMG_HuntFlowUI_Settlement_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntSettlementUI/Controller/c_UMG_HuntFlowUI_Settlement",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HuntSettlementUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_HuntFlowUI_KillBossAvatar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntFlowUI/UMG_HuntFlowUI_KillBossAvatar.UMG_HuntFlowUI_KillBossAvatar_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntSettlementUI/Controller/c_UMG_HuntFlowUI_KillBossAvatar"
  }
}
return SMC_BW_HuntSettlementUI
