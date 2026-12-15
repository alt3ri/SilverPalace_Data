local lt_Common_CaseInspectNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
local CaseInspectFinishLogicEventKey = "LogicEvent_CaseInspectFinish"

function lt_Common_CaseInspectNPC_Instance:Construct()
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self:RegisterCaseInspectResult()
  self:ProcessCaseInspect(true)
end

function lt_Common_CaseInspectNPC_Instance:Activate()
  if self.Active == true then
    return
  end
  self.Active = true
end

function lt_Common_CaseInspectNPC_Instance:Deactivate()
  if self.Active ~= true then
    return
  end
  self.Active = false
end

function lt_Common_CaseInspectNPC_Instance:Destroy()
  self:UnregisterCaseInspectResult()
  self:ProcessCaseInspect(false)
  self:Destroy_Base()
  if self.OnWorldStateChangeHandle ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
  end
  self.OnWorldStateChangeHandle = nil
end

function lt_Common_CaseInspectNPC_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  if 1 == CurrentState then
    self:StartCaseInspect()
  end
end

function lt_Common_CaseInspectNPC_Instance:ProcessCaseInspect(LoadOrUnload)
  _SP.Logger.Log(string.format("lt_Common_CaseInspectNPC_Instance:ProcessCaseInspect, LoadOrUnload=%s", tostring(LoadOrUnload)))
  if self.ParentSystem == nil or nil == self.ParentSystem.ParentSubModule or nil == self.TemplateData or nil == self.TemplateData.ID then
    _SP.Logger.LogWarn("lt_Common_CaseInspectNPC_Instance:ProcessCaseInspect,invalid data")
    return
  end
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil ~= CaseInspectModule then
    if true == LoadOrUnload then
      CaseInspectModule:LoadCaseInspectInstance(self.TemplateData.ID)
    else
      CaseInspectModule:UnloadCaseInspectInstance(self.TemplateData.ID)
    end
  else
    _SP.Logger.LogWarn(string.format("lt_Common_CaseInspectNPC_Instance:ProcessCaseInspect, CaseInspectModule is nil!"))
  end
end

function lt_Common_CaseInspectNPC_Instance:StartCaseInspect()
  _SP.Logger.Log(string.format("lt_Common_CaseInspectNPC_Instance:StartCaseInspect, Start CaseInspect ID=%d", self.TemplateData.ID))
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil ~= CaseInspectModule then
    CaseInspectModule:StartCaseInspect(self.TemplateData.ID)
  else
    _SP.Logger.LogWarn(string.format("lt_Common_CaseInspectNPC_Instance:StartCaseInspect, CaseInspectModule is nil!"))
  end
end

function lt_Common_CaseInspectNPC_Instance:RegisterCaseInspectResult()
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil == CaseInspectModule then
    _SP.Logger.LogWarn(string.format("[CINI]:Register case inspect result failed CI=%d Reason=CaseInspectModuleMissing", self.TemplateData.ID))
    return
  end
  self.CaseInspectResultHandle = CaseInspectModule:RegisterCaseInspectResultBroadcast(self, self.OnCaseInspectResult)
end

function lt_Common_CaseInspectNPC_Instance:UnregisterCaseInspectResult()
  if self.CaseInspectResultHandle == nil then
    return
  end
  local CaseInspectModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  if nil ~= CaseInspectModule then
    CaseInspectModule:UnregisterCaseInspectResultBroadcast(self.CaseInspectResultHandle)
  end
  self.CaseInspectResultHandle = nil
end

function lt_Common_CaseInspectNPC_Instance:OnCaseInspectResult(CaseInspectID, bIsSuccess)
  if CaseInspectID ~= self.TemplateData.ID or true ~= bIsSuccess then
    return
  end
  if self.InteractingObjectHandle == nil then
    _SP.Logger.LogWarn(string.format("[CINI]:Case inspect result ignored CI=%d Reason=InteractingObjectMissing", CaseInspectID))
    return
  end
  self.InteractingObjectHandle:TrySendLogicEvent(CaseInspectFinishLogicEventKey)
  _SP.Logger.Log(string.format("[CINI]:Case inspect result flowed CI=%d Key=%s HasKey=%s State=%s", CaseInspectID, CaseInspectFinishLogicEventKey, tostring(self.InteractingObjectHandle:CheckCurrentStateIsHaveLogicKey(CaseInspectFinishLogicEventKey)), tostring(self.InteractingObjectHandle:GetCurrentInteractingObjectState())))
end

function lt_Common_CaseInspectNPC_Instance:SetHide(NewHide)
  if self.InteractingObjectHandle ~= nil and self.InteractingObjectHandle:IsInteractingObjectCreated() then
    self.InteractingObjectHandle:SetHideInGame(NewHide, false)
  end
end

function lt_Common_CaseInspectNPC_Instance:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_LittleGame or ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:SetHide(true)
  else
    self:SetHide(false)
  end
end

return lt_Common_CaseInspectNPC_Instance
