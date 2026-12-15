local It_Newbie_DataStore = {}

function It_Newbie_DataStore:OnConstruct(System)
  self.NewbieInfo = {}
  self.NewbieStageInfo = {}
  self.System = System
end

function It_Newbie_DataStore:InitDataTable()
  _SP.Logger.Log("s_CSM_A_Newbie:InitDataTable")
  if next(self.NewbieInfo) then
    _SP.Logger.Log("s_CSM_A_Newbie:InitDataTable has been initialized")
    return
  end
  local RawNewbieStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieStageTable)
  if RawNewbieStageTable then
    for _, v in pairs(RawNewbieStageTable) do
      local SingleNewbieStageInfo = {
        ID = v.ID,
        NewbieIDList = {},
        bUnlocked = false,
        Progress = 0,
        Target = 0,
        IsRewardGet = false
      }
      self.NewbieStageInfo[v.ID] = SingleNewbieStageInfo
    end
  end
  local RawNewbieTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NewbieTable)
  if RawNewbieTable then
    for _, v in pairs(RawNewbieTable) do
      local SingleNewbieInfo = {
        ID = v.ID,
        Progress = 0,
        Target = v.NeedCount,
        bFinished = false,
        IsRewardGet = false
      }
      self.NewbieInfo[v.ID] = SingleNewbieInfo
      if v.StageID then
        if self.NewbieStageInfo[v.StageID] ~= nil then
          self.NewbieStageInfo[v.StageID].NewbieIDList[v.ID] = v.ID
        else
          _SP.Logger.LogWarn("s_CSM_N_Newbie NewbieID:%q uses invalid StageID:%q, not found in P_NewbieStageTable", v.ID, v.StageID)
        end
      end
    end
  end
  for _, v in pairs(self.NewbieStageInfo) do
    v.Target = _SP.SPUtil.CountTableNum(v.NewbieIDList)
  end
end

function It_Newbie_DataStore:InitServerData(MsgInfo)
  _SP.Logger.Log("s_CSM_A_Newbie:InitServerData")
  for _, v in pairs(MsgInfo.newbies or {}) do
    if self.NewbieInfo[v.newbie_id] ~= nil then
      self.NewbieInfo[v.newbie_id].Progress = v.progress
      self.NewbieInfo[v.newbie_id].bFinished = v.is_finish
      self.NewbieInfo[v.newbie_id].IsRewardGet = v.is_reward
    else
      _SP.Logger.LogWarn("s_CSM_A_Newbie:InitServerData NewbieID:%q, not found in client table P_NewbieTable", v.newbie_id)
    end
  end
  for _, v in pairs(MsgInfo.stages or {}) do
    if nil ~= self.NewbieStageInfo[v.stage_id] then
      self.NewbieStageInfo[v.stage_id].bUnlocked = v.is_unlocked
      self.NewbieStageInfo[v.stage_id].IsRewardGet = v.is_reward
    else
      _SP.Logger.LogWarn("s_CSM_A_Newbie:InitServerData NewbieStageID:%q, not found in client table P_NewbieStageTable", v.stage_id)
    end
  end
  self:_RefreshStageProgress()
end

function It_Newbie_DataStore:UpdateEvent(MsgInfo)
  _SP.Logger.Log("s_CSM_A_Newbie:UpdateEvent")
  for _, v in pairs(MsgInfo.newbies or {}) do
    local NewbieInfo = self.NewbieInfo[v.newbie_id]
    if nil ~= NewbieInfo then
      NewbieInfo.Progress = v.progress
      NewbieInfo.bFinished = v.is_finish
      NewbieInfo.IsRewardGet = v.is_reward
    else
      _SP.Logger.LogWarn("s_CSM_A_Newbie:UpdateEvent NewbieID:%q, not found in client table P_NewbieTable", v.newbie_id)
    end
  end
  local NewUnlockStageIDList = {}
  for _, v in pairs(MsgInfo.stages or {}) do
    local NewbieStageInfo = self.NewbieStageInfo[v.stage_id]
    if nil ~= NewbieStageInfo then
      if NewbieStageInfo.bUnlocked == false and v.is_unlocked == true then
        table.insert(NewUnlockStageIDList, v.stage_id)
      end
      NewbieStageInfo.bUnlocked = v.is_unlocked
      NewbieStageInfo.IsRewardGet = v.is_reward
    else
      _SP.Logger.LogWarn("s_CSM_A_Newbie:UpdateEvent NewbieStage:%q, not found in client table P_NewbieStageTable", v.stage_id)
    end
  end
  self:_RefreshStageProgress()
  return NewUnlockStageIDList
