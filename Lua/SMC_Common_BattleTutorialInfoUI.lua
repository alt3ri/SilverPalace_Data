local SMC_Common_BattleTutorialInfoUI = {}
SMC_Common_BattleTutorialInfoUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BattleTutorialInfo_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleTutorialInfoUI/UMG_BattleTutorialInfo_Main.UMG_BattleTutorialInfo_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BattleTutorialInfoUI/Controller/c_UMG_BattleTutorialInfo_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleTutorialInfoUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_BattleTutorialInfoUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_BattleTutorialInfo_MoveList",
    WidgetNameInWidgetTree = "UMG_BattleTutorialInfo_MoveList",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleTutorialInfoUI/UMG_BattleTutorialInfo_MoveList.UMG_BattleTutorialInfo_MoveList_C",
    LuaFile = "Module/CommonSubModule/SubModule_BattleTutorialInfoUI/Controller/c_UMG_BattleTutorialInfo_MoveList",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    ControllerName = "UMG_BattleTutorialInfo_ElementAbnormal",
    WidgetNameInWidgetTree = "UMG_BattleTutorialInfo_ElementAbnormal",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleTutorialInfoUI/UMG_BattleTutorialInfo_ElementAbnormal.UMG_BattleTutorialInfo_ElementAbnormal_C",
    LuaFile = "Module/CommonSubModule/SubModule_BattleTutorialInfoUI/Controller/c_UMG_BattleTutorialInfo_ElementAbnormal"
  },
  {
    ControllerName = "UMG_BattleTutorialInfo_EnemyInfo",
    WidgetNameInWidgetTree = "UMG_BattleTutorialInfo_EnemyInfo",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleTutorialInfoUI/UMG_BattleTutorialInfo_EnemyInfo.UMG_BattleTutorialInfo_EnemyInfo_C",
    LuaFile = "Module/CommonSubModule/SubModule_BattleTutorialInfoUI/Controller/c_UMG_BattleTutorialInfo_EnemyInfo"
  },
  {
    ControllerName = "UMG_Tutorial_Media",
    WidgetNameInWidgetTree = "UMG_Tutorial_Media",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Tutorial/UMG_Tutorial_Media.UMG_Tutorial_Media_C",
    LuaFile = "Module/CommonSubModule/SubModule_Tutorial/Controller/c_UMG_Tutorial_Media"
  }
}
SMC_Common_BattleTutorialInfoUI.TextID = {
  Title = 1010100025,
  TabMoveList = 1030000410,
  TabElement = 1600007002,
  TabReactor = 1862100026,
  TabWeakness = 1862100020,
  TabEnemy = 1010600047,
  EnemyTips = 1010600047
}
SMC_Common_BattleTutorialInfoUI.TabList = {
  {
    TextID = SMC_Common_BattleTutorialInfoUI.TextID.TabMoveList,
    Page = "MoveList"
  },
  {
    TextID = SMC_Common_BattleTutorialInfoUI.TextID.TabElement,
    Page = "ElementAbnormal"
  },
  {
    TextID = SMC_Common_BattleTutorialInfoUI.TextID.TabReactor,
    Page = "Media",
    GuideGroup = "Reactor"
  },
  {
    TextID = SMC_Common_BattleTutorialInfoUI.TextID.TabWeakness,
    Page = "Media",
    GuideGroup = "Weakness"
  },
  {
    TextID = SMC_Common_BattleTutorialInfoUI.TextID.TabEnemy,
    Page = "EnemyInfo"
  }
}
SMC_Common_BattleTutorialInfoUI.EnemyTipsTextID = SMC_Common_BattleTutorialInfoUI.TextID.EnemyTips
SMC_Common_BattleTutorialInfoUI.PageByName = {
  MoveList = {
    Name = "MoveList",
    WidgetName = "UMG_BattleTutorialInfo_MoveList",
    OwnController = true,
    SwitcherIndex = 0
  },
  ElementAbnormal = {
    Name = "ElementAbnormal",
    WidgetName = "UMG_BattleTutorialInfo_ElementAbnormal",
    OwnController = true,
    SwitcherIndex = 1
  },
  Media = {
    Name = "Media",
    WidgetName = "UMG_Tutorial_Media",
    OwnController = true,
    SwitcherIndex = 2
  },
  EnemyInfo = {
    Name = "EnemyInfo",
    WidgetName = "UMG_BattleTutorialInfo_EnemyInfo",
    OwnController = true,
    SwitcherIndex = 3
  }
}
SMC_Common_BattleTutorialInfoUI.GraphicGuideGroupID = {Reactor = 200626, Weakness = 200625}
SMC_Common_BattleTutorialInfoUI.DefaultTeamEntryTextID = 1863000222
SMC_Common_BattleTutorialInfoUI.CommandIconActionName = {
  LK_Key_Mouse0 = "Attack",
  LK_Key_Mouse1 = "StrafeSkill",
  LK_Key_Q = "UltimateSkill",
  LK_Key_LeftShift = "Dodge",
  LK_Key_1 = "ChangeRole1",
  LK_Key_2 = "ChangeRole2",
  LK_Key_3 = "ChangeRole3",
  LK_Key_4 = "ChangeRole4",
  LK_Key_Mouse2 = "ForceLock",
  LK_Key_Escape = "FightPause",
  LK_Key_F = "Execute",
  LK_Key_Space = "QTEAction",
  LK_Key_E = "SelfSkill"
}
SMC_Common_BattleTutorialInfoUI.RuntimeWidgetInfo = {
  PaginationIndicator = {
    ControllerName = "UMG_Common_PaginationIndicator",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/CommonUI/UMG_Common_PaginationIndicator.UMG_Common_PaginationIndicator_C",
    LuaFile = "Global/GlobalSystem/UIManager/SubDynamicController/Controller/CommonWidget/c_UMG_Common_PaginationIndicator",
    WidgetNameInWidgetTree = "List_Point"
  },
  EnemyItem = {
    ControllerName = "UMG_Common_Item_Medium",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/Item/UMG_Common_Item_Medium.UMG_Common_Item_Medium_C",
    LuaFile = "Global/GlobalSystem/UIManager/SubDynamicController/Controller/CommonItem/c_UMG_Common_Item_Medium",
    WidgetNameInWidgetTree = "UniFallView_Item"
  }
}
return SMC_Common_BattleTutorialInfoUI
