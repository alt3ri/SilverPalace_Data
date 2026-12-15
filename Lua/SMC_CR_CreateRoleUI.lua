local SMC_CR_CreateRoleUI = {}
SMC_CR_CreateRoleUI.WidgetPanelList = {
  {
    WidgetName = "UMG_CreateRole_SelectGender",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_CreateRole/SM_CR_CreateRoleUI/UMG_CreateRole_SelectGender.UMG_CreateRole_SelectGender_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CreateRole/SM_CR_CreateRoleUI/Controller/c_UMG_CreateRole_SelectGender"
  },
  {
    WidgetName = "UMG_CreateRole_MainCharacter_Male",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_CreateRole/SM_CR_CreateRoleUI/UMG_CreateRole_MainCharacter_Male.UMG_CreateRole_MainCharacter_Male_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CreateRole/SM_CR_CreateRoleUI/Controller/c_UMG_CreateRole_MainCharacter_Male",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CreateRole_MainCharacter_Female",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_CreateRole/SM_CR_CreateRoleUI/UMG_CreateRole_MainCharacter_Female.UMG_CreateRole_MainCharacter_Female_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CreateRole/SM_CR_CreateRoleUI/Controller/c_UMG_CreateRole_MainCharacter_Female",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CreateRole_BloodRelative_Male",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_CreateRole/SM_CR_CreateRoleUI/UMG_CreateRole_BloodRelative_Male.UMG_CreateRole_BloodRelative_Male_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CreateRole/SM_CR_CreateRoleUI/Controller/c_UMG_CreateRole_BloodRelative_Male",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CreateRole_BloodRelative_Female",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_CreateRole/SM_CR_CreateRoleUI/UMG_CreateRole_BloodRelative_Female.UMG_CreateRole_BloodRelative_Female_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_CreateRole/SM_CR_CreateRoleUI/Controller/c_UMG_CreateRole_BloodRelative_Female",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_CR_CreateRoleUI
