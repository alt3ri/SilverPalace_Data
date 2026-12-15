local SM_Common_TOD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TOD.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TOD/SMC_Common_TOD"):New()
SM_Common_TOD.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TOD/SL_Common_TOD"):New()

function SM_Common_TOD:OnConstruct(MainModuleConfig)
end

function SM_Common_TOD:OnInitialize(MainModuleConfig)
end

function SM_Common_TOD:OnUnInitialize()
end

function SM_Common_TOD:SetTOD(TimePeriod, Weather)
  self.SubSystems.TODSystem:SetTOD(TimePeriod, Weather)
end

function SM_Common_TOD:GetWindFieldIntensity()
  local TODSystem = self.SubSystems.TODSystem
  return TODSystem:GetWindFieldIntensity()
end

function SM_Common_TOD:SetWindFieldIntensity(Intensity, TransitionTime)
  local TODSystem = self.SubSystems.TODSystem
  TODSystem:SetWindFieldIntensity(Intensity, TransitionTime)
end

function SM_Common_TOD:WaitProbeGIUpdate(CallbackObject, CallbackFunc, Reason)
  self.SubSystems.TODSystem:WaitProbeGIUpdate(CallbackObject, CallbackFunc, Reason)
end

function SM_Common_TOD:PreloadTODByPreset(PresetID, Callback)
  self.SubSystems.TODSystem:PreloadTODByPreset(PresetID, Callback)
end

function SM_Common_TOD:SetTODByPreset(PresetID, bForce)
  self.SubSystems.TODSystem:SetTODByPreset(PresetID, bForce)
end

function SM_Common_TOD:RegisterTODPresetEnvironmentChange(LuaObject, Callback)
  return self.SubSystems.TODSystem:RegisterTODPresetEnvironmentChange(LuaObject, Callback)
end

function SM_Common_TOD:UnregisterTODPresetEnvironmentChange(BindID)
  return self.SubSystems.TODSystem:UnregisterTODPresetEnvironmentChange(BindID)
end

function SM_Common_TOD:RemoveTODByPresetID(PresetID)
  self.SubSystems.TODSystem:RemoveTODByPresetID(PresetID)
end

function SM_Common_TOD:RemoveAnyPreset()
  self.SubSystems.TODSystem:RemoveAnyPreset()
end

function SM_Common_TOD:SetBattleTOD(bEnterBattle, LerpTime)
  self.SubSystems.TODSystem:SetBattleTOD(bEnterBattle, LerpTime)
end

function SM_Common_TOD:Debug_SetTOD(TimePeriod, Weather)
  self.SubSystems.TODSystem:SetTOD(TimePeriod, Weather)
end

function SM_Common_TOD:Debug_SetTODByPreset(PresetID)
  self.SubSystems.TODSystem:PreloadTODByPreset(PresetID, function()
    self.SubSystems.TODSystem:SetTODByPreset(PresetID)
  end)
end

function SM_Common_TOD:Debug_RemoveAnyPreset()
  self.SubSystems.TODSystem:RemoveAnyPreset()
end

function SM_Common_TOD:Debug_ReloadTODConfigs()
  self.SubSystems.TODSystem:ReloadTODConfigs()
end

return SM_Common_TOD
