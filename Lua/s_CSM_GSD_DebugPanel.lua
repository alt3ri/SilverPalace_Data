local s_CSM_GSD_DebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TRANSITION_TEST_SYSTEM_TYPE = 1000001
local TRANSITION_TEST_SCENARIOS = {
  Queue = {
    {TransitionStyleID = 5, HoldDuration = 1.0},
    {TransitionStyleID = 5, HoldDuration = 0.5},
    {TransitionStyleID = 1, HoldDuration = 0.3}
  },
  Black = {
    {HoldDuration = 1.0},
    {HoldDuration = 0.5}
  },
  Bird = {
    {FadeInType = 2, HoldDuration = 1.0},
    {FadeInType = 2, HoldDuration = 0.5}
  },
  DynamicSame = {
    {TransitionStyleID = 5, HoldDuration = 1.0},
    {TransitionStyleID = 5, HoldDuration = 0.5}
  },
  DynamicToBlack = {
    {TransitionStyleID = 5, HoldDuration = 1.0},
    {HoldDuration = 0.5}
  },
  DynamicNoFade = {
    {TransitionStyleID = 5, HoldDuration = 1.0},
    {PlayFadeIn = false, HoldDuration = 0.5}
  },
  DelayedExit = {
    {
      TransitionStyleID = 5,
      HoldDuration = 1.0,
      ExitDelay = 0.3
    },
    {TransitionStyleID = 5, HoldDuration = 0.5}
  },
  InvalidFallback = {
    {
      TransitionStyleID = 999999999,
      FadeInType = 2,
      HoldDuration = 1.0
    }
  },
  DynamicBirdDynamic = {
    {TransitionStyleID = 5, HoldDuration = 1.0},
    {FadeInType = 2, HoldDuration = 0.5},
    {TransitionStyleID = 5, HoldDuration = 0.3}
  },
  BirdDynamicBird = {
    {FadeInType = 2, HoldDuration = 1.0},
    {TransitionStyleID = 5, HoldDuration = 0.5},
    {FadeInType = 2, HoldDuration = 0.3}
  }
}

function s_CSM_GSD_DebugPanel:OnConstruct()
  self._dispatcher_system = self:GetSubModuleOtherSystem("Dispatcher")
  self._text_frame_number = {
    "GameplaySystem",
    "Frame ",
    _SP.GEnv.GameFrameNumber
  }
  self._text_current = {
    "GameplaySystem",
    "Current:",
    "None"
  }
  self._text_switching = {
    "GameplaySystem",
    "Switching:",
    "None"
  }
  self._text_waiting = {
    "GameplaySystem",
    "Waiting:",
    "None"
  }
  self._transition_test_handle = nil
  self._transition_test_running = false
  self._transition_test_duration = nil
  self._transition_test_elapsed = 0
  self._transition_test_scenario = nil
  self._transition_test_stages = nil
  self._transition_test_stage = nil
  self._transition_test_waiting_to_exit = false
  self._transition_test_previous_transition_id = nil
end

function s_CSM_GSD_DebugPanel:OnInitialize()
  self:ApplyPanelData()
end

function s_CSM_GSD_DebugPanel:OnUnInitialize()
  self._transition_test_running = false
  self._transition_test_duration = nil
  self._transition_test_scenario = nil
  self._transition_test_stages = nil
  self._transition_test_stage = nil
  self._transition_test_waiting_to_exit = false
  self._transition_test_previous_transition_id = nil
  if nil ~= self._transition_test_handle then
    self.ParentSubModule:ReleaseSystemPipeline(TRANSITION_TEST_SYSTEM_TYPE)
    self._transition_test_handle = nil
  end
end

function s_CSM_GSD_DebugPanel:OnCoreTick(DeltaTime)
  if self._transition_test_running and self._transition_test_duration ~= nil then
    self._transition_test_elapsed = self._transition_test_elapsed + DeltaTime
    if self._transition_test_elapsed >= self._transition_test_duration then
      self._transition_test_duration = nil
      if self._transition_test_waiting_to_exit then
        self._transition_test_waiting_to_exit = false
        _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] GM transition scenario=%s delayed TryExit", tostring(self._transition_test_scenario))
        self._transition_test_handle:TryExit()
      else
        local stage = self._transition_test_stage
        self._transition_test_handle:OnSystemActiveFinished()
        if nil ~= stage and nil ~= stage.ExitDelay then
          self._transition_test_waiting_to_exit = true
          self._transition_test_elapsed = 0
          self._transition_test_duration = stage.ExitDelay
          _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] GM transition scenario=%s ActiveFinished, wait %.1fs before TryExit", tostring(self._transition_test_scenario), stage.ExitDelay)
        else
          self._transition_test_handle:TryExit()
        end
      end
    end
  end
  if not self.ParentSubModule:IsDebug() then
    return
  end
  self:UpdatePanelData()
