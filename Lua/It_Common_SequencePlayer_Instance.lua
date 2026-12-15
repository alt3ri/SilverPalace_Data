local It_Common_SequencePlayer_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")

local function NotifySequenceEnd(Callback, Reason)
  if nil ~= Callback and nil ~= Callback.func then
    local Func, Obj = Callback.func, Callback.obj
    Callback.func, Callback.obj = nil, nil
    Func(Obj, Reason)
  end
end

function It_Common_SequencePlayer_Instance:Construct(TemplateData)
  self.TemplateData = TemplateData
  self.CurrentPlayingSequenceID = -1
  self.PendingSequenceIndex = nil
  self.SequenceFinishCallback = nil
  local SequenceSystem = self.ParentSystem:GetSequenceSystem()
  if nil ~= SequenceSystem then
    self.SPSequenceStopedHandle = SequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSPSequenceStoped)
  else
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:Construct, SequenceSystem is nil"))
  end
end

function It_Common_SequencePlayer_Instance:OnActive()
  _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:OnActive"))
end

function It_Common_SequencePlayer_Instance:Deactive()
  _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:Deactive"))
end

function It_Common_SequencePlayer_Instance:UnLoad()
  _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:UnLoad"))
  self:StopPlayingSequence()
end

function It_Common_SequencePlayer_Instance:Destroy()
  _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:Destroy"))
  self.CurrentPlayingSequenceID = -1
  self.PendingSequenceIndex = nil
  if nil ~= self.SPSequenceStopedHandle then
    local SequenceSystem = self.ParentSystem:GetSequenceSystem()
    if nil ~= SequenceSystem then
      SequenceSystem:UnRegisterSPSequenceStopedCallback(self.SPSequenceStopedHandle)
      self.SPSequenceStopedHandle = nil
    else
      _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:UnLoad, SequenceSystem is nil"))
    end
  end
  self:Destroy_Base()
  self:FinishSequenceRequest("Destroyed")
end

function It_Common_SequencePlayer_Instance:OnInteractingObjectCreateOver()
  if self.PendingSequenceIndex == nil then
    return
  end
  local SequenceIndex = self.PendingSequenceIndex
  local FinishCallback = self.SequenceFinishCallback
  self.SequenceFinishCallback = nil
  self.PendingSequenceIndex = nil
  _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:OnInteractingObjectCreateOver, play pending SequenceIndex:%d", SequenceIndex))
  self:PlaySequence(SequenceIndex, FinishCallback)
end

function It_Common_SequencePlayer_Instance:PlaySequence(SequenceIndex, FinishCallback)
  local PreviousCallback = self.SequenceFinishCallback
  self.SequenceFinishCallback = FinishCallback
  local bAccepted = self:TryPlaySequence(SequenceIndex)
  if not bAccepted and self.SequenceFinishCallback == FinishCallback then
    self:FinishSequenceRequest("PlayFailed")
  end
  NotifySequenceEnd(PreviousCallback, "Replaced")
  return bAccepted
end

function It_Common_SequencePlayer_Instance:FinishSequenceRequest(Reason)
  local Callback = self.SequenceFinishCallback
  self.SequenceFinishCallback = nil
  NotifySequenceEnd(Callback, Reason)
end

