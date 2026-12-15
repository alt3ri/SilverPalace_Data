local s_MP_E_EvidenceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_MP_E_EvidenceSystem:OnConstruct()
  self.InstanceDataTablePath = _SP.DataManager.DBConfig.TableType.C_EvidenceInstanceTable
  self.bTableEnabled = false
  self.DefaultState = 0
  self.OnCrackingState = 1
  self.CrackSuccessState = 2
  self.CrackSuccessLogicKey = "CrackSuccess"
  self.CurrentEvidenceInstances = {}
  self.CurrentPuzzleID = 0
  self.bEvidencesHide = true
  self.bEvidenceInstanceReady = false
  self:InitInstanceDataTable()
end

function s_MP_E_EvidenceSystem:OnInitialize(WaitingList)
  self.ExploringEvidenceState = 1
  self.ExploredEvidenceState = 2
  local CaseModule = self.ParentSubModule:GetOtherSubModule("CaseModule")
  if nil ~= CaseModule and nil ~= CaseModule.SubModuleConfig then
    self.ExploringEvidenceState = CaseModule.SubModuleConfig.EvidenceState.Exploring
    self.ExploredEvidenceState = CaseModule.SubModuleConfig.EvidenceState.Explored
  end
  self.WaitingListHandle = WaitingList:RegisterWaitingList("EvidenceSystem")
end

function s_MP_E_EvidenceSystem:OnUnInitialize()
  self.InstanceDataTablePath = nil
  self.bTableEnabled = false
  self.CurrentEvidenceInstances = nil
  self.bEvidencesHide = true
  self.bEvidenceInstanceReady = false
  self.InteractingSystem = nil
  self.WaitingListHandle = nil
end

function s_MP_E_EvidenceSystem:SetOnCrackingState(OnCrackingState)
  self.OnCrackingState = OnCrackingState
end

function s_MP_E_EvidenceSystem:SetCrackSuccessState(CrackSuccessState)
  self.CrackSuccessState = CrackSuccessState
end

function s_MP_E_EvidenceSystem:SetCrackSuccessLogicKey(CrackSuccessLogicKey)
  self.CrackSuccessLogicKey = CrackSuccessLogicKey
end

function s_MP_E_EvidenceSystem:InitInstanceDataTable()
  _SP.DataManager:LoadTable(self.InstanceDataTablePath, self, self.InitInstanceDataTableCallBack)
end

function s_MP_E_EvidenceSystem:InitInstanceDataTableCallBack(TableName)
  _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:InitInstanceDataTableCallBack"))
  self.InstanceDataTable = _SP.DataManager:GetTable(self.InstanceDataTablePath)
  self.bTableEnabled = true
end

function s_MP_E_EvidenceSystem:CheckInstanceDataTableValid()
  _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:CheckInstanceDataTableValid"))
  if self.bTableEnabled == false then
    self:InitInstanceDataTableCallBack()
  end
  if self.InstanceDataTable == nil then
    _SP.Logger.LogWarn(string.format("s_MP_E_EvidenceSystem:CheckInstanceDataTableValid Invalid, Check Evidence Excel"))
    return false
  end
  return true
end

function s_MP_E_EvidenceSystem:UpdateCurrentEvidences(EvidenceTable)
  if nil == EvidenceTable or nil == next(EvidenceTable) then
    self:OnEvidenceLoadedOver(-1)
    return
  end
  self:CheckInstanceDataTableValid()
  for EvidenceInstanceID, EvidenceState in pairs(EvidenceTable) do
    if nil ~= self.CurrentEvidenceInstances[EvidenceInstanceID] then
      _SP.Logger.LogWarn(string.format("s_MP_E_EvidenceSystem:UpdateCurrentEvidences TryCreate Exsit EvidenceID %d", EvidenceInstanceID))
    elseif nil == self.InstanceDataTable[EvidenceInstanceID] then
      _SP.Logger.LogWarn(string.format("s_MP_E_EvidenceSystem:UpdateCurrentEvidences EvidenceExcel does not contain EvidenceID %d", EvidenceInstanceID))
    else
      _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:UpdateCurrentEvidences Create EvidenceID %d", EvidenceInstanceID))
      self.CurrentEvidenceInstances[EvidenceInstanceID] = {}
      local TargetState = self.DefaultState
      if EvidenceState == self.ExploredEvidenceState then
        TargetState = self.CrackSuccessState
      end
      local InstanceData = self.InstanceDataTable[EvidenceInstanceID]
      local EvidenceInstance = _SP.LuaClass(require(self.ParentSubModule.SubModuleConfig.EvidenceInstanceLuaTablePath)).New(EvidenceInstanceID, TargetState, self.OnCrackingState, InstanceData)
      self.CurrentEvidenceInstances[EvidenceInstanceID] = {
        InstanceData = InstanceData,
        EvidenceInstance = EvidenceInstance,
        CreateOver = false
      }
      EvidenceInstance.EvidenceManager = self
      EvidenceInstance.ParentSubModule = self.ParentSubModule
      EvidenceInstance:CreateEvidence()
    end
  end
  self.bEvidencesHide = false
