local lc_B_ScoreAnimDirector = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_AnimDirector")
local ScorePlayerCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScorePlayer")
local AnimDirectorBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_AnimDirector")
local STATE = AnimDirectorBase.STATE
local DEFAULT_HANDLER_TIMEOUT = AnimDirectorBase.DEFAULT_HANDLER_TIMEOUT

function lc_B_ScoreAnimDirector:OnConstruct(DataSystem)
  self:_InitDirectorBase()
  self._logPrefix = "[Balatro_AnimDirector] "
  self.ScorePlayer = nil
  self.DataSystem = DataSystem
end

function lc_B_ScoreAnimDirector:GetFlowAnimationScale()
  if not self.DataSystem then
    return 1
  end
  return self.DataSystem:GetFlowAnimationScale()
end

function lc_B_ScoreAnimDirector:Play(calcuSteps, luaobject, onComplete)
  if type(luaobject) == "function" and nil == onComplete then
    onComplete = luaobject
    luaobject = nil
  end
  self:Reset()
  self._completeLuaObject = luaobject
  self._completeCallback = onComplete
  if onComplete then
    self.OnCompleteCallback:Register(luaobject, onComplete)
  end
  calcuSteps = self:MergeItems(calcuSteps or {})
  local stepCount = calcuSteps and #calcuSteps or 0
  self:_Log("Play start, stepCount=%d, hasOnComplete=%s, wbBound=%s", stepCount, tostring(nil ~= onComplete), tostring(nil ~= self.WidgetBinding))
  if 0 == stepCount then
    self:_Log("Play empty/nil steps, fire onComplete immediately")
    self.State = STATE.Finished
    if onComplete and type(onComplete) == "function" then
      if luaobject then
        onComplete(luaobject)
      else
        onComplete()
      end
    end
    if self.OnCompleteCallback then
      self.OnCompleteCallback:Broadcast()
    end
    return
  end
  self.ScorePlayer = ScorePlayerCls.New(calcuSteps)
  self:_BindScorePlayerHandlers()
  self.ScorePlayer:BindCompleteCallBack(self, self.OnScorePlayerComplete)
  self.State = STATE.Playing
  self.ScorePlayer:Start()
  self:_Log("Play state -> Playing, ScorePlayer started")
end

function lc_B_ScoreAnimDirector:OnScorePlayerComplete(_finalScore)
  self:_Log("ScorePlayer complete, finalScore=%s, totalSteps=%d", tostring(_finalScore), self._stepIndex)
  self.State = STATE.Finished
  if self.OnCompleteCallback then
    self.OnCompleteCallback:Broadcast()
  end
end

function lc_B_ScoreAnimDirector:Tick(dt)
  if self.State == STATE.Playing and self.ScorePlayer then
    self.ScorePlayer:Tick(dt)
  end
end

function lc_B_ScoreAnimDirector:SkipAll()
  self:_Log("SkipAll called, state=%s", tostring(self.State))
  if self.State == STATE.Playing and self.ScorePlayer then
    self.ScorePlayer:SkipAll()
  end
end

function lc_B_ScoreAnimDirector:Reset()
  self:_ResetDirectorBase()
  self.ScorePlayer = nil
end

function lc_B_ScoreAnimDirector:_BindScorePlayerHandlers()
  if not self.ScorePlayer then
    return
  end
  local CalcStepType = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType
  local director = self
  local handler = {
    Timeout = DEFAULT_HANDLER_TIMEOUT,
    OnEnter = function(_, step)
      director._stepIndex = (director._stepIndex or 0) + 1
      local rd = director.StepRenderers[step.Type]
      director:_Log("Step#%d OnEnter type=%s phase=%s liveChips=%s liveMult=%s renderer=%s", director._stepIndex, tostring(step.Type), tostring(step.Phase), tostring(step.LiveChips), tostring(step.LiveMult), rd and "custom" or "default")
      local dur
      if rd then
        dur = director:_DispatchRenderer(step)
      else
        director:_WriteSlot("ChipsText", step.LiveChips or 0)
        director:_WriteSlot("MultText", string.format("%.4g", step.LiveMult or 0))
      end
      director:_RecordStepDuration(step, dur)
    end,
    IsDone = function(_, step)
      return (step._timer or 0) >= director:_GetStepDuration(step)
    end,
    OnLeave = function(_, step)
      director:_OnStepLeave(step)
    end
  }
  for _, stepType in pairs(CalcStepType) do
    self.ScorePlayer:RegisterHandler(stepType, handler)
  end
end

return _SP.LuaClass(lc_B_ScoreAnimDirector)
