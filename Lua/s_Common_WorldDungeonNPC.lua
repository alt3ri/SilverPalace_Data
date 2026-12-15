local s_Common_WorldDungeonNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_WorldDungeonNPC:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnConstruct"))
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.WorldDungeonNPC
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable)
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable
  self.Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCConfig)[1]
  self.HideStates = {}
  for _, value in ipairs(self.Config.HideStates) do
    self.HideStates[value] = true
  end
  self.bCurrentHide = false
  self.DungeonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  self.DungeonBattleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsBattleTable)
  self.DungeonsClientTabInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable)
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnWorldDungeonNPCStateChange)
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.CurrentNPCs = {}
  self.ActiveWorldDungeonList = {}
  self.UnlockWorldDungeonList = {}
  self.StreamingStateList = {}
  self.InstancePool = {}
end

function s_Common_WorldDungeonNPC:OnInitialize(WaitingList)
  self:CreateObjectPool()
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if self.RepeatableDungeonSystemModule == nil then
    _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnInitialize, RepeatableDungeonSystemModule is nil"))
    return
  end
  self.OnZombieWaveUnlockHandle = self.RepeatableDungeonSystemModule:RegisterZombieWaveUnlockStateChange(self, self.OnZombieWaveUnlock)
  self.OnWorldDungeonsUnlockHandle = self.RepeatableDungeonSystemModule:RegisterWorldDungeonUnlock(self, self.OnWorldDungeonsUnlock)
  self.OnWorldDungeonsActiveHandle = self.RepeatableDungeonSystemModule:RegisterWorldDungeonActivate(self, self.OnWorldRepeatableDungeonsActive)
  local FuncNpcInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if FuncNpcInfoSystem then
    FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(self.FunctionalNPCType, self, self.GetNPCInfoID)
  end
end

function s_Common_WorldDungeonNPC:OnActive()
  self:UpdateAllUnlockDungeonList()
end

function s_Common_WorldDungeonNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.WorldDungeonNPCObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.WorldDungeonNPCInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_Common_WorldDungeonNPC:GetObjectFromPool(NPCData, ExtraInfo)
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.WorldDungeonNPCInstanceLuaTablePath).New()
  end
end

