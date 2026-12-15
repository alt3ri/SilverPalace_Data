local SMC_Common_ZombieWaveUI = {}
SMC_Common_ZombieWaveUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ReadyUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Horde/UMG_Horde_ReadyPanel.UMG_Horde_ReadyPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Horde/Controller/c_UMG_Horde_ReadyPanel",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ZombieWaveReadyUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_FightUI_Top",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Horde/UMG_Horde_HUDIntegralTop.UMG_Horde_HUDIntegralTop_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Horde/Controller/c_UMG_Horde_HUDIntegralTop",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ZombieWaveFightKill
  },
  {
    WidgetName = "UMG_SettlementUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Horde/UMG_Horde_SettleAccount_V3.UMG_Horde_SettleAccount_V3_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Horde/Controller/c_UMG_Horde_SettleAccount_New",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ZombieWaveSettlementUI
  }
}
return SMC_Common_ZombieWaveUI
