local s_MP_MP_MindPalaceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SpotLightCreateState = {
  None = 1,
  Pending = 2,
  Finished = 3
}

function s_MP_MP_MindPalaceSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:OnInitialize"))
  self.GlobalConfigTable = {}
  self.GlobalConfig = nil
  self.bTableEnabled = false
  self.GlobalConfigPath = _SP.DataManager.DBConfig.TableType.C_MindPalaceGlobalConfig
  self.bUninitialized = false
  self.SpotLightCreateState = SpotLightCreateState.None
  self:InitGlobalConfig()
  self.CurrentEvidences = {}
  self.EvidenceDataTable = {}
  self.ModuleName = "MindPalace"
end

function s_MP_MP_MindPalaceSystem:OnInitialize(WaitingList)
  if self.WaitingListHandle == nil and self.SpotLightCreateState ~= SpotLightCreateState.Finished then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("MindPalaceSystem")
    self:TryCreateSpotLight()
  end
  local CaseModule = self.ParentSubModule:GetOtherSubModule("CaseModule")
  if nil == CaseModule then
    _SP.Logger.LogError("s_MP_MP_MindPalaceSystem:OnInitialize:CaseModule is nil")
    return
  end
  local CaseID = CaseModule:GetCurrentCaseID()
  self:OnChangeCase(CaseID)
end

function s_MP_MP_MindPalaceSystem:OnUnInitialize()
  self.bUninitialized = true
  local SpotLightModule = self.ParentSubModule.MainModule:GetSubModule("SpotLight")
  if nil ~= SpotLightModule then
    SpotLightModule:RemoveSpotLight(SpotLightModule.SubModuleConfig.SpotLightKey.MindPalace)
  end
  if nil ~= self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self.GlobalConfigTable = nil
  self.GlobalConfig = nil
  self.GlobalConfigPath = nil
  self.bTableEnabled = false
  self.SpotLightCreateState = SpotLightCreateState.None
  self.CurrentEvidences = nil
  self.EvidenceDataTable = nil
  self.InteractingSystem = nil
  self.EvidenceSystem = nil
end

function s_MP_MP_MindPalaceSystem:ExitMindPalace()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:ExitMindPlace"))
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
    _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:ExitMindPlace, back to mapid=%d", FinishEnterMapMsg.world_map_id))
    WorldRegionModule:TravelToMap(FinishEnterMapMsg.world_map_id)
  end
end

function s_MP_MP_MindPalaceSystem:InitGlobalConfig()
  _SP.DataManager:LoadTable(self.GlobalConfigPath, self, self.InitGlobalConfigCallBack)
end

function s_MP_MP_MindPalaceSystem:InitGlobalConfigCallBack(TableName)
  if self.bUninitialized then
    return
  end
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:InitGlobalConfigCallBack"))
  self.GlobalConfigTable = _SP.DataManager:GetTable(self.GlobalConfigPath)
  self.GlobalConfig = self.GlobalConfigTable ~= nil and self.GlobalConfigTable[1] or nil
  self.bTableEnabled = true
  self:TryCreateSpotLight()
end

function s_MP_MP_MindPalaceSystem:CheckGlobalConfigValid()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:CheckGlobalConfigValid"))
  if self.bTableEnabled == false then
    return false
  end
  if self.GlobalConfig == nil then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:CheckGlobalConfigValid Invalid Global Config, Check MindPalaceGlobalConfig Excel"))
    return false
  end
  return true
end

function s_MP_MP_MindPalaceSystem:TryCreateSpotLight()
  if not (self.WaitingListHandle ~= nil and self.bTableEnabled) or self.SpotLightCreateState ~= SpotLightCreateState.None then
    return
  end
  local SpotLightID = nil ~= self.GlobalConfig and self.GlobalConfig.SpotLightID or nil
  local SpotLightModule = self.ParentSubModule.MainModule:GetSubModule("SpotLight")
  local Key = nil ~= SpotLightModule and SpotLightModule.SubModuleConfig.SpotLightKey.MindPalace or nil
  if nil == SpotLightModule or nil == Key then
    _SP.Logger.LogWarn("[MindPalace] s_MP_MP_MindPalaceSystem:TryCreateSpotLight, SpotLight module or Key is invalid")
    self:OnSpotLightFinish(Key, false)
    return
  end
  self.SpotLightCreateState = SpotLightCreateState.Pending
  if not SpotLightModule:AddSpotLight(Key, SpotLightID, self, self.OnSpotLightFinish) then
    self:OnSpotLightFinish(Key, false)
  end
end

