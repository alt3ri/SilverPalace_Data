local SM_Common_BattleSuggest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleSuggest.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleSuggest/SMC_Common_BattleSuggest"):New()
SM_Common_BattleSuggest.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleSuggest/SL_Common_BattleSuggest"):New()

function SM_Common_BattleSuggest:OnConstruct(MainModuleConfig)
end

function SM_Common_BattleSuggest:OnInitialize(MainModuleConfig)
end

function SM_Common_BattleSuggest:OnUnInitialize()
end

function SM_Common_BattleSuggest:GetBattleSuggestResult()
  return self:GetBattleSuggestSystem():GetBattleSuggestResult()
end

function SM_Common_BattleSuggest:GetBattleSuggestSystem()
  return self:GetSubModuleSystem("BattleSuggestSystem")
end

return SM_Common_BattleSuggest
