local SM_BW_NPCFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_NPCFlow.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCFlow/SMC_BW_NPCFlow"):New()
SM_BW_NPCFlow.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_NPCFlow/SL_BW_NPCFlow"):New()

function SM_BW_NPCFlow:GetNPCType(NPCInstanceID)
  if not self:GetSubModuleSystem("NPCFlowManager"):IsNPCValid(NPCInstanceID) then
    _SP.Logger.LogWarn("SM_BW_NPCFlow:GetNPCType: NPCInstanceID %q is not valid", NPCInstanceID)
    return nil
  end
  local NPCData = self:GetSubModuleSystem("NPCFlowManager"):GetNPCData(NPCInstanceID)
  if nil == NPCData then
    _SP.Logger.LogWarn("SM_BW_NPCFlow:GetNPCType: NPCInstanceID %q is not valid", NPCInstanceID)
    return nil
  end
  if self:GetSubModuleSystem("NPCFlowManager"):GetDebugForceWolf() then
    return _SP.DataManager.DataEnumTypeConfig.NPCType.Monster
  end
  return NPCData.IsWolf and _SP.DataManager.DataEnumTypeConfig.NPCType.Monster or _SP.DataManager.DataEnumTypeConfig.NPCType.Flow
end

function SM_BW_NPCFlow:SetNPCMark(NPCInstanceID, MarkType)
  return self:GetSubModuleSystem("NPCFlowManager"):SetNPCMark(NPCInstanceID, MarkType)
end

function SM_BW_NPCFlow:SetAllNPCMarkVisibility(bVisible)
  return self:GetSubModuleSystem("NPCFlowManager"):SetAllNPCMarkVisibility(bVisible)
end

function SM_BW_NPCFlow:SetNPCBeAttacked(NPCInstanceID)
  return self:GetSubModuleSystem("NPCFlowManager"):SetNPCBeAttacked(NPCInstanceID)
end

function SM_BW_NPCFlow:ClearNPCBeAttacked()
  self:GetSubModuleSystem("NPCFlowManager"):ClearNPCBeAttacked()
end

function SM_BW_NPCFlow:OnPauseNPCFlow()
  self:GetSubModuleSystem("NPCFlowManager"):TryPauseNPCFlow()
end

function SM_BW_NPCFlow:OnContinueNPCFlow(IsFadeIn)
  local FadeIn = nil == IsFadeIn and true or IsFadeIn
  self:GetSubModuleSystem("NPCFlowManager"):TryContinueNPCFlow(FadeIn)
end

function SM_BW_NPCFlow:OnInitialize(MainModuleConfig)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.NPCFlowEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, self, self.OnNPCFlowStateChanged)
  end
end

function SM_BW_NPCFlow:OnNPCFlowStateChanged(bDisable)
  if bDisable then
    self:OnPauseNPCFlow()
  else
    self:OnContinueNPCFlow(false)
  end
end

function SM_BW_NPCFlow:OnUnInitialize()
  if self.NPCFlowEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.NPCFlowEnableHandle)
    self.NPCFlowEnableHandle = nil
  end
end

function SM_BW_NPCFlow:GetOverrideEnterBattleID(NPCID)
  return self:GetSubModuleSystem("NPCFlowManager"):GetOverrideEnterBattleID(NPCID)
end

function SM_BW_NPCFlow:IsSplineInEnemyLimitMap(SplineID)
  return self:GetSubModuleSystem("NPCFlowManager"):IsSplineInEnemyLimitMap(SplineID)
end

function SM_BW_NPCFlow:GetSplineEnemyLimitData(SplineID)
  return self:GetSubModuleSystem("NPCFlowManager"):GetSplineEnemyLimitData(SplineID)
end

function SM_BW_NPCFlow:IsSplineExposeMonsterAllKilled(SplineID)
  return self:GetSubModuleSystem("NPCFlowManager"):IsSplineEnemyAllKilled(SplineID)
end

function SM_BW_NPCFlow:GetSubRegionIDBySplineID(SplineID)
  return self:GetSubModuleSystem("NPCFlowManager"):GetSubRegionIDBySplineID(SplineID)
end

function SM_BW_NPCFlow:CheckActionDoExposeTarget(TargetTaskID, TargetIndexID)
  return self:GetSubModuleSystem("NPCFlowManager"):CheckActionDoExposeTarget(TargetTaskID, TargetIndexID)
end

function SM_BW_NPCFlow:RegisterOnSplineExposeMonsterAllKilled(LuaObject, Callback)
  return self:GetSubModuleSystem("NPCFlowManager"):RegisterOnSplineEnemyAllKilledDelegate(LuaObject, Callback)
end

function SM_BW_NPCFlow:UnRegisterOnSplineExposeMonsterAllKilled(BindID)
  return self:GetSubModuleSystem("NPCFlowManager"):UnRegisterOnSplineEnemyAllKilledDelegate(BindID)
end

function SM_BW_NPCFlow:RegisterOnNpcFlowMonsterRefreshCountChange(LuaObject, Callback)
  return self:GetSubModuleSystem("NPCFlowManager"):RegisterOnSplineEnemyRefreshCountChangeDelegate(LuaObject, Callback)
end

function SM_BW_NPCFlow:UnRegisterOnNpcFlowMonsterRefreshCountChange(BindID)
  return self:GetSubModuleSystem("NPCFlowManager"):UnRegisterOnSplineEnemyRefreshCountChangeDelegate(BindID)
end

return SM_BW_NPCFlow
