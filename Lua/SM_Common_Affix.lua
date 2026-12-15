local SM_Common_Affix = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Affix.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Affix/SMC_Common_Affix"):New()
SM_Common_Affix.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Affix/SL_Common_Affix"):New()

function SM_Common_Affix:OnInitialize(MainModuleConfig)
end

function SM_Common_Affix:OnUnInitialize()
end

function SM_Common_Affix:CollectAffixByCharacterInstID(characterIds)
  return self:GetSubModuleSystem("AffixCollector"):CollectAffixByCharacterInstID(characterIds)
end

function SM_Common_Affix:SetServerBlackboardValues(blackboardChars)
  self:GetSubModuleSystem("AffixSystem"):SetServerBlackboardValues(blackboardChars)
end

function SM_Common_Affix:GetServerBlackboardValues()
  return self:GetSubModuleSystem("AffixSystem"):GetServerBlackboardValues()
end

function SM_Common_Affix:NeedAutoTickSystem()
  return true
end

function SM_Common_Affix:Debug_AddGMAffix(character_id, affix_id)
  self:GetSubModuleSystem("AffixCollector"):Debug_AddGMAffix(character_id, affix_id)
end

function SM_Common_Affix:Debug_ClearGMAffix(character_id)
  self:GetSubModuleSystem("AffixCollector"):Debug_ClearGMAffix(character_id)
end

return SM_Common_Affix
