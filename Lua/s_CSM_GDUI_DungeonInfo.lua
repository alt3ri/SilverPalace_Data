local s_CSM_GDUI_DungeonInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_DungeonInfo:OnConstruct(waitingList)
  self.Delegate_UpdateTaskStateFightDesc = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_UpdateInfoBySysControl = _SP.DeclarationUtil.LuaDelegate()
  self.CurTypeVitalityCost = 0
  self.TypeLimitCountAll = 0
  self.CurDungeonLimitType = 0
  self.bExitAllowable = true
  self.CurDungeonGroupID = 0
  self.CurGroupIconPath = ""
  self.CurDungeonId = 0
  self.CurRecommendLevel = 0
  self.DungeonGroupUnlockState = {}
  self.BindCounter = 0
  self.AnimTimerTab = {}
  self.DungeonListData = {}
  self.IsInDungeonFight = false
  self.CurBattleID = 0
end

function s_CSM_GDUI_DungeonInfo:OnInitialize(waitingList)
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  self.FightDescNumSum = 0
  self.FightDescNumCur = 0
end

function s_CSM_GDUI_DungeonInfo:SetDungeonTargetTextParam(...)
  local args = {
    ...
  }
  self.FightDescNumCur = args[1]
  self.FightDescNumSum = args[2]
  self.Delegate_UpdateTaskStateFightDesc:ExecuteIfBind()
end

function s_CSM_GDUI_DungeonInfo:SetGroupInfoByGroupID(GroupID)
  local DungeonsTypeTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if not DungeonsTypeTab or not DungeonsGroupTab then
    return
  end
  for ID, Info in pairs(DungeonsTypeTab) do
    local ItemListIdTab = Info.ListID
    for _, v in pairs(ItemListIdTab) do
      local IdNum = tonumber(v)
      IdNum = math.floor(IdNum)
      if GroupID == IdNum then
        local ItemInfo = DungeonsGroupTab[IdNum]
        if ItemInfo then
          self.CurGroupIconPath = Info.TabIcon
          self.CurDungeonLimitType, self.TypeLimitCountAll, self.CurTypeVitalityCost, self.bExitAllowable = self:GetCurDungeonsTypeInfo(Info.DungeonTypeInst)
        end
        return
      end
    end
  end
end

function s_CSM_GDUI_DungeonInfo:InitDataByDungeonsSys(DungeonsID, DungeonsTypeInst)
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
    _SP.Logger.LogCfgError("C_RepeatableDungeonsClientTable", DungeonsID, nil, "s_CSM_GDUI_DungeonInfo:InitDataByDungeonsSys DungeonsClientTabInfo not found DungeonsID:%s", tostring(DungeonsID))
    return
  end
  self.CurDungeonGroupID = DungeonsClientTabInfo.DungeonGroupID
  self:InitDungeonListData()
end

function s_CSM_GDUI_DungeonInfo:IsWorldLevelBossSettlement()
  return self:GetCurDungeonTypeByID(self.CurDungeonId) == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss
end

function s_CSM_GDUI_DungeonInfo:GetCurDungeonsTypeInfo(DungeonTypeInst)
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

function s_CSM_GDUI_DungeonInfo:OnActive()
end

function s_CSM_GDUI_DungeonInfo:OnClear(waitingList)
end

function s_CSM_GDUI_DungeonInfo:OnUnInitialize()
  self.Delegate_UpdateTaskStateFightDesc:UnBind()
  self.Delegate_UpdateInfoBySysControl:UnBind()
end

function s_CSM_GDUI_DungeonInfo:InitDungeonListData()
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

function s_CSM_GDUI_DungeonInfo:GetDungeonListData()
  return self.DungeonListData
end

function s_CSM_GDUI_DungeonInfo:ChoseDifficultLevel(DungeonId)
  local DungeonsClientTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  if DungeonsClientTab then
    local DungeonsInfo = DungeonsClientTab[DungeonId]
    if DungeonsInfo then
      self.CurDungeonId = DungeonId
      self.CurRecommendLevel = DungeonsInfo.RecommendLevel
    end
  end
end

function s_CSM_GDUI_DungeonInfo:GetCurDungeonGroupInfo()
  local DungeonsGroupTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable)
  if DungeonsGroupTab then
    local DungeonsGroupTabInfo = DungeonsGroupTab[self.CurDungeonGroupID]
    if DungeonsGroupTabInfo then
      return DungeonsGroupTabInfo
    end
  end
end

function s_CSM_GDUI_DungeonInfo:GetCurDungeonData()
  return self.CurDungeonId, self.CurTypeVitalityCost, self.CurRecommendLevel, self.CurDungeonLimitType, self.TypeLimitCountAll
