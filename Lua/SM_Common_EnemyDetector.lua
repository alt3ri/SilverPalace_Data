local SM_Common_EnemyDetector = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_EnemyDetector.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_EnemyDetector/SMC_Common_EnemyDetector"):New()
SM_Common_EnemyDetector.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_EnemyDetector/SL_Common_EnemyDetector"):New()

function SM_Common_EnemyDetector:OnInitialize(MainModuleConfig)
end

function SM_Common_EnemyDetector:OnUnInitialize()
end

function SM_Common_EnemyDetector:NeedAutoTickSystem()
  return true
end

return SM_Common_EnemyDetector
