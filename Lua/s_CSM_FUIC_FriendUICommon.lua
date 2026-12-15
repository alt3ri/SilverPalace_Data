local s_CSM_FUIC_FriendUICommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FUIC_FriendUICommon:OnConstruct(waitingList)
end

function s_CSM_FUIC_FriendUICommon:OnInitialize(waitingList)
  local Socialization = self:GetOtherSubModule("Socialization")
  self.Socialization = Socialization
  if nil == Socialization then
    _SP.Logger.LogError("s_CSM_FUIC_FriendUICommon:OnInitialize: Socialization submodule not found")
  end
  self.OnFriendListItemInfoUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_FUIC_FriendUICommon:OnInitializeNetworkData(waitingList)
end

function s_CSM_FUIC_FriendUICommon:OnActive()
end

function s_CSM_FUIC_FriendUICommon:OnClear(waitingList)
end

local function CompareByOrder(LeftValue, RightValue, bIsDescending)
  if LeftValue == RightValue then
    return nil
  end
  if bIsDescending then
    return RightValue < LeftValue
  end
  return LeftValue < RightValue
end

local function GetFriendSortUID(Friend)
  return tonumber(Friend.Profile and Friend.Profile.UID) or 0
end

function s_CSM_FUIC_FriendUICommon:GetSortedFriendList(SortID, SortOrder, SearchKeyword)
  local FriendListSortID = self.SubModuleConfig and self.SubModuleConfig.FriendListSortID or {}
  local SortLastOnline = FriendListSortID.LastOnline or 1
  local SortAddedFriend = FriendListSortID.AddedFriend or 2
  local SortDangerLevel = FriendListSortID.DangerLevel or 3
  if SortID ~= SortAddedFriend and SortID ~= SortDangerLevel then
    SortID = SortLastOnline
  end
  local SortOrderCfg = self.SubModuleConfig and self.SubModuleConfig.SortOrder or {}
  local bIsDescending = SortOrder ~= SortOrderCfg.Asc
  local Keyword = SearchKeyword and tostring(SearchKeyword) or ""
  local Socialization = self.Socialization
  local Source = Socialization and Socialization:FilterFriendList(Keyword) or {}
  local Result = {}
  for _, Friend in ipairs(Source) do
    Result[#Result + 1] = Friend
  end
  table.sort(Result, function(Left, Right)
    local LeftOnline = Left.bOnline == true
    local RightOnline = Right.bOnline == true
    if LeftOnline ~= RightOnline then
      return LeftOnline
    end
    if SortID == SortLastOnline then
      if LeftOnline then
        local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
        local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
        if LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        end
        return GetFriendSortUID(Left) < GetFriendSortUID(Right)
      end
      local Cmp = CompareByOrder(tonumber(Left.LastOnlineTime) or 0, tonumber(Right.LastOnlineTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    if SortID == SortAddedFriend then
      local Cmp = CompareByOrder(tonumber(Left.AddFriendTime) or 0, tonumber(Right.AddFriendTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
    local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
    local Cmp = CompareByOrder(LeftLevel, RightLevel, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    Cmp = CompareByOrder(tonumber(Left.AddFriendTime) or 0, tonumber(Right.AddFriendTime) or 0, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    return GetFriendSortUID(Left) < GetFriendSortUID(Right)
  end)
  return Result
end

function s_CSM_FUIC_FriendUICommon:GetSortedRecommendedFriendList(SortID, SortOrder)
  local FriendAddSortID = self.SubModuleConfig and self.SubModuleConfig.FriendAddSortID or {}
  local SortLastOnline = FriendAddSortID.LastOnline or 1
  local SortDangerLevel = FriendAddSortID.DangerLevel or 3
  if SortID ~= SortDangerLevel then
    SortID = SortLastOnline
  end
  local SortOrderCfg = self.SubModuleConfig and self.SubModuleConfig.SortOrder or {}
  local bIsDescending = SortOrder ~= SortOrderCfg.Asc
  local Socialization = self.Socialization
  local Source = Socialization and Socialization:GetRecommendedFriendList() or {}
  local Result = {}
  for _, Friend in ipairs(Source) do
    Result[#Result + 1] = Friend
  end
  table.sort(Result, function(Left, Right)
    local LeftOnline = Left.bOnline == true
    local RightOnline = Right.bOnline == true
    if LeftOnline ~= RightOnline then
      return LeftOnline
    end
    if SortID == SortLastOnline then
      if LeftOnline then
        local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
        local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
        if LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        end
        return GetFriendSortUID(Left) < GetFriendSortUID(Right)
      end
      local Cmp = CompareByOrder(tonumber(Left.LastOnlineTime) or 0, tonumber(Right.LastOnlineTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
    local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
    local Cmp = CompareByOrder(LeftLevel, RightLevel, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    return GetFriendSortUID(Left) < GetFriendSortUID(Right)
  end)
  return Result
end

local function MatchFriendKeyword(Friend, KeywordLower)
  if nil == KeywordLower or "" == KeywordLower then
    return true
  end
  local Profile = Friend and Friend.Profile
  local PlayerName = type(Profile and Profile.Name) == "string" and Profile.Name or ""
  local RemarkName = "string" == type(Friend and Friend.RemarkName) and Friend.RemarkName or ""
  local ChannelUsername = ""
  local PlatformData = Profile and Profile.PlatformData
  if type(PlatformData) == "table" and "string" == type(PlatformData.ChannelUsername) then
    ChannelUsername = PlatformData.ChannelUsername
  end
  return nil ~= string.find(string.lower(PlayerName), KeywordLower, 1, true) or nil ~= string.find(string.lower(RemarkName), KeywordLower, 1, true) or nil ~= string.find(string.lower(ChannelUsername), KeywordLower, 1, true)
end

function s_CSM_FUIC_FriendUICommon:GetSortedPSFriendList(SortID, SortOrder, SearchKeyword)
  local FriendListSortID = self.SubModuleConfig and self.SubModuleConfig.FriendListSortID or {}
  local SortLastOnline = FriendListSortID.LastOnline or 1
  local SortDangerLevel = FriendListSortID.DangerLevel or 3
  if SortID ~= SortDangerLevel then
    SortID = SortLastOnline
  end
  local SortOrderCfg = self.SubModuleConfig and self.SubModuleConfig.SortOrder or {}
  local bIsDescending = SortOrder ~= SortOrderCfg.Asc
  local KeywordLower = SearchKeyword and string.lower(tostring(SearchKeyword)) or ""
  local Socialization = self.Socialization
  local Source = Socialization and Socialization:GetPSFriendList() or {}
  local Result = {}
  for _, Friend in ipairs(Source) do
    if MatchFriendKeyword(Friend, KeywordLower) then
      Result[#Result + 1] = Friend
    end
  end
  table.sort(Result, function(Left, Right)
    local LeftOnline = Left.bOnline == true
    local RightOnline = Right.bOnline == true
    if LeftOnline ~= RightOnline then
      return LeftOnline
    end
    if SortID == SortLastOnline then
      if LeftOnline then
        local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
        local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
        if LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        end
        return GetFriendSortUID(Left) < GetFriendSortUID(Right)
      end
      local Cmp = CompareByOrder(tonumber(Left.LastOnlineTime) or 0, tonumber(Right.LastOnlineTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
    local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
    local Cmp = CompareByOrder(LeftLevel, RightLevel, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    return GetFriendSortUID(Left) < GetFriendSortUID(Right)
  end)
  return Result
end

function s_CSM_FUIC_FriendUICommon:MergeFriendListPreserveOrder(OldList, FullSortedList)
  OldList = OldList or {}
  FullSortedList = FullSortedList or {}
  if #OldList <= 0 then
    return FullSortedList
  end
  local FullByUID = {}
  for _, Friend in ipairs(FullSortedList) do
    local UID = GetFriendSortUID(Friend)
    if UID > 0 then
      FullByUID[UID] = Friend
    end
  end
  local Result = {}
  local KeptUIDSet = {}
  for _, OldFriend in ipairs(OldList) do
    local UID = GetFriendSortUID(OldFriend)
    local Updated = UID > 0 and FullByUID[UID] or nil
    if nil ~= Updated then
      Result[#Result + 1] = Updated
      KeptUIDSet[UID] = true
    end
  end
  for _, Friend in ipairs(FullSortedList) do
    local UID = GetFriendSortUID(Friend)
    if UID > 0 and not KeptUIDSet[UID] then
      Result[#Result + 1] = Friend
      KeptUIDSet[UID] = true
    end
  end
  return Result
end

function s_CSM_FUIC_FriendUICommon:GetSortedFriendApplyList(SortID, SortOrder)
  local FriendApplySortID = self.SubModuleConfig and self.SubModuleConfig.FriendApplySortID or {}
  local SortLastOnline = FriendApplySortID.LastOnline or 1
  local SortApplyFriend = FriendApplySortID.ApplyFriend or 2
  local SortDangerLevel = FriendApplySortID.DangerLevel or 3
  if SortID ~= SortApplyFriend and SortID ~= SortDangerLevel then
    SortID = SortLastOnline
  end
  local SortOrderCfg = self.SubModuleConfig and self.SubModuleConfig.SortOrder or {}
  local bIsDescending = SortOrder ~= SortOrderCfg.Asc
  local Socialization = self.Socialization
  local Source = Socialization and Socialization:GetReceivedFriendApplyList() or {}
  local Result = {}
  for _, Friend in ipairs(Source) do
    Result[#Result + 1] = Friend
  end
  table.sort(Result, function(Left, Right)
    local LeftOnline = Left.bOnline == true
    local RightOnline = Right.bOnline == true
    if LeftOnline ~= RightOnline then
      return LeftOnline
    end
    if SortID == SortLastOnline then
      if LeftOnline then
        local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
        local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
        if LeftLevel ~= RightLevel then
          return LeftLevel > RightLevel
        end
        return GetFriendSortUID(Left) < GetFriendSortUID(Right)
      end
      local Cmp = CompareByOrder(tonumber(Left.LastOnlineTime) or 0, tonumber(Right.LastOnlineTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    if SortID == SortApplyFriend then
      local Cmp = CompareByOrder(tonumber(Left.ApplyTime) or 0, tonumber(Right.ApplyTime) or 0, bIsDescending)
      if nil ~= Cmp then
        return Cmp
      end
      return GetFriendSortUID(Left) < GetFriendSortUID(Right)
    end
    local LeftLevel = tonumber(Left.Profile and Left.Profile.Level) or 0
    local RightLevel = tonumber(Right.Profile and Right.Profile.Level) or 0
    local Cmp = CompareByOrder(LeftLevel, RightLevel, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    Cmp = CompareByOrder(tonumber(Left.ApplyTime) or 0, tonumber(Right.ApplyTime) or 0, bIsDescending)
    if nil ~= Cmp then
      return Cmp
    end
    return GetFriendSortUID(Left) < GetFriendSortUID(Right)
  end)
  return Result
end

function s_CSM_FUIC_FriendUICommon:NotifyFriendListItemInfoUpdate()
  if self.OnFriendListItemInfoUpdate ~= nil then
    self.OnFriendListItemInfoUpdate:Broadcast()
  end
end

function s_CSM_FUIC_FriendUICommon:RegisterOnFriendListItemInfoUpdateDelegate(LuaObject, Callback, ...)
  if self.OnFriendListItemInfoUpdate == nil then
    return nil
  end
  return self.OnFriendListItemInfoUpdate:Register(LuaObject, Callback, ...)
end

function s_CSM_FUIC_FriendUICommon:UnRegisterOnFriendListItemInfoUpdateDelegate(BindID)
  if nil == BindID or nil == self.OnFriendListItemInfoUpdate then
    return
  end
  self.OnFriendListItemInfoUpdate:UnRegister(BindID)
end

function s_CSM_FUIC_FriendUICommon:OnUnInitialize()
  self.OnFriendListItemInfoUpdate = nil
  self.Socialization = nil
end

return s_CSM_FUIC_FriendUICommon
