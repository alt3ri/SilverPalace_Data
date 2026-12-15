local It_RepeatableDungeon_DataStore = {}

function It_RepeatableDungeon_DataStore:OnConstruct(DungeonCommonSystem)
  self.DungeonInfo = {}
  self.DungeonTypeInstInfo = {}
  self.DungeonCommonSystem = DungeonCommonSystem
end

function It_RepeatableDungeon_DataStore:InitDataTable()
  local GlobalEventModule = self.DungeonCommonSystem:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:It_RepeatableDungeon_DataStore:InitDataTable() GlobalEvent Module not found")
    return
  end
  local RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DungeonTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  if not RepeatableDungeonsTable or not DungeonTypeTable then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Common:It_RepeatableDungeon_DataStore:InitDataTable() RepeatableDungeonsTable or DungeonTypeTable not found")
    return
  end
  for _, v in pairs(RepeatableDungeonsTable or {}) do
    local TempDungeonInfo = {
      ID = v.ID,
      FinishedCount = 0,
      DungeonTypeInstID = v.DungeonTypeID,
      DungeonType = DungeonTypeTable[v.DungeonTypeID] and DungeonTypeTable[v.DungeonTypeID].Type,
      DungeonGroup = v.DungeonGroupID
    }
    self.DungeonInfo[v.ID] = TempDungeonInfo
  end
  for _, v in pairs(DungeonTypeTable or {}) do
    local TempDungeonTypeInfo = {
      ID = v.ID,
      Type = v.Type,
      LimitType = v.LimitType,
      LimitParam = v.LimitParam
    }
    if TempDungeonTypeInfo.LimitType ~= _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.None then
      TempDungeonTypeInfo.CountDay = v.LimitParam
      TempDungeonTypeInfo.CountWeek = v.LimitParam
    end
    self.DungeonTypeInstInfo[v.ID] = TempDungeonTypeInfo
  end
end

function It_RepeatableDungeon_DataStore:UpdateDungeonTypeChallengedCountData(DungeonCountData)
  for _, v in pairs(DungeonCountData or {}) do
    if self.DungeonTypeInstInfo[v.type_instance] and self.DungeonTypeInstInfo[v.type_instance].LimitParam then
      if v.count_day then
        self.DungeonTypeInstInfo[v.type_instance].CountDay = self.DungeonTypeInstInfo[v.type_instance].LimitParam - v.count_day
      end
      if v.count_week then
        self.DungeonTypeInstInfo[v.type_instance].CountWeek = self.DungeonTypeInstInfo[v.type_instance].LimitParam - v.count_week
      end
    else
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] It_RepeatableDungeon_DataStore:UpdateDungeonTypeChallengedCountData DungeonType:%q not found", v.type_instance)
    end
  end
end

function It_RepeatableDungeon_DataStore:UpdateDungeonData(DungeonInfoList)
  for _, v in pairs(DungeonInfoList or {}) do
    if self.DungeonInfo[v.id] then
      self.DungeonInfo[v.id].FinishedCount = v.count
    else
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] It_RepeatableDungeon_DataStore:UpdateDungeonData DungeonID:%q not found", v.id)
    end
  end
end

function It_RepeatableDungeon_DataStore:UpdateDungeonDropSelect(select_reward_data)
  for _, v in pairs(select_reward_data or {}) do
    if self.DungeonInfo[v.dungeons_id] then
      self.DungeonInfo[v.dungeons_id].DropID = 0 ~= v.select_drop_id and v.select_drop_id or nil
      self.DungeonInfo[v.dungeons_id].ContinuousTimes = 0 ~= v.continuous_times and v.continuous_times or nil
    else
      _SP.Logger.LogWarn("[RepeatableDungeonSystem] It_RepeatableDungeon_DataStore:UpdateDungeonDropSelect DungeonID:%q not found", v.dungeons_id)
    end
  end
end

function It_RepeatableDungeon_DataStore:GetDungeonData(DungeonID)
  return self.DungeonInfo[DungeonID]
end

function It_RepeatableDungeon_DataStore:GetDungeonTypeInstData(DungeonTypeID)
  return self.DungeonTypeInstInfo[DungeonTypeID]
end

return It_RepeatableDungeon_DataStore
