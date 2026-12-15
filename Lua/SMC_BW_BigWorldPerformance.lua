local SMC_BW_BigWorldPerformance = {}
SMC_BW_BigWorldPerformance.WidgetPanelList = {
  {
    WidgetName = "UMG_BigWorld_TimePass",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_BigWorldPerformance/UMG_BigWorld_TimePass.UMG_BigWorld_TimePass_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/Controller/c_UMG_BigWorld_TimePass",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigWorldPerformance,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_BigWorld_ProactiveTimeManagement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_BigWorldPerformance/UMG_BigWorld_ProactiveTimeManagement.UMG_BigWorld_ProactiveTimeManagement_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/Controller/c_UMG_BigWorld_ProactiveTimeManagement",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GameTimeControlUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LeftAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_BW_BigWorldPerformance.MaxPushHour = 48
SMC_BW_BigWorldPerformance.RandomWeatherIconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/BigWorldPerformance/ProactiveTimeManagement/icon_hud_RandomWeather.icon_hud_RandomWeather"
return SMC_BW_BigWorldPerformance
