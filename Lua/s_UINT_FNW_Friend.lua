local s_UINT_FNW_Friend = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MOCK_FRIEND_COUNT = 10
local MOCK_ONLINE_FRIEND_COUNT = 1
local MOCK_RECEIVED_APPLY_COUNT = 10
local MOCK_SENT_APPLY_COUNT = 5
local MOCK_SEARCH_FRIEND_MIN_COUNT = 3
local MOCK_SEARCH_FRIEND_MAX_COUNT = 5
local MOCK_SEARCH_FRIEND_START_UID = 900401
local MOCK_SEARCH_PAGING_KEYWORD = "a"
local MOCK_SEARCH_PAGING_PAGE_SIZE = 20
local MOCK_SEARCH_PAGING_LAST_PAGE_COUNT = 10
local MOCK_SEARCH_PAGING_FULL_PAGE_COUNT = 4
local MOCK_RECOMMEND_FRIEND_COUNT = 8
local MOCK_RECOMMEND_START_UID = 900501
local MOCK_SECONDS_PER_DAY = 86400
local MOCK_OFFLINE_LAST_ONLINE_OFFSETS = {
  30,
  300,
  10800,
  5 * MOCK_SECONDS_PER_DAY,
  35 * MOCK_SECONDS_PER_DAY
}

local function _CollectProfileTableIDList(TableName)
  local IDList = {}
  local TableType = _SP.DataManager.DBConfig.TableType[TableName]
  local ConfigTable = nil ~= TableType and _SP.DataManager:GetTable(TableType) or nil
  if nil == ConfigTable then
    return IDList
  end
  for TableKey, Row in pairs(ConfigTable) do
    IDList[#IDList + 1] = Row.ID or TableKey
  end
  return IDList
end

local function _RandomProfileTableID(IDList, DefaultValue)
  if nil == IDList or 0 == #IDList then
    return DefaultValue
  end
  return IDList[math.random(1, #IDList)]
end

function s_UINT_FNW_Friend:OnConstruct()
  self.FriendResponseDelaySeconds = 0.3
  self._PendingTimerList = {}
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_LIST_RSP.cmd, self, self.FakeResponse_FriendList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RECEIVED_APPLY_LIST_RSP.cmd, self, self.FakeResponse_ReceivedFriendApplyList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SENT_APPLY_LIST_RSP.cmd, self, self.FakeResponse_SentFriendApplyList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_BLACKLIST_RSP.cmd, self, self.FakeResponse_Blacklist)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SEARCH_RSP.cmd, self, self.FakeResponse_SearchFriend)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RECOMMEND_LIST_RSP.cmd, self, self.FakeResponse_RecommendFriendList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_APPLY_RSP.cmd, self, self.FakeResponse_ApplyFriend)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_HANDLE_APPLY_RSP.cmd, self, self.FakeResponse_HandleFriendApply)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_RSP.cmd, self, self.FakeResponse_RemoveFriend)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_REMARK_NAME_RSP.cmd, self, self.FakeResponse_UpdateFriendRemarkName)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_ADD_TO_BLACKLIST_RSP.cmd, self, self.FakeResponse_AddToBlacklist)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_FROM_BLACKLIST_RSP.cmd, self, self.FakeResponse_RemoveFromBlacklist)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RELATION_QUERY_RSP.cmd, self, self.FakeResponse_RelationQuery)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SETTING_LIST_RSP.cmd, self, self.FakeResponse_SettingList)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SETTING_GET_RSP.cmd, self, self.FakeResponse_SettingGet)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_SETTING_RSP.cmd, self, self.FakeResponse_SettingUpdate)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_LIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_LIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RECEIVED_APPLY_LIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_RECEIVED_APPLY_LIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SENT_APPLY_LIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_SENT_APPLY_LIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_BLACKLIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_BLACKLIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SEARCH_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_SEARCH_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RECOMMEND_LIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_RECOMMEND_LIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_APPLY_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_APPLY_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_HANDLE_APPLY_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_HANDLE_APPLY_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_REMARK_NAME_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_REMARK_NAME_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_ADD_TO_BLACKLIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_ADD_TO_BLACKLIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_FROM_BLACKLIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_FROM_BLACKLIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RELATION_QUERY_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_RELATION_QUERY_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SETTING_LIST_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_SETTING_LIST_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SETTING_GET_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_SETTING_GET_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_SETTING_REQ.cmd, _SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_SETTING_RSP.cmd)
end

