local s_CSM_F_FriendPSListUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_F_FriendPSListUI:OnConstruct(waitingList)
end

function s_CSM_F_FriendPSListUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendPSListUI:OnInitialize: Socialization submodule not found")
  end
end

function s_CSM_F_FriendPSListUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendPSListUI:OnActive()
end

function s_CSM_F_FriendPSListUI:OnClear(waitingList)
end

function s_CSM_F_FriendPSListUI:OnUnInitialize()
  self._Socialization = nil
end

function s_CSM_F_FriendPSListUI:OnTabUnInitialize(tab_current, tab_next)
end

function s_CSM_F_FriendPSListUI:OnTabInitialize(tab_current, tab_before, waitingList)
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CustomData = tab_current and tab_current.CustomData
  local TabID = type(CustomData) == "table" and CustomData.ID or CfgTabID.FriendList
  if TabID ~= CfgTabID.PSPlatformFriend then
    return
  end
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  local Handle = waitingList:RegisterWaitingList("Friend_PSFriendList")
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_PSFriendList", Handle)
  end
  Socialization:Request_PSFriendList()
end

return s_CSM_F_FriendPSListUI
