local s_UT_TT_TransitionTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LOG_PREFIX = "[TransitionTest]"
local AUTO_RUN_CASE_ID = "RunAllAuto"
local AUTO_MARGIN_SEC = 0.35
local TEST_SUITE_VERSION = "UITransitionHandleStateMachine_v4_Dynamic"
local WHITEBOARD_STYLE_ROW_ID = 4
local EStyle = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
local TEST_CASE_LIST = {
  {
    CaseId = "Regression_MultiHandleHold",
    DisplayName = "Regression: old handle keeps black",
    Duration = 1.7
  },
  {
    CaseId = "MultiIn_FastestVisual",
    DisplayName = "Multi In: fastest visual, independent callbacks",
    Duration = 2.3
  },
  {
    CaseId = "MultiOut_MaxRemaining",
    DisplayName = "Multi Out: maximum remaining visual time",
    Duration = 1.6
  },
  {
    CaseId = "EarlyEnd_CallbackOrder",
    DisplayName = "Early End: visual independent, In then Out",
    Duration = 1.25
  },
  {
    CaseId = "ZeroDuration_NextTick",
    DisplayName = "Zero duration callbacks on next Tick",
    Duration = 0.3
  },
  {
    CaseId = "AcquireDuringOut_Reverses",
    DisplayName = "Acquire during Out reverses visual",
    Duration = 1.25
  },
  {
    CaseId = "Focus_HandlePriority",
    DisplayName = "Simple priority and latest active Focus",
    Duration = 0.65
  },
  {
    CaseId = "Bird_AnimationTimingAndReplay",
    DisplayName = "Bird animation timing and replay rules",
    Duration = 6.25
  },
  {
    CaseId = "Bird_EarlyEnd_CallbackOrder",
    DisplayName = "Bird early End keeps timers and orders callbacks",
    Duration = 1.65
  },
  {
    CaseId = "Callback_Reentry",
    DisplayName = "Callback reentry does not corrupt timers",
    Duration = 0.9
  },
  {
    CaseId = "ForceFlush_Order",
    DisplayName = "Force flush preserves In then Out",
    Duration = 0.45
  },
  {
    CaseId = "ForceFlush_Unreleased_NoOut",
    DisplayName = "Force flush does not invent OutEnd",
    Duration = 0.4
  },
  {
    CaseId = "Delegate_InOnly",
    DisplayName = "In-only delegate still completes lifecycle",
    Duration = 2.25
  },
  {
    CaseId = "FallbackInvariant",
    DisplayName = "Idle fallback logs once and self-heals",
    Duration = 0.7,
    ExpectedFallbackDelta = 2
  },
  {
    CaseId = "CrossType_Concurrent",
    DisplayName = "BlackBoard and Bird concurrent business flow",
    Duration = 2.4
  },
  {
    CaseId = "Scenario_ThreePhase",
    DisplayName = "Scenario three-phase black hold",
    Duration = 1.3
  },
  {
    CaseId = "HorseRace_ResetInBlack",
    DisplayName = "Horse race reset while black",
    Duration = 1.55
  },
  {
    CaseId = "GachaUI_GuardedInOut",
    DisplayName = "Gacha duplicate Start and End guards",
    Duration = 1.0
  },
  {
    CaseId = "CoffeeMake_ChainSteps",
    DisplayName = "Coffee step transitions overlap",
    Duration = 1.2
  },
  {
    CaseId = "Bird_InEnd_DeferredEnd",
    DisplayName = "Bird stays held during async work",
    Duration = 2.45
  },
  {
    CaseId = "Bird_DualGate_Load",
    DisplayName = "Bird waits for InEnd and load gates",
    Duration = 2.1
  },
  {
    CaseId = "Focus_PrepareThenFadeOut",
    DisplayName = "Focus prepare handle survives second Out",
    Duration = 1.3
  },
  {
    CaseId = "GSD_ChainHandoff",
    DisplayName = "GSD acquires next handle before release",
    Duration = 1.4
  },
  {
    CaseId = "HouseCamera_StreamingDual",
    DisplayName = "House camera waits for two readiness gates",
    Duration = 0.85
  },
  {
    CaseId = "TripleType_Concurrent",
    DisplayName = "BlackBoard Focus and Bird concurrent",
    Duration = 2.35
  },
  {
    CaseId = "WhiteBoard_Basic",
    DisplayName = "WhiteBoard: fade, hold, duplicate End and input unlock",
    Duration = 0.9
  },
  {
    CaseId = "WhiteBoard_MultiHandle",
    DisplayName = "WhiteBoard: independent callbacks and shared hold",
    Duration = 1.7
  },
  {
    CaseId = "WhiteBoard_EarlyEnd",
    DisplayName = "WhiteBoard: early End hides before ordered callbacks",
    Duration = 1.25
  },
  {
    CaseId = "WhiteBoard_ZeroDuration",
    DisplayName = "WhiteBoard: zero-duration callbacks on next Tick",
    Duration = 0.3
  },
  {
    CaseId = "WhiteBoard_Reverse",
    DisplayName = "WhiteBoard: acquire during Out reverses opacity",
    Duration = 1.4
  },
  {
    CaseId = "WhiteBoard_ForceFlush",
    DisplayName = "WhiteBoard: force flush and input cleanup",
    Duration = 0.45
  },
  {
    CaseId = "WhiteBoard_BlackConcurrent",
    DisplayName = "WhiteBoard: white over held black, independent release",
    Duration = 1.0
  },
  {
    CaseId = "WhiteBoard_BirdConcurrent",
    DisplayName = "WhiteBoard: independent Bird lifecycle",
    Duration = 2.5
  },
  {
    CaseId = "WhiteBoard_UnavailableRejected",
    DisplayName = "WhiteBoard: unavailable controller rejects Start with Error",
    Duration = 0.5
  },
  {
    CaseId = "Dynamic_SharedAndIndependent",
    DisplayName = "Dynamic: same ID shares, different IDs layer independently",
    Duration = 2.5
  },
  {
    CaseId = "Dynamic_EarlyEndAndCache",
    DisplayName = "Dynamic: early End, ordered callbacks, idle cache release",
    Duration = 1.8
  },
  {
    CaseId = "Dynamic_PreloadTakeover",
    DisplayName = "Dynamic: preload hidden, synchronous Start takeover",
    Duration = 2.4
  },
  {
    CaseId = "Dynamic_Fallback",
    DisplayName = "Dynamic: invalid path falls back with saved BlackBoard route",
    Duration = 0.6
  },
  {
    CaseId = "Dynamic_ScopeCleanup",
    DisplayName = "Dynamic: scope cancellation releases records, audio and input",
    Duration = 0.6
  }
}
local TEST_CASE_BY_ID = {}
for _, Case in ipairs(TEST_CASE_LIST) do
  TEST_CASE_BY_ID[Case.CaseId] = Case
end

function s_UT_TT_TransitionTestSystem:OnConstruct()
  self._Timers = {}
  self._Slots = {}
  self._TrackedTransitionIDs = {}
  self._Results = {}
  self._CaseState = {}
  self._AutoRun = nil
  self.CurrentCase = nil
end

function s_UT_TT_TransitionTestSystem:OnInitialize()
  self.DelegateID = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function s_UT_TT_TransitionTestSystem:OnUnInitialize()
  self:CleanupAll()
  if self.DelegateID ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.DelegateID)
    self.DelegateID = nil
  end
end

function s_UT_TT_TransitionTestSystem:_Log(Message, ...)
  if select("#", ...) > 0 then
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. string.format(Message, ...))
  else
    _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. tostring(Message))
  end
end

function s_UT_TT_TransitionTestSystem:_Result(CaseId)
  local Result = self._Results[CaseId]
  if nil == Result then
    Result = {
      Status = "Running",
      FailCount = 0,
      Asserts = {}
    }
    self._Results[CaseId] = Result
  end
  return Result
end

function s_UT_TT_TransitionTestSystem:_Assert(bOK, Message, ...)
  if select("#", ...) > 0 then
    Message = string.format(Message, ...)
  end
  local Result = self:_Result(self.CurrentCase or "Unknown")
  table.insert(Result.Asserts, {
    ok = true == bOK,
    msg = Message
  })
  if true == bOK then
    self:_Log("[PASS] %s: %s", tostring(self.CurrentCase), Message)
  else
    Result.Status = "Fail"
    Result.FailCount = Result.FailCount + 1
    self:_Log("[FAIL] %s: %s", tostring(self.CurrentCase), Message)
  end
  return true == bOK
end

function s_UT_TT_TransitionTestSystem:_GetCppUIManager()
  return _SP.UIManager ~= nil and _SP.UIManager.UIManager or nil
end

function s_UT_TT_TransitionTestSystem:_GetTransitionController()
  return _SP.UIManager ~= nil and _SP.UIManager.UITransitionController or nil
end

function s_UT_TT_TransitionTestSystem:_After(Delay, Method)
  local Timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  Timer:Bind(self, Method)
  Timer:Start(false, Delay or 0)
  table.insert(self._Timers, Timer)
  return Timer
end

