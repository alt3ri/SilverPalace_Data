local s_CSM_FR_FollowReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

local function ToIDSet(IDList)
  local IDSet = {}
  for _, ID in ipairs(IDList or {}) do
    IDSet[ID] = true
  end
  return IDSet
end

function s_CSM_FR_FollowReward:OnConstruct()
  self.ChannelListByArea = {}
  self.TierList = {}
  self.ValidChannelIDSet = {}
  self.FollowedIDSet = {}
  self.RewardIDSet = {}
  self.bQueryInFlight = false
  self.bReportInFlight = false
  self.bClaimInFlight = false
  self.OnFollowRewardStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_LoadConfig()
  self.QueryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FOLLOW_REWARD_RSP.cmd, self, self.OnFollowRewardRsp)
  self.ReportRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FOLLOW_REPORT_RSP.cmd, self, self.OnFollowReportRsp)
  self.ClaimRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FOLLOW_REWARD_CLAIM_RSP.cmd, self, self.OnFollowRewardClaimRsp)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetworkEstablished)
end

function s_CSM_FR_FollowReward:OnActive()
  self:RequestFollowRewardState()
end

function s_CSM_FR_FollowReward:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.QueryRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.ReportRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.ClaimRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
  if self.OnFollowRewardStateChangedDelegate then
    self.OnFollowRewardStateChangedDelegate:RemoveAll()
    self.OnFollowRewardStateChangedDelegate = nil
  end
end

function s_CSM_FR_FollowReward:_LoadConfig()
  local ChannelListByArea = {}
  local ValidChannelIDSet = {}
  local ChannelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FollowChannelTable) or {}
  for _, Row in pairs(ChannelTable) do
    if Row.ID ~= nil then
      ValidChannelIDSet[Row.ID] = true
    end
    if Row.bEnable then
      local ChannelList = ChannelListByArea[Row.LanguageArea]
      if nil == ChannelList then
        ChannelList = {}
        ChannelListByArea[Row.LanguageArea] = ChannelList
      end
      ChannelList[#ChannelList + 1] = {
        ID = Row.ID,
        NameID = Row.Name,
        URL = Row.URL,
        Icon = Row.Icon,
        QRCodePicture = Row.QRCodePicture
      }
    end
  end
  for _, ChannelList in pairs(ChannelListByArea) do
    table.sort(ChannelList, function(Left, Right)
      return Left.ID < Right.ID
    end)
  end
  self.ChannelListByArea = ChannelListByArea
  self.ValidChannelIDSet = ValidChannelIDSet
  local TierList = {}
  local AwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FollowAwardTable) or {}
  for _, Row in pairs(AwardTable) do
    TierList[#TierList + 1] = {
      ID = Row.ID,
      DropID = Row.DropID
    }
  end
  table.sort(TierList, function(Left, Right)
    return Left.ID < Right.ID
  end)
  self.TierList = TierList
end

function s_CSM_FR_FollowReward:_GetCurrentLanguageArea()
  local LanguageArea = _SP.DataManager.DataEnumTypeConfig.FollowLanguageArea
  if _SP.CPPUtil.IsCNRegion() then
    return LanguageArea.ZhCN
  end
  local LanguageCode = UE.FTrackLibrary.GetHeSDKDefaultLanguage()
  _SP.Logger.Log(string.format("s_CSM_FR_FollowReward:_GetCurrentLanguageArea LanguageCode: %s", tostring(LanguageCode)))
  local HeSDKLanguage = UE.EHeSDKLanguageCode
  if LanguageCode == HeSDKLanguage.zh_Hant then
    return LanguageArea.ZhTW
  elseif LanguageCode == HeSDKLanguage.ja then
    return LanguageArea.Ja
  elseif LanguageCode == HeSDKLanguage.ko then
    return LanguageArea.Ko
  elseif LanguageCode == HeSDKLanguage.ru then
    return LanguageArea.Ru
  elseif LanguageCode == HeSDKLanguage.th then
    return LanguageArea.Th
  elseif LanguageCode == HeSDKLanguage.id then
    return LanguageArea.Id
  end
  return LanguageArea.EnGroup
end

function s_CSM_FR_FollowReward:_GetCurrentChannelList()
  return self.ChannelListByArea[self:_GetCurrentLanguageArea()] or {}
end

function s_CSM_FR_FollowReward:_FindChannel(ChannelID)
  local ChannelList = self:_GetCurrentChannelList()
  for Index = 1, #ChannelList do
    if ChannelList[Index].ID == ChannelID then
      return ChannelList[Index]
    end
  end
  return nil
end

function s_CSM_FR_FollowReward:_GetFollowedCount()
  local Count = 0
  for ChannelID in pairs(self.FollowedIDSet) do
    if self.ValidChannelIDSet[ChannelID] then
      Count = Count + 1
    end
  end
  return Count
end