end

function s_MP_E_EvidenceSystem:OnEvidenceLoadedOver(EvidenceInstanceID)
  if EvidenceInstanceID >= 0 and self.CurrentEvidenceInstances[EvidenceInstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_MP_E_EvidenceSystem:OnEvidenceLoadedOver:does not contain EvidenceID %d", EvidenceInstanceID))
    return
  end
  if EvidenceInstanceID >= 0 and self.CurrentEvidenceInstances[EvidenceInstanceID] ~= nil then
    self.CurrentEvidenceInstances[EvidenceInstanceID].CreateOver = true
  end
  local AllReady = true
  for _, v in pairs(self.CurrentEvidenceInstances) do
    if v.CreateOver == false then
      AllReady = false
    end
  end
  if AllReady and self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_MP_E_EvidenceSystem:OnUnlockEvidence(EvidenceID)
  local PuzzleModule = self.ParentSubModule.MainModule:GetSubModule("PuzzleModule")
  if nil == PuzzleModule then
    _SP.Logger.LogError(string.format("s_MP_E_EvidenceSystem:OnUnlockEvidence PuzzleModule is nil"))
    return
  end
  self.TargetPuzzleStateID = PuzzleModule.SubModuleConfig.PuzzleState.FinishSuccess
  self.CurrentPuzzleID = self.CurrentEvidenceInstances[EvidenceID].InstanceData.PuzzleID
  self.CurrentEvidenceID = EvidenceID
  self:DeactiveEvidences()
  PuzzleModule:CreatePuzzleInstance(self.CurrentPuzzleID)
  PuzzleModule:ActivatePuzzle(self.CurrentPuzzleID)
  self.DelegateHandle_PuzzleStateChange = PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
end

function s_MP_E_EvidenceSystem:OnFinishEvidence(EvidenceID)
  local PuzzleModule = self.ParentSubModule.MainModule:GetSubModule("PuzzleModule")
  if nil == PuzzleModule then
    _SP.Logger.LogError(string.format("s_MP_E_EvidenceSystem:OnUnlockEvidence PuzzleModule is nil"))
    return
  end
  PuzzleModule:DestroyPuzzleInstance(self.CurrentPuzzleID)
  self.CurrentPuzzleID = 0
  if nil ~= self.DelegateHandle_PuzzleStateChange then
    PuzzleModule:UnregisterPuzzleStateChange(self.DelegateHandle_PuzzleStateChange)
  end
  self.DelegateHandle_PuzzleStateChange = nil
  self:ActiveEvidences()
  self.CurrentEvidenceInstances[EvidenceID].EvidenceInstance:OnFinishEvidence()
  self.CurrentEvidenceID = 0
  local CaseModule = self.ParentSubModule:GetOtherSubModule("CaseModule")
  if nil == CaseModule then
    _SP.Logger.LogError("s_MP_MP_MindPalaceSystem:GetCurrentEvidences:CaseModule is nil")
    return
  end
  CaseModule:SetCaseEvidenceExplored(EvidenceID)
end

function s_MP_E_EvidenceSystem:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if PuzzleID == self.CurrentPuzzleID then
    if PuzzleState == self.TargetPuzzleStateID then
      _SP.Logger.LogWithGFrameNumber("s_MP_E_EvidenceSystem:OnPuzzleStateChange PuzzleID : %s , PuzzleState : %s PuzzleFinish", tostring(PuzzleID), tostring(PuzzleState))
      self:OnFinishEvidence(self.CurrentEvidenceID)
    else
      _SP.Logger.LogWithGFrameNumber("s_MP_E_EvidenceSystem:OnPuzzleStateChange PuzzleID : %s , PuzzleState : %s", tostring(PuzzleID), tostring(PuzzleState))
    end
  end
end

function s_MP_E_EvidenceSystem:ActiveEvidences()
  _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:ActiveEvidences"))
  if not self.bEvidencesHide then
    _SP.Logger.LogWarn(string.format("s_MP_E_EvidenceSystem:ActiveEvidences Already Active"))
    return
  end
  self.bEvidencesHide = false
  for _, EvidenceInstance in pairs(self.CurrentEvidenceInstances) do
    EvidenceInstance.EvidenceInstance:ShowEvidence()
  end
end

function s_MP_E_EvidenceSystem:DeactiveEvidences()
  _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:DeactiveEvidences"))
  if self.bEvidencesHide then
    _SP.Logger.Log(string.format("s_MP_E_EvidenceSystem:ActiveEvidences Already Deactive"))
    return
  end
  self.bEvidencesHide = true
  for _, EvidenceInstance in pairs(self.CurrentEvidenceInstances) do
    EvidenceInstance.EvidenceInstance:HideEvidence()
  end
end

function s_MP_E_EvidenceSystem:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

return s_MP_E_EvidenceSystem
