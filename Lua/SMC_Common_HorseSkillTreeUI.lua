local SMC_Common_HorseSkillTreeUI = {}
SMC_Common_HorseSkillTreeUI.ViewModelPath = "/Game/UI/CommonSubModule/SM_Common_HorseSkillTreeUI/VM_Common_WorldSkillTreeUI.VM_Common_WorldSkillTreeUI_C"
SMC_Common_HorseSkillTreeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_VehicleTalTreeUI_InfoPlane",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_VehicleUI/VehicleTalTreeUI/UMG_VehicleTalTreeUI_InfoPlane.UMG_VehicleTalTreeUI_InfoPlane_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HorseSkillTreeUI/Controller/c_UMG_VehicleTalTreeUI_InfoPlane",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.VehicleUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
return SMC_Common_HorseSkillTreeUI
