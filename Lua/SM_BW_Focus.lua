local SM_BW_Focus = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Focus.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Focus/SMC_BW_Focus"):New()
SM_BW_Focus.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Focus/SL_BW_Focus"):New()

function SM_BW_Focus:OnInitialize(MainModuleConfig)
  self.AudioIdTab = {}
  for _, audioId in pairs(self.SubModuleConfig.AudioEventIDMap) do
    self.AudioIdTab[audioId] = audioId
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function SM_BW_Focus:NeedAutoTickSystem()
  return true
end

function SM_BW_Focus:OnUnInitialize(MainModuleConfig)
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function SM_BW_Focus:RegisterOnExposeNPC(...)
  return self:GetSubModuleSystem("FocusStateManager").MultiCastDelegate_OnExposeMonster:Register(...)
end

function SM_BW_Focus:UnRegisterOnExposeNPC(...)
  return self:GetSubModuleSystem("FocusStateManager").MultiCastDelegate_OnExposeMonster:UnRegister(...)
end

function SM_BW_Focus:RegisterOnAbsorbStateChanged(...)
  return self:GetSubModuleSystem("FocusStateManager").OnAbsorbStateChanged:Register(...)
end

function SM_BW_Focus:UnRegisterOnAbsorbStateChanged(...)
  return self:GetSubModuleSystem("FocusStateManager").OnAbsorbStateChanged:UnRegister(...)
end

function SM_BW_Focus:RegisterOnCaptureStateChanged(...)
  return self:GetSubModuleSystem("FocusStateManager").OnCaptureStateChanged:Register(...)
end

function SM_BW_Focus:UnRegisterOnCaptureStateChanged(...)
  return self:GetSubModuleSystem("FocusStateManager").OnCaptureStateChanged:UnRegister(...)
end

function SM_BW_Focus:IsAbsorbing()
  return self:GetSubModuleSystem("FocusStateManager"):GetStateInfo("IsAbsorbing")
end

function SM_BW_Focus:IsCaptureHolding()
  return self:GetSubModuleSystem("FocusStateManager"):GetStateInfo("IsCaptureHolding")
end

function SM_BW_Focus:GetObservingNPCInstanceID()
  return self:GetSubModuleSystem("FocusStateManager"):GetStateInfo("ObservingNPCInstanceID")
end

function SM_BW_Focus:GetAdsorbInfo()
  local AdsorbingInteractingObjectInstanceID = self:GetSubModuleSystem("FocusStateManager"):GetStateInfo("AdsorbingInteractingObjectInstanceID")
  if nil ~= AdsorbingInteractingObjectInstanceID then
    local bHave, Translation = _SP.ModuleManager:GetSubModule("FunctionalNPCModule"):GetAdsorbedInfo(AdsorbingInteractingObjectInstanceID)
    local Type = UE.ESPActorType.e_at_Interacting
    return bHave, Translation, Type
  end
  if nil ~= self:GetObservingNPCInstanceID() then
    local Translation = self:GetSubModuleSystem("TraceChecker").FocusStatus.TraceTransform.Translation
    local Type = self:GetSubModuleSystem("TraceChecker").FocusStatus.TraceTransform.TraceType or 0
    return true, Translation, Type
  end
  return false, nil, 0
end

function SM_BW_Focus:StopFocus()
  return self:GetSubModuleSystem("FocusStateManager"):ClearFocus()
end

function SM_BW_Focus:ForceExitFocusImmediately(Reason)
  local focusStateManager = self:GetSubModuleSystem("FocusStateManager")
  if focusStateManager and focusStateManager.ForceExitFocusImmediately then
    return focusStateManager:ForceExitFocusImmediately(Reason)
  end
  return false
end

function SM_BW_Focus:SetEnterBattleFocusBlocked(bBlocked, Reason)
  local focusStateManager = self:GetSubModuleSystem("FocusStateManager")
  if focusStateManager and focusStateManager.SetEnterBattleFocusBlocked then
    focusStateManager:SetEnterBattleFocusBlocked(bBlocked, Reason)
  end
end

function SM_BW_Focus:CheckCanExposeMonster()
  return self:GetSubModuleSystem("FocusStateManager"):CheckCanExposeMonster()
end

function SM_BW_Focus:OnFocusKeyPress()
  return self:GetSubModuleSystem("InputListener"):OnFocusKeyPress()
end

function SM_BW_Focus:OnFocusKeyRelease()
  return self:GetSubModuleSystem("InputListener"):OnFocusKeyRelease()
end

function SM_BW_Focus:OnActionInFocusPress()
  return self:GetSubModuleSystem("InputListener"):OnActionInFocusPress()
end

function SM_BW_Focus:OnActionInFocusRelease()
  return self:GetSubModuleSystem("InputListener"):OnActionInFocusRelease()
end

function SM_BW_Focus:SetDebugEnable(bEnable)
  if self.SubSystems.TraceChecker ~= nil then
    self.SubSystems.TraceChecker:SetDebugEnable(bEnable)
  end
end

function SM_BW_Focus:ExitExposeState_CallByOther()
  if self.SubSystems.FocusStateFlowSystem ~= nil then
    self.SubSystems.FocusStateFlowSystem:ExitExposeState_CallByOther()
  else
    _SP.Logger.LogWarn("SM_BW_Focus:ExitExposeState_CallByOther self.SubSystems.FocusStateFlowSystem is nil")
  end
end

function SM_BW_Focus:FindFocusConstConfig(key)
  local value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_FocusConfig, key)
  return tonumber(value)
end

function SM_BW_Focus:FindObserveConstConfig(key)
  local value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ObserveConfig, key)
  return tonumber(value)
end

function SM_BW_Focus:GetEnableDebug()
  return true
end

function SM_BW_Focus:SetOperationSensitivity(FocusState, Sensitivity)
  self:GetSubModuleSystem("FocusStateManager"):SetOperationSensitivity(FocusState, Sensitivity)
end

return SM_BW_Focus
