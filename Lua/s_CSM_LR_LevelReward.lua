local s_CSM_LR_LevelReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_LR_LevelReward:OnConstruct()
  self.AllLevelRewardData = {}
  self.LevelRewardDataMap = {}
  self.OnLevelRewardDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLevelRewardClaimDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:InitLevelRewardDataByConfig()
  self.NetHandlerLevelRewardData = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PLAYER_LEVEL_REWARD_DATA_RSP.cmd, self, self.OnRecv_PlayerLevelRewardData)
  self.NetHandlerLevelRewardClaim = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PLAYER_LEVEL_REWARD_CLAIM_RSP.cmd, self, self.OnRecv_PlayerLevelRewardClaim)
end

function s_CSM_LR_LevelReward:OnUnInitialize()
  if self.NetHandlerLevelRewardData then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerLevelRewardData)
    self.NetHandlerLevelRewardData = nil
  end
  if self.NetHandlerLevelRewardClaim then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerLevelRewardClaim)
    self.NetHandlerLevelRewardClaim = nil
  end
  if self.OnLevelRewardDataUpdateDelegate then
    self.OnLevelRewardDataUpdateDelegate:RemoveAll()
  end
  if self.OnLevelRewardClaimDelegate then
    self.OnLevelRewardClaimDelegate:RemoveAll()
  end
end