end

function s_CSM_GSD_DebugPanel:StartTransitionStyleTestQueue(ScenarioName)
  ScenarioName = type(ScenarioName) == "string" and ScenarioName or "Queue"
  local stages = TRANSITION_TEST_SCENARIOS[ScenarioName]
  if nil == stages then
    _SP.Logger.LogWarn("[GameplaySystemDispatcher] unknown GM transition scenario=%s", tostring(ScenarioName))
    return
  end
  if self._transition_test_running then
    _SP.Logger.LogWarn("[GameplaySystemDispatcher] GM transition scenario=%s already running", tostring(self._transition_test_scenario))
    return
  end
  if nil == self._transition_test_handle then
    self._transition_test_handle = self.ParentSubModule:RequestSystemPipeline(TRANSITION_TEST_SYSTEM_TYPE)
    self._transition_test_handle:RegistSystemActivePrepare(self, self.OnTransitionTestActivePrepare)
    self._transition_test_handle:RegistSystemActiveStart(self, self.OnTransitionTestActiveStart)
    self._transition_test_handle:RegistSystemDeActivePrepare(self, self.OnTransitionTestDeActivePrepare)
    self._transition_test_handle:RegistSystemDeActiveStart(self, self.OnTransitionTestDeActiveStart)
  end
  self._transition_test_running = true
  self._transition_test_scenario = ScenarioName
  self._transition_test_stages = stages
  self._transition_test_previous_transition_id = nil
  self._transition_test_waiting_to_exit = false
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] GM transition scenario=%s start, stages=%s", ScenarioName, tostring(#stages))
  for index, stage in ipairs(stages) do
    self.ParentSubModule:PushRequest(TRANSITION_TEST_SYSTEM_TYPE, {
      ScenarioName = ScenarioName,
      Index = index,
      TransitionStyleID = stage.TransitionStyleID,
      FadeInType = stage.FadeInType,
      PlayFadeIn = stage.PlayFadeIn,
      HoldDuration = stage.HoldDuration,
      ExitDelay = stage.ExitDelay
    }, _SP.SystemFunctionController.Config.GameplayExclusivity.None)
  end
  self.ParentSubModule:Start()
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionQueue()
  self:StartTransitionStyleTestQueue("Queue")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionBlack()
  self:StartTransitionStyleTestQueue("Black")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionBird()
  self:StartTransitionStyleTestQueue("Bird")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionDynamicSame()
  self:StartTransitionStyleTestQueue("DynamicSame")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionDynamicToBlack()
  self:StartTransitionStyleTestQueue("DynamicToBlack")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionDynamicNoFade()
  self:StartTransitionStyleTestQueue("DynamicNoFade")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionDelayedExit()
  self:StartTransitionStyleTestQueue("DelayedExit")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionInvalidFallback()
  self:StartTransitionStyleTestQueue("InvalidFallback")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionDynamicBirdDynamic()
  self:StartTransitionStyleTestQueue("DynamicBirdDynamic")
end

function s_CSM_GSD_DebugPanel:TestGameplayTransitionBirdDynamicBird()
  self:StartTransitionStyleTestQueue("BirdDynamicBird")
end

function s_CSM_GSD_DebugPanel:OnTransitionTestActivePrepare(Params, OutParams)
  local stage = Params and Params[1]
  if nil == stage then
    _SP.Logger.LogError("[GameplaySystemDispatcher] transition test stage missing")
    return
  end
  OutParams.PlayFadeIn = stage.PlayFadeIn ~= false
  OutParams.TransitionStyleID = stage.TransitionStyleID
  OutParams.FadeInType = stage.FadeInType
  OutParams.EnterWorldState = UE.EWorldState.EWS_UISystem
end

