local SM_Common_FollowAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FollowAssistant.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowAssistant/SMC_Common_FollowAssistant"):New()
SM_Common_FollowAssistant.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowAssistant/SL_Common_FollowAssistant"):New()

function SM_Common_FollowAssistant:OnConstruct(MainModuleConfig)
  self.bDrawCheckDebug = false
end

function SM_Common_FollowAssistant:OnInitialize(MainModuleConfig)
end

function SM_Common_FollowAssistant:OnUnInitialize()
end

function SM_Common_FollowAssistant:NeedAutoTickSystem()
  return false
end

function SM_Common_FollowAssistant:StartFollow()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:StartFollow()
  end
end

function SM_Common_FollowAssistant:StopFollow()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:StopFollow()
  end
end

function SM_Common_FollowAssistant:StopHandHold()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:StopHandHold()
  end
end

function SM_Common_FollowAssistant:StartHandHold()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:StartHandHold()
  end
end

function SM_Common_FollowAssistant:CheckCanSpawnAssistant(TemplateID, SpawnSource, SpawnLocation, SpawnRot)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    return System:CheckCanSpawnAssistant(TemplateID, SpawnSource, SpawnLocation, SpawnRot)
  end
  return false
end

function SM_Common_FollowAssistant:GetCurrentInstanceLocationRot()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance then
    return System.CurrentInstance:GetCurrentInstanceLocationRot()
  end
  return nil, nil
end

function SM_Common_FollowAssistant:SpawnAssistant(TemplateID, SpawnSource, SpawnLocation, SpawnRot)
  _SP.Logger.LogWithGFrameNumber("SM_Common_FollowAssistant:SpawnAssistant")
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    local CurrentModule = _SP.ModuleManager.CurrentModule
    local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
    if nil == AffinityModule then
      _SP.Logger.LogWarn("SM_Common_FollowAssistant:SpawnAssistant TemplateID:%d, AffinityModule is nil!", TemplateID)
      return nil
    end
    local CharacterID = AffinityModule:GetCharacterIDByFollowAssistantID(TemplateID)
    if not CharacterID or CharacterID <= 0 then
      _SP.Logger.LogWarn("SM_Common_FollowAssistant:SpawnAssistant TemplateID:%d, CharacterID is Invalid!", TemplateID)
      return nil
    end
    local PlayerDetailDataModule = nil ~= CurrentModule and CurrentModule:GetSubModule("PlayerDetailDataModule") or nil
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("SM_Common_FollowAssistant:SpawnAssistant TemplateID:%d, PlayerDetailDataModule is nil!", TemplateID)
      return nil
    end
    local AffinityData = AffinityModule:GetAffinityDataByCharacterID(CharacterID)
    local PlotID
    if AffinityData then
      PlotID = PlayerDetailDataModule:GetUnlockedCharacterAffinityPlotID(AffinityData.UniqueID)
    end
    if nil == PlotID then
      PlotID = PlayerDetailDataModule:GetCharacterAffinityPlotID(CharacterID)
    end
    if nil == PlotID then
      _SP.Logger.LogError("SM_Common_FollowAssistant:SpawnAssistant TemplateID:%d, PlotID is nil!", TemplateID)
      return nil
    end
    _SP.Logger.LogWithGFrameNumber("SM_Common_FollowAssistant:SpawnAssistant TemplateID:%d CharacterID:%d UniqueID:%s PlotID:%d", TemplateID, CharacterID, tostring(AffinityData and AffinityData.UniqueID), PlotID)
    System:SpawnAssistant(TemplateID, SpawnSource, SpawnLocation, SpawnRot, PlotID)
  end
end

function SM_Common_FollowAssistant:CheckCanPlaySequence(CheckParams)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.IsFollowOrHandHold and System:IsFollowOrHandHold() then
    _SP.Logger.LogWarn("SM_Common_FollowAssistant:CheckCanPlaySequence -- on Following or HandHolding, can't play sequence")
    return false
  end
  if System and System.CurrentInstance and System.CurrentInstance.PlaySequence then
    return System.CurrentInstance:CheckCanPlaySequence(CheckParams)
  end
  return false
end