function It_Common_SequencePlayer_Instance:TryPlaySequence(SequenceIndex)
  if type(SequenceIndex) ~= "number" or SequenceIndex < 1 or 0 ~= SequenceIndex % 1 then
    return false
  end
  if self.bIsCreatedOver ~= true then
    local PreviousSequenceIndex = self.PendingSequenceIndex
    self.PendingSequenceIndex = SequenceIndex
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:PlaySequence, InteractingObject is not ready, cache SequenceIndex:%s, PreviousSequenceIndex:%s", tostring(SequenceIndex), tostring(PreviousSequenceIndex)))
    return true
  end
  if self.InteractingObjectHandle == nil then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:PlaySequence, InteractingObjectHandle is nil"))
    return false
  end
  if nil == self.InteractingObjectHandle.StateFlowItem then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:PlaySequence, StateFlowItem is nil"))
    return false
  end
  if nil == self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:PlaySequence, InteractingObjectActor is nil"))
    return false
  end
  if self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor:IsA(UE.AInteractingLevelSequenceActor.StaticClass()) then
    local SequenceSystem = self.ParentSystem:GetSequenceSystem()
    local SequenceID = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor:GetSequenceIDByIndex(SequenceIndex - 1)
    if nil ~= SequenceSystem and nil ~= SequenceID and SequenceID > 0 then
      _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:PlaySequence, SequenceID:%d", SequenceID))
      local FinishCallback = self.SequenceFinishCallback
      if nil ~= FinishCallback and nil == self.SPSequenceStopedHandle then
        self.SPSequenceStopedHandle = SequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSPSequenceStoped)
      end
      self.CurrentPlayingSequenceID = SequenceID
      SequenceSystem:PlaySPSequence(SequenceID)
      if nil ~= FinishCallback and self.SequenceFinishCallback == FinishCallback and self.CurrentPlayingSequenceID == SequenceID and not SequenceSystem:IsSequencePlaying(SequenceID) then
        self.CurrentPlayingSequenceID = -1
        return false
      end
      return true
    end
  else
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:PlaySequence, InteractingObjectActor is not a InteractingLevelSequenceActor"))
  end
  return false
end

function It_Common_SequencePlayer_Instance:OnSPSequenceStoped(SequenceID)
  if SequenceID == self.CurrentPlayingSequenceID then
    self.CurrentPlayingSequenceID = -1
    _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:OnSPSequenceStoped, SequenceID:%d", SequenceID))
    self:FinishSequenceRequest()
  end
end

function It_Common_SequencePlayer_Instance:StopPlayingSequence()
  local FinishCallback = self.SequenceFinishCallback
  if self.PendingSequenceIndex ~= nil then
    _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:StopPlayingSequence, cancel pending SequenceIndex:%d", self.PendingSequenceIndex))
    self.PendingSequenceIndex = nil
  end
  if -1 ~= self.CurrentPlayingSequenceID then
    local SequenceSystem = self.ParentSystem:GetSequenceSystem()
    if nil ~= SequenceSystem then
      SequenceSystem:StopSPSequence(self.CurrentPlayingSequenceID)
      _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:StopPlayingSequence, SequenceID:%d", self.CurrentPlayingSequenceID))
    end
  else
    _SP.Logger.Log(string.format("It_Common_SequencePlayer_Instance:StopPlayingSequence, no playing sequence"))
  end
  if nil ~= FinishCallback and self.SequenceFinishCallback == FinishCallback then
    self:FinishSequenceRequest("StoppedBeforeCompletion")
  end
end

function It_Common_SequencePlayer_Instance:UnloadSequence(Index)
  if self.InteractingObjectHandle == nil then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:UnloadSequence, InteractingObjectHandle is nil"))
    return
  end
  if nil == self.InteractingObjectHandle.StateFlowItem then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:UnloadSequence, StateFlowItem is nil"))
    return
  end
  if nil == self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor then
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:UnloadSequence, InteractingObjectActor is nil"))
    return
  end
  if self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor:IsA(UE.AInteractingLevelSequenceActor.StaticClass()) then
    local SequenceSystem = self.ParentSystem:GetSequenceSystem()
    local SequenceID = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor:GetSequenceIDByIndex(Index - 1)
    if nil ~= SequenceSystem and nil ~= SequenceID then
      SequenceSystem:UnLoadSPSequence(SequenceID)
    end
  else
    _SP.Logger.LogWarn(string.format("It_Common_SequencePlayer_Instance:UnloadSequence, InteractingObjectActor is not a InteractingLevelSequenceActor"))
  end
end

return It_Common_SequencePlayer_Instance
