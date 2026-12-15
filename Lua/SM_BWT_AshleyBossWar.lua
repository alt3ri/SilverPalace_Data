local SM_BWT_AshleyBossWar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BWT_AshleyBossWar.SubModuleConfig = require("Module/MainModule_BossWarTest/SM_BWT_AshleyBossWar/SMC_BWT_AshleyBossWar")
SM_BWT_AshleyBossWar.SystemListConfig = _SP.MakeClass("Module/MainModule_BossWarTest/SM_BWT_AshleyBossWar/SL_BWT_AshleyBossWar"):New()

function SM_BWT_AshleyBossWar:OnInitialize()
end

function SM_BWT_AshleyBossWar:OnUnInitialize()
end

return SM_BWT_AshleyBossWar
