local It_Achievement_DataStore = {}

function It_Achievement_DataStore:OnConstruct()
  self.AchievementCategoryInfo = {}
  self.AchievementGroupInfo = {}
  self.AchievementInfo = {}
end

function It_Achievement_DataStore:InitDataTable()
  local RawAchievementCategoryTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementCategoryTable)
  if RawAchievementCategoryTable then
    for _, v in pairs(RawAchievementCategoryTable) do
      local SingleAchievementCategoryInfo = {
        ID = v.ID,
        AchievementGroupList = {},
        Progress = 0,
        Total = 0
      }
      self.AchievementCategoryInfo[v.ID] = SingleAchievementCategoryInfo
    end
  end
  local RawAchievementGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementGroupTable)
  if RawAchievementGroupTable then
    for _, v in pairs(RawAchievementGroupTable) do
      local SingleAchievementGroupInfo = {
        ID = v.ID,
        AchievementList = {},
        Progress = 0,
        Total = 0
      }
      self.AchievementGroupInfo[v.ID] = SingleAchievementGroupInfo
      if v.CategoryID and self.AchievementCategoryInfo[v.CategoryID] then
        table.insert(self.AchievementCategoryInfo[v.CategoryID].AchievementGroupList, v.ID)
      end
    end
  end
  local RawAchievementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AchievementTable)
  if RawAchievementTable then
    for _, v in pairs(RawAchievementTable) do
      local SingleAchievementInfo = {
        ID = v.ID,
        Progress = 0,
        Total = v.NeedCount,
        Rare = v.Rare,
        Visibility = v.Visibility
      }
      self.AchievementInfo[v.ID] = SingleAchievementInfo
      if v.GroupID and self.AchievementGroupInfo[v.GroupID] then
        table.insert(self.AchievementGroupInfo[v.GroupID].AchievementList, v.ID)
      end
    end
  end
end

function It_Achievement_DataStore:InitServerData(MsgInfo)
  _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:InitServerData")
  if not MsgInfo.data then
    _SP.Logger.LogWarn("[Achievement] s_CSM_A_Achievement:InitServerData MsgInfo.data is nil")
    return
  end
  for _, v in pairs(MsgInfo.data.achievement_group_list or {}) do
    if self.AchievementGroupInfo[v.achievement_group_id] ~= nil then
      self.AchievementGroupInfo[v.achievement_group_id].FinishTime = self:_ParseAchievementFinishTime(v.finish_time)
      self.AchievementGroupInfo[v.achievement_group_id].bRewardGet = v.is_rewarded
    end
  end
  for _, v in pairs(MsgInfo.data.achievement_list or {}) do
    if nil ~= self.AchievementInfo[v.achievement_id] then
      self.AchievementInfo[v.achievement_id].Progress = v.progress
      self.AchievementInfo[v.achievement_id].FinishTime = self:_ParseAchievementFinishTime(v.finish_time)
      self.AchievementInfo[v.achievement_id].bRewardGet = v.is_rewarded
    end
  end
  self:_UpdateAchievementSum()
end

function It_Achievement_DataStore:_ParseAchievementFinishTime(finish_time)
  if finish_time and finish_time > 0 then
    return finish_time // 1000
  end
  return nil
end

