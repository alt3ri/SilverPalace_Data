local SM_BW_AnimatorSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_AnimatorSystem.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_AnimatorSystem/SMC_BW_AnimatorSystem"):New()
SM_BW_AnimatorSystem.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_AnimatorSystem/SL_BW_AnimatorSystem"):New()

function SM_BW_AnimatorSystem:OnConstruct(MainModuleConfig)
end

function SM_BW_AnimatorSystem:OnInitialize(MainModuleConfig)
end

function SM_BW_AnimatorSystem:NeedAutoTickSystem()
  return true
end

function SM_BW_AnimatorSystem:OnUnInitialize()
end

return SM_BW_AnimatorSystem
