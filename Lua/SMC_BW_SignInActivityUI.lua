local SMC_BW_SignInActivityUI = {}
SMC_BW_SignInActivityUI.LocIDs = {MotiveTextFirst = 1320000006, MotiveTextSecond = 1112056001}
SMC_BW_SignInActivityUI.WidgetPanelList = {}
SMC_BW_SignInActivityUI.WidgetPanelList = {
  {
    WidgetName = "UMG_SignIn_Activity_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/UMG_SignIn_Activity_Main.UMG_SignIn_Activity_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/Controller/c_UMG_SignIn_Activity_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SignInActivityUI,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_Title",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Activity_Common_RoleInformation",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_RoleInformation.UMG_Activity_Common_RoleInformation_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_RoleInformation",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_GenericSignIn_Activity_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/UMG_GenericSignIn_Activity_Main.UMG_GenericSignIn_Activity_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/Controller/c_UMG_GenericSignIn_Activity_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SignInActivityUI,
    bBindingDebug = true
  }
}
SMC_BW_SignInActivityUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
SMC_BW_SignInActivityUI.SignInWidgetNameByTemplateType = {
  [_SP.DataManager.DataEnumTypeConfig.SignInUIType.CommonList] = "UMG_GenericSignIn_Activity_Main",
  [_SP.DataManager.DataEnumTypeConfig.SignInUIType.Custom] = "UMG_SignIn_Activity_Main"
}
SMC_BW_SignInActivityUI.DefaultSignInWidgetName = SMC_BW_SignInActivityUI.SignInWidgetNameByTemplateType[_SP.DataManager.DataEnumTypeConfig.SignInUIType.Custom]
SMC_BW_SignInActivityUI.MainWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/{0}.{0}_C"
SMC_BW_SignInActivityUI.BGWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/ActivitySignInBg/{0}.{0}_C"
SMC_BW_SignInActivityUI.ItemLayoutWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/ActivitySignInItemLayout/{0}.{0}_C"
SMC_BW_SignInActivityUI.ItemWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySignIn/ActivitySignInItem/{0}.{0}_C"
SMC_BW_SignInActivityUI.ItemWidgetPrefetchWindow = 4
SMC_BW_SignInActivityUI.ImagePath = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_7DaySign/BG/{0}.{0}"
SMC_BW_SignInActivityUI.SignInItemStyleConfig = {
  [0] = {
    EntryIndex = 0,
    ChildControllerPath = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/ChildWidget/cw_SignInItem_02"
  }
}
SMC_BW_SignInActivityUI.ViewModelVariableTable = {}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Countdown = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Details = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Character = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Identity = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.ViewModelVariableTable.Text_transferStore = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_SignInActivityUI.TrackActionName = "SignIn"
SMC_BW_SignInActivityUI.TrackButtonName = {
  Rule = "1",
  DayReward = "2",
  RewardPreview = "3"
}
SMC_BW_SignInActivityUI.TrackStatus = {
  Claimed = "1",
  CanClaim = "2",
  TomorrowClaim = "3",
  WaitSign = "4",
  Sign = "5"
}
SMC_BW_SignInActivityUI.TrackBoolFlag = {
  [false] = "0",
  [true] = "1"
}
return SMC_BW_SignInActivityUI
