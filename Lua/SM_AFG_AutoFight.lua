local SM_AFG_AutoFight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_AFG_AutoFight.SubModuleConfig = _SP.MakeClass("Module/MainModule_AutoFightGym/SM_AFG_AutoFight/SMC_AFG_AutoFight"):New()
SM_AFG_AutoFight.SystemListConfig = _SP.MakeClass("Module/MainModule_AutoFightGym/SM_AFG_AutoFight/SL_AFG_AutoFight"):New()

function SM_AFG_AutoFight:OnConstruct(MainModuleConfig)
end

function SM_AFG_AutoFight:OnInitialize(MainModuleConfig)
end

function SM_AFG_AutoFight:OnUnInitialize()
end

function SM_AFG_AutoFight:NeedAutoTickSystem()
  return true
end

return SM_AFG_AutoFight
