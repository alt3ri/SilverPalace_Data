local lt_Common_TaskSystem_Action_PlaySequence = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_PlaySequence:OnConstruct_CallFromBase(ActionConfig)
  self.bWaitSequenceEnd = 1 == tonumber(ActionConfig.client_param3)
  self.bActionEnded = false
  local Param1 = tonumber(ActionConfig.client_param1)
  if nil == Param1 then
    self:LevelActionLogWarn(string.format("lt_Common_TaskSystem_Action_PlaySequence:OnConstruct_CallFromBase, InstanceID is nil"))
  else
    self.InstanceID = Param1
    self:LevelActionLog(string.format("lt_Common_TaskSystem_Action_PlaySequence:OnConstruct_CallFromBase, InstanceID is: %d", self.InstanceID))
  end
  local Param2 = tonumber(ActionConfig.client_param2)
  if nil == Param2 then
    self.SequenceIndex = 1
    self:LevelActionLog(string.format("lt_Common_TaskSystem_Action_PlaySequence:OnConstruct_CallFromBase, Sequence Index has been set by default value"))
  else
    self.SequenceIndex = Param2
    self:LevelActionLog(string.format("lt_Common_TaskSystem_Action_PlaySequence:OnConstruct_CallFromBase, Sequnece Index is: %d", self.SequenceIndex))
  end
end

function lt_Common_TaskSystem_Action_PlaySequence:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_PlaySequence:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_PlaySequence:StartAction_CallFromBase()
  self:LevelActionLog(string.format("lt_Common_TaskSystem_Action_PlaySequence:StartAction_CallFromBase"))
  local FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil ~= FunctionalNPCModule then
    if self.bWaitSequenceEnd then
      self.SequenceFinishCallback = {
        obj = self,
        func = self.OnSequenceEnd
      }
      if FunctionalNPCModule:SequencePlayerNPC_PlaySeq(self.InstanceID, self.SequenceIndex, self.SequenceFinishCallback) then
        return
      end
      self:OnSequenceEnd("PlayFailed")
      return
    end
    FunctionalNPCModule:SequencePlayerNPC_PlaySeq(self.InstanceID, self.SequenceIndex)
  else
    self:LevelActionLog(string.format("lt_Common_TaskSystem_Action_PlaySequence:StartAction_CallFromBase, FunctionalNPCModule is nil"))
  end
  self:OnSequenceEnd(nil == FunctionalNPCModule and "ModuleMissing" or nil)
end

function lt_Common_TaskSystem_Action_PlaySequence:OnSequenceEnd(Reason)
  if self.bActionEnded then
    return
  end
  self.bActionEnded = true
  self:ClearSequenceFinishCallback()
  if nil ~= Reason then
    self:LevelActionLogWarn("PlaySequence ended without normal playback completion: %s, InstanceID:%s, SequenceIndex:%s", Reason, tostring(self.InstanceID), tostring(self.SequenceIndex))
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_PlaySequence:ClearSequenceFinishCallback()
  if self.SequenceFinishCallback ~= nil then
    self.SequenceFinishCallback.obj = nil
    self.SequenceFinishCallback.func = nil
    self.SequenceFinishCallback = nil
  end
end

function lt_Common_TaskSystem_Action_PlaySequence:OnUnInitialize_CallFromBase()
  self.bActionEnded = true
  self:ClearSequenceFinishCallback()
end

return lt_Common_TaskSystem_Action_PlaySequence