function s_MP_MP_MindPalaceSystem:OnSpotLightFinish(Key, bSuccess)
  if self.bUninitialized or self.SpotLightCreateState == SpotLightCreateState.Finished then
    return
  end
  self.SpotLightCreateState = SpotLightCreateState.Finished
  if not bSuccess then
    _SP.Logger.LogWarn("[MindPalace] s_MP_MP_MindPalaceSystem:OnSpotLightFinish, create failed, Key=%s", tostring(Key))
  end
  self:CheckAndRemoveWaitingList()
end

function s_MP_MP_MindPalaceSystem:CheckAndRemoveWaitingList()
  if self.SpotLightCreateState ~= SpotLightCreateState.Finished then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_MP_MP_MindPalaceSystem:GetCurrentEvidences()
  if self.CurrentCaseID == nil then
    _SP.Logger.LogError("s_MP_MP_MindPalaceSystem:GetCurrentEvidences:CurrentCaseID is nil")
    return
  end
  local CaseModule = self.ParentSubModule:GetOtherSubModule("CaseModule")
  if nil == CaseModule then
    _SP.Logger.LogError("s_MP_MP_MindPalaceSystem:GetCurrentEvidences:CaseModule is nil")
    return
  end
  local EvidenceList = CaseModule:GetEvidenceList(self.CurrentCaseID)
  for _, CaseInstance in pairs(EvidenceList) do
    local EvidenceID = CaseInstance.EvidenceID
    local EvidenceState = CaseInstance.EvidenceState
    if nil == self.CurrentEvidences[EvidenceID] then
      self.CurrentEvidences[EvidenceID] = EvidenceState
    end
  end
end

function s_MP_MP_MindPalaceSystem:UpdateCurrentEvidences()
  if self.CurrentEvidences == nil then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:UpdateCurrentEvidences Evidences List is nil"))
    return
  end
  local EvidenceSystem = self:GetEvidenceSystem()
  if nil == EvidenceSystem then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:UpdateCurrentEvidences EvidenceModule is nil"))
  end
  EvidenceSystem:UpdateCurrentEvidences(self.CurrentEvidences)
end

function s_MP_MP_MindPalaceSystem:SetEvidenceStateParams()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:SetEvidenceStateParams"))
  local EvidenceSystem = self:GetEvidenceSystem()
  if nil == EvidenceSystem then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:SetEvidenceStateParams EvidenceModule is nil"))
    return
  end
  if not self:CheckGlobalConfigValid() then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:SetEvidenceStateParams Invalid Global Config, Check MindPalaceGlobalConfig Excel"))
    return
  end
  if nil == self.GlobalConfig.OnCrackingState or nil == self.GlobalConfig.CrackSuccessState or self.GlobalConfig.CrackSuccessLogicKey then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:SetEvidenceStateParams Invalid KeyIndex, Check MindPalaceGlobalConfig Excel"))
    return
  end
  EvidenceSystem:SetOnCrackingState(self.GlobalConfig.OnCrackingState)
  EvidenceSystem:SetCrackSuccessState(self.GlobalConfig.CrackSuccessState)
  EvidenceSystem:SetCrackSuccessLogicKey(self.GlobalConfig.CrackSuccessLogicKey)
end

function s_MP_MP_MindPalaceSystem:OnChangeCase(CaseID)
  if self.CurrentCaseID ~= nil then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:OnChangeCase:Wrong process"))
    return
  end
  if nil == CaseID then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:OnChangeCase:CaseID is nil"))
  end
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:OnChangeCase:CaseID:%s", tostring(CaseID)))
  self.CurrentCaseID = CaseID
  self:GetCurrentEvidences()
  self:UpdateCurrentEvidences()
end

function s_MP_MP_MindPalaceSystem:ActiveEvidences()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:ActiveEvidences"))
  local EvidenceSystem = self:GetEvidenceSystem()
  if nil == EvidenceSystem then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:ActiveEvidences EvidenceModule is nil"))
    return
  end
  EvidenceSystem:ActiveEvidences()
end

function s_MP_MP_MindPalaceSystem:DeactiveEvidences()
  _SP.Logger.Log(string.format("s_MP_MP_MindPalaceSystem:ActiveEvidences"))
  local EvidenceSystem = self:GetEvidenceSystem()
  if nil == EvidenceSystem then
    _SP.Logger.LogWarn(string.format("s_MP_MP_MindPalaceSystem:ActiveEvidences EvidenceModule is nil"))
    return
  end
  EvidenceSystem:DeactiveEvidences()
end

function s_MP_MP_MindPalaceSystem:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_MP_MP_MindPalaceSystem:GetEvidenceSystem()
  if self.EvidenceSystem ~= nil then
    return self.EvidenceSystem
  end
  local EvidenceSubModule = self.ParentSubModule.MainModule:GetSubModule("Evidence")
  if EvidenceSubModule then
    self.EvidenceSystem = EvidenceSubModule:GetSubModuleSystem("EvidenceSystem")
  end
  return self.EvidenceSystem
end

return s_MP_MP_MindPalaceSystem