function s_UT_TT_TransitionTestSystem:OnCoreTick(DeltaTime)
  local Timers = self._Timers
  for Index = 1, #Timers do
    if self._Timers ~= Timers then
      return
    end
    local Timer = Timers[Index]
    if nil ~= Timer and Timer:IsStart() then
      Timer:TickEvent(DeltaTime)
    end
  end
  if self._Timers == Timers then
    for Index = #Timers, 1, -1 do
      if not Timers[Index]:IsStart() then
        table.remove(Timers, Index)
      end
    end
  end
  local Runner = self._AutoRun
  if nil ~= Runner and Runner.Active then
    Runner.Countdown = Runner.Countdown - DeltaTime
    if Runner.Countdown <= 0 then
      self:_AutoFinalizeCurrentCase()
      self:_AutoStartNextCase()
    end
  end
end

function s_UT_TT_TransitionTestSystem:_Track(TransitionID)
  if nil ~= TransitionID then
    self._TrackedTransitionIDs[TransitionID] = true
  end
end

function s_UT_TT_TransitionTestSystem:_Untrack(TransitionID)
  if nil ~= TransitionID then
    self._TrackedTransitionIDs[TransitionID] = nil
  end
end

function s_UT_TT_TransitionTestSystem:_TrackedCount()
  local Count = 0
  for _ in pairs(self._TrackedTransitionIDs) do
    Count = Count + 1
  end
  return Count
end

function s_UT_TT_TransitionTestSystem:_StartSlot(Key, Style, Duration, Tag, Args, OnIn, OnOut, DelegateOptions)
  local TransitionID = _SP.UIManager:StartTransition(Style, Duration, Tag, Args or {})
  self:_Assert(nil ~= TransitionID, "%s started", Tag)
  if nil == TransitionID then
    return nil
  end
  local Slot = {
    Key = Key,
    TransitionID = TransitionID,
    Tag = Tag,
    Args = Args or {},
    Events = {},
    bEndRequested = false,
    OnIn = OnIn,
    OnOut = OnOut
  }
  self._Slots[Key] = Slot
  self:_Track(TransitionID)
  DelegateOptions = DelegateOptions or {}
  local InCallback, OutCallback
  if false ~= DelegateOptions.BindIn then
    InCallback = self["On" .. Key .. "In"]
  end
  if false ~= DelegateOptions.BindOut then
    OutCallback = self["On" .. Key .. "Out"]
  end
  if nil ~= InCallback or nil ~= OutCallback then
    _SP.UIManager:SetTransitionDelegate(TransitionID, self, InCallback, OutCallback)
  end
  return Slot
end

function s_UT_TT_TransitionTestSystem:_EndSlot(Key, Duration, Tag)
  local Slot = self._Slots[Key]
  if nil == Slot or Slot.bEndRequested then
    return false
  end
  Slot.bEndRequested = true
  _SP.UIManager:EndTransition(Slot.TransitionID, Duration, Tag or Slot.Tag .. ":Out", Slot.Args)
  return true
end

function s_UT_TT_TransitionTestSystem:_HandleSlotIn(Key)
  local Slot = self._Slots[Key]
  if nil == Slot then
    return
  end
  table.insert(Slot.Events, "In")
  if nil ~= Slot.OnIn then
    Slot.OnIn(self, Slot)
  end
end

function s_UT_TT_TransitionTestSystem:_HandleSlotOut(Key)
  local Slot = self._Slots[Key]
  if nil == Slot then
    return
  end
  table.insert(Slot.Events, "Out")
  self:_Untrack(Slot.TransitionID)
  if nil ~= Slot.OnOut then
    Slot.OnOut(self, Slot)
  end
end

function s_UT_TT_TransitionTestSystem:OnPrimaryIn()
  self:_HandleSlotIn("Primary")
end

function s_UT_TT_TransitionTestSystem:OnPrimaryOut()
  self:_HandleSlotOut("Primary")
end

function s_UT_TT_TransitionTestSystem:OnSecondaryIn()
  self:_HandleSlotIn("Secondary")
end

function s_UT_TT_TransitionTestSystem:OnSecondaryOut()
  self:_HandleSlotOut("Secondary")
end

function s_UT_TT_TransitionTestSystem:OnTertiaryIn()
  self:_HandleSlotIn("Tertiary")
end

function s_UT_TT_TransitionTestSystem:OnTertiaryOut()
  self:_HandleSlotOut("Tertiary")
end

