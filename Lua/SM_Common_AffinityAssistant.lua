local SM_Common_AffinityAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AffinityAssistant.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AffinityAssistant/SMC_Common_AffinityAssistant"):New()
SM_Common_AffinityAssistant.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AffinityAssistant/SL_Common_AffinityAssistant"):New()

function SM_Common_AffinityAssistant:OnConstruct(MainModuleConfig)
  self.bDrawCheckDebug = false
end

function SM_Common_AffinityAssistant:OnInitialize(MainModuleConfig)
end

function SM_Common_AffinityAssistant:OnUnInitialize()
end

function SM_Common_AffinityAssistant:NeedAutoTickSystem()
  return false
end

function SM_Common_AffinityAssistant:CheckCanPlaySequence(AssistantID, SequenceID, CheckParams)
  local System = self:GetSubModuleSystem("Assistant")
  if nil ~= System then
    return System:CheckCanPlaySequence(AssistantID, SequenceID, CheckParams)
  end
  return false
end

function SM_Common_AffinityAssistant:GetAssistantInstanceInfo(AssistantID)
  local System = self:GetSubModuleSystem("Assistant")
  if nil ~= System then
    return System:GetAssistantInstanceInfo(AssistantID)
  end
  return nil
end

function SM_Common_AffinityAssistant:EnterControl(AssistantID)
  local System = self:GetSubModuleSystem("Assistant")
  if System then
    System:EnterControl(AssistantID)
  end
end

function SM_Common_AffinityAssistant:LeaveControl(AssistantID)
  local System = self:GetSubModuleSystem("Assistant")
  if System then
    System:LeaveControl(AssistantID)
  end
end

function SM_Common_AffinityAssistant:SetDrawCheckDebug(bEnable)
  self.bDrawCheckDebug = bEnable
end

return SM_Common_AffinityAssistant
