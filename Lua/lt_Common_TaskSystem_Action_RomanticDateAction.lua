local lt_Common_TaskSystem_Action_RomanticDateAction = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_RomanticDateAction:OnConstruct_CallFromBase(ActionConfig, ...)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_RomanticDateAction:OnConstruct_CallFromBase ActionConfig is nil")
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_RomanticDateAction:OnConstruct_CallFromBase ActionConfig client_params are not valid")
    return
  end
  self.CharacterID = math.floor(tonumber(ActionConfig.client_param1) or 0)
  self:LevelActionLog("lt_Common_TaskSystem_Action_RomanticDateAction:OnConstruct_CallFromBase CharacterID : %d", self.CharacterID)
end

function lt_Common_TaskSystem_Action_RomanticDateAction:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_RomanticDateAction:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_RomanticDateAction:StartAction_CallFromBase()
  if self.CharacterID and self.CharacterID > 0 then
    local RomanticDate = _SP.ModuleManager:GetSubModule("RomanticDate")
    if not RomanticDate then
      _SP.Logger.LogError("lt_Common_TaskSystem_Action_RomanticDateAction:StartAction_CallFromBase RomanticDate is nil")
      return
    end
    self.RomanticDateFlowStateBindID = RomanticDate:RegisterRomanticDateFlowStateChanged(self, self.OnRomanticDateFlowStateChanged)
  end
end

function lt_Common_TaskSystem_Action_RomanticDateAction:OnRomanticDateFlowStateChanged(FlowState, CharacterID)
  if CharacterID == self.CharacterID and FlowState > 0 then
    self:LevelActionLog("lt_Common_TaskSystem_Action_RomanticDateAction:OnRomanticDateActionChanged CharacterID : %d, FlowState : %d", self.CharacterID, FlowState)
    self.CharacterID = nil
    if self.RomanticDateFlowStateBindID then
      local RomanticDate = _SP.ModuleManager:GetSubModule("RomanticDate")
      if not RomanticDate then
        _SP.Logger.LogError("lt_Common_TaskSystem_Action_RomanticDateAction:OnRomanticDateActionChanged RomanticDate is nil")
        return
      end
      RomanticDate:UnRegisterRomanticDateFlowStateChanged(self.RomanticDateFlowStateBindID)
      self.RomanticDateFlowStateBindID = nil
    end
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_RomanticDateAction:OnUnInitialize_CallFromBase()
  if self.RomanticDateFlowStateBindID then
    local RomanticDate = _SP.ModuleManager:GetSubModule("RomanticDate")
    if not RomanticDate then
      _SP.Logger.LogError("lt_Common_TaskSystem_Action_RomanticDateAction:OnRomanticDateActionChanged RomanticDate is nil")
      return
    end
    RomanticDate:UnRegisterRomanticDateFlowStateChanged(self.RomanticDateFlowStateBindID)
    self.RomanticDateFlowStateBindID = nil
  end
end

return lt_Common_TaskSystem_Action_RomanticDateAction
