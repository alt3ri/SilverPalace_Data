local s_CSM_F_FriendSearchUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_NAME = "UMG_Friend_SearchResults"

local function NormalizeSearchKeyword(Keyword)
  local Result = Keyword and tostring(Keyword) or ""
  Result = string.gsub(Result, "^%s+", "")
  Result = string.gsub(Result, "%s+$", "")
  return Result
end

function s_CSM_F_FriendSearchUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.FriendSearchUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_F_FriendSearchUI:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self._Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_F_FriendSearchUI:OnInitialize: Socialization submodule not found")
  end
  self._SearchKeyword = ""
  self._CachedSwitchParams = nil
  self._PendingSearchTrack = nil
end

function s_CSM_F_FriendSearchUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_F_FriendSearchUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ParentSubModule:OpenWidget(WIDGET_NAME)
end

function s_CSM_F_FriendSearchUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy ~= nil and self.HandleProxy:IsSwitcherParamsValuable() then
    local ViewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
    local Controller = ViewModel and ViewModel:GetWidgetLuaObject(WIDGET_NAME)
    if Controller and Controller.GetSwitchParams then
      self.HandleProxy:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.FriendSearchUI, Controller:GetSwitchParams())
    end
  end
  self.ParentSubModule:CloseWidget(WIDGET_NAME)
end

function s_CSM_F_FriendSearchUI:_GetKeywordFromParams(Params)
  local LoadParams = Params and Params.LoadParams
  local SearchParams = LoadParams and LoadParams.FriendSearchUI
  if nil == SearchParams and nil ~= Params then
    SearchParams = Params.ActiveParams and Params.ActiveParams.FriendSearchUI
  end
  if nil == SearchParams and nil ~= Params then
    SearchParams = Params.SwitcherParams
  end
  if type(SearchParams) ~= "table" then
    return nil
  end
  return SearchParams.Keyword
end

function s_CSM_F_FriendSearchUI:_CacheSwitchParamsFromSwitcher(SwitcherParams)
  if type(SwitcherParams) ~= "table" or next(SwitcherParams) == nil then
    self._CachedSwitchParams = nil
    return false
  end
  local Keyword = NormalizeSearchKeyword(SwitcherParams.Keyword)
  self._CachedSwitchParams = {
    Keyword = Keyword,
    ListOffset = tonumber(SwitcherParams.ListOffset) or 0,
    SelectItemIndex = SwitcherParams.SelectItemIndex
  }
  self._SearchKeyword = Keyword
  return true
end

function s_CSM_F_FriendSearchUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if self:_CacheSwitchParamsFromSwitcher(Params and Params.SwitcherParams) then
    return
  end
  local Keyword = NormalizeSearchKeyword(self:_GetKeywordFromParams(Params))
  self._SearchKeyword = Keyword
  self._CachedSwitchParams = nil
  if "" == Keyword then
    self:ClearPendingSearchTrack()
    return
  end
  local Socialization = self._Socialization
  if nil == Socialization then
    return
  end
  self:BeginFriendSearchTrack(Keyword)
  local Handle = WaitingList:RegisterWaitingList("Friend_FriendSearchResult")
  if nil ~= Handle and nil ~= Socialization.RegisterFriendPendingWaiting then
    Socialization:RegisterFriendPendingWaiting("Friend_SearchFriend", Handle)
  end
  Socialization:Request_SearchFriend(Keyword)
end

function s_CSM_F_FriendSearchUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self._SearchKeyword = ""
  self._CachedSwitchParams = nil
  self:ClearPendingSearchTrack()
end

function s_CSM_F_FriendSearchUI:_GetSearchType(Keyword)
  local NormalizedKeyword = NormalizeSearchKeyword(Keyword)
  NormalizedKeyword = string.gsub(NormalizedKeyword, "%s", "")
  if "" == NormalizedKeyword then
    return nil
  end
  return string.match(NormalizedKeyword, "^%d+$") ~= nil and 1 or 2
end

function s_CSM_F_FriendSearchUI:BeginFriendSearchTrack(Keyword)
  local SearchType = self:_GetSearchType(Keyword)
  local TrackSystem = _SP.TrackSystem
  if nil == SearchType or nil == TrackSystem then
    return false
  end
  local Socialization = self._Socialization
  if nil ~= Socialization and nil ~= Socialization.IsFriendInitialRequestPending and Socialization:IsFriendInitialRequestPending("Friend_SearchFriend") then
    return false
  end
  self._PendingSearchTrack = {
    ActionID = TrackSystem:UpdateActionID("friend_search"),
    SearchType = SearchType
  }
  return true
end

function s_CSM_F_FriendSearchUI:TrackDataReport_Friend_FriendSearch()
  local Pending = self._PendingSearchTrack
  self._PendingSearchTrack = nil
  local Socialization = self._Socialization
  local TrackSystem = _SP.TrackSystem
  if nil == Pending or nil == Socialization or nil == TrackSystem or nil == Socialization.GetFriendSearchResultList then
    return
  end
  local ResultList = Socialization:GetFriendSearchResultList() or {}
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = Pending.ActionID
  EventData.search_type = Pending.SearchType
  EventData.has_result = #ResultList > 0 and 1 or 0
  _SP.Logger.Log(string.format("[s_CSM_F_FriendSearchUI:TrackDataReport_Friend_FriendSearch] action_id=%s, search_type=%s, has_result=%s", tostring(EventData.action_id), tostring(EventData.search_type), tostring(EventData.has_result)))
  local Config = TrackSystem.Config
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.User_Event, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Search, EventData)
end

function s_CSM_F_FriendSearchUI:TrackDataReport_Friend_FriendApplySend(UID, Keyword)
  if type(UID) ~= "number" or UID <= 0 then
    return
  end
  local Socialization = self._Socialization
  local LocalPlayerUID = Socialization and Socialization.GetPlayerUID ~= nil and Socialization:GetPlayerUID() or nil
  if type(LocalPlayerUID) ~= "number" or UID == LocalPlayerUID then
    return
  end
  local SearchType = self:_GetSearchType(Keyword)
  if nil == SearchType then
    return
  end
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    return
  end
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.friend_role_id = tostring(UID)
  EventData.add_channel = tostring(SearchType)
  _SP.Logger.Log(string.format("[s_CSM_F_FriendSearchUI:TrackDataReport_Friend_FriendApplySend] friend_role_id=%s, add_channel=%s", tostring(EventData.friend_role_id), tostring(EventData.add_channel)))
  local Config = TrackSystem.Config
  TrackSystem:ActiveFunctionalTrack(Config.Event_ID.User_Event, Config.CategoryType.Friend, Config.SubCategoryType.Friend_Apply_Send, EventData)
end

function s_CSM_F_FriendSearchUI:ClearPendingSearchTrack()
  self._PendingSearchTrack = nil
end

function s_CSM_F_FriendSearchUI:GetSearchKeyword()
  return self._SearchKeyword or ""
end

function s_CSM_F_FriendSearchUI:ConsumeCachedSwitchParams()
  local Cached = self._CachedSwitchParams
  self._CachedSwitchParams = nil
  return Cached
end

function s_CSM_F_FriendSearchUI:OnActive()
end

function s_CSM_F_FriendSearchUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_F_FriendSearchUI:OnClear(waitingList)
end

function s_CSM_F_FriendSearchUI:OnUnInitialize()
  self._Socialization = nil
  self._SearchKeyword = nil
  self._CachedSwitchParams = nil
  self._PendingSearchTrack = nil
  self.HandleProxy = nil
end

return s_CSM_F_FriendSearchUI