function s_CSM_FR_FollowReward:OnNetworkEstablished()
  self.bQueryInFlight = false
  self.bReportInFlight = false
  self.bClaimInFlight = false
  self:RequestFollowRewardState()
end

function s_CSM_FR_FollowReward:RequestFollowRewardState()
  if self.bQueryInFlight then
    return false
  end
  self.bQueryInFlight = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FOLLOW_REWARD_REQ, {}, false)
  return true
end

function s_CSM_FR_FollowReward:OnFollowRewardRsp(MsgInfo)
  local bExpected = self.bQueryInFlight
  self.bQueryInFlight = false
  if 0 ~= MsgInfo.result then
    if bExpected then
      _SP.Logger.LogWarn("s_CSM_FR_FollowReward:OnFollowRewardRsp failed, result=%s, error=%s", tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    end
    return
  end
  self.FollowedIDSet = ToIDSet(MsgInfo.followed_ids)
  self.RewardIDSet = ToIDSet(MsgInfo.reward_ids)
  self:_RefreshRewardRedDotsAndNotify()
end

function s_CSM_FR_FollowReward:ReportFollow(ChannelID, bForce)
  if self:_FindChannel(ChannelID) == nil or self.bReportInFlight then
    return false
  end
  if true ~= bForce and self.FollowedIDSet[ChannelID] then
    return false
  end
  self.bReportInFlight = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FOLLOW_REPORT_REQ, {
    follow_ids = {ChannelID}
  }, true)
  return true
end

function s_CSM_FR_FollowReward:OnFollowReportRsp(MsgInfo)
  local bExpected = self.bReportInFlight
  self.bReportInFlight = false
  if 0 == MsgInfo.result then
    self.FollowedIDSet = ToIDSet(MsgInfo.follow_ids)
    self:_RefreshRewardRedDotsAndNotify()
    return
  end
  if not bExpected then
    return
  end
  _SP.Logger.LogWarn("s_CSM_FR_FollowReward:OnFollowReportRsp failed, result=%s, error=%s", tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
  self:_RefreshRewardRedDotsAndNotify()
end

function s_CSM_FR_FollowReward:RequestClaimRewards(TierIDList)
  if nil == TierIDList or 0 == #TierIDList or self.bClaimInFlight then
    return false
  end
  self.bClaimInFlight = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FOLLOW_REWARD_CLAIM_REQ, {reward_ids = TierIDList}, true)
  return true
end

function s_CSM_FR_FollowReward:OnFollowRewardClaimRsp(MsgInfo)
  local bExpected = self.bClaimInFlight
  self.bClaimInFlight = false
  if 0 == MsgInfo.result then
    for _, TierID in ipairs(MsgInfo.reward_ids or {}) do
      self.RewardIDSet[TierID] = true
    end
    self:_RefreshRewardRedDotsAndNotify()
    return
  end
  if not bExpected then
    return
  end
  _SP.Logger.LogWarn("s_CSM_FR_FollowReward:OnFollowRewardClaimRsp failed, result=%s, error=%s", tostring(MsgInfo.result), tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
  self:_RefreshRewardRedDotsAndNotify()
end

function s_CSM_FR_FollowReward:GetFollowChannelList()
  return self:_GetCurrentChannelList()
end

function s_CSM_FR_FollowReward:GetFollowChannelByID(ChannelID)
  return self:_FindChannel(ChannelID)
end

function s_CSM_FR_FollowReward:GetRewardTierList()
  return self.TierList
end

function s_CSM_FR_FollowReward:GetProgress()
  local TotalProgress = #self.TierList
  local CurrentProgress = self:_GetFollowedCount()
  if TotalProgress < CurrentProgress then
    CurrentProgress = TotalProgress
  end
  return CurrentProgress, TotalProgress
end

function s_CSM_FR_FollowReward:IsFollowed(ChannelID)
  return self.FollowedIDSet[ChannelID] == true
end

function s_CSM_FR_FollowReward:IsRewardClaimed(TierID)
  return self.RewardIDSet[TierID] == true
end

function s_CSM_FR_FollowReward:IsRewardClaimable(TierID)
  if self.RewardIDSet[TierID] then
    return false
  end
  return TierID <= self:_GetFollowedCount()
end

function s_CSM_FR_FollowReward:RegisterOnFollowRewardStateChanged(LuaObject, Callback, ...)
  return self.OnFollowRewardStateChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_FR_FollowReward:UnRegisterOnFollowRewardStateChanged(BindID)
  self.OnFollowRewardStateChangedDelegate:UnRegister(BindID)
end

function s_CSM_FR_FollowReward:_RefreshRewardRedDotsAndNotify()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.FollowReward_Reward
    for Index = 1, #self.TierList do
      local TierID = self.TierList[Index].ID
      RedDotUIModule:SetRedDotActive(RedDotType, TierID, self:IsRewardClaimable(TierID))
    end
  end
  self.OnFollowRewardStateChangedDelegate:Broadcast()
end

return s_CSM_FR_FollowReward
