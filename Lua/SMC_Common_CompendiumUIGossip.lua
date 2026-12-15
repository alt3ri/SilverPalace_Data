local SMC_Common_CompendiumUIGossip = {}
SMC_Common_CompendiumUIGossip.WidgetPanelList = {}
local GossipSystemFunction = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CompendiumUIGossip
if nil ~= GossipSystemFunction then
  SMC_Common_CompendiumUIGossip.WidgetPanelList = {
    {
      WidgetName = "UMG_CompendiumUI_Gossip",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CompendiumUI/UMG_CompendiumUI_Information.UMG_CompendiumUI_Information_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIGossip/Controller/c_UMG_CompendiumUI_Gossip",
      SystemFunctionType = GossipSystemFunction,
      CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
    }
  }
end
SMC_Common_CompendiumUIGossip.ETabType = {Title = 0, Content = 1}
SMC_Common_CompendiumUIGossip.ECompendiumType = {
  Equipment = 0,
  Information = 1,
  Book = 2
}
SMC_Common_CompendiumUIGossip.ECompendiumTabItemState = {
  Lock = 0,
  UnLock = 1,
  UnLockSelected = 2,
  LockSelected = 3
}
SMC_Common_CompendiumUIGossip.InfoStateTextIDList = {
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED] = 1012003100,
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING] = 1012003002,
  [_SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED] = 1012003101
}
SMC_Common_CompendiumUIGossip.LocID = {LOCKED_TITLE = 1012003103, LOCKED_REGION = 1012003104}
return SMC_Common_CompendiumUIGossip