end

function s_CSM_GDUI_DungeonInfo:GeDungeonLimitData()
  return self.CurDungeonLimitType, self.TypeLimitCountAll
end

function s_CSM_GDUI_DungeonInfo:GetCurDungeonID()
  return self.CurDungeonId
end

function s_CSM_GDUI_DungeonInfo:GetCurDungeonTypeByID(DungeonId)
  if self.RepeatableDungeonSystemModule then
    local DungeonData = self.RepeatableDungeonSystemModule:GetDungeonData(DungeonId)
    if DungeonData then
      return DungeonData.DungeonType
    end
  end
  return nil
end

function s_CSM_GDUI_DungeonInfo:GetSettlementSuccessBtnInfoByID(DungeonId)
  local IsShowNextLevel = false
  local IsHighestLevel = false
  local IsNextLevelUnlock = false
  local DungeonsGroupNameId
  local NextDungeonId = 0
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonInfo:GetSettlementSuccessBtnInfoByID GlobalEventModule not found")
    return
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

function s_CSM_GDUI_DungeonInfo:GetExitAllowableVal()
  return self.bExitAllowable
end

function s_CSM_GDUI_DungeonInfo:GetCurTypeVitalityCost()
  return self.CurTypeVitalityCost
end

function s_CSM_GDUI_DungeonInfo:IsDungeonUnLock(DungeonIdInt)
  if self.DungeonGroupUnlockState[DungeonIdInt] then
    return true
  else
    return false
  end
end

function s_CSM_GDUI_DungeonInfo:GetIsInDungeonFight()
  return self.IsInDungeonFight
end

function s_CSM_GDUI_DungeonInfo:SetCurBattleID(CurBattleID)
  if not CurBattleID then
    self.CurBattleID = self.CurBattleID or 0
  else
    self.CurBattleID = CurBattleID
  end
end

function s_CSM_GDUI_DungeonInfo:GetCurGroupIconPath()
  return self.CurGroupIconPath
end

function s_CSM_GDUI_DungeonInfo:GetTaskTransIdAndNumInFight()
  local C_DungeonsBattleTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable, self.CurBattleID)
  if C_DungeonsBattleTabInfo and C_DungeonsBattleTabInfo.BattleTarget then
    return C_DungeonsBattleTabInfo.BattleTarget, self.FightDescNumCur, self.FightDescNumSum
  else
    _SP.Logger.LogFormat("s_CSM_GDUI_DungeonInfo:GetTaskTransIdInFight  get Table  C_RepeatableDungeonsBattleTable Data is nil   DungeonId:%d  CurBattleID:%d", self.CurDungeonId, self.CurBattleID)
  end
  return nil, self.FightDescNumCur, self.FightDescNumSum
end

function s_CSM_GDUI_DungeonInfo:CloseThisWidget()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
  end
end

function s_CSM_GDUI_DungeonInfo:HasNewDungeonLevel(DungeonGroupID)
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_GDUI_DungeonInfo:HasNewDungeonLevel GlobalEventModule not found")
    return false, 0
  end
  local DungeonGroupInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, DungeonGroupID)
  local LatestDungeonIndex = 0
  if DungeonGroupInfo and DungeonGroupInfo.bHidden ~= true then
    local EnteredDungeonIDString = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.RepeatableDungeonsGroup, tostring(DungeonGroupID))
    local NewDungeonIDList = {}
    for i = 1, _SP.SPUtil.CountTableNum(self.DungeonListData) do
      local DungeonID = self.DungeonListData[i][1]
      local DungeonInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
      local bUnlocked = DungeonInfo and DungeonInfo.UnlockCondition == nil or GlobalEventModule:IsUnlockConditionReached(DungeonInfo.UnlockCondition)
      if self.RepeatableDungeonSystemModule and bUnlocked and self.RepeatableDungeonSystemModule:IsDungeonFirstPass(DungeonID) and nil == string.find(EnteredDungeonIDString, tostring(DungeonID)) then
        table.insert(NewDungeonIDList, DungeonID .. "#")
        LatestDungeonIndex = i
      end
    end
    if #NewDungeonIDList > 0 then
      _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.RepeatableDungeonsGroup, tostring(DungeonGroupID), EnteredDungeonIDString .. table.concat(NewDungeonIDList))
      return true, LatestDungeonIndex
    end
    _SP.Logger.Log("s_CSM_RDS_Common:HasNewDungeonLevel: No New DungeonGroup found")
  end
  return false, LatestDungeonIndex
end

return s_CSM_GDUI_DungeonInfo
