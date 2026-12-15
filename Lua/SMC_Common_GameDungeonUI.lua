local SMC_Common_GameDungeonUI = {}
SMC_Common_GameDungeonUI.WidgetPanelList = {
  {
    WidgetName = "UMG_DungeonsMainUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_Main.UMG_Dungeon_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonUI/Controller/c_UMG_Dungeon_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsFightUI
  },
  {
    WidgetName = "UMG_Dungeon_Task",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_Task.UMG_Dungeon_Task_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonUI/Controller/c_UMG_Dungeon_Task",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Dungeon_Task
  },
  {
    WidgetName = "UMG_Dungeon_Popup_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_Popup_New.UMG_Dungeon_Popup_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonUI/Controller/c_UMG_Dungeon_Popup_New",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsRewardConfirmUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterTrial_QuickBtn",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_CharacterTrial_QuickBtn.UMG_CharacterTrial_QuickBtn_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonUI/Controller/c_UMG_CharacterTrial_QuickBtn",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTrialQuickBtn
  },
  {
    WidgetName = "UMG_Dungeon_SelectReward_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_SelectReward_Popup.UMG_Dungeon_SelectReward_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonUI/Controller/c_UMG_Dungeon_SelectReward_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsSelectRewardUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_GameDungeonUI.AudioIDs = {
  14057,
  14033,
  14055,
  14056
}
SMC_Common_GameDungeonUI.RewardTextList = {
  1010610032,
  1010610033,
  1010610034,
  1010610035,
  1010610036
}
return SMC_Common_GameDungeonUI