function s_CSM_LR_LevelReward:InitLevelRewardDataByConfig()
  local WorldLevelDataMap = self:BuildWorldLevelDataMap()
  local TeamLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable)
  if not TeamLevelTable then
    _SP.Logger.LogCfgError("P_TeamLevelTable", nil, nil, "s_CSM_LR_LevelReward:InitLevelRewardDataByConfig P_TeamLevelTable not found")
    return
  end
  local TeamLevelRows = {}
  local LevelRewardIDMap = {}
  for _, TeamLevelRow in pairs(TeamLevelTable) do
    local Level = tonumber(TeamLevelRow.ID) or 0
    if Level <= 0 then
      _SP.Logger.LogCfgError("P_TeamLevelTable", TeamLevelRow.ID, "ID", "s_CSM_LR_LevelReward:InitLevelRewardDataByConfig invalid ID")
    elseif LevelRewardIDMap[Level] then
      _SP.Logger.LogCfgError("P_TeamLevelTable", Level, "ID", "s_CSM_LR_LevelReward:InitLevelRewardDataByConfig duplicate ID:%d", Level)
    else
      TeamLevelRows[#TeamLevelRows + 1] = TeamLevelRow
      LevelRewardIDMap[Level] = true
    end
  end
  table.sort(TeamLevelRows, function(LeftRow, RightRow)
    return (tonumber(LeftRow.ID) or 0) < (tonumber(RightRow.ID) or 0)
  end)
  for RequiredTeamLevel, WorldLevelData in pairs(WorldLevelDataMap) do
    if not LevelRewardIDMap[RequiredTeamLevel] then
      _SP.Logger.LogCfgError("P_WorldLevelTable", WorldLevelData.RequiredWorldLevel, "require_team_level", "s_CSM_LR_LevelReward:InitLevelRewardDataByConfig P_TeamLevelTable row not found, require_team_level:%d", RequiredTeamLevel)
    end
  end
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
  local DataClassPath = SubModuleConfig and SubModuleConfig.LevelRewardDataClassPath
  if not DataClassPath then
    _SP.Logger.LogCfgError("SMC_Common_LevelReward", nil, nil, "s_CSM_LR_LevelReward:InitLevelRewardDataByConfig LevelRewardDataClassPath not found")
    return
  end
  local DataClass = _SP.MakeClass(DataClassPath)
  for _, TeamLevelRow in ipairs(TeamLevelRows) do
    local Level = tonumber(TeamLevelRow.ID) or 0
    local RewardDropID = tonumber(TeamLevelRow.level_reward_drop) or 0
    local RewardDatas = self:_BuildRewardDatasByDropID(Level, RewardDropID)
    local WorldLevelData = WorldLevelDataMap[Level]
    local LevelRewardData = DataClass.New(TeamLevelRow, RewardDatas, WorldLevelData)
    self.AllLevelRewardData[#self.AllLevelRewardData + 1] = LevelRewardData
    self.LevelRewardDataMap[Level] = LevelRewardData
  end
end

function s_CSM_LR_LevelReward:_BuildRewardDatasByDropID(InLevel, InRewardDropID)
  local RewardDatas = {}
  local RewardDropID = tonumber(InRewardDropID) or 0
  if RewardDropID <= 0 then
    _SP.Logger.LogCfgError("P_TeamLevelTable", InLevel, "level_reward_drop", "s_CSM_LR_LevelReward:_BuildRewardDatasByDropID invalid DropID:%d, Level:%d", RewardDropID, InLevel)
    return RewardDatas
  end
  local RewardShowList = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(RewardDropID)
  if not RewardShowList or next(RewardShowList) == nil then
    _SP.Logger.LogCfgError("P_DropTable", RewardDropID, nil, "s_CSM_LR_LevelReward:_BuildRewardDatasByDropID DropID:%d has no reward show data, Level:%d", RewardDropID, InLevel)
    return RewardDatas
  end
  for _, RewardText in ipairs(RewardShowList) do
    local RewardParams = _SP.SPUtil.split(RewardText, "=")
    local ItemID = tonumber(RewardParams[1]) or 0
    local ItemCount = tonumber(RewardParams[2]) or 0
    if ItemID <= 0 or ItemCount <= 0 then
      _SP.Logger.LogCfgError("P_DropTable", RewardDropID, nil, "s_CSM_LR_LevelReward:_BuildRewardDatasByDropID invalid reward:%s, DropID:%d, Level:%d", tostring(RewardText), RewardDropID, InLevel)
    else
      RewardDatas[#RewardDatas + 1] = {ItemID = ItemID, ItemCount = ItemCount}
    end
  end
  return RewardDatas
end

function s_CSM_LR_LevelReward:BuildWorldLevelDataMap()
  local WorldLevelDataMap = {}
  local WorldLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldLevelTable)
  if not WorldLevelTable then
    _SP.Logger.LogCfgError("P_WorldLevelTable", nil, nil, "s_CSM_LR_LevelReward:BuildWorldLevelDataMap P_WorldLevelTable not found")
    return WorldLevelDataMap
  end
  for _, WorldLevelRow in pairs(WorldLevelTable) do
    local WorldLevel = tonumber(WorldLevelRow.ID) or 0
    local RequiredTeamLevel = tonumber(WorldLevelRow.require_team_level) or 0
    local BreakthroughTaskID = tonumber(WorldLevelRow.request_task_id) or 0
    local BreakthroughDesc = _SP.DeepCopyTable(WorldLevelRow.level_reward_desc or {}, {})
    local BreakthroughSwitcherIndex = tonumber(WorldLevelRow.level_reward_switcher_index)
    if WorldLevel <= 0 then
      _SP.Logger.LogCfgError("P_WorldLevelTable", WorldLevelRow.ID, nil, "s_CSM_LR_LevelReward:BuildWorldLevelDataMap invalid world level row")
    elseif RequiredTeamLevel > 0 and BreakthroughTaskID <= 0 then
      _SP.Logger.LogCfgError("P_WorldLevelTable", WorldLevel, "request_task_id", "s_CSM_LR_LevelReward:BuildWorldLevelDataMap invalid breakthrough task ID:%d", BreakthroughTaskID)
    end
    if WorldLevel > 0 and RequiredTeamLevel > 0 and next(BreakthroughDesc) == nil then
      _SP.Logger.LogCfgError("P_WorldLevelTable", WorldLevel, "level_reward_desc", "s_CSM_LR_LevelReward:BuildWorldLevelDataMap breakthrough reward desc is empty")
    end
    if WorldLevel > 0 and RequiredTeamLevel > 0 and (nil == BreakthroughSwitcherIndex or BreakthroughSwitcherIndex < 0 or 0 ~= BreakthroughSwitcherIndex % 1) then
      _SP.Logger.LogCfgError("P_WorldLevelTable", WorldLevel, "level_reward_switcher_index", "s_CSM_LR_LevelReward:BuildWorldLevelDataMap invalid breakthrough switcher index:%s", tostring(WorldLevelRow.level_reward_switcher_index))
      BreakthroughSwitcherIndex = nil
    end
    if WorldLevel > 0 and RequiredTeamLevel > 0 then
      local WorldLevelData = {
        RequiredWorldLevel = WorldLevel,
        BreakthroughTaskID = BreakthroughTaskID,
        BreakthroughDesc = BreakthroughDesc,
        BreakthroughSwitcherIndex = BreakthroughSwitcherIndex
      }
      local ExistingData = WorldLevelDataMap[RequiredTeamLevel]
      if ExistingData then
        _SP.Logger.LogCfgError("P_WorldLevelTable", RequiredTeamLevel, "require_team_level", "s_CSM_LR_LevelReward:BuildWorldLevelDataMap duplicate require_team_level:%d", RequiredTeamLevel)
      end
      if not ExistingData or WorldLevel < ExistingData.RequiredWorldLevel then
        WorldLevelDataMap[RequiredTeamLevel] = WorldLevelData
      end
    end
  end
  return WorldLevelDataMap
end

function s_CSM_LR_LevelReward:Req_PlayerLevelRewardData()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PLAYER_LEVEL_REWARD_DATA_REQ, {}, false)
  return true
end

function s_CSM_LR_LevelReward:Req_PlayerLevelRewardClaim()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PLAYER_LEVEL_REWARD_CLAIM_REQ, {}, false)
  return true
