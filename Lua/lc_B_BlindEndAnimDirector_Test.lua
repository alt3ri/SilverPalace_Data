local lc_B_BlindEndAnimDirector_Test = {}
local DirectorCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_BlindEndAnimDirector")
local SMC = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")

function lc_B_BlindEndAnimDirector_Test:OnConstruct(UnitTestSubSys)
  self.TotalTests = 0
  self.PassedTests = 0
  self.UnitTestSubSystem = UnitTestSubSys
end

local function MakeEvent(overrides)
  local event = {
    Type = SMC.LiveEventType.JokerAttrChanged,
    Source = {
      Kind = SMC.LiveEventSourceKind.Joker
    },
    AttributeName = "Chips",
    OldValue = 0,
    NewValue = 10,
    Delta = 10,
    Reason = "OnRoundEnd"
  }
  if overrides then
    for k, v in pairs(overrides) do
      event[k] = v
    end
  end
  return event
end

local function TickUntilFinished(director, maxTicks)
  for _ = 1, maxTicks do
    director:Tick(0.05)
    if director.State ~= "Playing" then
      return
    end
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_DefaultHandler_LogsEachEvent()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local events = {
    MakeEvent({AttributeName = "Chips", Delta = 5}),
    MakeEvent({AttributeName = "Mult", Delta = 3}),
    MakeEvent({AttributeName = "Money", Delta = 100}),
    MakeEvent({
      AttributeName = "MultMultiplier",
      Delta = 2
    }),
    MakeEvent({AttributeName = "TargetSuit", Delta = 1})
  }
  director:Play(events)
  TickUntilFinished(director, 20)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("DefaultHandler_AllProcessed", 5, director._stepIndex) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("DefaultHandler_StateFinished", "Finished", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_RegisterRenderer_OverridesDefault()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local rendererCallCount = 0
  director:RegisterStepRenderer(SMC.LiveEventType.MoneyChanged, function(d, event)
    rendererCallCount = rendererCallCount + 1
    return 0.05
  end)
  director:Play({
    MakeEvent({
      Type = SMC.LiveEventType.MoneyChanged,
      Delta = 50
    }),
    MakeEvent({
      Type = SMC.LiveEventType.JokerAttrChanged,
      Delta = 1
    })
  })
  TickUntilFinished(director, 20)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("RendererOverride_Called", 1, rendererCallCount) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_OnCompleteCallback()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local called = false
  director:Play({
    MakeEvent(),
    MakeEvent()
  }, function()
    called = true
  end)
  TickUntilFinished(director, 20)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("OnComplete_Fired", called) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_EmptyEvents_ImmediateComplete()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local called = false
  director:Play({}, function()
    called = true
  end)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Empty_OnCompleteCalledImmediately", called) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("Empty_StateFinished", "Finished", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
  director = DirectorCls.New()
  director:SetEnableLog(false)
  local called2 = false
  director:Play(nil, function()
    called2 = true
  end)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("Nil_OnCompleteCalledImmediately", called2) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_OneFrameInterval()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  director:Play({
    MakeEvent(),
    MakeEvent()
  })
  director:Tick(0.05)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FirstTick_Cursor", 1, director._itemCursor) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("FirstTick_StillPlaying", "Playing", director.State) then
    self.PassedTests = self.PassedTests + 1
  end
  director:Tick(0.05)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("SecondTick_AllDone", 2, director._itemCursor) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_MergeItems_Default()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local events = {
    MakeEvent(),
    MakeEvent(),
    MakeEvent()
  }
  director:Play(events)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("MergeItems_LengthUnchanged", 3, #director._items) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:Test_SkipEventWithoutType()
  local director = DirectorCls.New()
  director:SetEnableLog(false)
  local events = {
    MakeEvent(),
    {AttributeName = "Bad"},
    MakeEvent()
  }
  local called = false
  director:Play(events, function()
    called = true
  end)
  TickUntilFinished(director, 10)
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertTrue("SkipNoType_OnCompleteFired", called) then
    self.PassedTests = self.PassedTests + 1
  end
  self.TotalTests = self.TotalTests + 1
  if self.UnitTestSubSystem:AssertEqual("SkipNoType_OnlyValidCounted", 2, director._stepIndex) then
    self.PassedTests = self.PassedTests + 1
  end
end

function lc_B_BlindEndAnimDirector_Test:RunAllTests()
  _SP.Logger.LogFormat("[Balatro_Info] ========== BlindEndAnimDirector \229\141\149\229\133\131\230\181\139\232\175\149\229\188\128\229\167\139 ==========")
  self.TotalTests = 0
  self.PassedTests = 0
  self:Test_DefaultHandler_LogsEachEvent()
  self:Test_RegisterRenderer_OverridesDefault()
  self:Test_OnCompleteCallback()
  self:Test_EmptyEvents_ImmediateComplete()
  self:Test_OneFrameInterval()
  self:Test_MergeItems_Default()
  self:Test_SkipEventWithoutType()
  local passRate = self.PassedTests / math.max(1, self.TotalTests) * 100
  _SP.Logger.LogFormat("[Balatro_Info] ========== BlindEndAnimDirector \230\181\139\232\175\149\229\174\140\230\136\144 ==========\n\230\128\187\232\174\161: %d | \233\128\154\232\191\135: %d | \229\164\177\232\180\165: %d | \233\128\154\232\191\135\231\142\135: %.1f%%", self.TotalTests, self.PassedTests, self.TotalTests - self.PassedTests, passRate)
  return self.PassedTests == self.TotalTests
end

return _SP.LuaClass(lc_B_BlindEndAnimDirector_Test)
