local SM_Common_UITests = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_UITests.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UITests/SMC_Common_UITests"):New()
SM_Common_UITests.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UITests/SL_Common_UITests"):New()

function SM_Common_UITests:OnConstruct(MainModuleConfig)
end

function SM_Common_UITests:OnInitialize(MainModuleConfig)
  self.json = require("Util/Json/dkjson")
  if _SP.UIManager then
    if _SP.UIManager.UITestsResumeState then
      local resumeState = _SP.UIManager.UITestsResumeState
      _SP.UIManager.UITestsResumeState = nil
      local flowManager = self:GetSubModuleSystem("FlowManager")
      if flowManager and resumeState and resumeState.FlowData then
        _SP.Logger.Log("SM_Common_UITests:ResumeFlow from saved state", resumeState.NextActionIndex)
        flowManager:ResumeFlow(resumeState.FlowData, resumeState.NextActionIndex or 1)
      end
      return
    end
    if _SP.UIManager:CheckEnableUITests() then
      self:ExecuteFlow(_SP.UIManager:TryGetUIAutomationTestName())
      return
    end
  end
end

function SM_Common_UITests:ExecuteFlow(TargetFlow)
  local flowJsonPath = string.format("Script/JsonDefine/UITests/Flows/UITestsFlow_%s.json", TargetFlow)
  local flowJsonStr = _SP.LoadManager:LoadFileToString(flowJsonPath, "UITests", _SP.PathUtil.DirectoryType.Content)
  if flowJsonStr and "" ~= flowJsonStr then
    local flowJson = self.json.decode(flowJsonStr)
    if flowJson then
      _SP.Logger.Log("SM_Common_UITests:ExecuteFlow FlowJson: ", flowJson)
      local flowManager = self:GetSubModuleSystem("FlowManager")
      if flowManager then
        flowManager:ExecuteFlow(flowJson)
      end
    else
      _SP.Logger.LogError("SM_Common_UITests:ExecuteFlow json decode failed: ", flowJsonPath)
    end
  else
    _SP.Logger.LogError("SM_Common_UITests:ExecuteFlow FlowJson not found: ", flowJsonPath)
  end
end

function SM_Common_UITests:OnUnInitialize()
  local flowManager = self:GetSubModuleSystem("FlowManager")
  if flowManager and flowManager.bIsExecuting and _SP.UIManager then
    _SP.UIManager.UITestsResumeState = flowManager:GetResumeState()
  end
  self.json = nil
end

function SM_Common_UITests:NeedAutoTickSystem()
  return true
end

return SM_Common_UITests
