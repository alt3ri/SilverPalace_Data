local s_CSM_UIT_StepManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIT_StepManager:OnConstruct()
  self.bIsExecuting = false
  self.StepInstances = {}
  self.CurrentStepIndex = 0
  self.NotifyActionManagerFinishCallback = nil
  self.ActionManager = nil
  self.StepsData = nil
  self.ActionArgs = nil
  self.StepClassCache = {}
  self.bIsWaitingForNextStep = false
  self.DelayTickCount = 0
  self.TargetDelayTickCount = 30
end

function s_CSM_UIT_StepManager:OnCoreTick(DeltaTime)
  if self.bIsWaitingForNextStep then
    self.DelayTickCount = self.DelayTickCount + 1
    if self.DelayTickCount >= self.TargetDelayTickCount then
      self.bIsWaitingForNextStep = false
      self:_DoExecuteNextStep()
    end
  end
end

function s_CSM_UIT_StepManager:OnInitialize()
end

function s_CSM_UIT_StepManager:ExecuteSteps(TargetUserWidget, StepsData, ActionArgs, SubModuleName, DelayTickCount, TargetUserWidgetName)
  self.bIsExecuting = true
  self.StepsData = StepsData or {}
  self.ActionArgs = ActionArgs or {}
  self.SubModuleName = SubModuleName
  self.TargetUserWidgetName = TargetUserWidgetName
  self.StepInstances = {}
  self.CurrentStepIndex = 0
  self.bIsWaitingForNextStep = false
  self.TargetDelayTickCount = DelayTickCount or 30
  self.DelayTickCount = 0
  _SP.Logger.Log("[UITests][StepManager] ========== \229\188\128\229\167\139\230\137\167\232\161\140 Steps ==========")
  _SP.Logger.Log("[UITests][StepManager] Step \230\128\187\230\149\176: " .. tostring(#self.StepsData))
  _SP.Logger.Log("[UITests][StepManager] SubModuleName: " .. tostring(SubModuleName))
  for i, stepData in ipairs(self.StepsData) do
    local stepType = stepData.Type
    _SP.Logger.Log("[UITests][StepManager] \229\135\134\229\164\135\229\138\160\232\189\189 Step [" .. tostring(i) .. "]: Type=" .. tostring(stepType))
    if stepType then
      local stepClassPath = self.StepClassCache[stepType]
      if not stepClassPath then
        stepClassPath = string.format("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStep_%s", stepType)
        local bSuccess, stepClass = pcall(require, stepClassPath)
        if bSuccess and stepClass then
          self.StepClassCache[stepType] = stepClassPath
          _SP.Logger.Log("[UITests][StepManager] Step \231\177\187\229\138\160\232\189\189\230\136\144\229\138\159: " .. stepClassPath)
        else
          stepClassPath = nil
          _SP.Logger.LogError("[UITests][StepManager] Step \231\177\187\229\138\160\232\189\189\229\164\177\232\180\165: " .. string.format("Module/CommonSubModule/SubModule_UITests/Step/lt_UITestsStep_%s", stepType))
        end
      end
      if stepClassPath then
        local stepInst = _SP.MakeClass(stepClassPath):New()
        stepInst:OnInitialize_Base(TargetUserWidget, stepData, self.ActionArgs, self, self.ExecuteNextStep, self.SubModuleName, TargetUserWidgetName)
        table.insert(self.StepInstances, {Inst = stepInst, Data = stepData})
        _SP.Logger.Log("[UITests][StepManager] Step [" .. tostring(i) .. "] \229\174\158\228\190\139\229\140\150\230\136\144\229\138\159")
      end
    else
      _SP.Logger.LogError("[UITests][StepManager] Step \231\177\187\229\158\139\228\184\186\231\169\186, Index: " .. tostring(i))
    end
  end
  self:ExecuteNextStep()
end

function s_CSM_UIT_StepManager:ExecuteNextStep()
  self.bIsWaitingForNextStep = true
  self.DelayTickCount = 0
end

function s_CSM_UIT_StepManager:_DoExecuteNextStep()
  self.CurrentStepIndex = self.CurrentStepIndex + 1
  if self.CurrentStepIndex > #self.StepInstances then
    _SP.Logger.Log("[UITests][StepManager] ========== \230\137\128\230\156\137 Step \230\137\167\232\161\140\229\174\140\230\136\144 ==========")
    self:FinishSteps()
    return
  end
  local stepInfo = self.StepInstances[self.CurrentStepIndex]
  if not stepInfo.Inst then
    _SP.Logger.LogError("[UITests][StepManager] Step \229\174\158\228\190\139\230\151\160\230\149\136, Index: " .. tostring(self.CurrentStepIndex))
    self:FinishSteps()
    return
  end
  local stepType = stepInfo.Data.Type or "Unknown"
  _SP.Logger.Log("[UITests][StepManager] ========== \230\137\167\232\161\140 Step [" .. tostring(self.CurrentStepIndex) .. "/" .. tostring(#self.StepInstances) .. "] ==========")
  _SP.Logger.Log("[UITests][StepManager] Step Type: " .. tostring(stepType))
  stepInfo.Inst:Execute()
end

function s_CSM_UIT_StepManager:FinishSteps()
  for _, stepInfo in ipairs(self.StepInstances) do
    stepInfo.Inst:OnUnInitialize_Base()
  end
  self.StepInstances = {}
  self.bIsExecuting = false
  self.bIsWaitingForNextStep = false
  self.DelayTickCount = 0
  local ActionManager = self:GetSubModuleOtherSystem("ActionManager")
  if ActionManager then
    ActionManager:FinishAction()
  end
end

function s_CSM_UIT_StepManager:OnUnInitialize()
  if self.bIsExecuting then
    self:FinishSteps()
  end
  self.StepInstances = {}
  self.StepsData = nil
  self.ActionArgs = nil
  self.TargetUserWidget = nil
  self.StepClassCache = {}
  self.bIsWaitingForNextStep = false
  self.DelayTickCount = 0
  self.TargetUserWidgetName = nil
end

return s_CSM_UIT_StepManager
