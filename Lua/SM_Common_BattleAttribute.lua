local SM_Common_BattleAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleAttribute.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleAttribute/SMC_Common_BattleAttribute"):New()
SM_Common_BattleAttribute.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleAttribute/SL_Common_BattleAttribute"):New()

function SM_Common_BattleAttribute:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("============>SM_Common_BattleAttribute:OnInitialize")
end

function SM_Common_BattleAttribute:OnUnInitialize()
end

return SM_Common_BattleAttribute
