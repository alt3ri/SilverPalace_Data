local SM_Common_AffinityTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AffinityTips.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityTips/SMC_Common_AffinityTips"):New()
SM_Common_AffinityTips.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityTips/SL_Common_AffinityTips"):New()

function SM_Common_AffinityTips:OnConstruct(MainModuleConfig)
end

function SM_Common_AffinityTips:OnInitialize(MainModuleConfig)
  self.AffinityTipsSystem = self:GetSubModuleSystem("AffinityTips")
end

function SM_Common_AffinityTips:OnUnInitialize()
end

function SM_Common_AffinityTips:GetCharacterAffinityLevelByCharacterID(CharacterID)
  if not self.AffinityTipsSystem then
    return 0
  end
  return self.AffinityTipsSystem:GetCharacterAffinityLevelByCharacterID(CharacterID)
end

function SM_Common_AffinityTips:GetCharacterAffinityLevelByCharacterUID(CharacterUID)
  if not self.AffinityTipsSystem then
    return 0
  end
  return self.AffinityTipsSystem:GetCharacterAffinityLevelByCharacterUID(CharacterUID)
end

function SM_Common_AffinityTips:GetCharacterAffinityStageByCharacterID(CharacterID)
  if not self.AffinityTipsSystem then
    return 0
  end
  return self.AffinityTipsSystem:GetCharacterAffinityStageByCharacterID(CharacterID)
end

function SM_Common_AffinityTips:GetCharacterAffinityStageByCharacterUID(CharacterUID)
  if not self.AffinityTipsSystem then
    return 0
  end
  return self.AffinityTipsSystem:GetCharacterAffinityStageByCharacterUID(CharacterUID)
end

return SM_Common_AffinityTips