function SM_Common_FollowAssistant:LogPlaySequenceOffset()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance and System.CurrentInstance.PlaySequence then
    System.CurrentInstance:LogPlaySequenceOffset()
  end
end

function SM_Common_FollowAssistant:SetDrawCheckDebug(bEnable)
  self.bDrawCheckDebug = bEnable
end

function SM_Common_FollowAssistant:PlaySequence()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance and System.CurrentInstance.PlaySequence then
    System.CurrentInstance:PlaySequence()
  end
end

function SM_Common_FollowAssistant:LoadAndPlaySequence()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance and System.CurrentInstance.LoadAndPlaySequence then
    System.CurrentInstance:LoadAndPlaySequence()
  end
end

function SM_Common_FollowAssistant:DestroyAssistant()
  _SP.Logger.LogWithGFrameNumber("SM_Common_FollowAssistant:DestroyAssistant")
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:Destroy()
  end
end

function SM_Common_FollowAssistant:EnterControl()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance then
    System.CurrentInstance:EnterControl()
  end
end

function SM_Common_FollowAssistant:LeaveControl()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance then
    System.CurrentInstance:LeaveControl()
  end
end

function SM_Common_FollowAssistant:CanHandHold()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance and System.CurrentInstance.CanHandHold then
    return System.CurrentInstance:CanHandHold()
  end
  return false
end

function SM_Common_FollowAssistant:RegisterOnAssistantCreated(LuaObject, Callback)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnAssistantCreated then
    return System.Delegate_OnAssistantCreated:Register(LuaObject, Callback)
  end
  return -1
end

function SM_Common_FollowAssistant:UnRegisterOnAssistantCreated(BindID)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnAssistantCreated then
    System.Delegate_OnAssistantCreated:UnRegister(BindID)
  end
end

function SM_Common_FollowAssistant:RegisterOnScenarioStart(LuaObject, Callback)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnScenarioStart then
    return System.Delegate_OnScenarioStart:Register(LuaObject, Callback)
  end
  return -1
end

function SM_Common_FollowAssistant:UnRegisterOnScenarioStart(BindID)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnScenarioStart then
    System.Delegate_OnScenarioStart:UnRegister(BindID)
  end
end

function SM_Common_FollowAssistant:RegisterOnScenarioPlayOver(LuaObject, Callback)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnScenarioPlayOver then
    return System.Delegate_OnScenarioPlayOver:Register(LuaObject, Callback)
  end
  return -1
end

function SM_Common_FollowAssistant:UnRegisterOnScenarioPlayOver(BindID)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.Delegate_OnScenarioPlayOver then
    System.Delegate_OnScenarioPlayOver:UnRegister(BindID)
  end
end

function SM_Common_FollowAssistant:ResumeNextNode()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:ResumeNextNode()
  end
end

function SM_Common_FollowAssistant:SetDuoSitChairTransform(InTransform)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System then
    System:SetChairTransform(InTransform)
  end
end

function SM_Common_FollowAssistant:RequestDuoSit(InTransform)
  local System = self:GetSubModuleSystem("FollowAssistant")
  if not System then
    return false
  end
  local AffinityModule = self:GetOtherSubModule("Affinity")
  if not AffinityModule then
    return false
  end
  if not AffinityModule:CanEnterRelyOn(self.SubModuleConfig.DuoSitConfig.SourceInteractID) then
    return false
  end
  if System.CurrentInstance and System.CurrentInstanceType == self.SubModuleConfig.AssistantType.DuoSit then
    if System:IsFollowOrHandHold() then
      local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
      if not RomanticDateModule then
        return false
      end
      RomanticDateModule:StopRomanticDateAction()
    end
    System:ReplayDuoSitScenario(InTransform)
    return true
  end
  System:SetChairTransform(InTransform)
  return AffinityModule:ReqEnterRelyOn(self.SubModuleConfig.DuoSitConfig.SourceInteractID)
end

function SM_Common_FollowAssistant:ShowFollowAssistantCreatedBubble()
  local System = self:GetSubModuleSystem("FollowAssistant")
  if System and System.CurrentInstance and System.CurrentInstance.RegisterBubble then
    return System.CurrentInstance:RegisterBubble()
  end
end

return SM_Common_FollowAssistant
