local SMC_Common_CompendiumUIInformation = {}
SMC_Common_CompendiumUIInformation.WidgetPanelList = {
  {
    WidgetName = "UMG_CompendiumUI_Information",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CompendiumUI/UMG_CompendiumUI_Information.UMG_CompendiumUI_Information_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIInformation/Controller/c_UMG_CompendiumUI_Information",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CompendiumUIInformation,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_CompendiumUIInformation.ETabType = {Title = 0, Content = 1}
SMC_Common_CompendiumUIInformation.ECompendiumType = {
  Equipment = 0,
  Information = 1,
  Book = 2
}
SMC_Common_CompendiumUIInformation.ECompendiumState = {
  Lock = 0,
  UnLock = 1,
  Collecting = 2
}
SMC_Common_CompendiumUIInformation.ECompendiumTabItemState = {
  Lock = 0,
  UnLock = 1,
  UnLockSelected = 2,
  LockSelected = 3
}
SMC_Common_CompendiumUIInformation.ECompendiumTabTitleFoldState = {Fold = 1, UnFold = 2}
SMC_Common_CompendiumUIInformation.InfoStateTextIDList = {
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED] = 1012003001,
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING] = 1012003002,
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED] = 1012003003
}
SMC_Common_CompendiumUIInformation.InfoStateTraceBtnTextIDList = {
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING] = 1012003005,
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED] = 1012003004
}
return SMC_Common_CompendiumUIInformation