function s_Common_WorldDungeonNPC:ReturnObjectToPool(FunctionalNPC)
  self.InstancePool[#self.InstancePool + 1] = FunctionalNPC
end

function s_Common_WorldDungeonNPC:ClearAllNPCs()
  for _, NPC in pairs(self.CurrentNPCs) do
    NPC:Deactivate()
    NPC:Destroy()
  end
  self.CurrentNPCs = {}
end

function s_Common_WorldDungeonNPC:OnClear()
  self:ClearAllNPCs()
end

function s_Common_WorldDungeonNPC:OnUnInitialize()
  self.ParentSubModule.SubSystems.FunctionalNPC:UnregisterOnGetTemplateData(self.FunctionalNPCType)
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
  end
  self.OnFunctionalNPCStateChangeHandle = nil
  if nil ~= self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
  if nil ~= self.RepeatableDungeonSystemModule then
    if nil ~= self.OnWorldBossUnlockHandle then
      self.RepeatableDungeonSystemModule:UnregisterWorldBossUnlockStateChange(self.OnWorldBossUnlockHandle)
      self.OnWorldBossUnlockHandle = nil
    end
    if nil ~= self.OnZombieWaveUnlockHandle then
      self.RepeatableDungeonSystemModule:UnregisterZombieWaveUnlockStateChange(self.OnZombieWaveUnlockHandle)
      self.OnZombieWaveUnlockHandle = nil
    end
    if nil ~= self.OnZombieWaveUnlockHandle then
      self.RepeatableDungeonSystemModule:UnregisterZombieWaveUnlockStateChange(self.OnZombieWaveUnlockHandle)
      self.OnZombieWaveUnlockHandle = nil
    end
    if nil ~= self.OnWorldDungeonsUnlockHandle then
      self.RepeatableDungeonSystemModule:UnregisterWorldDungeonUnlock(self.OnWorldDungeonsUnlockHandle)
      self.OnWorldDungeonsUnlockHandle = nil
    end
    if nil ~= self.OnWorldDungeonsActiveHandle then
      self.RepeatableDungeonSystemModule:UnregisterWorldDungeonActivate(self.OnWorldDungeonsActiveHandle)
      self.OnWorldDungeonsActiveHandle = nil
    end
  end
  self.UnlockWorldDungeonList = {}
  self.ActiveWorldDungeonList = {}
  self.StreamingStateList = {}
  self.InstancePool = {}
end

function s_Common_WorldDungeonNPC:UpdateAllUnlockDungeonList()
  if self.RepeatableDungeonSystemModule == nil then
    _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:UpdateAllUnlockDungeonList, self.RepeatableDungeonSystemModule is nil"))
    return
  end
  local ListAll = {}
  local ListZombie = self.RepeatableDungeonSystemModule:GetZombieWaveList()
  table.insert(ListAll, ListZombie)
  self:UpdateUnlockDungeonList(ListAll)
  local ListRepeatable = self.RepeatableDungeonSystemModule:GetActiveWorldDungeonGroup()
  local ListUnLockDungeon = self.RepeatableDungeonSystemModule:GetUnlockedWorldDungeonGroup()
  for _, GroupID in pairs(ListUnLockDungeon) do
    self.UnlockWorldDungeonList[GroupID] = true
    self.ActiveWorldDungeonList[GroupID] = true
  end
  for _, GroupID in pairs(ListRepeatable) do
    self.ActiveWorldDungeonList[GroupID] = true
  end
end

function s_Common_WorldDungeonNPC:UpdateUnlockDungeonList(ListAll)
  self.UnlockWorldDungeonList = {}
  for _, List in pairs(ListAll) do
    for _, id in pairs(List) do
      self.UnlockWorldDungeonList[id] = true
    end
  end
end

function s_Common_WorldDungeonNPC:CheckDungeonIsUnlock(DungeonID)
  if self.UnlockWorldDungeonList[DungeonID] == true then
    return true
  end
  return false
end

function s_Common_WorldDungeonNPC:CheckDungeonGroupIsActive(DungeonID)
  if self.ActiveWorldDungeonList[DungeonID] == true then
    return true
  end
  return false
end

function s_Common_WorldDungeonNPC:OnWorldDungeonNPCStateChange(InstanceState, NPCData, Callback)
  local id = NPCData.ID
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:OnWorldDungeonNPCStateChange, ID=%d, TemplateData is nil", id))
    return
  end
  local NPCStateData = {
    State = InstanceState,
    Data = NPCData,
    TemplateData = TemplateData
  }
  self.StreamingStateList[id] = NPCStateData
  self:RefreshNPC(id)
end

function s_Common_WorldDungeonNPC:OnWorldDungeonsUnlock(GroupID)
  _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnWorldRepeatableDungeonsUnlock, ID=%d", GroupID))
  self.UnlockWorldDungeonList[GroupID] = true
  for _, Instance in pairs(self.CurrentNPCs) do
    if Instance.TemplateData.DungeonGroupID > 0 and Instance.TemplateData.DungeonGroupID == GroupID then
      Instance:OnWorldDungeonNPCUnlock(GroupID)
    end
  end
end

function s_Common_WorldDungeonNPC:OnWorldRepeatableDungeonsActive(GroupID)
  _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnWorldRepeatableDungeonsActive, ID=%d", GroupID))
  self.ActiveWorldDungeonList[GroupID] = true
  local NPCInstanceID
  for id, value in pairs(self.StreamingStateList) do
    if value.TemplateData.DungeonGroupID == GroupID then
      NPCInstanceID = id
    end
  end
  if nil ~= NPCInstanceID then
    self:RefreshNPC(NPCInstanceID)
  end
end

function s_Common_WorldDungeonNPC:OnWorldBossUnlock(ID, NewState)
  _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnWorldBossUnlock, ID=%d", ID))
  self.UnlockWorldDungeonList[ID] = true
  local NPCInstanceID
  for id, value in pairs(self.StreamingStateList) do
    if value.TemplateData.DungeonID == ID then
      NPCInstanceID = id
    end
  end
  if nil ~= NPCInstanceID then
    self:RefreshNPC(NPCInstanceID)
  end
end

function s_Common_WorldDungeonNPC:OnZombieWaveUnlock(ID, NewState)
  _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:OnWorldBossUnlock, ID=%d", ID))
  self.UnlockWorldDungeonList[ID] = true
  local NPCInstanceID
  for id, value in pairs(self.StreamingStateList) do
    if value.TemplateData.DungeonID == ID then
      NPCInstanceID = id
    end
  end
  if nil ~= NPCInstanceID then
    self:RefreshNPC(NPCInstanceID)
  end
end

function s_Common_WorldDungeonNPC:RefreshNPC(id)
  local NPCStateData = self.StreamingStateList[id]
  if nil == NPCStateData then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:RefreshNPC, NPCStateData is nil"))
    return
  end
  local NPCData = NPCStateData.Data
  local InstanceState = NPCStateData.State
  local TemplateData = NPCStateData.TemplateData
  local SwitchState = UE.ESPLEInstancesState
  self:UpdateAllUnlockDungeonList()
  if TemplateData.DungeonID and TemplateData.DungeonID > 0 then
    if not self:CheckDungeonIsUnlock(TemplateData.DungeonID) then
      _SP.Logger.Log(string.format("s_Common_WorldDungeonNPC:RefreshNPC, DungeonNPCID=%d, DungeonID=%d  DungeonGroupID=%d is locked", id, TemplateData.DungeonID, TemplateData.DungeonGroupID))
      return
    end
  elseif TemplateData.DungeonGroupID and TemplateData.DungeonGroupID > 0 then
    if not self:CheckDungeonGroupIsActive(TemplateData.DungeonGroupID) then
      return
    end
  else
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:RefreshNPC, DungeonNPCID=%d, DungeonID=%d  DungeonGroupID=%d Setting error", id, TemplateData.DungeonID, TemplateData.DungeonGroupID))
  end
  if InstanceState == SwitchState.Load then
    if nil == self.CurrentNPCs[id] then
      self.CurrentNPCs[id] = self:LoadWorldDungeonNPCInstance(NPCData)
    end
  elseif InstanceState == SwitchState.Active then
    if nil == self.CurrentNPCs[id] then
      self.CurrentNPCs[id] = self:LoadWorldDungeonNPCInstance(NPCData)
    end
    if nil ~= self.CurrentNPCs[id] then
      self.CurrentNPCs[id]:Activate()
    end
  elseif InstanceState == SwitchState.Deactive then
    if nil ~= self.CurrentNPCs[id] then
      self.CurrentNPCs[id]:Deactivate()
    end
  elseif InstanceState == SwitchState.Unload and nil ~= self.CurrentNPCs[id] then
    self.CurrentNPCs[id]:Deactivate()
    self:UnloadWorldDungeonNPCInstance(NPCData)
    self.CurrentNPCs[id] = nil
  end
end

function s_Common_WorldDungeonNPC:LoadWorldDungeonNPCInstance(NPCData)
  local TemplateData = self.TemplateDataTable[NPCData.TemplateID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:LoadWorldDungeonNPCInstance, TemplateData is nil, NPCData=%s", tostring(NPCData)))
    return nil
  end
  local DirtyNPCData = {}
  _SP.DeepCopyTable(NPCData, DirtyNPCData)
  if TemplateData.DungeonGroupID > 0 and self.UnlockWorldDungeonList[TemplateData.DungeonGroupID] then
    DirtyNPCData.StartState = 3
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if FuncNpcCommonFunctionSystem then
    FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, TemplateData)
  end
  local NPCInstance = self:GetObjectFromPool(NPCData)
  NPCInstance:OnConstruct_Base(self, NPCData.ID, DirtyNPCData, TemplateData)
  return NPCInstance
end

function s_Common_WorldDungeonNPC:UnloadWorldDungeonNPCInstance(NPCData)
  self.CurrentNPCs[NPCData.ID]:Destroy()
  local NPCInstance = self.CurrentNPCs[NPCData.ID]
  self:ReturnObjectToPool(NPCInstance)
  self.CurrentNPCs[NPCData.ID] = nil
end

function s_Common_WorldDungeonNPC:GetBattleInfoByDungeonID(ID)
  local DungeonInfo = self.DungeonTable[ID]
  if nil == DungeonInfo then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:GetBattleInfoByDungeonID, DungeonID=%d is not exist", ID))
    return nil
  end
  if 1 ~= #DungeonInfo.BattleID then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:GetBattleInfoByDungeonID, DungeonID=%d, BattleID number is not 1", ID))
    return nil
  end
  local DungeonBattleInfo = self.DungeonBattleTable[DungeonInfo.BattleID[1]]
  if nil == DungeonBattleInfo then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:GetBattleInfoByDungeonID, DungeonID=%d, BattleID=%d is not exist", ID, DungeonInfo.BattleID[1]))
    return nil
  end
  return DungeonBattleInfo
end

function s_Common_WorldDungeonNPC:GetBattleInfoByDungeonGroupID(GroupID)
  local DungeonID = 0
  for i, v in ipairs(self.DungeonsClientTabInfo) do
    if v.DungeonGroupID == GroupID then
      DungeonID = v.ID
      break
    end
  end
  if 0 == DungeonID then
    _SP.Logger.LogWarn(string.format("s_Common_WorldDungeonNPC:GetBattleInfoByDungeonID, GroupID=%d  DungeonID=%d cant find Config", GroupID, DungeonID))
    return nil
  end
  return self:GetBattleInfoByDungeonID(DungeonID)
end

function s_Common_WorldDungeonNPC:GetBattleAreaModule()
  return self.ParentSubModule:GetOtherSubModule("BattleAreaSubModule")
end

function s_Common_WorldDungeonNPC:GetWorldDungeonGameplayModule()
  return self.ParentSubModule:GetOtherSubModule("WorldDungeonGameplayModule")
end

function s_Common_WorldDungeonNPC:OnWorldStateChange(FromWorldState, ToWorldState)
  local bShowHide = false
  for State, _ in pairs(self.HideStates) do
    if _SP.WorldStateSystem:IsContainsTargetState(State) then
      if self.bCurrentHide == true then
        return
      end
      bShowHide = true
      break
    end
  end
  if self.bCurrentHide == bShowHide then
    return
  end
  self.bCurrentHide = bShowHide
  for _, NPC in pairs(self.CurrentNPCs) do
    if NPC.TemplateData and NPC.TemplateData.DungeonID and NPC.TemplateData.DungeonID > 0 then
      NPC:SetZombieWaveNPCHide(self.bCurrentHide)
    end
  end
end

function s_Common_WorldDungeonNPC:GetNPCInfoID(InstanceID, OutNPCTemplateData)
  local FunctionalNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, InstanceID)
  if not FunctionalNPCData or not self.TemplateDataTable[FunctionalNPCData.TemplateID] then
    return
  end
  self:UpdateAllUnlockDungeonList()
  local TemplateID = FunctionalNPCData.TemplateID
  if self.TemplateDataTable[TemplateID].DungeonGroupID and self.TemplateDataTable[TemplateID].DungeonGroupID > 0 then
    if self.TemplateDataTable[TemplateID].DungeonGroupID > 0 and self.ActiveWorldDungeonList[self.TemplateDataTable[TemplateID].DungeonGroupID] == true then
      if true == self.UnlockWorldDungeonList[self.TemplateDataTable[TemplateID].DungeonGroupID] then
        OutNPCTemplateData.CurState = 2
      else
        OutNPCTemplateData.CurState = 1
      end
      return
    end
    OutNPCTemplateData.CurState = -1
    return
  end
