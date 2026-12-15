local SMC_Common_CharacterTraining = {}
SMC_Common_CharacterTraining.AudioIDs = {
  14047,
  14458,
  14453,
  14167,
  14459,
  14460,
  14456,
  14168,
  14029,
  14457,
  14165,
  14282,
  14281,
  30032,
  14467,
  14468,
  14469,
  14002,
  30032
}
SMC_Common_CharacterTraining.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterShow_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTraining/UMG_CharacterShow_Main.UMG_CharacterShow_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTraining/Controller/c_UMG_CharacterShow_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterShow,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CharacterShow_PropList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTraining/CommonUI/UMG_CharacterShow_PropList.UMG_CharacterShow_PropList_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTraining/CommonUI/Controller/c_UMG_CharacterShow_PropList",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterShow_CharList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTraining/CommonUI/UMG_CharacterShow_CharList.UMG_CharacterShow_CharList_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTraining/CommonUI/Controller/c_UMG_CharacterShow_CharList",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_CharacterShow_Profile",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTraining/UMG_CharacterShow_Profile.UMG_CharacterShow_Profile_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTraining/Controller/c_UMG_CharacterShow_Profile",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_Common_CharacterTraining
