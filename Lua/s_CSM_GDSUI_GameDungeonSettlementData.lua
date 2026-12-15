local s_CSM_GDSUI_GameDungeonSettlementData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDSUI_GameDungeonSettlementData:OnConstruct(waitingList)
  self.CurTypeVitalityCost = 0
  self.TypeLimitCountAll = 0
  self.CurDungeonLimitType = 0
  self.bExitAllowable = true
  self.CurDungeonGroupID = 0
  self.CurDungeonId = 0
  self.CurRecommendLevel = 0
  self.BindCounter = 0
  self.AnimTimerTab = {}
  self.DungeonListData = {}
end

function s_CSM_GDSUI_GameDungeonSettlementData:OnInitialize(waitingList)
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
end

function s_CSM_GDSUI_GameDungeonSettlementData:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDSUI_GameDungeonSettlementData:OnActive()
end

function s_CSM_GDSUI_GameDungeonSettlementData:OnClear(waitingList)
end

function s_CSM_GDSUI_GameDungeonSettlementData:OnUnInitialize()
end

function s_CSM_GDSUI_GameDungeonSettlementData:InitDungeonListData()
  self.DungeonListData = {}
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if not DungeonsClientTab then
    return
  end
  local TabIndex = 0
  for DungeonId, DungeonInfo in pairs(DungeonsClientTab) do
    if DungeonInfo.DungeonGroupID and DungeonInfo.DungeonGroupID == self.CurDungeonGroupID then
      TabIndex = TabIndex + 1
      self.DungeonListData[TabIndex] = {
        DungeonId,
        DungeonInfo.Difficult,
        DungeonInfo.DifficultPic
      }
    end
  end
  table.sort(self.DungeonListData, function(a, b)
    return a[2] < b[2]
  end)
end

function s_CSM_GDSUI_GameDungeonSettlementData:ChoseDifficultLevel(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if DungeonsClientTab then
    local DungeonsInfo = DungeonsClientTab[DungeonId]
    if DungeonsInfo then
      self.CurDungeonId = DungeonId
      self.CurRecommendLevel = DungeonsInfo.RecommendLevel
    end
  end
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonsTypeInfo(DungeonTypeInst)
  if DungeonTypeInst then
    local P_DungeonsTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
    if P_DungeonsTypeTable then
      local DungeonsTypeInfo = P_DungeonsTypeTable[DungeonTypeInst]
      if DungeonsTypeInfo then
        return DungeonsTypeInfo.LimitType, DungeonsTypeInfo.LimitParam, DungeonsTypeInfo.VitalityCost, DungeonsTypeInfo.Exit
      end
    end
  end
  return nil
end

function s_CSM_GDSUI_GameDungeonSettlementData:InitDataByDungeonsSys(DungeonsID, DungeonsTypeInst)
  self:ChoseDifficultLevel(DungeonsID)
  local LimitType, LimitCount, VitalityCost, bExitAllowable = self:GetCurDungeonsTypeInfo(DungeonsTypeInst)
  self.CurDungeonLimitType = LimitType or self.CurDungeonLimitType
  self.CurTypeVitalityCost = VitalityCost or self.CurTypeVitalityCost
  self.TypeLimitCountAll = LimitCount or self.TypeLimitCountAll
  self.bExitAllowable = bExitAllowable or self.bExitAllowable
  self.BindCounter = 0
  self.AnimTimerTab = {}
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonsID)
  if not DungeonsClientTabInfo then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", DungeonsID, nil, "s_CSM_GDSUI_GameDungeonSettlementData:InitDataByDungeonsSys DungeonsClientTabInfo not found DungeonsID:%s", tostring(DungeonsID))
    return
  end
  self.CurDungeonGroupID = DungeonsClientTabInfo.DungeonGroupID
  self:InitDungeonListData()
end

function s_CSM_GDSUI_GameDungeonSettlementData:IsWorldLevelBossSettlement()
  return self:GetCurDungeonTypeByID(self.CurDungeonId) == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss
end

function s_CSM_GDSUI_GameDungeonSettlementData:CanRechallenge()
  local DungeonTypeInstID
  if self.RepeatableDungeonSystemModule then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(self.CurDungeonId)
    if DungeonData then
      DungeonTypeInstID = DungeonData.DungeonTypeInstID
    end
  end
  local P_DungeonsTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable)
  if P_DungeonsTypeTable and DungeonTypeInstID then
    local DungeonsTypeInfo = P_DungeonsTypeTable[DungeonTypeInstID]
    if DungeonsTypeInfo then
      return DungeonsTypeInfo.bRepeatSupport
    end
  end
  return false
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonData()
  return self.CurDungeonId, self.CurTypeVitalityCost, self.CurRecommendLevel, self.CurDungeonLimitType, self.TypeLimitCountAll
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonTypeByID(DungeonId)
  if not self.RepeatableDungeonSystemModule then
    _SP.Logger.LogError("s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonTypeByID RepeatableDungeonSystemModule is nil pls check")
    return
  end
  if self.RepeatableDungeonSystemModule then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(DungeonId)
    if DungeonData then
      return DungeonData.DungeonType
    end
  end
  return nil
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonID()
  return self.CurDungeonId
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetSettlementSuccessBtnInfoByID(DungeonId)
  local IsShowNextLevel = false
  local IsHighestLevel = false
  local IsNextLevelUnlock = false
  local DungeonsGroupNameId
  local NextDungeonId = 0
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_GDSUI_GameDungeonSettlementData:GetSettlementSuccessBtnInfoByID GlobalEventModule not found")
    return IsShowNextLevel, IsHighestLevel, IsNextLevelUnlock, DungeonsGroupNameId, NextDungeonId
  end
  local DungeonsGroupTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, self.CurDungeonGroupID)
  if DungeonsGroupTabInfo then
    if DungeonsGroupTabInfo.DungeonSettlementConfirmAction == _SP.DataManager.DataEnumTypeConfig.DungeonSettlementConfirmAction.NextLevel then
      IsShowNextLevel = true
    end
    DungeonsGroupNameId = DungeonsGroupTabInfo.DungeonGroupName
  end
  local DungeonListLen = #self.DungeonListData
  if self.DungeonListData[DungeonListLen] and self.DungeonListData[DungeonListLen][1] == DungeonId then
    IsHighestLevel = true
  else
    for i = 1, DungeonListLen - 1 do
      if self.DungeonListData[i][1] == DungeonId then
        NextDungeonId = self.DungeonListData[i + 1][1]
        local P_DungeonsTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, NextDungeonId)
        local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, NextDungeonId)
        if P_DungeonsTabInfo and DungeonInfo then
          IsNextLevelUnlock = DungeonInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
        end
      end
    end
  end
  return IsShowNextLevel, IsHighestLevel, IsNextLevelUnlock, DungeonsGroupNameId, NextDungeonId
end

function s_CSM_GDSUI_GameDungeonSettlementData:GetCurDungeonGroupInfo()
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if DungeonsGroupTab then
    local DungeonsGroupTabInfo = DungeonsGroupTab[self.CurDungeonGroupID]
    if DungeonsGroupTabInfo then
      return DungeonsGroupTabInfo
    end
  end
end

return s_CSM_GDSUI_GameDungeonSettlementData