function s_UINT_FNW_Friend:OnInitialize()
  self:_EnsureServerData()
  self._SettingValueMap = {
    [1] = 1,
    [2] = 0,
    [3] = 0
  }
end

function s_UINT_FNW_Friend:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_LIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RECEIVED_APPLY_LIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SENT_APPLY_LIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_BLACKLIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SEARCH_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RECOMMEND_LIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_APPLY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_HANDLE_APPLY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_REMARK_NAME_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_ADD_TO_BLACKLIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_REMOVE_FROM_BLACKLIST_RSP.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_LIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RECEIVED_APPLY_LIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SENT_APPLY_LIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_BLACKLIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SEARCH_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RECOMMEND_LIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_APPLY_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_HANDLE_APPLY_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_REMARK_NAME_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_ADD_TO_BLACKLIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_REMOVE_FROM_BLACKLIST_REQ.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_RELATION_QUERY_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SETTING_LIST_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_SETTING_GET_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FRIEND_UPDATE_SETTING_RSP.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_RELATION_QUERY_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SETTING_LIST_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_SETTING_GET_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FRIEND_UPDATE_SETTING_REQ.cmd)
  if self._CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._CoreTickHandle)
    self._CoreTickHandle = nil
  end
  if nil ~= self._PendingTimerList then
    for _, timer_entry in ipairs(self._PendingTimerList) do
      timer_entry.timer:Reset()
      timer_entry.timer:UnBind()
    end
    self._PendingTimerList = {}
  end
end

function s_UINT_FNW_Friend:OnCoreTick(delta_time)
  if self._PendingTimerList == nil then
    return
  end
  for index = #self._PendingTimerList, 1, -1 do
    local timer_entry = self._PendingTimerList[index]
    if timer_entry.timer:TickEvent(delta_time) then
      timer_entry.timer:UnBind()
      table.remove(self._PendingTimerList, index)
    end
  end
end

function s_UINT_FNW_Friend:_CallResponse(lua_obj, callback, msg)
  local delay_seconds = self.FriendResponseDelaySeconds or 0
  if delay_seconds <= 0 then
    self.ParentSubModule:Call(lua_obj, callback, msg)
    return
  end
  self:_ScheduleResponse(delay_seconds, lua_obj, callback, msg)
end

function s_UINT_FNW_Friend:_CallWithErrorCode(lua_obj, callback, err_code)
  local msg = nil ~= err_code and {result = err_code} or {result = -1}
  self:_CallResponse(lua_obj, callback, msg)
end

function s_UINT_FNW_Friend:_ScheduleResponse(delay_seconds, lua_obj, callback, msg)
  local timer_entry = {
    timer = _SP.DeclarationUtil.LuaTimerEvent(),
    lua_obj = lua_obj,
    callback = callback,
    msg = msg
  }
  timer_entry.timer:Bind(self, self._OnResponseTimer, timer_entry)
  timer_entry.timer:Start(false, delay_seconds)
  self._PendingTimerList[#self._PendingTimerList + 1] = timer_entry
end

function s_UINT_FNW_Friend:_OnResponseTimer(timer_entry)
  self.ParentSubModule:Call(timer_entry.lua_obj, timer_entry.callback, timer_entry.msg)
end

function s_UINT_FNW_Friend:FakeResponse_FriendList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_FriendList")
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    friend_list = self._FriendList
  })
