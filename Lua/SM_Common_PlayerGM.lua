local SM_Common_PlayerGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PlayerGM.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlayerGM/SMC_Common_PlayerGM"):New()
SM_Common_PlayerGM.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PlayerGM/SL_Common_PlayerGM"):New()

function SM_Common_PlayerGM:OnConstruct(MainModuleConfig)
end

function SM_Common_PlayerGM:OnInitialize(MainModuleConfig)
end

function SM_Common_PlayerGM:NeedAutoTickSystem()
  return true
end

function SM_Common_PlayerGM:OnUnInitialize()
end

return SM_Common_PlayerGM
