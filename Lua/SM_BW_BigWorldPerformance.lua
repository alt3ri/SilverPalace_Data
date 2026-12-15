local SM_BW_BigWorldPerformance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_BigWorldPerformance.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/SMC_BW_BigWorldPerformance"):New()
SM_BW_BigWorldPerformance.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigWorldPerformance/SL_BW_BigWorldPerformance"):New()

function SM_BW_BigWorldPerformance:OnConstruct()
end

function SM_BW_BigWorldPerformance:OnInitialize()
end

function SM_BW_BigWorldPerformance:OnUnInitialize()
end

function SM_BW_BigWorldPerformance:GetTimePassSystem()
  return self:GetSubModuleSystem("TimePassing")
end

return SM_BW_BigWorldPerformance