end

function s_UINT_FNW_Friend:FakeResponse_ReceivedFriendApplyList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_ReceivedFriendApplyList")
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    received_apply_list = self._ReceivedApplyList
  })
end

function s_UINT_FNW_Friend:FakeResponse_SentFriendApplyList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_SentFriendApplyList")
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    sent_apply_list = self._SentApplyList
  })
end

function s_UINT_FNW_Friend:FakeResponse_Blacklist(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_Blacklist")
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    blacklist = self._Blacklist
  })
end

function s_UINT_FNW_Friend:FakeResponse_SearchFriend(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_SearchFriend")
  if nil == body or type(body.keyword) ~= "string" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local Keyword = body.keyword
  local SearchResultList = {}
  local SearchResultCount = 0
  local bHasMore = false
  local NextCursor = ""
  if Keyword == MOCK_SEARCH_PAGING_KEYWORD then
    local PageIndex = 0
    if nil ~= body.cursor and "" ~= body.cursor then
      PageIndex = math.floor(tonumber(body.cursor) or 0)
    end
    if PageIndex < MOCK_SEARCH_PAGING_FULL_PAGE_COUNT then
      SearchResultCount = MOCK_SEARCH_PAGING_PAGE_SIZE
      bHasMore = true
      NextCursor = tostring(PageIndex + 1)
    elseif PageIndex == MOCK_SEARCH_PAGING_FULL_PAGE_COUNT then
      SearchResultCount = MOCK_SEARCH_PAGING_LAST_PAGE_COUNT
      bHasMore = false
      NextCursor = ""
    else
      SearchResultCount = 0
      bHasMore = false
      NextCursor = ""
    end
    for Index = 1, SearchResultCount do
      local UID = self._NextSearchUID
      self._NextSearchUID = UID + 1
      local Name = string.format("MockSearch_%s_p%s_%02d", Keyword, tostring(PageIndex), Index)
      self._SearchNameMap[UID] = Name
      SearchResultList[#SearchResultList + 1] = self:_BuildSearchResultData(UID, Name, nil ~= self:_FindData(self._SentApplyList, UID), nil ~= self:_FindData(self._Blacklist, UID))
    end
  else
    SearchResultCount = math.random(MOCK_SEARCH_FRIEND_MIN_COUNT, MOCK_SEARCH_FRIEND_MAX_COUNT)
    for Index = 1, SearchResultCount do
      local UID = self._NextSearchUID
      self._NextSearchUID = UID + 1
      local Name = string.format("MockSearch_%s_%02d", Keyword, Index)
      self._SearchNameMap[UID] = Name
      local SearchData = self:_BuildSearchResultData(UID, Name, nil ~= self:_FindData(self._SentApplyList, UID), nil ~= self:_FindData(self._Blacklist, UID))
      SearchResultList[#SearchResultList + 1] = SearchData
    end
  end
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    search_result_list = SearchResultList,
    next_cursor = NextCursor,
    has_more = bHasMore
  })
end

function s_UINT_FNW_Friend:FakeResponse_RecommendFriendList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_RecommendFriendList")
  local RecommendFriendList = {}
  for Index = 1, MOCK_RECOMMEND_FRIEND_COUNT do
    local UID = self._NextRecommendUID
    self._NextRecommendUID = UID + 1
    local SearchData = self:_BuildSearchResultData(UID, string.format("MockRecommend%s", tostring(UID)), false, false)
    if 1 == Index then
      self:_ApplyProfileVisibility(SearchData.profile_data, UID)
    end
    RecommendFriendList[#RecommendFriendList + 1] = SearchData
  end
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    recommend_friend_list = RecommendFriendList,
    allow_recommend = true
  })
end

