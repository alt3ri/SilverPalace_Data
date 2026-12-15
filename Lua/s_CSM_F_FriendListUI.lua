local s_CSM_F_FriendListUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_F_FriendListUI:OnConstruct(waitingList)
end

function s_CSM_F_FriendListUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendListUI:OnInitialize: Socialization submodule not found")
  end
end

function s_CSM_F_FriendListUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendListUI:OnActive()
end

function s_CSM_F_FriendListUI:OnClear(waitingList)
end

function s_CSM_F_FriendListUI:OnUnInitialize()
  self._Socialization = nil
end

function s_CSM_F_FriendListUI:OnTabUnInitialize(tab_current, tab_next)
end

function s_CSM_F_FriendListUI:OnTabInitialize(tab_current, tab_before, waitingList)
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CustomData = tab_current and tab_current.CustomData
  local TabID = type(CustomData) == "table" and CustomData.ID or CfgTabID.FriendList
  if TabID ~= CfgTabID.FriendList then
    return
  end
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  local Handle = waitingList:RegisterWaitingList("Friend_FriendList")
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_FriendList", Handle)
  end
  Socialization:Request_FriendList()
end

function s_CSM_F_FriendListUI:GetTabSwitchParams(tab_data)
  local ParentSubModule = self.ParentSubModule
  local ViewModel = ParentSubModule and ParentSubModule:GetViewModel()
  local WidgetName = ParentSubModule and ParentSubModule.GetTabWidgetName and ParentSubModule:GetTabWidgetName() or "UMG_Friend_Management"
  local Controller = ViewModel and ViewModel:GetWidgetLuaObject(WidgetName)
  if nil ~= Controller and nil ~= Controller.GetTabSwitchParams then
    return Controller:GetTabSwitchParams()
  end
  return nil
end

return s_CSM_F_FriendListUI