end

function s_Common_WorldDungeonNPC:GetMonsterClusterIDByDungeonID(DungeonID)
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID then
    for _, Data in pairs(self.TemplateDataTable) do
      if Data.DungeonGroupID == DungeonsClientTabInfo.DungeonGroupID then
        return Data.DungeonClusterID
      end
    end
  end
  return 0
end

function s_Common_WorldDungeonNPC:IsDungeonClusterLoaded(DungeonID)
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID then
    for _, Instance in pairs(self.CurrentNPCs) do
      if Instance.TemplateData.DungeonGroupID == DungeonsClientTabInfo.DungeonGroupID then
        return Instance:IsDungeonClusterLoaded()
      end
    end
  end
  return true
end

function s_Common_WorldDungeonNPC:GetScenarioIDByDungeonID(DungeonID)
  local DungeonsClientTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
  if DungeonsClientTabInfo and DungeonsClientTabInfo.DungeonGroupID then
    for _, Data in pairs(self.TemplateDataTable) do
      if Data.DungeonGroupID == DungeonsClientTabInfo.DungeonGroupID then
        if Data.DisplayEntityID and Data.DisplayEntityID > 0 and Data.ScenarioID and Data.ScenarioID > 0 then
          return Data.ScenarioID, Data.DisplayEntityPosition, Data.DisplayEntityRotation
        end
        return 0
      end
    end
  end
  return 0
end

return s_Common_WorldDungeonNPC
