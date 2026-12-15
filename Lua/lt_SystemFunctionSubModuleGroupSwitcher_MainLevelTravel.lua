local lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemFunctionController/SubModuleGroupSwitcher/lt_SystemFunctionSubModuleGroupSwitcher_Base")
local SwitchStep = {
  [1] = "SwitchStep_Ready",
  [2] = "SwitchStep_CheckEnable",
  [3] = "SwitchStep_SubModuleLoad",
  [4] = "SwitchStep_Load",
  [5] = "SwitchStep_Active"
}

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:GetSwitchSteps()
  return SwitchStep
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:StartSwitch()
  self.CurrentStep = 0
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:StartNextStep()
  self.CurrentStep = self.CurrentStep + 1
  if self.CurrentStep > #SwitchStep then
    _SP.Logger.LogError("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:StartNextStep CurrentStep is out of range")
    return
  end
  local FunName = SwitchStep[self.CurrentStep]
  if nil == self[FunName] then
    _SP.Logger.LogError("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:StartNextStep FunName is nil")
    return
  end
  self[FunName](self)
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_SubModuleLoad()
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_SubModuleLoad")
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Load()
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Load")
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Active()
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Active")
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Ready()
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_Ready")
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_CheckEnable()
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_CheckEnable")
  local SystemFunctionInfoCenter = self.ParentSystem:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  if nil == SystemFunctionInfoCenter then
    _SP.Logger.LogError("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_CheckEnable SystemFunctionInfoCenter is nil")
    return
  end
  local ToFunctionList = self.SwitchConfig.ActiveFunctionList
  for i = 1, ToFunctionList do
    local FunctionType = ToFunctionList[i]
    if nil == FunctionType then
      _SP.Logger.LogError("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SwitchStep_CheckEnable FunctionType is nil")
      return
    end
  end
  self.ParentSystem:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
end

function lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SetTravelParams(InParams)
  _SP.SystemFunctionController:SetSystemParams(InParams)
  _SP.Logger.LogWithGFrameNumber("lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel:SetTravelParams")
end

return lt_SystemFunctionSubModuleGroupSwitcher_MainLevelTravel
