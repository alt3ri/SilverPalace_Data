local SM_MT_AITraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_MT_AITraining.SubModuleConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/SM_MT_AITraining/SMC_MT_AITraining"):New()
SM_MT_AITraining.SystemListConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/SM_MT_AITraining/SL_MT_AITraining"):New()

function SM_MT_AITraining:OnInitialize(MainModuleConfig)
end

function SM_MT_AITraining:NeedAutoTickSystem()
  return true
end

function SM_MT_AITraining:OnUnInitialize()
end

return SM_MT_AITraining
