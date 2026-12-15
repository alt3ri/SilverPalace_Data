local SM_Common_HitState = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_HitState.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HitState/SMC_Common_HitState"):New()
SM_Common_HitState.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_HitState/SL_Common_HitState"):New()

function SM_Common_HitState:OnInitialize(MainModuleConfig)
end

function SM_Common_HitState:NeedAutoTickSystem()
  return true
end

function SM_Common_HitState:OnUnInitialize()
end

return SM_Common_HitState