end

function It_Newbie_DataStore:UpdateEventReward(MsgInfo)
  if not self.NewbieInfo[MsgInfo.newbie_id] then
    _SP.Logger.LogWarn("s_CSM_A_Newbie:UpdateEventReward, invalid newbie_id:%q", MsgInfo.newbie_id)
    return
  end
  self.NewbieInfo[MsgInfo.newbie_id].IsRewardGet = true
  self:_RefreshStageProgress()
end

function It_Newbie_DataStore:UpdateStageReward(MsgInfo)
  if not self.NewbieStageInfo[MsgInfo.stage_id] then
    _SP.Logger.LogWarn("s_CSM_A_Newbie:UpdateStageReward, invalid stageid:%q", MsgInfo.stage_id)
    return
  end
  self.NewbieStageInfo[MsgInfo.stage_id].IsRewardGet = true
  self:_RefreshStageProgress()
end

function It_Newbie_DataStore:_RefreshStageProgress()
  for _, v in pairs(self.NewbieStageInfo) do
    v.Target = _SP.SPUtil.CountTableNum(v.NewbieIDList)
    local RewardCount = 0
    for _, v in pairs(v.NewbieIDList) do
      if self.NewbieInfo[v] ~= nil and self.NewbieInfo[v].IsRewardGet == true then
        RewardCount = RewardCount + 1
      end
    end
    v.Progress = RewardCount
  end
  local RedDotUIModule = self.System:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    _SP.Logger.LogWarn("s_CSM_N_Newbie._RefreshStageProgress RedDotUIModule not found")
    return
  end
  local PrevReddotActiveMap = {}
  local NextReddotActiveMap = {}
  for _, StageInfo in pairs(self.NewbieStageInfo) do
    PrevReddotActiveMap[StageInfo.ID] = false
    NextReddotActiveMap[StageInfo.ID] = false
  end
  for _, v in pairs(self.NewbieStageInfo) do
    local bNeedSetActive = false
    if v.bUnlocked then
      if not v.IsRewardGet then
        if v.Progress == v.Target then
          bNeedSetActive = true
        else
          for _, v2 in pairs(v.NewbieIDList) do
            local NewbieInfo = self:GetNewbieInfo(v2)
            if NewbieInfo and NewbieInfo.bFinished and not NewbieInfo.IsRewardGet then
              bNeedSetActive = true
              break
            end
          end
        end
      end
      if bNeedSetActive then
        for _, StageInfo in pairs(self.NewbieStageInfo) do
          if v.ID < StageInfo.ID then
            PrevReddotActiveMap[StageInfo.ID] = true
          elseif v.ID > StageInfo.ID then
            NextReddotActiveMap[StageInfo.ID] = true
          end
        end
      end
    end
    RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, v.ID, bNeedSetActive, "StageReward")
  end
  for StageID, bReddotActive in pairs(PrevReddotActiveMap) do
    RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, StageID + self.System.SubModuleConfig.PrevOffset, bReddotActive, "StageRewardPrev")
  end
  for StageID, bReddotActive in pairs(NextReddotActiveMap) do
    RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Newbie_ProgressReward, StageID + self.System.SubModuleConfig.NextOffset, bReddotActive, "StageRewardNext")
  end
end

function It_Newbie_DataStore:GetNewbieInfo(ID)
  return self.NewbieInfo[ID]
end

function It_Newbie_DataStore:GetAllNewbieInfo()
  return self.NewbieInfo
end

function It_Newbie_DataStore:GetNewbieStageInfo(ID)
  return self.NewbieStageInfo[ID]
end

function It_Newbie_DataStore:GetAllNewbieStageInfo()
  return self.NewbieStageInfo
end

return It_Newbie_DataStore
