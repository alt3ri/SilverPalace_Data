local s_CSM_F_FriendApplyUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_NAME = "UMG_Friend_ApplyPopup"

function s_CSM_F_FriendApplyUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.FriendApplyUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_F_FriendApplyUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendApplyUI:OnInitialize: Socialization submodule not found")
  end
end

function s_CSM_F_FriendApplyUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendApplyUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ParentSubModule:OpenWidget(WIDGET_NAME)
end

function s_CSM_F_FriendApplyUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ParentSubModule:CloseWidget(WIDGET_NAME)
end

function s_CSM_F_FriendApplyUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  local Handle = WaitingList:RegisterWaitingList("Friend_ReceivedFriendApplyList")
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_ReceivedFriendApplyList", Handle)
  end
  Socialization:Request_ReceivedFriendApplyList()
  local BlacklistHandle = WaitingList:RegisterWaitingList("Friend_Blacklist")
  if nil ~= BlacklistHandle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_Blacklist", BlacklistHandle)
  end
  Socialization:Request_Blacklist()
end

function s_CSM_F_FriendApplyUI:OnActive()
end

function s_CSM_F_FriendApplyUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_F_FriendApplyUI:OnClear(waitingList)
end

function s_CSM_F_FriendApplyUI:OnUnInitialize()
  self._Socialization = nil
  self.HandleProxy = nil
end

return s_CSM_F_FriendApplyUI
