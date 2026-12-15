local lt_Common_TaskSystem_Action_OpenLetterUI = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OpenLetterUI:OnConstruct_CallFromBase(ActionConfig)
  if not ActionConfig then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnConstruct_CallFromBase ActionConfig is nil")
    self:OnActionEnd_Base()
    return
  end
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:OnConstruct_CallFromBase ActionConfig client_param1 is nil")
    self:OnActionEnd_Base()
    return
  end
  self.LetterModule = self.ParentSystem:GetOtherSubModule("Letter")
  self.LetterId = tonumber(ActionConfig.client_param1) or -1
  self.LetterAllRegisterDelegateId = nil
  self.LetterRecvRegisterDelegateId = nil
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnConstruct_CallFromBase LetterId : %d", self.LetterId)
end

function lt_Common_TaskSystem_Action_OpenLetterUI:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:StartAction_CallFromBase()
  self.LetterModule = self.ParentSystem:GetOtherSubModule("Letter")
  if not self.LetterModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:StartAction_CallFromBase SubModule Letter is nil")
    self:OnActionEnd_Base()
    return
  end
  if not self:CheckLetterIdValid() then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:StartAction_CallFromBase Check LetterData Valid Failed")
    if not self:CheckLetterConfigValid() then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:StartAction_CallFromBase LetterConfig is nil, LetterID: %d in P_Letters Table", self.LetterId)
      self:OnActionEnd_Base()
      return
    end
    self.LetterAllRegisterDelegateId = self.LetterModule:RegisterOnLetterGetAllDelegate(self, self.OnLetterGetAll)
    self.LetterRecvRegisterDelegateId = self.LetterModule:RegisterOnLetterRecvDelegate(self, self.OnLetterRecv)
    return
  end
  self.LetterModule:OpenLetterUIFromTaskLevelAction(self.LetterId)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:StartAction_CallFromBase LetterId : %d", self.LetterId)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:CheckLetterIdValid()
  if not self.LetterModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:CheckLetterIdValid SubModule Letter is nil")
    return false
  end
  local LetterData = self.LetterModule:GetLetterDataByLetterId(self.LetterId)
  if not LetterData then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:CheckLetterIdValid LetterData is nil")
    return false
  end
  return true
end

function lt_Common_TaskSystem_Action_OpenLetterUI:CheckLetterConfigValid()
  if not self.LetterModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:CheckLetterIdValid SubModule Letter is nil")
    return false
  end
  return self.LetterModule:CheckLetterConfigExist(self.LetterId)
end

function lt_Common_TaskSystem_Action_OpenLetterUI:TryGetLetterAll()
  if not self.LetterModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLetterUI:TryGetLetterAll SubModule Letter is nil")
    return
  end
  self.LetterModule:RequestLetterGetAll()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterRecv(LetterId)
  if LetterId == self.LetterId then
    self.LetterModule:OpenLetterUIFromTaskLevelAction(self.LetterId)
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterRecv LetterId : %d", self.LetterId)
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_OpenLetterUI:UnRegisterOnLetterRecvDelegate()
  if self.LetterModule == nil then
    return
  end
  if self.LetterRecvRegisterDelegateId then
    self.LetterModule:UnRegisterOnLetterRecvDelegate(self.LetterRecvRegisterDelegateId)
    self.LetterRecvRegisterDelegateId = nil
  end
end

function lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterGetAll(bSuccess)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterGetAll")
  self:UnRegisterLetterGetAllDelegate()
  if not bSuccess then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterGetAll Failed")
  end
  if bSuccess and self:CheckLetterIdValid() then
    self.LetterModule:OpenLetterUIFromTaskLevelAction(self.LetterId)
    self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLetterUI:OnLetterGetAll LetterId : %d", self.LetterId)
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:UnRegisterLetterGetAllDelegate()
  if self.LetterModule == nil then
    return
  end
  if self.LetterAllRegisterDelegateId then
    self.LetterModule:UnRegisterOnLetterGetAllDelegate(self.LetterAllRegisterDelegateId)
    self.LetterAllRegisterDelegateId = nil
  end
end

function lt_Common_TaskSystem_Action_OpenLetterUI:OnActionEnd_CallFromBase()
  self:UnRegisterLetterGetAllDelegate()
  self:UnRegisterOnLetterRecvDelegate()
end

function lt_Common_TaskSystem_Action_OpenLetterUI:OnUnInitialize_CallFromBase()
  self:UnRegisterLetterGetAllDelegate()
  self:UnRegisterOnLetterRecvDelegate()
end

return lt_Common_TaskSystem_Action_OpenLetterUI
