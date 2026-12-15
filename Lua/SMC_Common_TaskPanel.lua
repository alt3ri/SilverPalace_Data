local SMC_Common_TaskPanel = {}
SMC_Common_TaskPanel.WidgetPanelList = {
  {
    WidgetName = "UMG_TaskMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskSystem/UMG_TaskMain_Panel.UMG_TaskMain_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TaskPanel/Controller/c_UMG_TaskMain",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Task_Container",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskSystem/UMG_Task_Container.UMG_Task_Container_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TaskPanel/Controller/c_UMG_Task_Container",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskPanel,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_TaskPanel
