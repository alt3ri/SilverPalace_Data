local SM_SB_AshleyBossWar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_SB_AshleyBossWar.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_SB_AshleyBossWar/SMC_SB_AshleyBossWar"):New()
SM_SB_AshleyBossWar.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_SB_AshleyBossWar/SL_SB_AshleyBossWar"):New()

function SM_SB_AshleyBossWar:OnInitialize()
end

function SM_SB_AshleyBossWar:OnUnInitialize()
end

function SM_SB_AshleyBossWar:NeedAutoTickSystem()
  return true
end

return SM_SB_AshleyBossWar