end

function s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardData(InMsgInfo)
  if not InMsgInfo then
    _SP.Logger.LogError("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardData InMsgInfo is nil")
    self.OnLevelRewardDataUpdateDelegate:Broadcast(false)
    return
  end
  if 0 ~= InMsgInfo.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardData", InMsgInfo.result)
    self.OnLevelRewardDataUpdateDelegate:Broadcast(false)
    return
  end
  self:UpdateLevelRewardDataByProto(InMsgInfo.nodes)
  self.OnLevelRewardDataUpdateDelegate:Broadcast(true)
end

function s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto(InLevelRewardNodes)
  for _, LevelRewardData in ipairs(self.AllLevelRewardData) do
    LevelRewardData:ResetProtocolState()
  end
  local ProtoLevelMap = {}
  for _, LevelRewardNode in ipairs(InLevelRewardNodes or {}) do
    local Level = tonumber(LevelRewardNode.level) or 0
    if Level <= 0 then
      _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Invalid Level:%d", Level)
    elseif ProtoLevelMap[Level] then
      _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Duplicate Level:%d", Level)
    else
      ProtoLevelMap[Level] = true
      local LevelRewardData = self.LevelRewardDataMap[Level]
      if not LevelRewardData then
        _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Config not found, Level:%d", Level)
      else
        local _, bValid = LevelRewardData:UpdateStateByProto(LevelRewardNode.state)
        if not bValid then
          _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Invalid State:%s, Level:%d", tostring(LevelRewardNode.state), Level)
        end
        local bProtoMilestone = true == LevelRewardNode.is_milestone or 1 == tonumber(LevelRewardNode.is_milestone)
        if bProtoMilestone ~= LevelRewardData.bMilestone then
          _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Milestone mismatch, Level:%d Proto:%s Config:%s", Level, tostring(bProtoMilestone), tostring(LevelRewardData.bMilestone))
        end
      end
    end
  end
  local MissingLevelList = {}
  for _, LevelRewardData in ipairs(self.AllLevelRewardData) do
    if not ProtoLevelMap[LevelRewardData.Level] then
      MissingLevelList[#MissingLevelList + 1] = tostring(LevelRewardData.Level)
    end
  end
  if #MissingLevelList > 0 then
    _SP.Logger.LogWarn("s_CSM_LR_LevelReward:UpdateLevelRewardDataByProto Protocol nodes missing, Levels:%s", table.concat(MissingLevelList, ","))
  end
end

function s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim(InMsgInfo)
  if not InMsgInfo then
    _SP.Logger.LogError("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim InMsgInfo is nil")
    self.OnLevelRewardClaimDelegate:Broadcast(false, {})
    return
  end
  if 0 ~= InMsgInfo.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim", InMsgInfo.result)
    self.OnLevelRewardClaimDelegate:Broadcast(false, {})
    return
  end
  local ClaimedLevelList = {}
  local ClaimedLevelMap = {}
  for _, ClaimedLevelValue in ipairs(InMsgInfo.claimed_levels or {}) do
    local ClaimedLevel = tonumber(ClaimedLevelValue) or 0
    if ClaimedLevel <= 0 then
      _SP.Logger.LogWarn("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim Invalid Level:%d", ClaimedLevel)
    elseif ClaimedLevelMap[ClaimedLevel] then
      _SP.Logger.LogWarn("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim Duplicate Level:%d", ClaimedLevel)
    else
      ClaimedLevelMap[ClaimedLevel] = true
      local LevelRewardData = self.LevelRewardDataMap[ClaimedLevel]
      if LevelRewardData then
        local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
        LevelRewardData:UpdateStateByProto(SubModuleConfig.LevelRewardState.Claimed)
        ClaimedLevelList[#ClaimedLevelList + 1] = ClaimedLevel
      else
        _SP.Logger.LogWarn("s_CSM_LR_LevelReward:OnRecv_PlayerLevelRewardClaim Config not found, Level:%d", ClaimedLevel)
      end
    end
  end
  self.OnLevelRewardDataUpdateDelegate:Broadcast(true)
  self.OnLevelRewardClaimDelegate:Broadcast(true, ClaimedLevelList)
end

function s_CSM_LR_LevelReward:RegisterLevelRewardDataUpdateDelegate(LuaObject, Callback, ...)
  return self.OnLevelRewardDataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_LR_LevelReward:UnRegisterLevelRewardDataUpdateDelegate(InBindID)
  self.OnLevelRewardDataUpdateDelegate:UnRegister(InBindID)
end

function s_CSM_LR_LevelReward:RegisterLevelRewardClaimDelegate(LuaObject, Callback, ...)
  return self.OnLevelRewardClaimDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_LR_LevelReward:UnRegisterLevelRewardClaimDelegate(InBindID)
  self.OnLevelRewardClaimDelegate:UnRegister(InBindID)
end

function s_CSM_LR_LevelReward:HasClaimableLevelReward()
  for _, LevelRewardData in ipairs(self.AllLevelRewardData) do
    if LevelRewardData.bClaimable then
      return true
    end
  end
  return false
end

function s_CSM_LR_LevelReward:GetAllLevelRewardData()
  return self.AllLevelRewardData
end

function s_CSM_LR_LevelReward:GetLevelRewardDataByLevel(InLevel)
  InLevel = tonumber(InLevel) or 0
  if InLevel <= 0 then
    _SP.Logger.LogWarn("s_CSM_LR_LevelReward:GetLevelRewardDataByLevel Invalid Level:%d", InLevel)
    return nil
  end
  return self.LevelRewardDataMap[InLevel]
end

function s_CSM_LR_LevelReward:GM_BuildLevelRewardDataLog(InLevelRewardData, InIndex, InTotalCount)
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
  local DescTextList = {}
  for _, DescID in ipairs(InLevelRewardData.Desc or {}) do
    DescTextList[#DescTextList + 1] = tostring(DescID)
  end
  local IndexText = ""
  if InIndex and InTotalCount then
    IndexText = string.format("[%02d/%02d] ", InIndex, InTotalCount)
  end
  local RewardTextList = {}
  for _, RewardData in ipairs(InLevelRewardData.RewardDatas or {}) do
    RewardTextList[#RewardTextList + 1] = string.format("%dx%d", RewardData.ItemID or 0, RewardData.ItemCount or 0)
  end
  return string.format("%sLv=%d | State=%s(%d) | Done=%s | Claimable=%s | Claimed=%s | Type=%s | Desc=%s | Drop=%d | World=%d | Task=%d | Rewards=%s", IndexText, InLevelRewardData.Level or 0, SubModuleConfig.LevelRewardStateTextMap[InLevelRewardData.State] or "Invalid", InLevelRewardData.State or 0, tostring(InLevelRewardData.bCompleted), tostring(InLevelRewardData.bClaimable), tostring(InLevelRewardData.bClaimed), InLevelRewardData.bMilestone and "Milestone" or "Normal", table.concat(DescTextList, ","), InLevelRewardData.RewardDropID or 0, InLevelRewardData.RequiredWorldLevel or 0, InLevelRewardData.BreakthroughTaskID or 0, #RewardTextList > 0 and table.concat(RewardTextList, ",") or "empty")
end

function s_CSM_LR_LevelReward:GM_PrintLevelRewardSummary()
  local SubModuleConfig = self.ParentSubModule and self.ParentSubModule.SubModuleConfig or self.SubModuleConfig
  local LevelRewardState = SubModuleConfig.LevelRewardState
  local TeamLevel = _SP.NetWork:GetPlayerTeamLevel(true)
  local LevelRewardDataList = self:GetAllLevelRewardData()
  local CompletedCount = 0
  local ClaimableCount = 0
  local ClaimedCount = 0
  local MilestoneCount = 0
  local StateCountMap = {}
  for _, LevelRewardData in ipairs(LevelRewardDataList) do
    StateCountMap[LevelRewardData.State] = (StateCountMap[LevelRewardData.State] or 0) + 1
    if LevelRewardData.bCompleted then
      CompletedCount = CompletedCount + 1
    end
    if LevelRewardData.bClaimable then
      ClaimableCount = ClaimableCount + 1
    end
    if LevelRewardData.bClaimed then
      ClaimedCount = ClaimedCount + 1
    end
    if LevelRewardData.bMilestone then
      MilestoneCount = MilestoneCount + 1
    end
  end
  _SP.Logger.LogFormat("s_CSM_LR_LevelReward:GM_PrintLevelRewardSummary TeamLevel:%d Total:%d None:%d NotReached:%d Claimable:%d Claimed:%d Completed:%d Uncompleted:%d Milestone:%d", TeamLevel or 0, #LevelRewardDataList, StateCountMap[LevelRewardState.None] or 0, StateCountMap[LevelRewardState.NotReached] or 0, ClaimableCount, ClaimedCount, CompletedCount, #LevelRewardDataList - CompletedCount, MilestoneCount)
end

function s_CSM_LR_LevelReward:GM_PrintAllLevelRewardData()
  local LevelRewardDataList = self:GetAllLevelRewardData()
  _SP.Logger.LogFormat("s_CSM_LR_LevelReward:GM_PrintAllLevelRewardData ==================== BEGIN Total:%d ====================", #LevelRewardDataList)
  for Index, LevelRewardData in ipairs(LevelRewardDataList) do
    _SP.Logger.LogFormat("s_CSM_LR_LevelReward:GM_PrintAllLevelRewardData %s", self:GM_BuildLevelRewardDataLog(LevelRewardData, Index, #LevelRewardDataList))
  end
  _SP.Logger.LogFormat("s_CSM_LR_LevelReward:GM_PrintAllLevelRewardData ===================== END Total:%d =====================", #LevelRewardDataList)
end

function s_CSM_LR_LevelReward:GM_PrintLevelRewardDataByLevel(InLevel)
  InLevel = tonumber(InLevel) or 0
  if InLevel <= 0 then
    _SP.Logger.LogWarn("s_CSM_LR_LevelReward:GM_PrintLevelRewardDataByLevel Invalid Level:%d", InLevel)
    return
  end
  local LevelRewardData = self:GetLevelRewardDataByLevel(InLevel)
  if not LevelRewardData then
    _SP.Logger.LogWarn("s_CSM_LR_LevelReward:GM_PrintLevelRewardDataByLevel LevelRewardData not found, Level:%d", InLevel)
    return
  end
  _SP.Logger.LogFormat("s_CSM_LR_LevelReward:GM_PrintLevelRewardDataByLevel %s", self:GM_BuildLevelRewardDataLog(LevelRewardData))
end

return s_CSM_LR_LevelReward
