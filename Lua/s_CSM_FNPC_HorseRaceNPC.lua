local s_CSM_FNPC_HorseRaceNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_HorseRaceNPC:OnConstruct()
  self.FunctionalNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.HorseRaceNPC
  self.TemplateDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRacingNPCTemplate)
  self.ParentSubModule.SubModuleConfig.FunctionalNPCTemplateTableName[self.FunctionalNPCType] = _SP.DataManager.DBConfig.TableType.C_HorseRacingNPCTemplate
  self.FunctionalNPCSystem = self.ParentSubModule.SubSystems.FunctionalNPC
  self.CurrentNPCs = {}
  self.InstancePool = {}
  self.OnFunctionalNPCStateChangeHandle = self.ParentSubModule:RegisterFunctionalNPCStateChange(self.FunctionalNPCType, self, self.OnHorseRaceNPCStateChange)
end

function s_CSM_FNPC_HorseRaceNPC:OnInitialize()
  local FuncNpcInfoSystem = self:GetSubModuleOtherSystem("FuncNpcInfoSystem")
  if FuncNpcInfoSystem then
    FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(self.FunctionalNPCType, self, self.GetNPCInfoID)
  end
end

function s_CSM_FNPC_HorseRaceNPC:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.HorseRaceNPCObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HorseRaceInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_CSM_FNPC_HorseRaceNPC:GetObjectFromPool(NPCData, ExtraInfo)
  local count = #self.InstancePool
  if count > 0 then
    local obj = self.InstancePool[count]
    self.InstancePool[count] = nil
    return obj
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.HorseRaceInstanceLuaTablePath).New()
  end
end

function s_CSM_FNPC_HorseRaceNPC:ReturnObjectToPool(FunctionalNPC)
  self.InstancePool[#self.InstancePool + 1] = FunctionalNPC
end

function s_CSM_FNPC_HorseRaceNPC:OnUnInitialize()
  if self.OnFunctionalNPCStateChangeHandle ~= nil then
    self.ParentSubModule:UnregisterFunctionalNPCStateChange(self.FunctionalNPCType, self.OnFunctionalNPCStateChangeHandle)
    self.OnFunctionalNPCStateChangeHandle = nil
  end
  self.FunctionalNPCSystem:UnregisterOnGetTemplateData(self.FunctionalNPCType)
  self.CurrentNPCs = nil
  self.TemplateDataTable = nil
  self.InstancePool = {}
end

function s_CSM_FNPC_HorseRaceNPC:OnHorseRaceNPCStateChange(InstanceState, NPCData, Callback, ExtraInfo, bFromToggleState)
  local id = NPCData.ID
  local SwitchState = UE.ESPLEInstancesState
  if InstanceState == SwitchState.Load then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadHorseRaceNPC(NPCData, ExtraInfo)
      if self.CurrentNPCs[id] == nil then
        _SP.Logger.LogWarn(string.format("s_CSM_FNPC_HorseRaceNPC:OnHorseRaceNPCStateChange, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
      end
    else
      _SP.Logger.LogError(string.format("s_CSM_FNPC_HorseRaceNPC:OnHorseRaceNPCStateChange,Load Had NPC ID=%d", NPCData.ID))
    end
  elseif InstanceState == SwitchState.Active then
    if self.CurrentNPCs[id] == nil then
      self.CurrentNPCs[id] = self:LoadHorseRaceNPC(NPCData, ExtraInfo)
      if self.CurrentNPCs[id] == nil then
        _SP.Logger.LogError(string.format("s_CSM_FNPC_HorseRaceNPC:OnHorseRaceNPCStateChange, Active NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
      end
    end
  elseif InstanceState == SwitchState.Deactive then
    if self.CurrentNPCs[id] ~= nil then
      self.CurrentNPCs[id]:Deactivate()
    end
  elseif InstanceState == SwitchState.Unload and self.CurrentNPCs[id] ~= nil then
    self:UnLoadHorseRaceNPC(id)
  end
end

function s_CSM_FNPC_HorseRaceNPC:LoadHorseRaceNPC(NPCData, ExtraInfo)
  local id = NPCData.TemplateID
  if self.TemplateDataTable[id] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_HorseRaceNPC:LoadHorseRaceNPC, NPC ID=%d, not found templateID=%d", NPCData.ID, NPCData.TemplateID))
    return nil
  end
  local FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  if FuncNpcCommonFunctionSystem then
    FuncNpcCommonFunctionSystem:SetExtraFunctionData(NPCData.ID, self.FunctionalNPCType, self.TemplateDataTable[id])
  end
  local NPCInstance = self:GetObjectFromPool(NPCData, ExtraInfo)
  NPCInstance:OnConstruct_Base(self, NPCData.ID, NPCData, self.TemplateDataTable[id], ExtraInfo)
  return NPCInstance
end

function s_CSM_FNPC_HorseRaceNPC:UnLoadHorseRaceNPC(ID)
  self.CurrentNPCs[ID]:Destroy()
  local NPCInstance = self.CurrentNPCs[ID]
  self:ReturnObjectToPool(NPCInstance)
  self.CurrentNPCs[ID] = nil
end

function s_CSM_FNPC_HorseRaceNPC:GetNPCInfoID(InstanceID, OutNPCTemplateData)
  local FunctionalNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, InstanceID)
  if FunctionalNPCData and self.TemplateDataTable[FunctionalNPCData.TemplateID] then
    local HorseRaceSubModule = self.ParentSubModule:GetOtherSubModule("HorseRace")
    if HorseRaceSubModule then
      if HorseRaceSubModule:IsTrackUnlocked(self.TemplateDataTable[FunctionalNPCData.TemplateID].RacingTrackID) then
        OutNPCTemplateData.CurState = 2
      else
        OutNPCTemplateData.CurState = 1
      end
    end
  end
end

return s_CSM_FNPC_HorseRaceNPC
