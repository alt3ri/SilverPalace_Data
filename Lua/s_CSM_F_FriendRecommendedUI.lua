local s_CSM_F_FriendRecommendedUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TAB_DATA_CONFIG = {
  {
    Key = "Friend_RecommendFriendList",
    Request = "Request_RecommendFriendList"
  },
  {
    Key = "Friend_SentFriendApplyList",
    Request = "Request_SentFriendApplyList"
  },
  {
    Key = "Friend_Blacklist",
    Request = "Request_Blacklist"
  }
}
local TAB_DATA_CONFIG_BY_KEY = {}
for _, Config in ipairs(TAB_DATA_CONFIG) do
  TAB_DATA_CONFIG_BY_KEY[Config.Key] = Config
end

function s_CSM_F_FriendRecommendedUI:OnConstruct(waitingList)
end

function s_CSM_F_FriendRecommendedUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendRecommendedUI:OnInitialize: Socialization submodule not found")
  elseif nil ~= Socialization.RegisterOnRecommendFriendListResultDelegate then
    self._RecommendFriendListResultBindID = Socialization:RegisterOnRecommendFriendListResultDelegate(self, self.OnRecommendFriendListResult)
  end
  self._PendingAddSearchKeyword = nil
  self._PendingRecommendTrack = nil
end

function s_CSM_F_FriendRecommendedUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendRecommendedUI:OnActive()
end

function s_CSM_F_FriendRecommendedUI:OnClear(waitingList)
end

function s_CSM_F_FriendRecommendedUI:OnUnInitialize()
  if self._RecommendFriendListResultBindID ~= nil then
    local Socialization = self._Socialization
    if Socialization and Socialization.UnRegisterOnRecommendFriendListResultDelegate then
      Socialization:UnRegisterOnRecommendFriendListResultDelegate(self._RecommendFriendListResultBindID)
    end
    self._RecommendFriendListResultBindID = nil
  end
  self._Socialization = nil
  self._PendingAddSearchKeyword = nil
  self._PendingRecommendTrack = nil
end

function s_CSM_F_FriendRecommendedUI:SetPendingAddSearchKeyword(Keyword)
  if nil == Keyword then
    self._PendingAddSearchKeyword = nil
    return
  end
  self._PendingAddSearchKeyword = tostring(Keyword)
end

function s_CSM_F_FriendRecommendedUI:ConsumePendingAddSearchKeyword()
  local Pending = self._PendingAddSearchKeyword
  self._PendingAddSearchKeyword = nil
  return Pending
end

function s_CSM_F_FriendRecommendedUI:OnTabUnInitialize(tab_current, tab_next)
end

function s_CSM_F_FriendRecommendedUI:OnTabInitialize(tab_current, tab_before, waitingList)
  local MainFrameModule = self.ParentSubModule and self.ParentSubModule:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CustomData = tab_current and tab_current.CustomData
  local TabID = type(CustomData) == "table" and CustomData.ID or CfgTabID.FriendList
  if TabID ~= CfgTabID.AddFriend then
    return
  end
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  local Remaining = 0
  if nil ~= Socialization.GetRecommendRefreshRemaining then
    Remaining = tonumber(Socialization:GetRecommendRefreshRemaining()) or 0
  end
  local bOpenedFromSwitcher = false
  if MainFrameModule and MainFrameModule.IsPendingOpenedFromSwitcher then
    bOpenedFromSwitcher = MainFrameModule:IsPendingOpenedFromSwitcher() == true
  end
  if Remaining <= 0 and not bOpenedFromSwitcher and Socialization:CanReceiveFriendRecommend() then
    self:BeginFriendRecommendTrack(1)
    self:_RequestTabData(waitingList, TAB_DATA_CONFIG_BY_KEY.Friend_RecommendFriendList, false)
  end
  if Socialization:CanReceiveFriendApply() then
    self:_RequestTabData(waitingList, TAB_DATA_CONFIG_BY_KEY.Friend_SentFriendApplyList)
  end
  self:_RequestTabData(waitingList, TAB_DATA_CONFIG_BY_KEY.Friend_Blacklist)
end

function s_CSM_F_FriendRecommendedUI:BeginFriendRecommendTrack(TriggerType)
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem or 1 ~= TriggerType and 2 ~= TriggerType then
    return
  end
  self._PendingRecommendTrack = {
    ActionID = TrackSystem:UpdateActionID("friend_recom"),
    TriggerType = TriggerType,
    RequestSucceeded = false,
    RecommendCount = nil
  }
end

function s_CSM_F_FriendRecommendedUI:OnRecommendFriendListResult(bSuccess)
  local Pending = self._PendingRecommendTrack
  if nil == Pending then
    return
  end
  if true ~= bSuccess then
    self._PendingRecommendTrack = nil
    return
  end
  Pending.RequestSucceeded = true
  self:_TryReportFriendRecommendTrack()
end

function s_CSM_F_FriendRecommendedUI:TrackDataReport_Friend_FriendRecom(RecommendCount)
  local Pending = self._PendingRecommendTrack
  if nil == Pending or type(RecommendCount) ~= "number" then
    return
  end
  Pending.RecommendCount = math.tointeger(RecommendCount) or 0
  self:_TryReportFriendRecommendTrack()
end

function s_CSM_F_FriendRecommendedUI:_TryReportFriendRecommendTrack()
  local Pending = self._PendingRecommendTrack
  local TrackSystem = _SP.TrackSystem
  if nil == Pending or Pending.RequestSucceeded ~= true or nil == Pending.RecommendCount or nil == TrackSystem then
    return
  end
  self._PendingRecommendTrack = nil
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = Pending.ActionID
  EventData.trigger_type = Pending.TriggerType
  EventData.recommend_count = Pending.RecommendCount
  _SP.Logger.Log(string.format("[s_CSM_F_FriendRecommendedUI:TrackDataReport_Friend_FriendRecom] action_id=%s, trigger_type=%s, recommend_count=%s", tostring(EventData.action_id), tostring(EventData.trigger_type), tostring(EventData.recommend_count)))
  local Config = TrackSystem.Config
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.User_Event, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Recom, EventData)
end

function s_CSM_F_FriendRecommendedUI:_RequestTabData(waitingList, Config, bInitialRequest)
  local Socialization = self._Socialization
  if nil == Socialization or nil == Config then
    return
  end
  local Handle = waitingList:RegisterWaitingList(Config.Key)
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting(Config.Key, Handle)
  end
  Socialization[Config.Request](Socialization, bInitialRequest)
end

return s_CSM_F_FriendRecommendedUI