function s_CSM_GSD_DebugPanel:OnTransitionTestActiveStart(Params)
  local stage = Params and Params[1]
  self._transition_test_stage = stage
  self._transition_test_elapsed = 0
  self._transition_test_duration = stage and stage.HoldDuration or 0
  local fadeJob = self._dispatcher_system._active_fade_job
  local transitionID = fadeJob and fadeJob.TransitionID or nil
  local hasTransition = nil ~= transitionID and _SP.UIManager:HasTransition(transitionID) or false
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] GM transition scenario=%s stage=%s row=%s legacy=%s fade=%s hold=%s transition=%s alive=%s previous=%s reused=%s", tostring(stage and stage.ScenarioName), tostring(stage and stage.Index), tostring(stage and stage.TransitionStyleID), tostring(stage and stage.FadeInType), tostring(stage and stage.PlayFadeIn ~= false), tostring(self._transition_test_duration), tostring(transitionID), tostring(hasTransition), tostring(self._transition_test_previous_transition_id), tostring(nil ~= transitionID and transitionID == self._transition_test_previous_transition_id))
  self._transition_test_previous_transition_id = transitionID
end

function s_CSM_GSD_DebugPanel:OnTransitionTestDeActivePrepare(Params, OutParams)
  local stage = Params and Params[1]
  if nil == stage then
    _SP.Logger.LogError("[GameplaySystemDispatcher] transition test stage missing")
    return
  end
  OutParams.PlayFadeIn = stage.PlayFadeIn ~= false
  OutParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
end

function s_CSM_GSD_DebugPanel:OnTransitionTestDeActiveStart(Params)
  local stage = Params and Params[1]
  if nil ~= stage and nil ~= self._transition_test_stages and stage.Index == #self._transition_test_stages then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] GM transition scenario=%s completed; verify final fade-out and no residual mask", tostring(self._transition_test_scenario))
    self._transition_test_running = false
    self._transition_test_duration = nil
    self._transition_test_stage = nil
    self._transition_test_stages = nil
    self._transition_test_scenario = nil
    self._transition_test_previous_transition_id = nil
  end
  self._transition_test_handle:OnSystemDeActiveFinished()
end

function s_CSM_GSD_DebugPanel:GetSystemFunctionName(SystemFunctionType)
  local SystemFunctionName = _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, SystemFunctionType)
  return nil ~= SystemFunctionName and string.format("%s(%d)", SystemFunctionName, SystemFunctionType) or nil
end

function s_CSM_GSD_DebugPanel:ParseTable(t, depth, token_max)
  if depth < 1 then
    return "table"
  end
  local token_list
  for k, v in pairs(t) do
    if nil == token_list then
      token_list = {}
    elseif token_max <= #token_list then
      token_list[#token_list + 1] = "..."
      break
    end
    local key_str = type(k)
    if "table" ~= key_str and "function" ~= key_str then
      key_str = tostring(k)
    end
    local value_str = type(v)
    if "table" == value_str then
      value_str = self:ParseTable(v, depth - 1, token_max - 1)
    elseif "function" ~= value_str then
      value_str = tostring(v)
    end
    token_list[#token_list + 1] = string.format("%s=%s", key_str, value_str)
  end
  if nil ~= token_list then
    return "{" .. table.concat(token_list, ", ") .. "}"
  else
    return "{}"
  end
end

function s_CSM_GSD_DebugPanel:GetParamString(params)
  if nil == params then
    return ""
  end
  if type(params) ~= "table" then
    return tostring(params)
  end
  local section_list
  for _, param in pairs(params) do
    if nil == section_list then
      section_list = {}
    end
    section_list[#section_list + 1] = self:ParseTable(param, 2, 3)
  end
  if nil ~= section_list then
    return table.concat(section_list, "\n")
  else
    return ""
  end
end

function s_CSM_GSD_DebugPanel:UpdatePanelData()
  self._text_frame_number[3] = _SP.GEnv.GameFrameNumber
  if self._dispatcher_system._current_system then
    self._text_current[3] = string.format("%s {%s}", self:GetSystemFunctionName(self._dispatcher_system._current_system.SystemType), self:GetParamString(self._dispatcher_system._current_system.ExecuteParams))
  else
    self._text_current[3] = "None"
  end
  if self._dispatcher_system._waiting_active_system or self._dispatcher_system._waiting_deactive_system then
    local job_section_list
    if self._dispatcher_system._waiting_active_system then
      if #self._dispatcher_system._waiting_active_system.CurrentJobs > 0 then
        job_section_list = {}
        for _, job in ipairs(self._dispatcher_system._waiting_active_system.CurrentJobs) do
          job_section_list[#job_section_list + 1] = job:GetShowString()
        end
      end
      self._text_switching[3] = string.format("Activating %s {%s}%s", self:GetSystemFunctionName(self._dispatcher_system._waiting_active_system.SystemType), self:GetParamString(self._dispatcher_system._waiting_active_system.ExecuteParams), nil ~= job_section_list and [[

	-]] .. table.concat(job_section_list, [[

	-]]) or "")
    elseif self._dispatcher_system._waiting_deactive_system then
      job_section_list = {}
      for _, job in ipairs(self._dispatcher_system._waiting_deactive_system.CurrentJobs) do
        job_section_list[#job_section_list + 1] = job:GetShowString()
      end
      self._text_switching[3] = string.format("Deactivating %s {%s}%s", self:GetSystemFunctionName(self._dispatcher_system._waiting_deactive_system.SystemType), self:GetParamString(self._dispatcher_system._waiting_deactive_system.ExecuteParams), nil ~= job_section_list and [[

	-]] .. table.concat(job_section_list, [[

	-]]) or "")
    end
  else
    self._text_switching[3] = "None"
  end
  local section_list
  for _, gameplay_system_param in ipairs(self.ParentSubModule.GameSystemRequestQueue) do
    if nil == section_list then
      section_list = {}
    end
    section_list[#section_list + 1] = string.format("%s {%s}", self:GetSystemFunctionName(gameplay_system_param.SystemType), self:GetParamString({
      gameplay_system_param.Params
    }))
  end
  if nil ~= section_list then
    self._text_waiting[3] = table.concat(section_list, "\n")
  else
    self._text_waiting[3] = "None"
  end
  self:ApplyPanelData()
end

function s_CSM_GSD_DebugPanel:ApplyPanelData()
end

function s_CSM_GSD_DebugPanel:Add1Scenario()
  self.ParentSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {
      self.ParentSubModule.SubSystems.Dispatcher:IsCurrentSystem(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex) and 30019 or 30018
    }
  })
  self.ParentSubModule:Start()
end

function s_CSM_GSD_DebugPanel:Add3ScenarioAtOnce()
  self.ParentSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {
      30018,
      30019,
      30022
    }
  })
  self.ParentSubModule:Start()
  _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {30019}
  })
  _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher:Start()