function It_Achievement_DataStore:_UpdateAchievementSum()
  local ENUM_RARE = _SP.DataManager.DataEnumTypeConfig.AchievementRare
  local ENUM_VIS_Hidden = _SP.DataManager.DataEnumTypeConfig.AchievementVis.Hidden
  self.SumInfo = {
    Rare_Low = 0,
    Rare_Middle = 0,
    Rare_High = 0,
    Sum = 0,
    ClaimableGroup = {},
    ClaimableAchievement = {}
  }
  for _, Group in pairs(self.AchievementGroupInfo) do
    Group.Progress = 0
    Group.Total = #Group.AchievementList
    for _, AchievementID in pairs(Group.AchievementList) do
      local AchievementInfo = self.AchievementInfo[AchievementID]
      if AchievementInfo then
        if AchievementInfo.FinishTime then
          Group.Progress = Group.Progress + 1
          if AchievementInfo.Rare == ENUM_RARE.Low then
            self.SumInfo.Rare_Low = self.SumInfo.Rare_Low + 1
          elseif AchievementInfo.Rare == ENUM_RARE.Middle then
            self.SumInfo.Rare_Middle = self.SumInfo.Rare_Middle + 1
          elseif AchievementInfo.Rare == ENUM_RARE.High then
            self.SumInfo.Rare_High = self.SumInfo.Rare_High + 1
          end
          if AchievementInfo.bRewardGet ~= true then
            table.insert(self.SumInfo.ClaimableAchievement, AchievementID)
          end
        end
        if not AchievementInfo.FinishTime and AchievementInfo.Visibility == ENUM_VIS_Hidden then
          Group.Total = Group.Total - 1
        end
      end
    end
  end
  self.SumInfo.Sum = self.SumInfo.Rare_Low + self.SumInfo.Rare_Middle + self.SumInfo.Rare_High
  for _, Category in pairs(self.AchievementCategoryInfo) do
    Category.Progress = 0
    Category.Total = 0
    for _, GroupID in pairs(Category.AchievementGroupList) do
      local GroupInfo = self.AchievementGroupInfo[GroupID]
      if GroupInfo then
        Category.Progress = Category.Progress + GroupInfo.Progress
        Category.Total = Category.Total + GroupInfo.Total
        if GroupInfo.FinishTime and GroupInfo.bRewardGet ~= true then
          local GroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AchievementGroupTable, GroupID)
          if GroupInfo and GroupInfo.Reward then
            table.insert(self.SumInfo.ClaimableGroup, GroupID)
          end
        end
      end
    end
  end
end

function It_Achievement_DataStore:UpdateServerReward(MsgInfo)
  _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:UpdateServerReward")
  for _, v in pairs(MsgInfo.all_achievement_group_ids or {}) do
    if self.AchievementGroupInfo[v] ~= nil then
      self.AchievementGroupInfo[v].bRewardGet = true
      _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:UpdateServerReward achievement_group_id:%q reward received", v)
    else
      _SP.Logger.LogWarn("[Achievement] s_CSM_A_Achievement:UpdateServerReward achievement_group_id:%q not found", v)
    end
  end
  for _, v in pairs(MsgInfo.all_achievement_ids or {}) do
    if nil ~= self.AchievementInfo[v] then
      self.AchievementInfo[v].bRewardGet = true
      _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:UpdateServerReward achievement_id:%q reward received", v)
    else
      _SP.Logger.LogWarn("[Achievement] s_CSM_A_Achievement:UpdateServerReward achievement_id:%q not found", v)
    end
  end
  self:_UpdateAchievementSum()
end

function It_Achievement_DataStore:GetAchievementCategoryInfo(ID)
  return self.AchievementCategoryInfo[ID]
end

function It_Achievement_DataStore:GetAchievementGroupInfo(ID)
  return self.AchievementGroupInfo[ID]
end

function It_Achievement_DataStore:GetAchievementInfo(ID)
  return self.AchievementInfo[ID]
end

function It_Achievement_DataStore:GetAchievementSum()
  if self.SumInfo ~= nil then
    return self.SumInfo.Sum, self.SumInfo.Rare_High, self.SumInfo.Rare_Middle, self.SumInfo.Rare_Low
  end
  _SP.Logger.LogWarn("[Achievement] It_Achievement_DataStore:GetAchievementSum SumInfo is nil")
  return 0, 0, 0, 0
end

function It_Achievement_DataStore:GetAllClaimableAchievement()
  if self.SumInfo ~= nil then
    return self.SumInfo.ClaimableGroup, self.SumInfo.ClaimableAchievement
  end
  _SP.Logger.LogWarn("[Achievement] It_Achievement_DataStore:GetAllClaimableAchievement SumInfo is nil")
  return {}, {}
end

return It_Achievement_DataStore