function s_UINT_FNW_Friend:_ApplyProfileVisibility(profile_data, uid)
  if nil == profile_data then
    return
  end
  local VisibilityMap = self.ParentSubModule.SubModuleConfig.MockProfileVisibilityMap
  if nil == VisibilityMap then
    return
  end
  local Item = VisibilityMap[uid]
  if nil ~= Item then
    profile_data.name = Item.Name
    profile_data.profile_visibility = Item.ProfileVisibility
  end
end

function s_UINT_FNW_Friend:FakeResponse_ApplyFriend(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_ApplyFriend")
  if nil == body or type(body.uid) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UID = body.uid
  local Name = self._SearchNameMap[UID] or "MockAppliedPlayer"
  local SentApplyData = self:_BuildFriendApplyData(UID, Name)
  self:_UpsertData(self._SentApplyList, SentApplyData)
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    uid = UID,
    sent_apply_data = SentApplyData
  })
end

function s_UINT_FNW_Friend:FakeResponse_HandleFriendApply(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_HandleFriendApply")
  if nil == body or type(body.uid_list) ~= "table" or type(body.accept) ~= "boolean" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UIDList = body.uid_list
  local bAccept = body.accept
  self._ReceivedApplyList = self:_RemoveDataListByUIDList(self._ReceivedApplyList, UIDList)
  local AddedFriendList = {}
  if bAccept then
    self._SentApplyList = self:_RemoveDataListByUIDList(self._SentApplyList, UIDList)
    self._Blacklist = self:_RemoveDataListByUIDList(self._Blacklist, UIDList)
    for _, UID in ipairs(UIDList) do
      local FriendData = self:_BuildFriendData(UID, "MockAcceptedFriend", "", true, nil, nil)
      self:_UpsertData(self._FriendList, FriendData)
      AddedFriendList[#AddedFriendList + 1] = FriendData
    end
  end
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    uid_list = UIDList,
    accept = bAccept,
    added_friend_list = AddedFriendList
  })
end

function s_UINT_FNW_Friend:FakeResponse_RemoveFriend(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_RemoveFriend")
  if nil == body or type(body.uid) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UID = body.uid
  self._FriendList = self:_RemoveDataListByUIDList(self._FriendList, {UID})
  self:_CallResponse(lua_obj, callback, {result = 0, uid = UID})
end

function s_UINT_FNW_Friend:FakeResponse_UpdateFriendRemarkName(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_UpdateFriendRemarkName")
  if nil == body or type(body.uid) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UID = body.uid
  local RemarkName = body.remark_name or ""
  local FriendData = self:_FindData(self._FriendList, UID)
  if nil ~= FriendData then
    FriendData.remark_name = RemarkName
  end
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    uid = UID,
    remark_name = RemarkName
  })
end

function s_UINT_FNW_Friend:FakeResponse_AddToBlacklist(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_AddToBlacklist")
  if nil == body or type(body.uid) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UID = body.uid
  self._FriendList = self:_RemoveDataListByUIDList(self._FriendList, {UID})
  self._ReceivedApplyList = self:_RemoveDataListByUIDList(self._ReceivedApplyList, {UID})
  self._SentApplyList = self:_RemoveDataListByUIDList(self._SentApplyList, {UID})
  local BlacklistData = self:_BuildBlacklistData(UID, "MockBlacklistedPlayer")
  self:_UpsertData(self._Blacklist, BlacklistData)
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    uid = UID,
    blacklist_data = BlacklistData
  })
end

