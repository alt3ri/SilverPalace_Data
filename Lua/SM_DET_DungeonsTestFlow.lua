local SM_DET_DungeonsTestFlow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DET_DungeonsTestFlow.SubModuleConfig = _SP.MakeClass("Module/MainModule_DungeonsEnvTest/SM_DET_DungeonsTestFlow/SMC_DET_DungeonsTestFlow"):New()
SM_DET_DungeonsTestFlow.SystemListConfig = _SP.MakeClass("Module/MainModule_DungeonsEnvTest/SM_DET_DungeonsTestFlow/SL_DET_DungeonsTestFlow"):New()

function SM_DET_DungeonsTestFlow:OnConstruct(MainModuleConfig)
end

function SM_DET_DungeonsTestFlow:OnInitialize(MainModuleConfig)
end

function SM_DET_DungeonsTestFlow:SetDungeonsDebugInfo(UseObject)
  self.Test = UseObject
end

function SM_DET_DungeonsTestFlow:GetDungeonsDebugInfo(UseObjec)
end

function SM_DET_DungeonsTestFlow:OnUnInitialize()
end

return SM_DET_DungeonsTestFlow