end

function s_CSM_GSD_DebugPanel:Add3ScenarioSeparately()
  self.ParentSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {30018}
  })
  self.ParentSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {30019}
  })
  self.ParentSubModule:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex, {
    ScenarioInstanceIDs = {30022}
  })
  self.ParentSubModule:Start()
end

function s_CSM_GSD_DebugPanel:TestObserveNPC()
  local ScenarioSys = self:GetOtherSubModule("ScenarioModule"):GetSubModuleSystem("ScenarioSys")
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = {30018}
  PlayerParams.PlayReason = "StoryScenario"
  ScenarioSys:ControllerPlay(PlayerParams)
  local CaseInspectModule = self:GetOtherSubModule("CaseInspectModule")
  CaseInspectModule:StartCaseInspect(4)
  PlayerParams.ScenarioInstanceIDs = {30019}
  ScenarioSys:ControllerPlay(PlayerParams)
end

function s_CSM_GSD_DebugPanel:TestPrepareScenario()
  local ScenarioSys = self:GetOtherSubModule("ScenarioModule"):GetSubModuleSystem("ScenarioSys")
  ScenarioSys:PrepareTaskScenario(1, 1, 30018, "TestPrepareScenario")
end

function s_CSM_GSD_DebugPanel:TestScenarioWithUI()
  local ScenarioSys = self:GetOtherSubModule("ScenarioModule"):GetSubModuleSystem("ScenarioSys")
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = {30018}
  PlayerParams.PlayReason = "TestScenarioWithUI"
  ScenarioSys:ControllerPlay(PlayerParams)
  _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI, {BookUIID = 10001})
end

function s_CSM_GSD_DebugPanel:TestUIWithScenario()
  _SP.ModuleManager.CurrentModule.SubModules.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BookCollectionContentUI, {BookUIID = 10001})
  local ScenarioSys = self:GetOtherSubModule("ScenarioModule"):GetSubModuleSystem("ScenarioSys")
  local PlayerParams = {}
  PlayerParams.ScenarioInstanceIDs = {30018}
  PlayerParams.PlayReason = "TestUIWithScenario"
  ScenarioSys:ControllerPlay(PlayerParams)
end

return s_CSM_GSD_DebugPanel
