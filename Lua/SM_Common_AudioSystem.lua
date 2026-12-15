local SM_Common_AudioSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AudioSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AudioSystem/SMC_Common_AudioSystem"):New()
SM_Common_AudioSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AudioSystem/SL_Common_AudioSystem"):New()

function SM_Common_AudioSystem:OnInitialize(MainModuleConfig)
end

function SM_Common_AudioSystem:OnUnInitialize()
end

function SM_Common_AudioSystem:Get3DAudioSystem()
  return self:GetSubModuleSystem("3DAudioSystem")
end

function SM_Common_AudioSystem:EnterPause(PauseType)
  local AudioSystem = self:Get3DAudioSystem()
  if nil ~= AudioSystem then
    AudioSystem:OnGlobalPauseChanged(PauseType, true)
  end
end

function SM_Common_AudioSystem:ExitPause(PauseType)
  local AudioSystem = self:Get3DAudioSystem()
  if nil ~= AudioSystem then
    AudioSystem:OnGlobalPauseChanged(PauseType, false)
  end
end

function SM_Common_AudioSystem:PlayTaskControlledAudio(InstanceID)
  local AudioSystem = self:Get3DAudioSystem()
  if nil == AudioSystem then
    return
  end
  AudioSystem:PlayTaskControlledAudio(InstanceID)
end

function SM_Common_AudioSystem:StopTaskControlledAudio(InstanceID)
  local AudioSystem = self:Get3DAudioSystem()
  if nil == AudioSystem then
    return
  end
  AudioSystem:StopTaskControlledAudio(InstanceID)
end

function SM_Common_AudioSystem:StopAllTaskControlledAudio()
  local AudioSystem = self:Get3DAudioSystem()
  if nil == AudioSystem then
    return
  end
  AudioSystem:StopAllTaskControlledAudio()
end

return SM_Common_AudioSystem
