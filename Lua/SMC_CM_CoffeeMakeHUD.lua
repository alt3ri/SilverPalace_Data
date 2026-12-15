local SMC_CM_CoffeeMakeHUD = {}
SMC_CM_CoffeeMakeHUD.WidgetPanelList = {
  {
    WidgetName = "UMG_CoffeeMake_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_Main.UMG_CoffeeMake_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_Main"
  },
  {
    WidgetName = "UMG_CoffeeMake_QTE_1",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_QTE_1_New.UMG_CoffeeMake_QTE_1_New_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_QTE_1",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CoffeeMake_QTE_2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_QTE_2_New.UMG_CoffeeMake_QTE_2_New_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_QTE_2",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CoffeeMake_QTE_3",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_QTE_3_New.UMG_CoffeeMake_QTE_3_New_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_QTE_3",
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CoffeeMake_Round_Select_1",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_Round_Select_1.UMG_CoffeeMake_Round_Select_1_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_Round_Select_1"
  },
  {
    WidgetName = "UMG_CoffeeMake_Round_Select_2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_Round_Select_2.UMG_CoffeeMake_Round_Select_2_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_Round_Select_2"
  },
  {
    WidgetName = "UMG_CoffeeMake_Achievement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_Achievement.UMG_CoffeeMake_Achievement_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_Achievement"
  },
  {
    WidgetName = "UMG_CoffeeMake_CountDown",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CoffeeMakeUI/UMG_CoffeeMake_CountDown.UMG_CoffeeMake_CountDown_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/Controller/c_UMG_CoffeeMake_CountDown"
  }
}
SMC_CM_CoffeeMakeHUD.CountDownRedTimeMS = 30000
SMC_CM_CoffeeMakeHUD.StepToWidget = {
  [0] = "",
  [2] = "UMG_CoffeeMake_Round_Select_1",
  [3] = "UMG_CoffeeMake_QTE_1",
  [4] = "UMG_CoffeeMake_QTE_2",
  [5] = "UMG_CoffeeMake_Round_Select_2",
  [6] = "UMG_CoffeeMake_QTE_3",
  [8] = "",
  [9] = "UMG_CoffeeMake_Achievement"
}
SMC_CM_CoffeeMakeHUD.Btn_QTE_1_IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CoffeeMake/T_CoffeeMake_Lq0_BtnBg_1.T_CoffeeMake_Lq0_BtnBg_1"
SMC_CM_CoffeeMakeHUD.Btn_QTE_2_IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CoffeeMake/T_CoffeeMake_Lq0_BtnBg_2.T_CoffeeMake_Lq0_BtnBg_2"
SMC_CM_CoffeeMakeHUD.Btn_QTE_3_IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/CoffeeMake/T_CoffeeMake_Lq0_BtnBg_3.T_CoffeeMake_Lq0_BtnBg_3"
SMC_CM_CoffeeMakeHUD.CupSize_1_IconPath = "/Game/UI/Common/Atlas/Icon/Item_Food/T_Item_Coffee_Small_Cup.T_Item_Coffee_Small_Cup"
SMC_CM_CoffeeMakeHUD.CupSize_2_IconPath = "/Game/UI/Common/Atlas/Icon/Item_Food/T_Item_Coffee_Medium_Cup.T_Item_Coffee_Medium_Cup"
SMC_CM_CoffeeMakeHUD.CupSize_3_IconPath = "/Game/UI/Common/Atlas/Icon/Item_Food/T_Item_Coffee_Large_Cup.T_Item_Coffee_Large_Cup"
SMC_CM_CoffeeMakeHUD.CupSize_1_TextID = 1890210272
SMC_CM_CoffeeMakeHUD.CupSize_2_TextID = 1890210273
SMC_CM_CoffeeMakeHUD.CupSize_3_TextID = 1890210274
SMC_CM_CoffeeMakeHUD.StepTypeToNum = {
  [2] = 1,
  [5] = 2,
  [3] = 3,
  [6] = 4
}
SMC_CM_CoffeeMakeHUD.StepNumToLocID = {
  [1] = 1890210253,
  [2] = 1890210254,
  [3] = 1890210255,
  [4] = 1890210256,
  [5] = 1890210257
}
SMC_CM_CoffeeMakeHUD.StepTypeToTitleLocID = {
  [2] = 1890210270,
  [5] = 1890210212,
  [3] = 1890210210,
  [6] = 1890210213
}
SMC_CM_CoffeeMakeHUD.MoviewNameMap = {
  Step_PreStart = "Coffee/Step_PreStart",
  Step_Select_Loop = "Coffee/Step_Select_Loop",
  Step_QTE_Loop = "Coffee/Step_QTE_Loop",
  Step_Match_Success = "Coffee/Step_Match_Success",
  Step_Settlement = "Coffee/Step_Settlement"
}
return SMC_CM_CoffeeMakeHUD
