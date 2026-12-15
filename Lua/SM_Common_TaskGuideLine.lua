local SM_Common_TaskGuideLine = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TaskGuideLine.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskGuideLine/SMC_Common_TaskGuideLine"):New()
SM_Common_TaskGuideLine.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskGuideLine/SL_Common_TaskGuideLine"):New()

function SM_Common_TaskGuideLine:OnConstruct(MainModuleConfig)
end

function SM_Common_TaskGuideLine:OnInitialize(MainModuleConfig)
end

function SM_Common_TaskGuideLine:OnUnInitialize()
end

function SM_Common_TaskGuideLine:TryShowTaskGuideLine(LineID)
  local ControlSystem = self:GetSubModuleSystem("ControlSystem")
  if nil ~= ControlSystem then
    ControlSystem:TryShowTaskGuideLine(LineID)
  end
end

function SM_Common_TaskGuideLine:TryHideTaskGuideLine()
  local ControlSystem = self:GetSubModuleSystem("ControlSystem")
  if nil ~= ControlSystem then
    ControlSystem:TryHideTaskGuideLine()
  end
end

return SM_Common_TaskGuideLine