function s_UINT_FNW_Friend:FakeResponse_RemoveFromBlacklist(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_RemoveFromBlacklist")
  if nil == body or type(body.uid) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local UID = body.uid
  self._Blacklist = self:_RemoveDataListByUIDList(self._Blacklist, {UID})
  self:_CallResponse(lua_obj, callback, {result = 0, uid = UID})
end

function s_UINT_FNW_Friend:FakeResponse_RelationQuery(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_RelationQuery")
  if nil == body or type(body.uid_list) ~= "table" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  local RelationList = {}
  for _, UID in ipairs(body.uid_list) do
    local RelationFlags = 0
    if nil ~= self:_FindData(self._FriendList, UID) then
      RelationFlags = 1
    elseif nil ~= self:_FindData(self._Blacklist, UID) then
      RelationFlags = 8
    end
    RelationList[#RelationList + 1] = {
      uid = UID,
      relation_flags = RelationFlags,
      remark_name = "",
      relation_time = 0
    }
  end
  self:_CallResponse(lua_obj, callback, {result = 0, relation_list = RelationList})
end

function s_UINT_FNW_Friend:FakeResponse_SettingList(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_SettingList")
  local SettingList = {}
  for SettingType, Value in pairs(self._SettingValueMap) do
    SettingList[#SettingList + 1] = {setting_type = SettingType, value = Value}
  end
  self:_CallResponse(lua_obj, callback, {result = 0, setting_list = SettingList})
end

function s_UINT_FNW_Friend:FakeResponse_SettingGet(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_SettingGet")
  if nil == body or type(body.setting_type) ~= "number" then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    setting_data = {
      setting_type = body.setting_type,
      value = self._SettingValueMap[body.setting_type] or 0
    }
  })
end

function s_UINT_FNW_Friend:FakeResponse_SettingUpdate(lua_obj, callback, body)
  _SP.Logger.Log("s_UINT_FNW_Friend:FakeResponse_SettingUpdate")
  if nil == body or type(body.setting_type) ~= "number" or "number" ~= type(body.value) then
    self:_CallWithErrorCode(lua_obj, callback)
    return
  end
  self._SettingValueMap[body.setting_type] = body.value
  self:_CallResponse(lua_obj, callback, {
    result = 0,
    setting_data = {
      setting_type = body.setting_type,
      value = body.value
    }
  })
end

function s_UINT_FNW_Friend:_GetCurrentTime()
  return math.floor(_SP.GameTimeClockSystem:GetCurrentTimeInZone() or 1)
end

function s_UINT_FNW_Friend:_GetDataUID(Data)
  if type(Data) ~= "table" or "table" ~= type(Data.profile_data) then
    return nil
  end
  return Data.profile_data.uid
end

function s_UINT_FNW_Friend:_EnsureProfileTableIDLists()
  if self._HeadIconIDList ~= nil then
    return
  end
  self._HeadIconIDList = _CollectProfileTableIDList("P_HeadIconTable")
  self._HeadFrameIDList = _CollectProfileTableIDList("P_HeadFrameTable")
  self._TitleIDList = _CollectProfileTableIDList("P_TitleTable")
  self._DecorationIDList = _CollectProfileTableIDList("P_ProfileDecorationTable")
end

function s_UINT_FNW_Friend:_BuildProfileData(UID, Name, Index, NicknamePrefix)
  self:_EnsureProfileTableIDLists()
  local PlatformData = {
    plat_id = 0,
    channel_name = "",
    channel_uid = "",
    channel_username = ""
  }
  local FinalName = Name
  if UID >= 900101 and UID <= 900103 then
    local OverlapIndex = UID - 900100
    local Nickname = string.format("%s%02d", NicknamePrefix, OverlapIndex)
    FinalName = Nickname
    PlatformData.plat_id = 4
    PlatformData.channel_name = "PSN"
    PlatformData.channel_uid = tostring(UID * 10000)
    PlatformData.channel_username = Nickname
  end
  return {
    uid = UID,
    name = FinalName,
    name_code = 1000 + Index,
    level = 10 + Index * 3,
    head_icon_id = _RandomProfileTableID(self._HeadIconIDList, 0),
    head_frame_id = _RandomProfileTableID(self._HeadFrameIDList, 0),
    title_id = _RandomProfileTableID(self._TitleIDList, 0),
    decoration_id = _RandomProfileTableID(self._DecorationIDList, 0),
    gender = 0 == UID % 2 and _SP.MsgEnum.EnmGender.ENM_GENDER_MALE or _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE,
    platform_data = PlatformData,
    profile_visibility = 0
  }
end

function s_UINT_FNW_Friend:_BuildFriendData(UID, Name, RemarkName, bOnline, LastOnlineTime, AddFriendTime, ProfileIndex)
  local CurrentTime = self:_GetCurrentTime()
  local TimeIndex = math.floor(tonumber(ProfileIndex) or (UID - 1) % MOCK_FRIEND_COUNT + 1)
  return {
    profile_data = self:_BuildProfileData(UID, Name or string.format("MockPlayer%s", tostring(UID)), TimeIndex, "Mio"),
    remark_name = RemarkName or "",
    is_online = true == bOnline,
    last_online_time = math.floor(tonumber(LastOnlineTime) or CurrentTime - TimeIndex * 3600),
    add_friend_time = math.floor(tonumber(AddFriendTime) or CurrentTime - TimeIndex * MOCK_SECONDS_PER_DAY)
  }
end

function s_UINT_FNW_Friend:_BuildFriendApplyData(UID, Name)
  local CurrentTime = self:_GetCurrentTime()
  local ApplyTime = CurrentTime - (UID % 12 + 1) * 3600
  return {
    profile_data = self:_BuildProfileData(UID, Name or string.format("MockPlayer%s", tostring(UID)), (UID - 1) % MOCK_FRIEND_COUNT + 1, "Mio"),
    apply_time = ApplyTime,
    expire_time = ApplyTime + 7 * MOCK_SECONDS_PER_DAY,
    is_online = 0 == UID % 2,
    last_online_time = CurrentTime - (UID % 24 + 1) * 3600
  }
end

function s_UINT_FNW_Friend:_BuildBlacklistData(UID, Name)
  local CurrentTime = self:_GetCurrentTime()
  return {
    profile_data = self:_BuildProfileData(UID, Name or string.format("MockPlayer%s", tostring(UID)), (UID - 1) % MOCK_FRIEND_COUNT + 1, "Rin"),
    add_time = CurrentTime - (UID % 30 + 1) * 3600,
    is_online = 0 == UID % 2,
    last_online_time = CurrentTime - (UID % 24 + 1) * 3600
  }
end

function s_UINT_FNW_Friend:_BuildSearchResultData(UID, Name, bHasSentFriendApply, bInMyBlacklist)
  local CurrentTime = self:_GetCurrentTime()
  return {
    profile_data = self:_BuildProfileData(UID, Name or string.format("MockPlayer%s", tostring(UID)), (UID - 1) % MOCK_FRIEND_COUNT + 1, "Mio"),
    has_sent_friend_apply = true == bHasSentFriendApply,
    in_my_blacklist = true == bInMyBlacklist,
    is_online = 0 == UID % 2,
    last_online_time = CurrentTime - (UID % 24 + 1) * 3600
  }
end

function s_UINT_FNW_Friend:_FindData(DataList, UID)
  for _, Data in ipairs(DataList) do
    if self:_GetDataUID(Data) == UID then
      return Data
    end
  end
  return nil
end

function s_UINT_FNW_Friend:_UpsertData(DataList, Data)
  local UID = self:_GetDataUID(Data)
  if nil == UID then
    return
  end
  for Index, ExistingData in ipairs(DataList) do
    if self:_GetDataUID(ExistingData) == UID then
      DataList[Index] = Data
      return
    end
  end
  DataList[#DataList + 1] = Data
end

function s_UINT_FNW_Friend:_RemoveDataListByUIDList(DataList, UIDList)
  local RemovedUIDMap = {}
  for _, UID in ipairs(UIDList) do
    RemovedUIDMap[UID] = true
  end
  local NewDataList = {}
  for _, Data in ipairs(DataList) do
    if not RemovedUIDMap[self:_GetDataUID(Data)] then
      NewDataList[#NewDataList + 1] = Data
    end
  end
  return NewDataList
end

function s_UINT_FNW_Friend:_EnsureServerData()
  if self._FriendList ~= nil then
    return
  end
  local CurrentTime = self:_GetCurrentTime()
  self._FriendList = {}
  for Index = 1, MOCK_FRIEND_COUNT do
    local bOnline = Index <= MOCK_ONLINE_FRIEND_COUNT
    local LastOnlineOffset = 0
    if not bOnline then
      local OfflineIndex = Index - MOCK_ONLINE_FRIEND_COUNT
      local CaseIndex = (OfflineIndex - 1) % #MOCK_OFFLINE_LAST_ONLINE_OFFSETS + 1
      LastOnlineOffset = MOCK_OFFLINE_LAST_ONLINE_OFFSETS[CaseIndex]
    end
    local FriendUID = 900100 + Index
    local FriendName = Index <= 3 and string.format("Mio%02d", Index) or string.format("MockFriend%02d", Index)
    self._FriendList[#self._FriendList + 1] = self:_BuildFriendData(FriendUID, FriendName, string.format("Friend%02d", Index), bOnline, CurrentTime - LastOnlineOffset, CurrentTime - Index * 3 * MOCK_SECONDS_PER_DAY, Index)
  end
  self._ReceivedApplyList = {}
  for Index = 1, MOCK_RECEIVED_APPLY_COUNT do
    self._ReceivedApplyList[#self._ReceivedApplyList + 1] = self:_BuildFriendApplyData(900200 + Index, string.format("MockReceivedApply%02d", Index))
  end
  self._SentApplyList = {}
  for Index = 1, MOCK_SENT_APPLY_COUNT do
    self._SentApplyList[#self._SentApplyList + 1] = self:_BuildFriendApplyData(900300 + Index, string.format("MockSentApply%02d", Index))
  end
  self._Blacklist = {}
  for Index = 1, 3 do
    self._Blacklist[#self._Blacklist + 1] = self:_BuildBlacklistData(900100 + Index, string.format("Rin%02d", Index))
  end
  self._SearchNameMap = {}
  self._NextSearchUID = MOCK_SEARCH_FRIEND_START_UID
  self._NextRecommendUID = MOCK_RECOMMEND_START_UID
  self:_AppendVisibilityTestPlayers(CurrentTime)
end

function s_UINT_FNW_Friend:_AppendVisibilityTestPlayers(CurrentTime)
  local FriendUIDs = {900111, 900112}
  for _, UID in ipairs(FriendUIDs) do
    local Data = self:_BuildFriendData(UID, "", "", true, CurrentTime, CurrentTime, UID - 900100)
    self:_ApplyProfileVisibility(Data.profile_data, UID)
    self._FriendList[#self._FriendList + 1] = Data
  end
  local ReceivedUIDs = {900211, 900212}
  for _, UID in ipairs(ReceivedUIDs) do
    local Data = self:_BuildFriendApplyData(UID, "")
    self:_ApplyProfileVisibility(Data.profile_data, UID)
    self._ReceivedApplyList[#self._ReceivedApplyList + 1] = Data
  end
  local SentUIDs = {900306, 900307}
  for _, UID in ipairs(SentUIDs) do
    local Data = self:_BuildFriendApplyData(UID, "")
    self:_ApplyProfileVisibility(Data.profile_data, UID)
    self._SentApplyList[#self._SentApplyList + 1] = Data
  end
  local BlacklistUIDs = {900115, 900116}
  for _, UID in ipairs(BlacklistUIDs) do
    local Data = self:_BuildBlacklistData(UID, "")
    self:_ApplyProfileVisibility(Data.profile_data, UID)
    self._Blacklist[#self._Blacklist + 1] = Data
  end
end

return s_UINT_FNW_Friend