function s_UT_TT_TransitionTestSystem:_AssertSlotOrder(Key)
  local Slot = self._Slots[Key]
  self:_Assert(nil ~= Slot and 2 == #Slot.Events and Slot.Events[1] == "In" and Slot.Events[2] == "Out", "%s callback order is In then Out (got %s)", Key, nil ~= Slot and table.concat(Slot.Events, ",") or "nil")
end

function s_UT_TT_TransitionTestSystem:_AssertOpacity(Expected, Tolerance, Label)
  local Cpp = self:_GetCppUIManager()
  local BB = nil ~= Cpp and Cpp.BlackBoardController or nil
  local Opacity = nil ~= BB and BB.CurrentOpacity or nil
  Tolerance = Tolerance or 0.03
  self:_Assert(nil ~= Opacity and Tolerance >= math.abs(Opacity - Expected), "%s opacity %.2f (got %s)", Label or "BlackBoard", Expected, tostring(Opacity))
end

function s_UT_TT_TransitionTestSystem:_AssertIdle()
  local Cpp = self:_GetCppUIManager()
  if nil == Cpp then
    self:_Assert(false, "C++ UIManager exists")
    return
  end
  local BB = Cpp.BlackBoardController
  if nil ~= BB then
    self:_Assert(0 == BB:GetActiveHandleCount(), "BlackBoard active handles == 0")
    self:_Assert(0 == BB:GetPendingInCallbackCount() and 0 == BB:GetPendingOutCallbackCount(), "BlackBoard callback timers are empty")
    self:_Assert(not BB:IsBlackBoardWidgetVisible(), "BlackBoard root is hidden")
  end
  local TW = Cpp.TransitionWidgetController
  if nil ~= TW then
    self:_Assert(0 == TW:GetActiveHandleCount(), "Bird active handles == 0")
    self:_Assert(0 == TW:GetPendingInCallbackCount() and 0 == TW:GetPendingOutCallbackCount(), "Bird callback timers are empty")
    self:_Assert(not TW:IsTransitionWidgetVisible(), "Bird root is hidden")
  end
  local WB = Cpp.WhiteBoardController
  if nil ~= WB then
    self:_Assert(0 == WB:GetActiveHandleCount(), "WhiteBoard active handles == 0")
    self:_Assert(0 == WB:GetPendingInCallbackCount() and 0 == WB:GetPendingOutCallbackCount(), "WhiteBoard callback timers are empty")
    self:_Assert(not WB:IsWhiteBoardWidgetVisible(), "WhiteBoard root is hidden")
  end
  local Controller = self:_GetTransitionController()
  if nil ~= Controller then
    self:_Assert(0 == Controller:GetActiveTransitionCount(), "Lua active handle records == 0")
    self:_Assert(0 == Controller:GetPendingTransitionRecordCount(), "Lua pending records == 0")
  end
  if nil ~= Cpp.DynamicTransitionWidgetController then
    self:_Assert(not Cpp.DynamicTransitionWidgetController:IsAnyTransitionWidgetVisible(), "dynamic roots are hidden")
  end
  self:_Assert(0 == self:_TrackedCount(), "test tracked transitions == 0")
end

function s_UT_TT_TransitionTestSystem:_GetFallbackHideCount()
  local Cpp = self:_GetCppUIManager()
  if nil == Cpp then
    return 0
  end
  local Count = 0
  if nil ~= Cpp.BlackBoardController then
    Count = Count + Cpp.BlackBoardController:GetFallbackHideCount()
  end
  if nil ~= Cpp.TransitionWidgetController then
    Count = Count + Cpp.TransitionWidgetController:GetFallbackHideCount()
  end
  if nil ~= Cpp.WhiteBoardController then
    Count = Count + Cpp.WhiteBoardController:GetFallbackHideCount()
  end
  return Count
end

function s_UT_TT_TransitionTestSystem:_ValidateRuntimeVersion()
  local Controller = self:_GetTransitionController()
  local Cpp = self:_GetCppUIManager()
  local BB = nil ~= Cpp and Cpp.BlackBoardController or nil
  local TW = nil ~= Cpp and Cpp.TransitionWidgetController or nil
  local Missing = {}
  
  local function RequireMethod(Object, MethodName, OwnerName)
    if nil == Object or nil == Object[MethodName] then
      table.insert(Missing, OwnerName .. "." .. MethodName)
    end
  end
  
  RequireMethod(Controller, "GetPendingTransitionRecordCount", "LuaController")
  RequireMethod(Controller, "HasActiveTransition", "LuaController")
  RequireMethod(nil ~= Cpp and Cpp.DynamicTransitionWidgetController or nil, "PreloadTransition", "DynamicTransitionWidgetController")
  for _, MethodName in ipairs({
    "GetActiveHandleCount",
    "GetPendingInCallbackCount",
    "GetPendingOutCallbackCount",
    "GetVisualState"
  }) do
    RequireMethod(BB, MethodName, "BlackBoardController")
    RequireMethod(TW, MethodName, "TransitionWidgetController")
  end
  if #Missing > 0 then
    self:_Log("[FATAL] Suite=%s runtime API mismatch: %s", TEST_SUITE_VERSION, table.concat(Missing, ", "))
    self:_Log("[FATAL] Regenerate ScriptConversion from Script before running TransitionTest")
    return false
  end
  return true
end

function s_UT_TT_TransitionTestSystem:_HardCleanup()
  local IDs = {}
  for TransitionID in pairs(self._TrackedTransitionIDs) do
    table.insert(IDs, TransitionID)
  end
  for _, TransitionID in ipairs(IDs) do
    if _SP.UIManager:HasTransition(TransitionID) then
      _SP.UIManager:EndTransition(TransitionID, 0, "TransitionTest:Cleanup")
    end
  end
  local Cpp = self:_GetCppUIManager()
  if nil ~= Cpp then
    if nil ~= Cpp.BlackBoardController then
      Cpp.BlackBoardController:ForceEndCurrentAnimation()
    end
    if nil ~= Cpp.TransitionWidgetController then
      Cpp.TransitionWidgetController:ForceEndCurrentTransition()
    end
    if nil ~= Cpp.WhiteBoardController then
      Cpp.WhiteBoardController:ForceEndCurrentAnimation()
    end
    if nil ~= Cpp.DynamicTransitionWidgetController then
      Cpp.DynamicTransitionWidgetController:ResetScope()
      Cpp.DynamicTransitionWidgetController:SetScopeActive(true)
    end
  end
  local Controller = self:_GetTransitionController()
  if nil ~= Controller then
    local PendingIDs = {}
    for TransitionID in pairs(Controller.ActiveTransitions or {}) do
      table.insert(PendingIDs, TransitionID)
    end
    for _, TransitionID in ipairs(PendingIDs) do
      Controller:RemoveTransitionRecord(TransitionID, "TransitionTest:HardCleanup")
    end
  end
  self._TrackedTransitionIDs = {}
  self._Slots = {}
  self._CaseState = {}
  self._Timers = {}
end

function s_UT_TT_TransitionTestSystem:CleanupAll()
  self:_HardCleanup()
  if self._AutoRun ~= nil then
    self._AutoRun.Active = false
  end
  self.CurrentCase = nil
end

function s_UT_TT_TransitionTestSystem:GetTestCaseList()
  local Result = {
    {
      CaseId = AUTO_RUN_CASE_ID,
      DisplayName = "Run all transition tests"
    }
  }
  for _, Case in ipairs(TEST_CASE_LIST) do
    table.insert(Result, {
      CaseId = Case.CaseId,
      DisplayName = Case.DisplayName
    })
  end
  return Result
end

function s_UT_TT_TransitionTestSystem:RunAllAuto(FocusWidget)
  if self._AutoRun ~= nil and self._AutoRun.Active then
    return
  end
  self:_Log("==== AUTO START: Suite=%s cases=%d ====", TEST_SUITE_VERSION, #TEST_CASE_LIST)
  if not self:_ValidateRuntimeVersion() then
    return
  end
  self._Results = {}
  self._AutoRun = {
    Active = true,
    Index = 0,
    FocusWidget = FocusWidget,
    Countdown = 0
  }
  self:_AutoStartNextCase()
end

function s_UT_TT_TransitionTestSystem:_AutoStartNextCase()
  local Runner = self._AutoRun
  Runner.Index = Runner.Index + 1
  local Case = TEST_CASE_LIST[Runner.Index]
  if nil == Case then
    Runner.Active = false
    self:_HardCleanup()
    self:_PrintReport()
    return
  end
  self:_HardCleanup()
  self.CurrentCase = Case.CaseId
  self:_Result(Case.CaseId).Status = "Running"
  self:_Log("---- [%d/%d] %s ----", Runner.Index, #TEST_CASE_LIST, Case.CaseId)
  Runner.FallbackBaseline = self:_GetFallbackHideCount()
  self:_DispatchCase(Case.CaseId, Runner.FocusWidget)
  Runner.Countdown = Case.Duration + AUTO_MARGIN_SEC
end

function s_UT_TT_TransitionTestSystem:_AutoFinalizeCurrentCase()
  local Case = TEST_CASE_LIST[self._AutoRun.Index]
  self:_AssertIdle()
  local FallbackDelta = self:_GetFallbackHideCount() - (self._AutoRun.FallbackBaseline or 0)
  self:_Assert(FallbackDelta == (Case.ExpectedFallbackDelta or 0), "fallback hide count delta == %d (got %d)", Case.ExpectedFallbackDelta or 0, FallbackDelta)
  local Result = self:_Result(Case.CaseId)
  if Result.Status ~= "Fail" then
    Result.Status = "Pass"
  end
  self:_Log("---- DONE %s: %s (%d failures) ----", Case.CaseId, Result.Status, Result.FailCount)
end

function s_UT_TT_TransitionTestSystem:_PrintReport()
  local Passed = 0
  local Failed = 0
  for _, Case in ipairs(TEST_CASE_LIST) do
    local Result = self._Results[Case.CaseId]
    if nil ~= Result and Result.Status == "Pass" then
      Passed = Passed + 1
      self:_Log("[PASS] %s (%s)", Case.CaseId, Case.DisplayName)
    else
      Failed = Failed + 1
      self:_Log("[FAIL] %s (%s)", Case.CaseId, Case.DisplayName)
      if nil ~= Result then
        for _, AssertResult in ipairs(Result.Asserts) do
          if AssertResult.ok ~= true then
            self:_Log("       - %s", AssertResult.msg)
          end
        end
      end
    end
  end
  self:_Log("==== AUTO REPORT: Suite=%s total=%d passed=%d failed=%d ====", TEST_SUITE_VERSION, #TEST_CASE_LIST, Passed, Failed)
end

function s_UT_TT_TransitionTestSystem:RunTestCase(CaseId, FocusWidget)
  if CaseId == AUTO_RUN_CASE_ID then
    self:RunAllAuto(FocusWidget)
    return
  end
  if self._AutoRun ~= nil then
    self._AutoRun.Active = false
  end
  self:_HardCleanup()
  self.CurrentCase = CaseId
  self._Results[CaseId] = nil
  self:_DispatchCase(CaseId, FocusWidget)
end

function s_UT_TT_TransitionTestSystem:_DispatchCase(CaseId, FocusWidget)
  local Method = self["_Run_" .. tostring(CaseId)]
  if nil == Method then
    self:_Assert(false, "unknown case %s", tostring(CaseId))
    return
  end
  Method(self, FocusWidget)
end

function s_UT_TT_TransitionTestSystem:_Run_Regression_MultiHandleHold()
  local A = self:_StartSlot("Primary", EStyle.BlackBoard, 0.2, "Regression:Assembly", {})
  self:_After(0.25, function(Test)
    Test:_Assert(A.Events[1] == "In", "old handle InEnd arrives first")
    Test:_AssertOpacity(1, 0.03, "old handle holding")
    Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.4, "Regression:System", {})
  end)
  self:_After(0.72, function(Test)
    local B = Test._Slots.Secondary
    Test:_Assert(nil ~= B and B.Events[1] == "In", "new handle has independent InEnd")
    Test:_EndSlot("Secondary", 0.2, "Regression:SystemEnd")
  end)
  self:_After(0.98, function(Test)
    local Cpp = Test:_GetCppUIManager()
    Test:_AssertOpacity(1, 0.03, "old handle still covers after new handle End")
    Test:_Assert(1 == Cpp.BlackBoardController:GetActiveHandleCount(), "only the old assembly handle remains")
    Test:_Assert(_SP.UIManager:HasTransition(A.TransitionID), "old handle remains active")
  end)
  self:_After(1.05, function(Test)
    Test:_EndSlot("Primary", 0.3, "Regression:AssemblyEnd")
  end)
  self:_After(1.42, function(Test)
    Test:_AssertOpacity(0, 0.04, "black clears only after old handle End")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_MultiIn_FastestVisual()
  local A = self:_StartSlot("Primary", EStyle.BlackBoard, 2.0, "MultiIn:A", {})
  self:_After(0.1, function(Test)
    Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.4, "MultiIn:B", {})
  end)
  self:_After(0.25, function(Test)
    local Cpp = Test:_GetCppUIManager()
    local Opacity = Cpp.BlackBoardController.CurrentOpacity
    Test:_Assert(Opacity > 0.05 and Opacity < 0.9, "visual is still fading at 0.25s (%.3f)", Opacity)
  end)
  self:_After(0.58, function(Test)
    local Cpp = Test:_GetCppUIManager()
    Test:_AssertOpacity(1, 0.04, "fastest In controls visual completion")
    Test:_Assert(1 == #Test._Slots.Secondary.Events, "short In callback has fired")
    Test:_Assert(0 == #A.Events, "long In callback remains independent")
    Test:_Assert(1 == Cpp.BlackBoardController:GetPendingInCallbackCount(), "one long In callback timer remains")
    Test:_EndSlot("Primary", 0, "MultiIn:AOut")
    Test:_EndSlot("Secondary", 0, "MultiIn:BOut")
  end)
  self:_After(2.1, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_MultiOut_MaxRemaining()
  self:_StartSlot("Primary", EStyle.BlackBoard, 0, "MultiOut:A", {})
  self:_StartSlot("Secondary", EStyle.BlackBoard, 0, "MultiOut:B", {})
  self:_After(0.08, function(Test)
    Test:_EndSlot("Primary", 1.2, "MultiOut:AOut")
  end)
  self:_After(0.5, function(Test)
    Test:_EndSlot("Secondary", 0.4, "MultiOut:BOut")
  end)
  self:_After(0.98, function(Test)
    local Cpp = Test:_GetCppUIManager()
    Test:_Assert(Cpp.BlackBoardController:IsFadeOutActive(), "visual still fades using A's larger remaining time")
    Test:_Assert(Cpp.BlackBoardController.CurrentOpacity > 0.2, "visual has not used only the newest 0.4s request")
  end)
  self:_After(1.38, function(Test)
    Test:_AssertOpacity(0, 0.04, "max remaining FadeOut completes")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_EarlyEnd_CallbackOrder()
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 1.0, "EarlyEnd", {})
  self:_EndSlot("Primary", 0.2, "EarlyEnd:Out")
  self:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "HasTransition is false immediately after End")
  self:_Assert(_SP.UIManager:IsTransitioning(), "IsTransitioning stays true while fade-out callbacks are pending")
  self:_Assert(0 == #Slot.Events, "callbacks are not synchronous")
  self:_After(0.3, function(Test)
    Test:_AssertOpacity(0, 0.04, "visual can hide before callback timers complete")
    Test:_Assert(0 == #Slot.Events, "due Out waits for the same ID InEnd")
    local BB = Test:_GetCppUIManager().BlackBoardController
    Test._CaseState.FallbackBaseline = BB:GetFallbackHideCount()
    BB.BlackBoardWidget:SetRenderOpacity(1)
    BB.BlackBoardWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end)
  self:_After(0.45, function(Test)
    local BB = Test:_GetCppUIManager().BlackBoardController
    Test:_Assert(BB:GetFallbackHideCount() == Test._CaseState.FallbackBaseline + 1, "pending callbacks do not keep a handle-less BlackBoard visible")
    Test:_Assert(not BB:IsBlackBoardWidgetVisible(), "fallback hides BlackBoard while Out still waits for In")
  end)
  self:_After(1.08, function(Test)
    Test:_AssertSlotOrder("Primary")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_ZeroDuration_NextTick()
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 0, "ZeroDuration", {})
  self:_EndSlot("Primary", 0, "ZeroDuration:Out")
  self:_Assert(0 == #Slot.Events, "zero-duration callbacks wait for Tick")
  self:_After(0.05, function(Test)
    Test:_AssertSlotOrder("Primary")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_AcquireDuringOut_Reverses()
  self:_StartSlot("Primary", EStyle.BlackBoard, 0, "Reverse:A", {})
  self:_After(0.08, function(Test)
    Test:_EndSlot("Primary", 1.0, "Reverse:AOut")
  end)
  self:_After(0.32, function(Test)
    local BB = Test:_GetCppUIManager().BlackBoardController
    Test._CaseState.OpacityBeforeReverse = BB.CurrentOpacity
    Test:_Assert(BB:IsFadeOutActive(), "FadeOut active before reverse")
    Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.4, "Reverse:B", {})
    Test:_Assert(BB:IsFadeInActive(), "new handle reverses target to FadeIn")
  end)
  self:_After(0.48, function(Test)
    local Opacity = Test:_GetCppUIManager().BlackBoardController.CurrentOpacity
    Test:_Assert(Opacity > Test._CaseState.OpacityBeforeReverse, "opacity rises after reverse")
  end)
  self:_After(0.78, function(Test)
    Test:_AssertOpacity(1, 0.04, "reversed FadeIn reaches black")
    Test:_EndSlot("Secondary", 0.2, "Reverse:BOut")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Focus_HandlePriority(FocusWidget)
  local BB = self:_GetCppUIManager().BlackBoardController
  local SecondFocus = BB.FocusWidgets.BottomImage
  self:_Assert(nil ~= FocusWidget and nil ~= SecondFocus, "two Focus targets are available")
  if nil == FocusWidget or nil == SecondFocus then
    return
  end
  self:_StartSlot("Primary", EStyle.BlackBoardFocus, 0, "Focus:A", {FocusWidget})
  self:_Assert(BB.TargetFocusWidget == FocusWidget, "first Focus is selected")
  self:_StartSlot("Secondary", EStyle.BlackBoardFocus, 0, "Focus:B", {SecondFocus})
  self:_Assert(BB.TargetFocusWidget == SecondFocus, "latest active Focus is selected")
  self:_StartSlot("Tertiary", EStyle.BlackBoard, 0, "Focus:Simple", {})
  self:_Assert(nil == BB.TargetFocusWidget, "Simple handle overrides Focus handles")
  self:_After(0.1, function(Test)
    Test:_EndSlot("Tertiary", 0, "Focus:SimpleOut")
    Test:_Assert(BB.TargetFocusWidget == SecondFocus, "releasing Simple falls back to latest Focus")
  end)
  self:_After(0.2, function(Test)
    Test:_EndSlot("Secondary", 0, "Focus:BOut")
    Test:_Assert(BB.TargetFocusWidget == FocusWidget, "releasing latest Focus falls back to previous Focus")
  end)
  self:_After(0.3, function(Test)
    Test:_EndSlot("Primary", 0, "Focus:AOut")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Bird_AnimationTimingAndReplay()
  local TW = self:_GetCppUIManager().TransitionWidgetController
  self:_Assert(nil ~= TW and TW:IsGeneralTransitionWidgetRegistered(), "Bird widget is registered")
  if nil == TW or not TW:IsGeneralTransitionWidgetRegistered() then
    return
  end
  local BaseIn = TW:GetCommonInAnimationPlayCount()
  local BaseLoop = TW:GetCommonLoopAnimationPlayCount()
  local BaseOut = TW:GetCommonOutAnimationPlayCount()
  local A = self:_StartSlot("Primary", EStyle.Bird, 0.05, "Bird:A", {})
  self:_Assert(TW:GetCommonInAnimationPlayCount() == BaseIn + 1, "Bird starts Common_In once")
  self:_After(0.2, function(Test)
    TW:OnFadeInFinished_General("LegacyEndEvent")
    Test:_Assert(0 == #A.Events, "legacy Animation End does not dispatch InEnd")
    Test:_StartSlot("Secondary", EStyle.Bird, 0.05, "Bird:B", {})
    Test:_Assert(TW:GetCommonInAnimationPlayCount() == BaseIn + 1, "new handle during FadingIn does not replay Common_In")
  end)
  self:_After(1.0, function(Test)
    Test:_Assert(0 == #A.Events, "Lua Duration does not shorten Bird Common_In timer")
  end)
  self:_After(1.42, function(Test)
    Test:_Assert(A.Events[1] == "In", "Bird InEnd follows Common_In duration")
    Test:_Assert(0 == #Test._Slots.Secondary.Events, "handle acquired later has an independent Common_In timer")
    Test:_Assert(TW:GetCommonLoopAnimationPlayCount() == BaseLoop + 1, "Holding starts Common_Loop")
    Test:_StartSlot("Tertiary", EStyle.Bird, 0.05, "Bird:C", {})
    Test:_Assert(TW:GetCommonInAnimationPlayCount() == BaseIn + 1, "new handle during Holding does not replay Common_In")
  end)
  self:_After(1.62, function(Test)
    Test:_Assert(Test._Slots.Secondary.Events[1] == "In", "second Bird In timer completes independently")
    Test:_EndSlot("Primary", 0.01, "Bird:AOut")
    Test:_EndSlot("Secondary", 0.01, "Bird:BOut")
    Test:_Assert(TW:GetCommonOutAnimationPlayCount() == BaseOut, "releasing two handles does not play Common_Out while C remains")
  end)
  self:_After(2.35, function(Test)
    Test:_Assert(A.Events[1] == "In" and A.Events[2] == "Out", "A callbacks finish while C holds visual")
    Test:_AssertSlotOrder("Secondary")
    Test:_Assert(TW:IsTransitionWidgetVisible(), "Bird stays visible while C handle remains")
    Test:_Assert(1 == TW:GetActiveHandleCount(), "only C Bird handle remains")
  end)
  self:_After(2.84, function(Test)
    Test:_Assert(Test._Slots.Tertiary.Events[1] == "In", "Holding acquire still gets its own In callback")
    Test:_EndSlot("Tertiary", 0.01, "Bird:COut")
    Test:_Assert(TW:GetCommonOutAnimationPlayCount() == BaseOut + 1, "last release starts Common_Out")
  end)
  self:_After(3.04, function(Test)
    Test:_Assert(1 == #Test._Slots.Tertiary.Events, "Bird OutEnd waits for Common_Out duration")
    Test:_StartSlot("Primary", EStyle.Bird, 0.05, "Bird:D", {})
    Test:_Assert(TW:GetCommonInAnimationPlayCount() == BaseIn + 2, "Acquire during Common_Out restarts Common_In")
  end)
  self:_After(3.5, function(Test)
    Test:_AssertSlotOrder("Tertiary")
    Test:_Assert(0 == #Test._Slots.Primary.Events, "restarted Bird In timer is still pending")
  end)
  self:_After(4.45, function(Test)
    Test:_Assert(Test._Slots.Primary.Events[1] == "In", "restarted Bird In callback follows animation time")
    Test:_Assert(TW:GetCommonLoopAnimationPlayCount() == BaseLoop + 2, "restarted Common_In returns to Common_Loop")
    Test:_EndSlot("Primary", 0.01, "Bird:DOut")
    Test:_Assert(TW:GetCommonOutAnimationPlayCount() == BaseOut + 2, "final release starts a new Common_Out")
  end)
  self:_After(4.65, function(Test)
    Test:_Assert(1 == #Test._Slots.Primary.Events, "final Bird OutEnd is not driven by Lua Duration")
    Test:_Assert(TW:IsTransitionWidgetVisible(), "Bird remains visible during Common_Out")
  end)
  self:_After(5.08, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(not TW:IsTransitionWidgetVisible(), "Bird hides after Common_Out timer")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Bird_EarlyEnd_CallbackOrder()
  local TW = self:_GetCppUIManager().TransitionWidgetController
  local Slot = self:_StartSlot("Primary", EStyle.Bird, 0.01, "BirdEarlyEnd", {})
  if nil == Slot then
    return
  end
  self:_EndSlot("Primary", 0.01, "BirdEarlyEnd:Out")
  self:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "Bird HasTransition is false immediately after End")
  self:_Assert(0 == #Slot.Events, "Bird early End callbacks are not synchronous")
  self:_After(0.7, function(Test)
    Test:_Assert(not TW:IsTransitionWidgetVisible(), "Common_Out can hide before callback timers complete")
    Test:_Assert(1 == TW:GetPendingInCallbackCount(), "Bird In callback timer remains after visual Out")
    Test:_Assert(1 == TW:GetPendingOutCallbackCount(), "due Bird Out waits for the same ID In")
    Test:_Assert(0 == #Slot.Events, "Bird callbacks remain pending at visual Out completion")
    local Controller = Test:_GetTransitionController()
    Test:_Assert(0 == Controller:GetActiveTransitionCount(), "ended Bird owns no Lua handle")
    Test:_Assert(1 == Controller:GetPendingTransitionRecordCount(), "ended Bird record waits for callbacks")
    Test:_Assert(not _SP.UIManager:IsTransitioning(), "a hidden Bird does not keep IsTransitioning after its handle ended")
  end)
  self:_After(1.45, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(0 == Test:_GetTransitionController():GetPendingTransitionRecordCount(), "Bird early End record is removed after ordered callbacks")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Callback_Reentry()
  self:_StartSlot("Primary", EStyle.BlackBoard, 0.1, "Reentry:A", {}, function(Test)
    Test:_EndSlot("Primary", 0.2, "Reentry:AOut")
    Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.1, "Reentry:B", {}, function(InnerTest)
      InnerTest:_EndSlot("Secondary", 0.1, "Reentry:BOut")
    end)
  end)
  self:_After(0.55, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_ForceFlush_Order()
  self:_StartSlot("Primary", EStyle.BlackBoard, 1.0, "ForceFlush", {})
  self:_EndSlot("Primary", 0.8, "ForceFlush:Out")
  self:_After(0.1, function(Test)
    Test:_GetCppUIManager().BlackBoardController:ForceEndCurrentAnimation()
    Test:_AssertSlotOrder("Primary")
    Test:_AssertOpacity(0, 0.01, "ForceFlush hides visual")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_ForceFlush_Unreleased_NoOut()
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 5.0, "ForceFlushUnreleased", {})
  if nil == Slot then
    return
  end
  self:_After(0.1, function(Test)
    Test:_GetCppUIManager().BlackBoardController:ForceEndCurrentAnimation()
    Test:_Assert(1 == #Slot.Events and Slot.Events[1] == "In", "ForceFlush dispatches pending In but does not invent OutEnd")
    Test:_Assert(0 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "ForceFlush clears the unreleased C++ handle")
    Test:_AssertOpacity(0, 0.01, "ForceFlush unreleased hides visual")
    local Controller = Test:_GetTransitionController()
    Test:_Assert(Controller:GetTransitionRecord(Slot.TransitionID) ~= nil, "unended Lua record is retained until its owner is torn down")
    Controller:RemoveTransitionRecord(Slot.TransitionID, "TransitionTest:ForceFlushUnreleased")
    Test:_Untrack(Slot.TransitionID)
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Delegate_InOnly()
  local Slot = self:_StartSlot("Primary", EStyle.Bird, 0.01, "DelegateInOnly", {}, function(Test)
    Test:_EndSlot("Primary", 0.01, "DelegateInOnly:Out")
  end, nil, {BindOut = false})
  if nil == Slot then
    return
  end
  self:_After(2.05, function(Test)
    Test:_Assert(1 == #Slot.Events and Slot.Events[1] == "In", "only the registered InEnd delegate is invoked")
    Test:_Assert(Test:_GetTransitionController():GetTransitionRecord(Slot.TransitionID) == nil, "record completes even without an OutEnd listener")
    Test:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "In-only transition no longer owns a handle")
    Test:_Untrack(Slot.TransitionID)
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_FallbackInvariant()
  local BB = self:_GetCppUIManager().BlackBoardController
  local TW = self:_GetCppUIManager().TransitionWidgetController
  local BBBaseline = BB:GetFallbackHideCount()
  local TWBaseline = nil ~= TW and TW:GetFallbackHideCount() or 0
  self:_StartSlot("Primary", EStyle.BlackBoard, 0, "Fallback:Normal", {})
  self:_EndSlot("Primary", 0, "Fallback:NormalOut")
  self:_After(0.1, function(Test)
    Test:_Assert(BB:GetFallbackHideCount() == BBBaseline, "normal completion does not trigger fallback Error")
    Test:_Assert(not BB:IsBlackBoardWidgetVisible(), "normal completion hides root")
    BB.BlackBoardWidget:SetRenderOpacity(1)
    BB.BlackBoardWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end)
  self:_After(0.2, function(Test)
    Test:_Assert(BB:GetFallbackHideCount() == BBBaseline + 1, "visible idle BlackBoard triggers exactly one fallback")
    Test:_Assert(not BB:IsBlackBoardWidgetVisible(), "BlackBoard fallback self-heals visibility")
    Test:_Assert(nil ~= TW and nil ~= TW.GeneralTransitionWidget, "Bird root is available for fallback test")
    if nil ~= TW and nil ~= TW.GeneralTransitionWidget then
      TW.GeneralTransitionWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end)
  self:_After(0.35, function(Test)
    Test:_Assert(BB:GetFallbackHideCount() == BBBaseline + 1, "BlackBoard fallback Error is not repeated after self-heal")
    Test:_Assert(nil ~= TW and TW:GetFallbackHideCount() == TWBaseline + 1, "visible idle Bird triggers exactly one fallback")
    Test:_Assert(nil ~= TW and not TW:IsTransitionWidgetVisible(), "Bird fallback self-heals visibility")
  end)
  self:_After(0.5, function(Test)
    Test:_Assert(nil ~= TW and TW:GetFallbackHideCount() == TWBaseline + 1, "Bird fallback Error is not repeated after self-heal")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_CrossType_Concurrent()
  local BB = self:_StartSlot("Primary", EStyle.BlackBoard, 0, "CrossType:BlackBoard", {})
  local Bird = self:_StartSlot("Secondary", EStyle.Bird, 0.1, "CrossType:Bird", {})
  if nil == Bird then
    self:_EndSlot("Primary", 0, "CrossType:BlackBoardOut")
    return
  end
  self:_After(1.42, function(Test)
    Test:_Assert(Bird.Events[1] == "In", "Bird In completes while BlackBoard handle is held")
    Test:_EndSlot("Secondary", 0.1, "CrossType:BirdOut")
  end)
  self:_After(2.1, function(Test)
    local TW = Test:_GetCppUIManager().TransitionWidgetController
    Test:_Assert(not TW:IsTransitionWidgetVisible(), "Bird can finish independently")
    Test:_AssertOpacity(1, 0.03, "BlackBoard handle still covers after Bird finishes")
    Test:_Assert(_SP.UIManager:HasTransition(BB.TransitionID), "BlackBoard handle remains active")
    Test:_EndSlot("Primary", 0.2, "CrossType:BlackBoardOut")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Scenario_ThreePhase()
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 0.3, "Scenario:FadeIn", {}, nil, nil, {BindIn = false})
  if nil == Slot then
    return
  end
  self:_After(0.38, function(Test)
    Test:_AssertOpacity(1, 0.04, "Scenario enters full black")
    Test:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "Scenario handle remains active")
  end)
  self:_After(0.68, function(Test)
    Test:_AssertOpacity(1, 0.03, "Scenario loop phase stays black")
    Test:_EndSlot("Primary", 0.3, "Scenario:FadeOut")
  end)
  self:_After(1.05, function(Test)
    Test:_AssertOpacity(0, 0.04, "Scenario FadeOut completes")
    Test:_Assert(1 == #Slot.Events and Slot.Events[1] == "Out", "Scenario receives only the registered OutEnd delegate")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_HorseRace_ResetInBlack()
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 0.3, "HorseRace:Restart", {}, nil, nil, {BindIn = false})
  if nil == Slot then
    return
  end
  self:_After(0.38, function(Test)
    Test:_AssertOpacity(1, 0.04, "HorseRace reset starts after full black")
  end)
  self:_After(0.75, function(Test)
    Test:_AssertOpacity(1, 0.03, "HorseRace stays black while streaming is pending")
    Test:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "HorseRace handle is held during streaming")
    Test:_EndSlot("Primary", 0.35, "HorseRace:StreamingReady")
  end)
  self:_After(1.18, function(Test)
    Test:_AssertOpacity(0, 0.04, "HorseRace clears after streaming readiness")
    Test:_Assert(1 == #Slot.Events and Slot.Events[1] == "Out", "HorseRace OutEnd fires once")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_GachaUI_GuardedInOut()
  self._CaseState.GachaInRequested = false
  self._CaseState.GachaOutRequested = false
  
  local function TryStart(Test)
    if Test._CaseState.GachaInRequested then
      return false
    end
    Test._CaseState.GachaInRequested = true
    return Test:_StartSlot("Primary", EStyle.BlackBoard, 0.1, "Gacha:FadeIn", {}) ~= nil
  end
  
  self:_Assert(TryStart(self), "first guarded Gacha FadeIn starts")
  self:_Assert(not TryStart(self), "duplicate guarded Gacha FadeIn is ignored")
  self:_Assert(1 == self:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "Gacha guard creates exactly one handle")
  self:_After(0.3, function(Test)
    local function TryEnd()
      if Test._CaseState.GachaOutRequested then
        return false
      end
      Test._CaseState.GachaOutRequested = true
      return Test:_EndSlot("Primary", 0.35, "Gacha:FadeOut")
    end
    
    Test:_Assert(TryEnd(), "first guarded Gacha FadeOut releases the handle")
    Test:_Assert(not TryEnd(), "duplicate guarded Gacha FadeOut is ignored")
    Test:_Assert(0 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "Gacha guard releases exactly one handle")
  end)
  self:_After(0.72, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertOpacity(0, 0.04, "Gacha FadeOut completes")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_CoffeeMake_ChainSteps()
  self:_StartSlot("Primary", EStyle.BlackBoard, 0.1, "Coffee:Step1", {})
  self:_After(0.15, function(Test)
    Test:_EndSlot("Primary", 0.2, "Coffee:Step1Out")
    Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.1, "Coffee:Step2", {})
    Test:_AssertOpacity(1, 0.03, "Coffee step2 reverses Out without a visible gap")
    Test:_Assert(1 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "Coffee step2 owns the only active handle")
  end)
  self:_After(0.4, function(Test)
    Test:_EndSlot("Secondary", 0.2, "Coffee:Step2Out")
    Test:_StartSlot("Tertiary", EStyle.BlackBoard, 0.1, "Coffee:Step3", {})
    Test:_AssertOpacity(1, 0.03, "Coffee step3 reverses Out without a visible gap")
  end)
  self:_After(0.65, function(Test)
    Test:_EndSlot("Tertiary", 0.2, "Coffee:Step3Out")
  end)
  self:_After(0.92, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertSlotOrder("Tertiary")
    Test:_AssertOpacity(0, 0.04, "Coffee final step clears the blackboard")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Bird_InEnd_DeferredEnd()
  local Slot
  Slot = self:_StartSlot("Primary", EStyle.Bird, 0.01, "BirdDeferred:In", {}, function(Test)
    local TW = Test:_GetCppUIManager().TransitionWidgetController
    Test:_Assert(TW:IsTransitionWidgetVisible(), "Bird is visible when InEnd starts async work")
    Test:_After(0.35, function(InnerTest)
      InnerTest:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "Bird handle remains active throughout async work")
      InnerTest:_EndSlot("Primary", 0.01, "BirdDeferred:AsyncDone")
    end)
  end)
  if nil == Slot then
    return
  end
  self:_After(1.5, function(Test)
    Test:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "Bird remains held after InEnd and before async completion")
    Test:_Assert(Test:_GetCppUIManager().TransitionWidgetController:IsTransitionWidgetVisible(), "Bird visual remains visible during deferred End")
  end)
  self:_After(2.35, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(not Test:_GetCppUIManager().TransitionWidgetController:IsTransitionWidgetVisible(), "Bird hides after async completion and Common_Out")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Bird_DualGate_Load()
  self._CaseState.BirdAnimReady = false
  self._CaseState.BirdLoadReady = false
  local Slot
  
  local function TryEnd(Test)
    if Test._CaseState.BirdAnimReady and Test._CaseState.BirdLoadReady then
      Test:_EndSlot("Primary", 0.01, "BirdDualGate:Ready")
    end
  end
  
  Slot = self:_StartSlot("Primary", EStyle.Bird, 0.01, "BirdDualGate:In", {}, function(Test)
    Test._CaseState.BirdAnimReady = true
    TryEnd(Test)
  end, function(Test)
    Test._CaseState.BirdAnimReady = false
    Test._CaseState.BirdLoadReady = false
  end)
  if nil == Slot then
    return
  end
  self:_After(0.7, function(Test)
    Test._CaseState.BirdLoadReady = true
    Test:_Assert(not Test._CaseState.BirdAnimReady, "load gate can finish before Bird InEnd")
    Test:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "one ready gate does not release Bird")
    TryEnd(Test)
  end)
  self:_After(1.45, function(Test)
    Test:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "both ready gates release the Bird handle")
    Test:_Assert(1 == #Slot.Events and Slot.Events[1] == "In", "Bird OutEnd remains pending during Common_Out")
  end)
  self:_After(2.05, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(not Test._CaseState.BirdAnimReady and not Test._CaseState.BirdLoadReady, "Bird OutEnd resets both gate flags")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Focus_PrepareThenFadeOut(FocusWidget)
  self:_Assert(nil ~= FocusWidget, "Focus business target is available")
  if nil == FocusWidget then
    return
  end
  self:_StartSlot("Primary", EStyle.BlackBoardFocus, 0, "FocusPrepare:Hold", {FocusWidget})
  self:_After(0.3, function(Test)
    Test:_StartSlot("Secondary", EStyle.BlackBoardFocus, 0, "FocusPrepare:Transient", {FocusWidget})
    Test:_EndSlot("Secondary", 0.35, "FocusPrepare:TransientOut")
    Test:_Assert(1 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "prepare handle remains after transient Focus release")
  end)
  self:_After(0.72, function(Test)
    Test:_AssertOpacity(1, 0.03, "prepare handle keeps Focus visual after transient OutEnd")
    Test:_Assert(_SP.UIManager:HasTransition(Test._Slots.Primary.TransitionID), "prepare Focus handle is still active")
    Test:_AssertSlotOrder("Secondary")
    Test:_EndSlot("Primary", 0.3, "FocusPrepare:Close")
  end)
  self:_After(1.08, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertOpacity(0, 0.04, "Focus visual hides after prepare handle release")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_GSD_ChainHandoff()
  local First = self:_StartSlot("Primary", EStyle.BlackBoard, 0.3, "GSD:Batch1", {})
  if nil == First then
    return
  end
  self:_After(0.38, function(Test)
    Test:_AssertOpacity(1, 0.03, "GSD batch1 reaches full black")
    local Second = Test:_StartSlot("Secondary", EStyle.BlackBoard, 0.3, "GSD:Batch2", {})
    Test:_Assert(nil ~= Second, "GSD acquires batch2 before releasing batch1")
    Test:_Assert(2 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "GSD overlap has two handles before release")
    Test:_EndSlot("Primary", 0, "GSD:AddFadeInReplace")
    Test:_Assert(1 == Test:_GetCppUIManager().BlackBoardController:GetActiveHandleCount(), "GSD handoff never reaches zero handles")
    Test:_AssertOpacity(1, 0.01, "GSD handoff remains continuously black")
  end)
  self:_After(0.75, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(Test._Slots.Secondary.Events[1] == "In", "GSD batch2 InEnd remains independent")
    Test:_AssertOpacity(1, 0.02, "GSD remains black after old OutEnd")
    Test:_EndSlot("Secondary", 0.3, "GSD:DeActiveFinish")
  end)
  self:_After(1.12, function(Test)
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertOpacity(0, 0.04, "GSD final batch FadeOut completes")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_HouseCamera_StreamingDual()
  self._CaseState.HouseCameraReady = false
  self._CaseState.HouseStreamingReady = false
  local Slot = self:_StartSlot("Primary", EStyle.BlackBoard, 0, "HouseCamera:Enter", {})
  if nil == Slot then
    return
  end
  
  local function TryEnd(Test)
    if Test._CaseState.HouseCameraReady and Test._CaseState.HouseStreamingReady then
      Test:_EndSlot("Primary", 0, "HouseCamera:BothReady")
    end
  end
  
  self:_After(0.25, function(Test)
    Test._CaseState.HouseCameraReady = true
    TryEnd(Test)
    Test:_Assert(_SP.UIManager:HasTransition(Slot.TransitionID), "camera readiness alone does not release HouseCamera handle")
    Test:_AssertOpacity(1, 0.01, "HouseCamera remains black after first gate")
  end)
  self:_After(0.5, function(Test)
    Test._CaseState.HouseStreamingReady = true
    TryEnd(Test)
    Test:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "both HouseCamera gates release the handle")
  end)
  self:_After(0.62, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertOpacity(0, 0.01, "instant HouseCamera Out hides on the next Tick")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_TripleType_Concurrent(FocusWidget)
  self:_Assert(nil ~= FocusWidget, "TripleType Focus target is available")
  if nil == FocusWidget then
    return
  end
  local BB = self:_GetCppUIManager().BlackBoardController
  local TW = self:_GetCppUIManager().TransitionWidgetController
  self:_StartSlot("Primary", EStyle.BlackBoard, 0.4, "TripleType:BlackBoard", {})
  self:_StartSlot("Secondary", EStyle.BlackBoardFocus, 0.4, "TripleType:Focus", {FocusWidget})
  self:_StartSlot("Tertiary", EStyle.Bird, 0.01, "TripleType:Bird", {})
  self:_Assert(nil == BB.TargetFocusWidget, "Simple BlackBoard overrides concurrent Focus")
  self:_After(0.48, function(Test)
    Test:_Assert(Test._Slots.Primary.Events[1] == "In" and "In" == Test._Slots.Secondary.Events[1], "BlackBoard and Focus callbacks use their own durations")
    Test:_AssertOpacity(1, 0.04, "shared BlackBoard visual reaches full black")
    Test:_Assert(TW:IsTransitionWidgetVisible(), "Bird runs independently of BlackBoard styles")
  end)
  self:_After(1.45, function(Test)
    Test:_Assert(Test._Slots.Tertiary.Events[1] == "In", "Bird InEnd follows Common_In duration")
    Test:_EndSlot("Primary", 0.3, "TripleType:BlackBoardOut")
    Test:_EndSlot("Secondary", 0.3, "TripleType:FocusOut")
    Test:_EndSlot("Tertiary", 0.01, "TripleType:BirdOut")
  end)
  self:_After(1.85, function(Test)
    Test:_Assert(not BB:IsBlackBoardWidgetVisible(), "BlackBoard styles can finish before Bird")
    Test:_Assert(TW:IsTransitionWidgetVisible(), "Bird remains visible for its longer Common_Out")
  end)
  self:_After(2.12, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertSlotOrder("Tertiary")
    Test:_Assert(not TW:IsTransitionWidgetVisible(), "Bird hides after Common_Out")
  end)
end

function s_UT_TT_TransitionTestSystem:_RequireWhiteBoard()
  local Cpp = self:_GetCppUIManager()
  local WB = nil ~= Cpp and Cpp.WhiteBoardController or nil
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, WHITEBOARD_STYLE_ROW_ID)
  local Ready = nil ~= WB and nil ~= WB.StartFadeInWhiteBoard and nil ~= WB.WhiteBoardWidget and nil ~= Config and Config.StyleID == EStyle.WhiteBoard
  self:_Assert(Ready, "WhiteBoard C++ controller, UMG child and exported row ID=4 are ready")
  return Ready and WB or nil
end

function s_UT_TT_TransitionTestSystem:_AssertWhiteOpacity(Expected)
  local WB = self:_GetCppUIManager().WhiteBoardController
  self:_Assert(math.abs(WB.CurrentOpacity - Expected) <= 0.04, "WhiteBoard opacity expected %.2f, got %.3f", Expected, WB.CurrentOpacity)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_Basic()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  local Slot = self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 0.2, "WhiteBoard:Basic", {})
  if nil == Slot then
    return
  end
  local Record = self:_GetTransitionController():GetTransitionRecord(Slot.TransitionID)
  self:_Assert(Record.VisualStyle == "WhiteBoard" and not Record.bPlayBlackScreenAudio, "actual WhiteBoard route is silent")
  self:_Assert(Record.bInputLocked, "WhiteBoard owns an input lock")
  self:_After(0.3, function(Test)
    Test:_AssertWhiteOpacity(1)
    Test:_Assert(1 == WB:GetActiveHandleCount() and WB:IsWhiteBoardWidgetVisible(), "WhiteBoard held")
    Test:_Assert(Slot.Events[1] == "In", "In callback received after requested duration")
    Test:_EndSlot("Primary", 0.2)
    Test:_Assert(not _SP.UIManager:EndTransition(Slot.TransitionID, 0), "duplicate End rejected")
    Test:_Assert(not _SP.UIManager:HasTransition(Slot.TransitionID), "End releases handle ownership")
    Test:_Assert(_SP.UIManager:IsTransitioning(), "fade-out remains transitioning")
  end)
  self:_After(0.65, function(Test)
    Test:_AssertWhiteOpacity(0)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(not Record.bInputLocked, "input lock released after Out")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_MultiHandle()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 1.0, "WhiteBoard:Slow", {})
  self:_After(0.1, function(Test)
    Test:_StartSlot("Secondary", WHITEBOARD_STYLE_ROW_ID, 0.2, "WhiteBoard:Fast", {})
  end)
  self:_After(0.4, function(Test)
    Test:_AssertWhiteOpacity(1)
    Test:_Assert(0 == #Test._Slots.Primary.Events and Test._Slots.Secondary.Events[1] == "In", "fast visual does not shorten slow request callback")
    Test:_EndSlot("Secondary", 0.2)
  end)
  self:_After(0.75, function(Test)
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertWhiteOpacity(1)
    Test:_Assert(1 == WB:GetActiveHandleCount(), "remaining white handle keeps the visual held")
  end)
  self:_After(1.1, function(Test)
    Test:_EndSlot("Primary", 0.2)
  end)
  self:_After(1.45, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_EarlyEnd()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  local Slot = self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 1.0, "WhiteBoard:Early", {})
  if nil == Slot then
    return
  end
  local Record = self:_GetTransitionController():GetTransitionRecord(Slot.TransitionID)
  self:_EndSlot("Primary", 0.2)
  self:_Assert(0 == #Slot.Events, "early End callbacks are not synchronous")
  self:_After(0.35, function(Test)
    Test:_Assert(not WB:IsWhiteBoardWidgetVisible(), "visual hides before long In callback")
    Test:_Assert(0 == #Slot.Events, "due Out waits for In")
    Test:_Assert(not Record.bInputLocked, "hidden visual releases input before callback tail")
    Test:_Assert(not _SP.UIManager:IsTransitioning(), "callback tail does not count as transitioning")
  end)
  self:_After(1.1, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_ZeroDuration()
  if self:_RequireWhiteBoard() == nil then
    return
  end
  local Slot = self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 0, "WhiteBoard:Zero", {})
  if nil == Slot then
    return
  end
  self:_EndSlot("Primary", 0)
  self:_Assert(0 == #Slot.Events, "zero-duration callbacks wait for Tick")
  self:_After(0.1, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_Reverse()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 0, "WhiteBoard:ReverseA", {})
  self:_After(0.08, function(Test)
    Test:_EndSlot("Primary", 1.0)
  end)
  self:_After(0.32, function(Test)
    Test._CaseState.WhiteOpacityBeforeReverse = WB.CurrentOpacity
    Test:_StartSlot("Secondary", WHITEBOARD_STYLE_ROW_ID, 0.3, "WhiteBoard:ReverseB", {})
    Test:_Assert(WB:IsFadeInActive(), "new white handle reverses fade-out")
  end)
  self:_After(0.5, function(Test)
    Test:_Assert(WB.CurrentOpacity > Test._CaseState.WhiteOpacityBeforeReverse, "reverse continues from current opacity without resetting to zero")
  end)
  self:_After(0.7, function(Test)
    Test:_AssertWhiteOpacity(1)
    Test:_EndSlot("Secondary", 0.2)
  end)
  self:_After(1.25, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_ForceFlush()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  local Slot = self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 1.0, "WhiteBoard:Flush", {})
  if nil == Slot then
    return
  end
  local Record = self:_GetTransitionController():GetTransitionRecord(Slot.TransitionID)
  self:_EndSlot("Primary", 1.0)
  WB:ForceEndCurrentAnimation()
  self:_AssertSlotOrder("Primary")
  self:_Assert(not Record.bInputLocked, "force flush releases input")
  self:_AssertIdle()
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_BlackConcurrent()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  local BB = self:_GetCppUIManager().BlackBoardController
  self:_StartSlot("Primary", EStyle.BlackBoard, 0, "WhiteBoard:BlackHold", {})
  self:_StartSlot("Secondary", WHITEBOARD_STYLE_ROW_ID, 0.2, "WhiteBoard:OverBlack", {})
  self:_After(0.35, function(Test)
    Test:_AssertWhiteOpacity(1)
    Test:_AssertOpacity(1, 0.04, "black remains held behind white")
    Test:_Assert(1 == WB:GetActiveHandleCount() and 1 == BB:GetActiveHandleCount(), "white and black have independent handles")
    Test:_EndSlot("Secondary", 0.2)
  end)
  self:_After(0.7, function(Test)
    Test:_Assert(not WB:IsWhiteBoardWidgetVisible() and BB:IsBlackBoardWidgetVisible(), "white disappears while black remains visible")
    Test:_Assert(_SP.UIManager:IsTransitioning(), "remaining black still counts as transitioning")
    Test:_AssertSlotOrder("Secondary")
    Test:_EndSlot("Primary", 0)
  end)
  self:_After(0.85, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_UnavailableRejected()
  local Controller = self:_GetTransitionController()
  local Cpp = self:_GetCppUIManager()
  if nil == Controller or nil == Cpp then
    self:_Assert(false, "unavailable test requires UIManager")
    return
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, WHITEBOARD_STYLE_ROW_ID)
  if not self:_Assert(nil ~= Config and Config.StyleID == EStyle.WhiteBoard, "unavailable test requires exported WhiteBoard row") then
    return
  end
  local PreviousGetter = rawget(Controller, "GetCppUIManager")
  
  function Controller.GetCppUIManager()
    return {
      BlackBoardController = Cpp.BlackBoardController,
      TransitionWidgetController = Cpp.TransitionWidgetController
    }
  end
  
  local OK, TransitionID = pcall(_SP.UIManager.StartTransition, _SP.UIManager, WHITEBOARD_STYLE_ROW_ID, 0, "WhiteBoard:UnavailableRejected", {})
  Controller.GetCppUIManager = PreviousGetter
  if not OK then
    self:_Assert(false, "unavailable Start threw: %s", tostring(TransitionID))
    return
  end
  self:_Assert(nil == TransitionID, "unavailable WhiteBoard returns nil instead of black fallback")
  self:_Assert(0 == Cpp.BlackBoardController:GetActiveHandleCount(), "no black fallback handle acquired")
  self:_AssertIdle()
end

function s_UT_TT_TransitionTestSystem:_Run_WhiteBoard_BirdConcurrent()
  local WB = self:_RequireWhiteBoard()
  if nil == WB then
    return
  end
  local TW = self:_GetCppUIManager().TransitionWidgetController
  self:_StartSlot("Primary", WHITEBOARD_STYLE_ROW_ID, 0.2, "WhiteBoard:WithBird", {})
  local Bird = self:_StartSlot("Secondary", EStyle.Bird, 0.01, "WhiteBoard:Bird", {})
  if nil == Bird then
    return
  end
  self:_Assert("Bird" == self:_GetTransitionController():GetTransitionRecord(Bird.TransitionID).VisualStyle, "Bird visual acquired, not black fallback")
  self:_After(0.4, function(Test)
    Test:_AssertWhiteOpacity(1)
    Test:_EndSlot("Primary", 0.2)
  end)
  self:_After(0.85, function(Test)
    Test:_Assert(not WB:IsWhiteBoardWidgetVisible() and TW:IsTransitionWidgetVisible(), "white can finish while Bird remains independently active")
  end)
  self:_After(1.55, function(Test)
    Test:_EndSlot("Secondary", 0.01)
  end)
  self:_After(2.35, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_WithDynamicConfig(RowID, Path, Action)
  local Data = _SP.DataManager
  local Original = Data.GetTableRowByID
  
  function Data.GetTableRowByID(Manager, TableType, ID, ...)
    if TableType == Data.DBConfig.TableType.C_TransitionWidgetStyleTable and ID == RowID then
      return {
        ID = RowID,
        StyleID = EStyle.Dynamic,
        WidgetPath = Path,
        ShowAudioID = 0,
        HideAudioID = 0
      }
    end
    return Original(Manager, TableType, ID, ...)
  end
  
  local OK, Error = pcall(Action)
  Data.GetTableRowByID = Original
  self:_Assert(OK, "scoped dynamic config: %s", tostring(Error))
end

function s_UT_TT_TransitionTestSystem:_DynamicPath()
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, 101)
  self:_Assert(nil ~= Row and Row.StyleID == EStyle.Dynamic, "dynamic demo row 101 exported")
  return Row and Row.WidgetPath or ""
end

function s_UT_TT_TransitionTestSystem:_Run_Dynamic_SharedAndIndependent()
  local D = self:_GetCppUIManager().DynamicTransitionWidgetController
  local A = self:_StartSlot("Primary", 101, 0, "Dynamic:A", {})
  local B = self:_StartSlot("Secondary", 101, 0, "Dynamic:B", {})
  if not A or not B then
    return
  end
  local Worker = D:GetController(101)
  if not self:_Assert(nil ~= Worker, "dynamic worker created, not BlackBoard fallback") then
    return
  end
  self:_Assert(2 == Worker:GetActiveHandleCount() and 1 == Worker:GetCommonInAnimationPlayCount(), "same row shares visual and does not replay In")
  self:_WithDynamicConfig(1000101, self:_DynamicPath(), function()
    self:_StartSlot("Tertiary", 1000101, 0, "Dynamic:Independent", {})
  end)
  local Other = D:GetController(1000101)
  self:_Assert(nil ~= Other and Other ~= Worker, "same class, different row creates separate worker")
  if Other then
    self:_Assert(Other.GeneralTransitionWidget ~= Worker.GeneralTransitionWidget, "different rows own separate widgets")
    self:_Assert(Other.GeneralTransitionWidget.Slot:GetZOrder() > Worker.GeneralTransitionWidget.Slot:GetZOrder(), "latest activated row is above earlier row")
  end
  self:_EndSlot("Primary", 0)
  self:_EndSlot("Tertiary", 0)
  self:_After(1.5, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertSlotOrder("Tertiary")
    Test:_Assert(1 == Worker:GetActiveHandleCount() and D:IsTransitionWidgetVisible(101), "A and other row ending cannot release B")
    Test:_EndSlot("Secondary", 0)
  end)
  self:_After(2.2, function(Test)
    Test:_AssertSlotOrder("Secondary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Dynamic_EarlyEndAndCache()
  local D = self:_GetCppUIManager().DynamicTransitionWidgetController
  local A = self:_StartSlot("Primary", 101, 0, "Dynamic:Early", {})
  if not A then
    return
  end
  self:_Assert(not _SP.UIManager:ReleaseDynamicTransitionCache(101), "active cache cannot be released")
  self:_EndSlot("Primary", 0)
  self:_Assert(0 == #A.Events, "early End does not synchronously complete callbacks")
  self:_After(0.75, function(Test)
    Test:_Assert(not D:IsTransitionWidgetVisible(101), "visual hides before In timer finishes")
    Test:_Assert(not _SP.UIManager:ReleaseDynamicTransitionCache(101), "pending callback timers protect cache")
  end)
  self:_After(1.5, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(_SP.UIManager:IsDynamicTransitionReady(101), "hidden instance remains cached")
    Test:_Assert(_SP.UIManager:ReleaseDynamicTransitionCache(101), "idle cache released")
    Test:_Assert(not _SP.UIManager:IsDynamicTransitionReady(101), "release clears ready state")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Dynamic_PreloadTakeover()
  local D = self:_GetCppUIManager().DynamicTransitionWidgetController
  local Calls = 0
  local Request = _SP.UIManager:PreloadDynamicTransition(101, self, function(Test, Row, Success, Error)
    Calls = Calls + 1
    Test:_Assert(101 == Row and Success, "preload succeeds once: %s", tostring(Error))
  end)
  self:_Assert(nil ~= Request and 0 == Calls, "preload callback never runs inline")
  self:_Assert(not D:IsTransitionWidgetVisible(101), "preloading remains hidden")
  self:_StartSlot("Primary", 101, 0, "Dynamic:PreloadTakeover", {})
  self:_After(0.1, function(Test)
    Test:_Assert(1 == Calls and _SP.UIManager:IsDynamicTransitionReady(101), "synchronous Start takes over preload exactly once")
  end)
  self:_After(1.5, function(Test)
    local HitCalls = 0
    _SP.UIManager:PreloadDynamicTransition(101, Test, function(Inner, Row, Success)
      HitCalls = HitCalls + 1
      Inner:_Assert(Success, "cache-hit preload succeeds")
    end)
    Test:_Assert(0 == HitCalls, "cache-hit callback deferred")
    Test:_After(0.1, function(Inner)
      Inner:_Assert(1 == HitCalls, "cache-hit callback exactly once")
    end)
    Test:_EndSlot("Primary", 0)
  end)
  self:_After(2.2, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_Assert(1 == Calls, "no stale async completion")
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Dynamic_Fallback()
  local A
  self:_WithDynamicConfig(1000102, "/Game/UI/DoesNotExist.DoesNotExist_C", function()
    A = self:_StartSlot("Primary", 1000102, 0.1, "Dynamic:Fallback", {})
  end)
  if not A then
    return
  end
  local R = self:_GetTransitionController():GetTransitionRecord(A.TransitionID)
  self:_Assert(R.VisualStyle == "BlackBoard", "failed dynamic startup saves actual BlackBoard route")
  self:_EndSlot("Primary", 0.1)
  self:_After(0.35, function(Test)
    Test:_AssertSlotOrder("Primary")
    Test:_AssertIdle()
  end)
end

function s_UT_TT_TransitionTestSystem:_Run_Dynamic_ScopeCleanup()
  local D = self:_GetCppUIManager().DynamicTransitionWidgetController
  local Calls = 0
  _SP.UIManager:PreloadDynamicTransition(101, self, function(Test, Row, Success)
    Calls = Calls + 1
    Test:_Assert(not Success, "scope cancellation reports failure")
  end)
  local A = self:_StartSlot("Primary", 101, 0, "Dynamic:Scope", {})
  D:ResetScope()
  self:_Assert(1 == Calls, "preload cancelled exactly once before listener removal")
  if A then
    self:_AssertSlotOrder("Primary")
    self:_Assert(self:_GetTransitionController():GetTransitionRecord(A.TransitionID) == nil, "scope closes Lua record and its input/audio ownership")
  end
  self:_Assert(not _SP.UIManager:IsDynamicTransitionReady(101), "scope destroys cached instance")
  D:SetScopeActive(true)
  self:_After(0.2, function(Test)
    Test:_Assert(1 == Calls, "cancelled async callbacks cannot resurrect cache")
    Test:_AssertIdle()
  end)
end

return s_UT_TT_TransitionTestSystem
