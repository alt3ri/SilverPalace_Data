local GameSubModuleControllerBase = {}
GameSubModuleControllerBase.bIsShow = false
local ConstAnimationEndType = {ByTimer = 1, ByEvent = 2}
local AnimationPlayState = {
  None = "None",
  Common_In = "Common_In",
  Common_Loop = "Common_Loop",
  Common_Out = "Common_Out",
  Common_Out_Reverse = "Common_Out_Reverse"
}

local function WapTrace(fmt, ...)
  local UIManager = _SP.UIManager
  if nil == UIManager or UIManager.bEnableUIDebug ~= true then
    return
  end
  local where = "?"
  if nil ~= debug and nil ~= debug.getinfo then
    local caller = debug.getinfo(2, "Sl")
    if nil ~= caller then
      where = string.format("%s:%s", tostring(caller.short_src), tostring(caller.currentline))
    end
  end
  local ok, message = pcall(string.format, fmt, ...)
  if true ~= ok then
    message = tostring(fmt)
  end
  _SP.Logger.LogWithGFrameNumber("[WAP] %s | %s", message, where)
end

local function UnpackEventArgs(EventArgs)
  if type(EventArgs) ~= "table" then
    return
  end
  return table.unpack(EventArgs, 1, EventArgs.n or #EventArgs)
end

function GameSubModuleControllerBase:GetParentSubModule()
  return self.ParentSubModule
end

function GameSubModuleControllerBase:GetSubModuleSystem(SystemName)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetSubModuleSystem(SystemName)
  end
  return nil
end

function GameSubModuleControllerBase:RequestGlobalSystemPause(PauseType)
  if _SP.OwningGameInstance ~= nil and nil ~= _SP.OwningGameInstance.RequestGlobalSystemPause then
    _SP.OwningGameInstance:RequestGlobalSystemPause(PauseType, self.WidgetName)
  end
end

function GameSubModuleControllerBase:CancelGlobalSystemPause(PauseType)
  if _SP.OwningGameInstance ~= nil and nil ~= _SP.OwningGameInstance.CancelGlobalSystemPause then
    _SP.OwningGameInstance:CancelGlobalSystemPause(PauseType, self.WidgetName)
  end
end

function GameSubModuleControllerBase:OnConstruct_ControllerBase()
  _SP.UIManager:UILog("GameSubModuleControllerBase:OnConstruct_ControllerBase name : %s", tostring(self.WidgetName))
  self.bNeedPlayCommonOutAnimation = true
  self.AnimationLifecycleGeneration = (self.AnimationLifecycleGeneration or 0) + 1
  self.AnimationEndContext = nil
  self.bCommonOutFinalized = false
  self.bIsShow = false
  self:OnConstruct()
  local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule:GetViewModel()
  if nil ~= ViewModel and nil ~= ViewModel.MarkControllerAsBindOver then
    ViewModel:MarkControllerAsBindOver(self.ControllerID)
  end
  self.CurrentInAnimationPlayState = AnimationPlayState.None
  self.CommonOutGeneration = 0
  self.AnimationEndTypeCache = {}
  self.TimerAnimationEndTypeCache = {}
  self.TimerAnimationPlaybackCache = {}
  self.TimerAnimationOperationDepth = 0
  self.PendingTimerAnimationCompletions = {}
  self.bAnimationUnInitializing = false
  self.bControllerUnInitializeStarted = false
  self.InfiniteAnimationEndTypeCache = {}
  self.AnimationHandleTypeMap = {}
  self.AnimationTimerHandleByPlaybackId = {}
  self.PausedAnimationInfoCache = {}
  self.TimerPausedAnimationInfoCache = {}
  self.bOnControllerFadeInAnimationEndCalled = false
  self.bExitFromKey = false
  self.bHomeKeyValid = false
  self.CurrentPlayAnimationHandleIDMap = {}
  self.SubControllerMap = {}
end

function GameSubModuleControllerBase:OnShow_ControllerBase()
  local btoShow = self.bIsShow == false
  self.bExitFromKey = false
  if true == btoShow then
    self.bIsShow = true
    self.bCommonOutFinalized = false
    _SP.UIManager:UILog("GameSubModuleControllerBase:OnShow_ControllerBase name : %s SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)", tostring(self.WidgetName))
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:OnWidgetOpened(self.ControllerID, self.WidgetPath)
    self.bOnControllerFadeInAnimationEndCalled = false
    self:PlayCommonStateAnimation(AnimationPlayState.Common_In)
    if self.WidgetBP.FlushAnimations then
      self.WidgetBP:FlushAnimations()
    end
    self:OnShow()
    self:CallSubControllerFunction("OnShow_ControllerBase")
  end
end

function GameSubModuleControllerBase:OnUINavigationHappened_ControllerBase(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
  self:OnUINavigationHappened(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
end

function GameSubModuleControllerBase:OnUINavigationHappened(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
  _SP.UIManager:UILog("GameSubModuleControllerBase:OnUINavigationHappened_ControllerBase name : %s DirectionFor : %s", tostring(self.WidgetName), tostring(DirectionFor))
end

local function StopHideDescendantAnimations(Controller, Wap, Names, bAllowReuse)
  local Ids = Wap:StopStateAnimationsOnDescendantUserWidgets(Controller.WidgetBP:GetWorld(), Controller.WidgetBP, Names, bAllowReuse)
  for _, Id in ipairs(Ids) do
    if Controller.PendingDescendantOutIds ~= nil then
      Controller.PendingDescendantOutIds[Id] = nil
    end
  end
  return Ids
end

local function IsBaseControllerHideAnimationPath(Controller)
  return Controller.StopAnimation == GameSubModuleControllerBase.StopAnimation and Controller.StopUserWidgetAnimation == GameSubModuleControllerBase.StopUserWidgetAnimation and Controller.PlayUserWidgetAnimation == GameSubModuleControllerBase.PlayUserWidgetAnimation and Controller.PlayCommonStateAnimation == GameSubModuleControllerBase.PlayCommonStateAnimation and Controller.PlayCommonInOutAnimation == GameSubModuleControllerBase.PlayCommonInOutAnimation and Controller.PlayDescendantStateAnimation == GameSubModuleControllerBase.PlayDescendantStateAnimation and Controller.StopDescendantStateAnimation == GameSubModuleControllerBase.StopDescendantStateAnimation
end

local function ExecuteControllerHide(self, Wap, bHideScope)
  self:BeginTimerAnimationOperation()
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey, self.WidgetName)
    self:OnHidden()
    self:CallSubControllerFunction("OnHide_ControllerBase")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local bBatchHide = true == bHideScope and IsBaseControllerHideAnimationPath(self)
    WapTrace("HIDE name=%s State=%s Detail=hide stops In/Loop/Out before playing Out", tostring(self.WidgetName), tostring(self.CurrentInAnimationPlayState))
    if bBatchHide then
      self.ControllerHideTransition = {
        Generation = self.CommonOutGeneration,
        Wap = Wap,
        Root = self.WidgetBP
      }
      Wap:BeginControllerHideRoot(self.WidgetBP)
      self:StopUserWidgetAnimation(self.WidgetBP, AnimationPlayState.Common_In)
      self:StopUserWidgetAnimation(self.WidgetBP, AnimationPlayState.Common_Loop)
      self:StopUserWidgetAnimation(self.WidgetBP, AnimationPlayState.Common_Out)
      self:StopUserWidgetAnimation(self.WidgetBP, AnimationPlayState.Common_Out_Reverse)
    else
      self:StopAnimation(AnimationPlayState.Common_In)
      self:StopAnimation(AnimationPlayState.Common_Loop)
      self:StopAnimation(AnimationPlayState.Common_Out)
      self:StopAnimation(AnimationPlayState.Common_Out_Reverse)
      if nil ~= Wap then
        self:StopDescendantStateAnimation(AnimationPlayState.Common_In)
        self:StopDescendantStateAnimation(AnimationPlayState.Common_Loop)
      end
    end
    self.CurrentInAnimationPlayState = AnimationPlayState.None
    if self.bNeedPlayCommonOutAnimation then
      self:PlayCommonStateAnimation(AnimationPlayState.Common_Out)
    else
      if bBatchHide then
        StopHideDescendantAnimations(self, Wap, {
          AnimationPlayState.Common_In,
          AnimationPlayState.Common_Loop,
          AnimationPlayState.Common_Out,
          AnimationPlayState.Common_Out_Reverse
        }, false)
      end
      self.CurrentInAnimationPlayState = AnimationPlayState.Common_Out
      self:Common_Out_OnAnimationEnd()
    end
    if bBatchHide and self.bNeedPlayCommonOutAnimation then
      local Ids = self.ControllerHideTransition.StartedIds or {}
      for _, Id in ipairs(Wap:CollectUIHandleIds(self.WidgetBP, AnimationPlayState.Common_Out)) do
        Ids[#Ids + 1] = Id
      end
      Wap:CaptureControllerHidePlaybacks(self, Ids)
    end
  end
  self:EndTimerAnimationOperation()
end

local function RunControllerHideCleanupStep(Controller, Step, Callback, ...)
  local bOk, Error = xpcall(Callback, debug.traceback, ...)
  if true ~= bOk then
    _SP.Logger.LogError("[ControllerHide] cleanup failed Controller=%s Widget=%s Step=%s: %s", tostring(Controller.ControllerID), tostring(Controller.WidgetName), Step, tostring(Error))
  end
  return bOk
end

local function IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration)
  return Controller.bIsShow ~= true and true ~= Controller.bAnimationUnInitializing and Controller.CommonOutGeneration == Generation and Controller.AnimationLifecycleGeneration == LifecycleGeneration
end

local function HasControllerHideOutEnd(Controller, Wap, Generation)
  local Pending = Wap and Wap.PendingControllerAnimationEnds and Wap.PendingControllerAnimationEnds[Controller]
  for _, Info in pairs(Pending or {}) do
    if type(Info) == "table" and Info.Widget == Controller.WidgetBP and Info.Generation == Generation and Info.bEndDispatched ~= true and (Info.AnimationName == AnimationPlayState.Common_Out or Info.AnimationName == AnimationPlayState.Common_Out_Reverse) then
      return true
    end
  end
  return false
end

local function AbortControllerHide(Controller, Wap, Generation, LifecycleGeneration)
  if not IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration) then
    return
  end
  RunControllerHideCleanupStep(Controller, "ChildHide", Controller.CallSubControllerFunction, Controller, "OnHide_ControllerBase")
  if not IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration) then
    return
  end
  local bHadOutEnd = HasControllerHideOutEnd(Controller, Wap, Generation)
  RunControllerHideCleanupStep(Controller, "StopAnimations", GameSubModuleControllerBase.StopAllUserWidgetAnimationEvent, Controller)
  if not IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration) then
    return
  end
  if nil ~= Wap then
    RunControllerHideCleanupStep(Controller, "CompleteEnds", Wap.CompleteControllerAnimationEnds, Wap, Controller, "Cancelled")
  end
  if not IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration) then
    return
  end
  if Controller.bCommonOutFinalized ~= true then
    Controller.PendingDescendantOutIds = {}
    Controller.CurrentInAnimationPlayState = AnimationPlayState.Common_Out
    if true ~= bHadOutEnd then
      RunControllerHideCleanupStep(Controller, "MissingOutEnd", Controller.Common_Out_OnAnimationEnd, Controller, Generation)
    end
    if IsControllerHideFailureCurrent(Controller, Generation, LifecycleGeneration) and Controller.bCommonOutFinalized ~= true then
      RunControllerHideCleanupStep(Controller, "FinalizeOut", GameSubModuleControllerBase.FinishCommonOutNow, Controller)
    end
  end
end

local function DrainControllerHideTimerEnds(Controller)
  GameSubModuleControllerBase.BeginTimerAnimationOperation(Controller)
  GameSubModuleControllerBase.EndTimerAnimationOperation(Controller)
end

function GameSubModuleControllerBase:OnHide_ControllerBase()
  if self.bIsShow ~= true then
    ExecuteControllerHide(self, nil, false)
    return
  end
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
  local bHideScope = nil ~= Wap and nil ~= Wap.BeginControllerHide and true == Wap:BeginControllerHide(World)
  local PreviousTransition = self.ControllerHideTransition
  local TimerDepth = self.TimerAnimationOperationDepth or 0
  local bWasDispatchingTimerCompletions = self.bDispatchingTimerAnimationCompletions
  local LifecycleGeneration = self.AnimationLifecycleGeneration
  local bOk, Error = xpcall(ExecuteControllerHide, debug.traceback, self, Wap, bHideScope)
  local Transition = self.ControllerHideTransition
  if true ~= bOk and nil ~= Wap then
    Wap:InvalidateControllerHideReuse()
  end
  if bHideScope and Transition ~= PreviousTransition and nil ~= Transition and nil ~= Transition.Root and true ~= RunControllerHideCleanupStep(self, "EndRootScope", Wap.EndControllerHideRoot, Wap, Transition.Root) then
    Wap:InvalidateControllerHideReuse()
  end
  self.ControllerHideTransition = PreviousTransition
  if bHideScope then
    RunControllerHideCleanupStep(self, "EndHideScope", Wap.EndControllerHide, Wap)
  end
  if true ~= bOk then
    _SP.Logger.LogError("[ControllerHide] Hide failed Controller=%s Widget=%s: %s", tostring(self.ControllerID), tostring(self.WidgetName), tostring(Error))
    local FailedGeneration = self.CommonOutGeneration
    self.TimerAnimationOperationDepth = TimerDepth
    self.bDispatchingTimerAnimationCompletions = bWasDispatchingTimerCompletions
    self.ControllerHideTransition = nil
    RunControllerHideCleanupStep(self, "AbortHide", AbortControllerHide, self, Wap, FailedGeneration, LifecycleGeneration)
    self.ControllerHideTransition = PreviousTransition
    self.TimerAnimationOperationDepth = TimerDepth
    self.bDispatchingTimerAnimationCompletions = bWasDispatchingTimerCompletions
    RunControllerHideCleanupStep(self, "DrainTimerEnds", DrainControllerHideTimerEnds, self)
    self.TimerAnimationOperationDepth = TimerDepth
    self.bDispatchingTimerAnimationCompletions = bWasDispatchingTimerCompletions
    return false
  end
end

function GameSubModuleControllerBase:OnInitialize_ControllerBase(WaitingList)
  self._commonInEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._commonOutEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:CallSubControllerFunction("OnInitialize_ControllerBase")
  self:OnInitialize(WaitingList)
  self.ViewModel:InitVMVar(self.ControllerID)
  self:CallSubControllerFunction("OnParentController_Initialized_ControllerBase")
end

function GameSubModuleControllerBase:OnUnInitialize_ControllerBase()
  if self.bControllerUnInitializeStarted == true then
    return
  end
  self.bControllerUnInitializeStarted = true
  self.bAnimationUnInitializing = true
  self:BeginTimerAnimationOperation()
  self:StopAllUserWidgetAnimationEvent()
  self:CompleteAllTimerAnimations()
  self:EndTimerAnimationOperation()
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if nil ~= Wap then
    Wap:CompleteControllerAnimationEnds(self)
  end
  local bAnimationCleanupCompleted = false
  if true == self.bIsShow then
    self.bIsShow = false
    self.bRootOutFinished = false
    self.PendingDescendantOutIds = {}
    self:StopAllUserWidgetAnimationEvent()
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey, self.WidgetName)
    self:OnHidden()
    self:CallSubControllerFunction("OnHide_ControllerBase")
    if nil ~= self.WidgetBP and true == self.WidgetBP:IsValid() then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:StopAllUserWidgetAnimationEvent()
    bAnimationCleanupCompleted = true
    if not self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
      self.CurrentInAnimationPlayState = AnimationPlayState.Common_Out
    end
  end
  if true ~= bAnimationCleanupCompleted then
    self:StopAllUserWidgetAnimationEvent()
  end
  if nil ~= Wap then
    Wap:CompleteControllerAnimationEnds(self)
  end
  if true ~= self.bCommonOutFinalized and true ~= self.bIsShow and self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
    self.PendingDescendantOutIds = {}
    self:Common_Out_OnAnimationEnd(self.CommonOutGeneration)
  end
  self.ModuleEventIDTable = self.ModuleEventIDTable or {}
  for i = 1, #self.ModuleEventIDTable do
    self.ParentSubModule.MainModule.EventDispatcher:UnRegisterEvent(self.ModuleEventIDTable[i])
  end
  if nil ~= self.WidgetBP and true == self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
  end
  self:UnInitializeAllSubController()
  if nil ~= Wap then
    Wap:CompleteControllerAnimationEnds(self)
  end
  self:OnUnInitialize()
  if self._commonInEndDelegate then
    self._commonInEndDelegate:RemoveAll()
    self._commonInEndDelegate = nil
  end
  if self._commonOutEndDelegate then
    self._commonOutEndDelegate:RemoveAll()
    self._commonOutEndDelegate = nil
  end
  if nil ~= self._icon_loader then
    self:CancelAllLoadIcon()
  end
end

function GameSubModuleControllerBase:OnKeyHappened_ControllerBase(bIsTrigger, UIInputEvent)
  if self.CurrentInAnimationPlayState == AnimationPlayState.Common_Out or self.CurrentInAnimationPlayState == AnimationPlayState.Common_Out_Reverse then
    return false
  end
  if self.WidgetInfo.CloseInputEventType == _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse1 then
      local bIsGamepadB = UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B
      if true == bIsTrigger and UIInputEvent.Phase == UE.ESPUIInputPhase.Began then
        self.bCloseKeySuppressed = bIsGamepadB and _SP.UIManager:IsCloseWidgetInCoolDown(self.WidgetName)
        return true
      end
      local bSuppressClose = bIsGamepadB and true == self.bCloseKeySuppressed
      if bSuppressClose and (UIInputEvent.Phase == UE.ESPUIInputPhase.Released or UIInputEvent.Phase == UE.ESPUIInputPhase.Cancelled) then
        self.bCloseKeySuppressed = false
      end
      if UIInputEvent.TriggerType == UE.ESPUIInputTriggerType.Click then
        if bSuppressClose then
          return true
        end
        return self:OnExitKeyExecute()
      elseif UIInputEvent.TriggerType == UE.ESPUIInputTriggerType.Hold then
        if UIInputEvent.Phase == UE.ESPUIInputPhase.Reached then
          return self:OnExitBackToHud_ControllerBase(true)
        elseif not self.bHomeKeyValid then
          if bSuppressClose then
            return true
          end
          return self:OnExitKeyExecute()
        end
        return true
      end
    end
  elseif self.WidgetInfo.CloseInputEventType == _SP.UIManager.UIManagerConfig.ECloseInputEventType.Block then
    return true
  end
  return false
end

function GameSubModuleControllerBase:OnExitKeyExecute()
  self.bExitFromKey = true
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if self.WidgetInfo.SystemFunctionType ~= nil and nil ~= SystemFunctionController then
    local ActiveSwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(self.WidgetInfo.SystemFunctionType)
    if nil == ActiveSwitcherHandle then
      _SP.Logger.LogWarn("GameSubModuleControllerBase:OnKeyHappened_ControllerBase name : %s ActiveSwitcherHandle == nil", tostring(self.WidgetName))
      return false
    end
    ActiveSwitcherHandle:OnSystemExit("OnKeyHappened_ControllerBase")
  else
    self:OnHide_ControllerBase()
  end
  return true
end

function GameSubModuleControllerBase:OnExitBackToHud_ControllerBase(bFromKey)
  if not _SP.UIManager:IsHomeKeyValid() then
    return false
  end
  if not self.bHomeKeyValid then
    return false
  end
  if bFromKey then
    _SP.AudioUtil.PlayAudioAt2DAsync(14012, "GameSubModuleControllerBase:HomeKey")
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
    if SystemFunctionSwitchController and self:OnExitBackToHud() then
      if nil == self.WidgetInfo.SystemFunctionType then
        self:OnHide_ControllerBase()
      end
      SystemFunctionSwitchController:ExitToBackground()
      return true
    end
  end
  return false
end

function GameSubModuleControllerBase:OnExitBackToHud()
  return true
end

function GameSubModuleControllerBase:SetHomeKeyValid(bValid, bCollapsedKey)
  self.bHomeKeyValid = bValid
  local HomeBtnList = self.ViewModel:GetHomeBtnControllerList()
  for SubControllerID, _ in pairs(HomeBtnList) do
    local RootControllerID = _SP.UIManager:GetRootUserWidgetID(SubControllerID)
    if RootControllerID == self.ControllerID then
      local SubController = self.ViewModel:GetWidgetLuaObjectByID(SubControllerID)
      if SubController then
        if bValid then
          SubController:RegisterLongPressPerform()
        else
          SubController:UnRegisterLongPressPerform(bCollapsedKey)
        end
      end
    end
  end
end

function GameSubModuleControllerBase:IsHomeKeyValid()
  return self.bHomeKeyValid
end

function GameSubModuleControllerBase:RequestUINavigationActionBar_ControllerBase(ControllerID, SelectedStyle, SlotWidget)
  _SP.UIManager:RequestUINavigationActionBar(ControllerID, SelectedStyle, SlotWidget)
end

function GameSubModuleControllerBase:ReleaseUINavigationActionBar_ControllerBase(ControllerID)
  _SP.UIManager:ReleaseUINavigationActionBar(ControllerID)
end

function GameSubModuleControllerBase:UpdateUINavigationActionBar_ControllerBase(ControllerID, EntryInfos)
  _SP.UIManager:UpdateUINavigationActionBar(ControllerID, EntryInfos)
end

function GameSubModuleControllerBase:GetNavigationCustomDefaultFocus()
  return nil
end

function GameSubModuleControllerBase:OnConstruct()
end

function GameSubModuleControllerBase:OnInitialize(WaitingList)
end

function GameSubModuleControllerBase:OnHidden()
end

function GameSubModuleControllerBase:OnShow()
end

function GameSubModuleControllerBase:OnUnInitialize()
end

function GameSubModuleControllerBase:GetWidgetAnimationConfig(WidgetBP)
  WidgetBP = WidgetBP or self.WidgetBP
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if nil ~= Wap and nil ~= Wap.GetWidgetAnimationConfig then
    return Wap:GetWidgetAnimationConfig(WidgetBP)
  end
  return {
    bAutoPlayCommonIn = true,
    bAutoPlayCommonLoop = true,
    bAutoPlayCommonOut = true
  }
end

function GameSubModuleControllerBase:StopDescendantStateAnimation(AnimationName, bNotifyOutJoin)
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if nil == Wap or nil == self.WidgetBP then
    return
  end
  local World = self.WidgetBP:GetWorld()
  local CancelledIds = Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, AnimationName)
  WapTrace("STOP_DESCENDANT name=%s Anim=%s NotifyOut=%s Cancelled=%s", tostring(self.WidgetName), tostring(AnimationName), tostring(bNotifyOutJoin), type(CancelledIds) == "table" and tostring(#CancelledIds) or "nil")
  if type(CancelledIds) == "table" and nil ~= self.PendingDescendantOutIds then
    for _, PlayBackId in ipairs(CancelledIds) do
      self.PendingDescendantOutIds[PlayBackId] = nil
    end
  end
  if false ~= bNotifyOutJoin and (AnimationName == AnimationPlayState.Common_Out or AnimationName == AnimationPlayState.Common_Out_Reverse) then
    self:TryFinishCommonOut()
  end
end

function GameSubModuleControllerBase:IsCommonOutAnimationState(AnimationName)
  return AnimationName == AnimationPlayState.Common_Out or AnimationName == AnimationPlayState.Common_Out_Reverse
end

function GameSubModuleControllerBase:GetAnimationViewModel()
  if self.ViewModel ~= nil then
    return self.ViewModel
  end
  if nil ~= self.ParentSubModule and nil ~= self.ParentSubModule.GetViewModel then
    return self.ParentSubModule:GetViewModel()
  end
  return nil
end

function GameSubModuleControllerBase:IsAnimationCallbackValid(AnimationName, Generation)
  if nil == Generation then
    return true
  end
  if self:IsCommonOutAnimationState(AnimationName) then
    local bValid = Generation == self.CommonOutGeneration and self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) and self.bIsShow == false
    if true ~= bValid then
      WapTrace("CALLBACK_REJECT name=%s Anim=%s Gen=%s CurrentGen=%s State=%s bIsShow=%s", tostring(self.WidgetName), tostring(AnimationName), tostring(Generation), tostring(self.CommonOutGeneration), tostring(self.CurrentInAnimationPlayState), tostring(self.bIsShow))
    end
    return bValid
  end
  return true
end

function GameSubModuleControllerBase:PlayDescendantStateAnimation(TargetState, Loop)
  if self.bAnimationUnInitializing == true then
    return nil
  end
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if nil == Wap or nil == Wap.PlayStateAnimationOnDescendantUserWidgets then
    return nil
  end
  local ViewModel = self:GetAnimationViewModel()
  local ViewModelID = ViewModel and ViewModel.ViewModelID
  local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
  local bReplay = nil ~= Wap.BeginDescendantCallbackReplay and true == Wap:BeginDescendantCallbackReplay(self.WidgetBP, TargetState, Loop)
  local HideTransition = self.ControllerHideTransition
  local bHideReuse = nil ~= HideTransition and HideTransition.Wap == Wap and HideTransition.Generation == self.CommonOutGeneration and TargetState == AnimationPlayState.Common_Out
  local CancelledIds
  if bHideReuse then
    CancelledIds = StopHideDescendantAnimations(self, Wap, {TargetState})
  else
    CancelledIds = Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, TargetState)
  end
  if nil ~= Wap.EndCallbackReplay then
    Wap:EndCallbackReplay(bReplay)
  end
  if type(CancelledIds) == "table" and nil ~= self.PendingDescendantOutIds then
    for _, PlayBackId in ipairs(CancelledIds) do
      self.PendingDescendantOutIds[PlayBackId] = nil
    end
  end
  local StartedIds = Wap:PlayStateAnimationOnDescendantUserWidgets({
    ControllerID = self.ControllerID,
    Controller = self,
    ViewModelID = ViewModelID,
    WidgetBP = self.WidgetBP,
    bControllerHideReuse = bHideReuse,
    AnimationName = TargetState,
    AnimationGeneration = self.CommonOutGeneration,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = Loop,
      PlayMode = 0,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
  local startedCount = type(StartedIds) == "table" and #StartedIds or 0
  if bHideReuse then
    HideTransition.StartedIds = StartedIds
  end
  WapTrace("PLAY_DESCENDANT name=%s Anim=%s Loops=%s ViewModel=%s Started=%s", tostring(self.WidgetName), tostring(TargetState), tostring(Loop), tostring(ViewModelID), tostring(startedCount))
  if self:IsCommonOutAnimationState(TargetState) and nil ~= ViewModelID and type(StartedIds) == "table" then
    self.PendingDescendantOutIds = self.PendingDescendantOutIds or {}
    for _, PlayBackId in ipairs(StartedIds) do
      self.PendingDescendantOutIds[PlayBackId] = self.CommonOutGeneration
    end
  end
  return StartedIds
end

function GameSubModuleControllerBase:PlayCommonInOutRootAnimation(AnimationName, NumLoopsToPlay, Generation)
  local EventName = AnimationName .. "_OnAnimationEnd"
  if AnimationName == AnimationPlayState.Common_Out_Reverse then
    EventName = AnimationPlayState.Common_Out .. "_OnAnimationEnd"
  end
  return self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = AnimationName,
    EventName = EventName,
    AnimationGeneration = Generation,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = NumLoopsToPlay or 1,
      PlayMode = 0,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  })
end

function GameSubModuleControllerBase:PlayCommonInOutAnimation(TargetState, Options)
  if self.bAnimationUnInitializing == true then
    return false
  end
  Options = Options or {}
  local bIncludeDescendants = Options.bIncludeDescendants
  if nil == bIncludeDescendants then
    bIncludeDescendants = true
  end
  if type(TargetState) ~= "string" then
    _SP.Logger.LogError("GameSubModuleControllerBase:PlayCommonInOutAnimation name : %s TargetState : %s", tostring(self.WidgetName), tostring(TargetState))
    return
  end
  _SP.UIManager:UILog("GameSubModuleControllerBase:PlayCommonInOutAnimation name : %s TargetState : %s", tostring(self.WidgetName), tostring(TargetState))
  self:StopCurrentRootStateAnimation()
  self.CommonOutGeneration = (self.CommonOutGeneration or 0) + 1
  local Generation = self.CommonOutGeneration
  local Loop = 1
  if TargetState == AnimationPlayState.Common_Loop then
    Loop = 0
  end
  local Config = self:GetWidgetAnimationConfig()
  local bAnimationPlaySuccess = false
  local bSkipRoot = false
  local bIsCommonOut = self:IsCommonOutAnimationState(TargetState)
  if bIsCommonOut then
    local HideTransition = self.ControllerHideTransition
    if nil ~= HideTransition and HideTransition.Generation == Generation - 1 then
      HideTransition.Generation = Generation
      StopHideDescendantAnimations(self, HideTransition.Wap, {
        AnimationPlayState.Common_In,
        AnimationPlayState.Common_Loop,
        AnimationPlayState.Common_Out,
        AnimationPlayState.Common_Out_Reverse
      })
    else
      self:StopDescendantStateAnimation(AnimationPlayState.Common_In)
      self:StopDescendantStateAnimation(AnimationPlayState.Common_Loop)
      self:StopDescendantStateAnimation(AnimationPlayState.Common_Out, false)
      self:StopDescendantStateAnimation(AnimationPlayState.Common_Out_Reverse, false)
    end
    self.bRootOutFinished = false
    self.bCommonOutFinalized = false
    self.PendingDescendantOutIds = {}
    if Config.bAutoPlayCommonOut then
      bAnimationPlaySuccess = self:PlayCommonInOutRootAnimation(TargetState, Loop, Generation)
    else
      bSkipRoot = true
    end
  elseif TargetState == AnimationPlayState.Common_In then
    self:StopDescendantStateAnimation(AnimationPlayState.Common_Out, false)
    self:StopDescendantStateAnimation(AnimationPlayState.Common_Out_Reverse, false)
    self.PendingDescendantOutIds = {}
    self.bRootOutFinished = false
    if Config.bAutoPlayCommonIn then
      bAnimationPlaySuccess = self:PlayCommonInOutRootAnimation(TargetState, Loop, Generation)
    else
      bSkipRoot = true
    end
  elseif TargetState == AnimationPlayState.Common_Loop then
    if Config.bAutoPlayCommonLoop then
      bAnimationPlaySuccess = self:PlayCommonInOutRootAnimation(TargetState, Loop, Generation)
    end
  else
    bAnimationPlaySuccess = self:PlayCommonInOutRootAnimation(TargetState, Loop, Generation)
  end
  if bAnimationPlaySuccess then
    self.CurrentInAnimationPlayState = TargetState
  elseif bIsCommonOut then
    self.CurrentInAnimationPlayState = TargetState
  elseif true ~= bIsCommonOut and true ~= bSkipRoot then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayCommonInOutAnimation name : %s TargetState : %s Failed", tostring(self.WidgetName), tostring(TargetState))
  end
  WapTrace("STATE name=%s Target=%s IncludeDesc=%s Success=%s SkipRoot=%s Gen=%s AutoIn=%s AutoLoop=%s AutoOut=%s Show=%s", tostring(self.WidgetName), tostring(TargetState), tostring(bIncludeDescendants), tostring(bAnimationPlaySuccess), tostring(bSkipRoot), tostring(Generation), tostring(Config.bAutoPlayCommonIn), tostring(Config.bAutoPlayCommonLoop), tostring(Config.bAutoPlayCommonOut), tostring(self.bIsShow))
  if bIncludeDescendants then
    self:PlayDescendantStateAnimation(TargetState, Loop)
  end
  if TargetState == AnimationPlayState.Common_In and true ~= bAnimationPlaySuccess then
    WapTrace("STATE_SKIP_IN name=%s SkipRoot=%s Detail=common in did not start, run Common_In_OnAnimationEnd now", tostring(self.WidgetName), tostring(bSkipRoot))
    self.CurrentInAnimationPlayState = AnimationPlayState.Common_In
    self:Common_In_OnAnimationEnd()
  elseif bIsCommonOut and true ~= bAnimationPlaySuccess then
    WapTrace("STATE_SKIP_OUT name=%s Target=%s Detail=root out did not start, run the end hook and wait for descendants", tostring(self.WidgetName), tostring(TargetState))
    self:Common_Out_OnAnimationEnd(Generation)
  elseif false == bAnimationPlaySuccess and true ~= bSkipRoot and true ~= bIsCommonOut then
    WapTrace("STATE_INSTANT_END name=%s Target=%s Detail=root play failed, end callback runs immediately", tostring(self.WidgetName), tostring(TargetState))
    local Fun = self[TargetState .. "_OnAnimationEnd"]
    if nil ~= Fun then
      Fun(self)
    end
  end
end

function GameSubModuleControllerBase:PlayCommonStateAnimation(TargetState, bIncludeDescendants)
  return self:PlayCommonInOutAnimation(TargetState, {bIncludeDescendants = bIncludeDescendants})
end

function GameSubModuleControllerBase:StopCurrentRootStateAnimation()
  if self.CurrentInAnimationPlayState ~= AnimationPlayState.None then
    WapTrace("STOP_ROOT name=%s State=%s Detail=stop only the root's current common animation", tostring(self.WidgetName), tostring(self.CurrentInAnimationPlayState))
    self:StopUserWidgetAnimation(self.WidgetBP, self.CurrentInAnimationPlayState)
    self.CurrentInAnimationPlayState = AnimationPlayState.None
  end
end

function GameSubModuleControllerBase:StopCurrentStateAnimation()
  self:StopCurrentRootStateAnimation()
end

function GameSubModuleControllerBase:RegisterCommonInAnimationEndDelegate(LuaObject, Callback, ...)
  return self._commonInEndDelegate:Register(LuaObject, Callback, ...)
end

function GameSubModuleControllerBase:RegisterCommonOutAnimationEndDelegate(LuaObject, Callback, ...)
  return self._commonOutEndDelegate:Register(LuaObject, Callback, ...)
end

function GameSubModuleControllerBase:UnRegisterCommonInAnimationEndDelegate(HandleID)
  if self._commonInEndDelegate ~= nil then
    self._commonInEndDelegate:UnRegister(HandleID)
  end
end

function GameSubModuleControllerBase:UnRegisterCommonOutAnimationEndDelegate(HandleID)
  if self._commonOutEndDelegate ~= nil then
    self._commonOutEndDelegate:UnRegister(HandleID)
  end
end

function GameSubModuleControllerBase:OnAnimationInputDisableEvent()
  self:OnControllerFadeInAnimationEnd()
end

function GameSubModuleControllerBase:OnControllerFadeInAnimationEnd()
  if self.bOnControllerFadeInAnimationEndCalled then
    return
  end
  self.bOnControllerFadeInAnimationEndCalled = true
  if self.ParentSubModule ~= nil then
    self.ParentSubModule:OnControllerFadeInAnimationEnd(self.WidgetName, self.ControllerID, self.SystemFunctionType)
  end
end

function GameSubModuleControllerBase:Common_In_OnAnimationEnd()
  WapTrace("IN_END name=%s Show=%s State=%s", tostring(self.WidgetName), tostring(self.bIsShow), tostring(self.CurrentInAnimationPlayState))
  local EndContext = self.AnimationEndContext
  if nil ~= EndContext and (EndContext.bCurrentPlayback ~= true or EndContext.Reason == "Replaced") then
    return
  end
  self:OnControllerFadeInAnimationEnd()
  if true ~= self.bAnimationUnInitializing and (nil == EndContext or EndContext.Reason == "Completed") and self.bIsShow == true and self.CurrentInAnimationPlayState == AnimationPlayState.Common_In then
    self.CurrentInAnimationPlayState = AnimationPlayState.None
    local Config = self:GetWidgetAnimationConfig()
    if Config.bAutoPlayCommonLoop then
      WapTrace("IN_TO_LOOP name=%s Detail=root in ended while still shown, play root loop only", tostring(self.WidgetName))
      self:PlayCommonStateAnimation(AnimationPlayState.Common_Loop, false)
    else
      WapTrace("IN_NO_LOOP name=%s Detail=auto loop is off", tostring(self.WidgetName))
    end
  else
    WapTrace("IN_END_SKIP_LOOP name=%s Show=%s State=%s", tostring(self.WidgetName), tostring(self.bIsShow), tostring(self.CurrentInAnimationPlayState))
  end
  if self._commonInEndDelegate then
    self._commonInEndDelegate:Broadcast(self)
  end
end

function GameSubModuleControllerBase:OnDescendantStateAnimationEnd(AnimationName, PlayBackId, Generation)
  WapTrace("DESCENDANT_END name=%s Anim=%s Id=%s Gen=%s CurrentGen=%s", tostring(self.WidgetName), tostring(AnimationName), tostring(PlayBackId), tostring(Generation), tostring(self.CommonOutGeneration))
  if self.PendingDescendantOutIds ~= nil and self.PendingDescendantOutIds[PlayBackId] ~= nil then
    self.PendingDescendantOutIds[PlayBackId] = nil
    self:TryFinishCommonOut()
  end
end

function GameSubModuleControllerBase:TryFinishCommonOut()
  if self.bIsShow == true or not self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
    WapTrace("OUT_WAIT name=%s Show=%s State=%s Detail=hide is not in an out state", tostring(self.WidgetName), tostring(self.bIsShow), tostring(self.CurrentInAnimationPlayState))
    return
  end
  if true ~= self.bRootOutFinished then
    WapTrace("OUT_WAIT name=%s Detail=root out has not finished", tostring(self.WidgetName))
    return
  end
  if self.PendingDescendantOutIds ~= nil and nil ~= next(self.PendingDescendantOutIds) then
    if nil ~= _SP.UIManager and true == _SP.UIManager.bEnableUIDebug then
      local PendingCount = 0
      for _ in pairs(self.PendingDescendantOutIds) do
        PendingCount = PendingCount + 1
      end
      WapTrace("OUT_WAIT name=%s Pending=%s Detail=descendant out is still playing", tostring(self.WidgetName), tostring(PendingCount))
    end
    return
  end
  WapTrace("OUT_FINISH name=%s Detail=root and descendants are done, collapse widget", tostring(self.WidgetName))
  self.bRootOutFinished = false
  self:FinishCommonOutNow()
end

function GameSubModuleControllerBase:Common_Out_OnAnimationEnd(Generation)
  local EndContext = self.AnimationEndContext
  if nil ~= EndContext then
    if EndContext.bCurrentPlayback ~= true or EndContext.Reason == "Replaced" then
      WapTrace("OUT_END_STALE name=%s Id=%s Reason=%s Detail=end delivered without changing current state", tostring(self.WidgetName), tostring(EndContext.PlaybackId), tostring(EndContext.Reason))
      return
    end
    Generation = EndContext.Generation
  end
  WapTrace("OUT_END name=%s Gen=%s CurrentGen=%s Show=%s State=%s", tostring(self.WidgetName), tostring(Generation), tostring(self.CommonOutGeneration), tostring(self.bIsShow), tostring(self.CurrentInAnimationPlayState))
  if nil ~= Generation and Generation ~= self.CommonOutGeneration then
    WapTrace("OUT_END_DROP name=%s Detail=stale generation", tostring(self.WidgetName))
    return
  end
  if true == self.bIsShow then
    WapTrace("OUT_END_DROP name=%s Detail=widget is shown again", tostring(self.WidgetName))
    return
  end
  if nil == Generation and not self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
    self.CurrentInAnimationPlayState = AnimationPlayState.Common_Out
  end
  if not self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
    WapTrace("OUT_END_DROP name=%s State=%s Detail=current state is not out", tostring(self.WidgetName), tostring(self.CurrentInAnimationPlayState))
    return
  end
  self.bRootOutFinished = true
  self:TryFinishCommonOut()
end

function GameSubModuleControllerBase:FinishCommonOutNow()
  if self.bCommonOutFinalized == true or true == self.bIsShow or not self:IsCommonOutAnimationState(self.CurrentInAnimationPlayState) then
    return
  end
  self.bCommonOutFinalized = true
  if self.WidgetBP ~= nil then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.UIManager:UILog("GameSubModuleControllerBase:Common_Out_OnAnimationEnd name : %s SetVisibility(UE.ESlateVisibility.Collapsed)", tostring(self.WidgetName))
  self:ResetAllAnimation()
  if self._commonOutEndDelegate then
    self._commonOutEndDelegate:Broadcast(self)
  end
  if nil ~= self.ParentSubModule then
    self.ParentSubModule:OnControllerFadeOutAnimationEnd(self.WidgetName, self.ControllerID, self.SystemFunctionType)
  end
end

function GameSubModuleControllerBase:ResetAllAnimation()
  self:BeginTimerAnimationOperation()
  self.CurrentInAnimationPlayState = AnimationPlayState.None
  local ViewModel = self:GetAnimationViewModel()
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if self.CurrentPlayAnimationHandleIDMap ~= nil then
    for WidgetBP, KeyNames in pairs(self.CurrentPlayAnimationHandleIDMap) do
      for AnimationName, handleId in pairs(KeyNames) do
        local info = self:GetAnimationEndInfo(handleId, WidgetBP, AnimationName)
        if info and info.AnimationEndType == ConstAnimationEndType.ByTimer then
          self:StopTimerAnimationPlayback(info)
        elseif info and info.bPlaybackByCpp == true and nil ~= Wap and nil ~= info.WidgetBP then
          Wap:StopUserWidgetAnimation(info.WidgetBP:GetWorld(), handleId, info.WidgetBP, info.AnimationName)
        elseif nil ~= ViewModel then
          ViewModel:StopCheck_AnimationPlay(handleId)
        end
      end
    end
  end
  self.CurrentPlayAnimationHandleIDMap = {}
  self.AnimationEndTypeCache = {}
  self.InfiniteAnimationEndTypeCache = {}
  self.AnimationHandleTypeMap = {}
  self.AnimationTimerHandleByPlaybackId = {}
  self.PausedAnimationInfoCache = {}
  self.TimerPausedAnimationInfoCache = {}
  self:StopRemainingTimerAnimationPlaybacks()
  self:EndTimerAnimationOperation()
end

function GameSubModuleControllerBase:PlayAnimation(_AnimationName, _StartAtTime, _NumLoopsToPlay, _PlayMode, _PlaybackSpeed, _bRestoreState, _EventName)
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = _AnimationName or "",
    EventName = _EventName,
    AnimationParams = {
      StartAtTime = _StartAtTime or 0,
      NumLoopsToPlay = _NumLoopsToPlay or 1,
      PlayMode = _PlayMode or 0,
      RestoreState = _bRestoreState or false,
      PlaybackSpeed = _PlaybackSpeed or 1
    }
  }
  return self:PlayUserWidgetAnimation(args)
end

function GameSubModuleControllerBase:InternalClearAnimationKey(WidgetBP, AnimationName, ViewModel)
  local bucket = WidgetBP and self.CurrentPlayAnimationHandleIDMap[WidgetBP]
  local oldId = bucket and bucket[AnimationName]
  if nil == oldId then
    return
  end
  WapTrace("CLEAR_PREV name=%s Widget=%s Anim=%s Id=%s Detail=replay stops the unfinished playback", tostring(self.WidgetName), nil ~= WidgetBP and WidgetBP:GetName() or "nil", tostring(AnimationName), tostring(oldId))
  local info = self:GetAnimationEndInfo(oldId, WidgetBP, AnimationName)
  if not info then
    bucket[AnimationName] = nil
    return
  end
  local stopWidget = info.WidgetBP or WidgetBP
  if info.AnimationEndType == ConstAnimationEndType.ByTimer then
    self:StopTimerAnimationPlayback(info)
    return
  elseif info.bPlaybackByCpp == true and nil ~= _SP.UIManager.WidgetAnimationPlayer then
    local World = stopWidget and stopWidget:GetWorld() or nil
    _SP.UIManager.WidgetAnimationPlayer:StopUserWidgetAnimation(World, oldId, stopWidget, info.AnimationName or AnimationName)
  elseif nil ~= ViewModel then
    ViewModel:StopCheck_AnimationPlay(oldId)
  end
  if self.CurrentPlayAnimationHandleIDMap[stopWidget] then
    self.CurrentPlayAnimationHandleIDMap[stopWidget][info.AnimationName or AnimationName] = nil
  end
  if self.AnimationHandleTypeMap[stopWidget] then
    self.AnimationHandleTypeMap[stopWidget][info.AnimationName or AnimationName] = nil
  end
  bucket[AnimationName] = nil
  self.AnimationEndTypeCache[oldId] = nil
  if self.PausedAnimationInfoCache then
    self.PausedAnimationInfoCache[oldId] = nil
  end
end

function GameSubModuleControllerBase:GetAnimationEndInfo(HandleId, WidgetBP, AnimationName)
  if nil == HandleId then
    return nil
  end
  local TypeBucket = nil ~= WidgetBP and self.AnimationHandleTypeMap and self.AnimationHandleTypeMap[WidgetBP] or nil
  if nil ~= TypeBucket and nil ~= AnimationName and true == TypeBucket[AnimationName] then
    local TimerInfo = self.TimerAnimationEndTypeCache and self.TimerAnimationEndTypeCache[HandleId]
    if nil ~= TimerInfo and TimerInfo.WidgetBP == WidgetBP and TimerInfo.AnimationName == AnimationName then
      return TimerInfo
    end
    return self.InfiniteAnimationEndTypeCache and self.InfiniteAnimationEndTypeCache[HandleId] or nil
  elseif nil ~= TypeBucket and nil ~= AnimationName and false == TypeBucket[AnimationName] then
    return self.AnimationEndTypeCache and self.AnimationEndTypeCache[HandleId] or nil
  end
  local TimerCache = self.TimerAnimationEndTypeCache
  if nil ~= TimerCache and nil ~= TimerCache[HandleId] then
    return TimerCache[HandleId]
  end
  if nil ~= self.InfiniteAnimationEndTypeCache and nil ~= self.InfiniteAnimationEndTypeCache[HandleId] then
    return self.InfiniteAnimationEndTypeCache[HandleId]
  end
  return self.AnimationEndTypeCache and self.AnimationEndTypeCache[HandleId] or nil
end

function GameSubModuleControllerBase:ClearPlayAnimationHandleByTimerId(TimerHandleId, bStopPlayback, bClearTimer)
  local Info = nil ~= TimerHandleId and self.TimerAnimationEndTypeCache[TimerHandleId]
  if nil == Info then
    return
  end
  self.TimerAnimationEndTypeCache[TimerHandleId] = nil
  local ViewModel = self:GetAnimationViewModel()
  if false ~= bClearTimer and nil ~= ViewModel then
    ViewModel:ClearTimer(TimerHandleId)
  end
  local WidgetBP = Info.WidgetBP
  local Bucket = nil ~= WidgetBP and self.CurrentPlayAnimationHandleIDMap[WidgetBP]
  if nil ~= Bucket and Bucket[Info.AnimationName] == TimerHandleId then
    Bucket[Info.AnimationName] = nil
    if self.AnimationHandleTypeMap[WidgetBP] then
      self.AnimationHandleTypeMap[WidgetBP][Info.AnimationName] = nil
    end
  end
  self.TimerPausedAnimationInfoCache[TimerHandleId] = nil
  if false ~= bStopPlayback then
    self:StopTimerAnimationPlayback(Info)
  end
  return Info
end

function GameSubModuleControllerBase:MarkTimerAnimationPlaybackFinished(TimerHandleId, PlaybackId, bCancelled)
  local Info = nil ~= PlaybackId and self.TimerAnimationPlaybackCache[PlaybackId] or nil ~= TimerHandleId and self.TimerAnimationEndTypeCache[TimerHandleId]
  if nil ~= Info and (nil == PlaybackId or Info.PlaybackId == PlaybackId) then
    local Id = Info.PlaybackId
    if nil ~= Id then
      self.AnimationTimerHandleByPlaybackId[Id] = nil
      self.TimerAnimationPlaybackCache[Id] = nil
    end
    Info.PlaybackId = nil
    if true == bCancelled and nil ~= TimerHandleId then
      self:CompleteTimerAnimation(TimerHandleId, false, "Cancelled")
    end
  end
end

function GameSubModuleControllerBase:BeginTimerAnimationOperation()
  self.TimerAnimationOperationDepth = (self.TimerAnimationOperationDepth or 0) + 1
end

function GameSubModuleControllerBase:EndTimerAnimationOperation()
  self.TimerAnimationOperationDepth = self.TimerAnimationOperationDepth - 1
  if 0 ~= self.TimerAnimationOperationDepth or self.bDispatchingTimerAnimationCompletions and not self.bAnimationUnInitializing then
    return
  end
  local bWasDispatching = self.bDispatchingTimerAnimationCompletions
  self.bDispatchingTimerAnimationCompletions = true
  self.TimerAnimationCompletionIndex = self.TimerAnimationCompletionIndex or 1
  local Pending = self.PendingTimerAnimationCompletions or {}
  while self.TimerAnimationCompletionIndex <= #Pending do
    local Entry = Pending[self.TimerAnimationCompletionIndex]
    self.TimerAnimationCompletionIndex = self.TimerAnimationCompletionIndex + 1
    self:DispatchTimerAnimationCompletion(Entry.Info, Entry.ViewModel)
  end
  if not bWasDispatching then
    self.PendingTimerAnimationCompletions = {}
    self.TimerAnimationCompletionIndex = 1
  end
  self.bDispatchingTimerAnimationCompletions = bWasDispatching
end

local function InvokeTimerAnimationEnd(Controller, Info, ViewModel)
  if Info.LuaObject ~= nil and type(Info.Callback) == "function" then
    Info.Callback(Info.LuaObject, UnpackEventArgs(Info.CallbackParams))
  elseif "function" == type(Info.EndFunction) then
    Info.EndFunction(Controller, UnpackEventArgs(Info.EventVarArgs))
  elseif nil ~= ViewModel then
    ViewModel:ExecuteVMEvent(Controller.ControllerID, Info.EventName, UnpackEventArgs(Info.EventVarArgs))
  end
end

function GameSubModuleControllerBase:DispatchTimerAnimationCompletion(Info, ViewModel)
  if Info.bEndDispatched == true then
    return
  end
  Info.bEndDispatched = true
  local Bucket = self.CurrentPlayAnimationHandleIDMap and self.CurrentPlayAnimationHandleIDMap[Info.WidgetBP]
  local CurrentId = Bucket and Bucket[Info.AnimationName]
  local PreviousContext = self.AnimationEndContext
  self.AnimationEndContext = {
    PlaybackId = Info.PlaybackIdentity,
    AnimationName = Info.AnimationName,
    Generation = Info.Generation,
    Reason = Info.EndReason or "Completed",
    bCurrentPlayback = (nil == CurrentId or CurrentId == Info.TimerHandleId) and Info.ControllerLifecycleGeneration == self.AnimationLifecycleGeneration and (Info.Generation == nil or Info.Generation == self.CommonOutGeneration)
  }
  local bOk, Error = xpcall(InvokeTimerAnimationEnd, debug.traceback, self, Info, ViewModel)
  self.AnimationEndContext = PreviousContext
  if not bOk then
    _SP.Logger.LogError("[TimerAnimation] completion failed Controller=%s Animation=%s: %s", tostring(self.ControllerID), tostring(Info.AnimationName), tostring(Error))
  end
end

function GameSubModuleControllerBase:CompleteTimerAnimation(TimerHandleId, bStopPlayback, Reason)
  local ViewModel = self:GetAnimationViewModel()
  local Info = self:ClearPlayAnimationHandleByTimerId(TimerHandleId, bStopPlayback)
  if nil == Info then
    return false
  end
  Info.EndReason = Reason or self.bAnimationUnInitializing and "UnInitialize" or "Completed"
  self.PendingTimerAnimationCompletions = self.PendingTimerAnimationCompletions or {}
  table.insert(self.PendingTimerAnimationCompletions, {Info = Info, ViewModel = ViewModel})
  if 0 == (self.TimerAnimationOperationDepth or 0) then
    self:BeginTimerAnimationOperation()
    self:EndTimerAnimationOperation()
  end
  return true
end

function GameSubModuleControllerBase:CompleteAllTimerAnimations()
  self:BeginTimerAnimationOperation()
  local Ids = {}
  for Id in pairs(self.TimerAnimationEndTypeCache) do
    Ids[#Ids + 1] = Id
  end
  table.sort(Ids)
  for _, Id in ipairs(Ids) do
    self:CompleteTimerAnimation(Id)
  end
  self:EndTimerAnimationOperation()
end

function GameSubModuleControllerBase:StopTimerAnimationPlayback(Info)
  local TimerId = Info.TimerHandleId
  local WidgetBP = Info.WidgetBP
  local ActiveId = TimerId or Info.PlaybackId
  local Bucket = nil ~= WidgetBP and self.CurrentPlayAnimationHandleIDMap[WidgetBP]
  if nil ~= Bucket and Bucket[Info.AnimationName] == ActiveId then
    Bucket[Info.AnimationName] = nil
    if self.AnimationHandleTypeMap[WidgetBP] then
      self.AnimationHandleTypeMap[WidgetBP][Info.AnimationName] = nil
    end
  end
  local PlaybackId = Info.PlaybackId
  if nil ~= PlaybackId then
    self.TimerAnimationPlaybackCache[PlaybackId] = nil
    self.AnimationTimerHandleByPlaybackId[PlaybackId] = nil
    self.InfiniteAnimationEndTypeCache[PlaybackId] = nil
    if nil == TimerId then
      self.PausedAnimationInfoCache[PlaybackId] = nil
    end
    Info.PlaybackId = nil
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    if nil ~= WidgetBP and (nil == WidgetBP.IsValid or WidgetBP:IsValid()) then
      if nil ~= Wap then
        Wap:StopUserWidgetAnimation(WidgetBP:GetWorld(), PlaybackId, WidgetBP, Info.AnimationName)
      else
        UE.USPUIFunctionLibrary.StopUserWidgetAnimation(WidgetBP, Info.AnimationName)
      end
    end
  end
  if nil ~= TimerId then
    self:CompleteTimerAnimation(TimerId, false, "Cancelled")
  end
end

function GameSubModuleControllerBase:StopRemainingTimerAnimationPlaybacks()
  local Infos = {}
  for _, Info in pairs(self.TimerAnimationPlaybackCache) do
    Infos[#Infos + 1] = Info
  end
  for _, Info in ipairs(Infos) do
    self:StopTimerAnimationPlayback(Info)
  end
end

function GameSubModuleControllerBase:ClearPlayAnimationHandleByPlayBackId(PlayBackId, RealPlaybackId)
  if nil == PlayBackId or nil == self.AnimationEndTypeCache then
    return
  end
  local info = self.AnimationEndTypeCache[PlayBackId]
  if nil == info then
    local TimerInfo = self.TimerAnimationPlaybackCache[PlayBackId]
    if nil ~= TimerInfo then
      return self:MarkTimerAnimationPlaybackFinished(TimerInfo.TimerHandleId, PlayBackId, true)
    end
    return
  end
  self.AnimationEndTypeCache[PlayBackId] = nil
  if self.PausedAnimationInfoCache then
    self.PausedAnimationInfoCache[PlayBackId] = nil
  end
  if nil == info.WidgetBP or nil == self.CurrentPlayAnimationHandleIDMap then
    return
  end
  local bucket = self.CurrentPlayAnimationHandleIDMap[info.WidgetBP]
  if nil ~= bucket and bucket[info.AnimationName] == PlayBackId then
    bucket[info.AnimationName] = nil
    if self.AnimationHandleTypeMap[info.WidgetBP] then
      self.AnimationHandleTypeMap[info.WidgetBP][info.AnimationName] = nil
    end
  end
end

function GameSubModuleControllerBase:PlayUserWidgetAnimation(args)
  if self.bAnimationUnInitializing == true then
    return false
  end
  self:BeginTimerAnimationOperation()
  local bSuccess, TimerHandleId = self:InternalPlayUserWidgetAnimation(args)
  self:EndTimerAnimationOperation()
  return bSuccess, TimerHandleId
end

function GameSubModuleControllerBase:InternalPlayUserWidgetAnimation(args)
  if nil == args then
    return false
  end
  if args.bReceiveEndByTimer == true then
    local bPlaySuccess, TimerHandleId = self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
    return true == bPlaySuccess, TimerHandleId
  end
  local WidgetBP = args.WidgetBP
  local AnimationName = args.AnimationName
  local bIsReusable = args.bIsReusable
  local LuaObject = args.LuaObject
  local Callback = args.Callback
  local CallbackParams = args.CallbackParams or {}
  local AnimationParams = args.AnimationParams or {}
  local EventName = args.EventName
  AnimationParams = {
    StartAtTime = AnimationParams.StartAtTime or 0,
    NumLoopsToPlay = AnimationParams.NumLoopsToPlay or 1,
    PlayMode = AnimationParams.PlayMode or 0,
    RestoreState = AnimationParams.RestoreState or false,
    PlaybackSpeed = AnimationParams.PlaybackSpeed or 1,
    StallTimeoutSeconds = AnimationParams.StallTimeoutSeconds
  }
  if nil == WidgetBP then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation WidgetBP is nil")
    return false
  end
  self.CurrentPlayAnimationHandleIDMap[WidgetBP] = self.CurrentPlayAnimationHandleIDMap[WidgetBP] or {}
  local ViewModel = self:GetAnimationViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation ViewModel is nil")
    return false
  end
  local Wap = _SP.UIManager.WidgetAnimationPlayer
  if nil == Wap then
    _SP.Logger.LogError("GameSubModuleControllerBase:PlayUserWidgetAnimation WidgetAnimationPlayer (lt) is nil")
    return false
  end
  local bReplay = nil ~= Wap.BeginSameWidgetCallbackReplay and true == Wap:BeginSameWidgetCallbackReplay(WidgetBP, AnimationName, AnimationParams.NumLoopsToPlay)
  self:InternalClearAnimationKey(WidgetBP, AnimationName, ViewModel)
  if nil ~= Wap.EndCallbackReplay then
    Wap:EndCallbackReplay(bReplay)
  end
  local wArgs = {
    ViewModelID = ViewModel.ViewModelID,
    ControllerID = self.ControllerID,
    Controller = self,
    Widget = WidgetBP,
    WidgetBP = WidgetBP,
    MainWidget = args.MainWidget or self.WidgetBP,
    AnimationName = AnimationName,
    EventName = EventName,
    EventVarArgs = args.EventVarArgs,
    LuaObject = LuaObject,
    Callback = Callback,
    CallbackParams = CallbackParams,
    AnimationGeneration = args.AnimationGeneration,
    AnimationParams = AnimationParams
  }
  local bPlaySuccess, playBackId = Wap:PlayUserWidgetAnimation(wArgs)
  if true ~= bPlaySuccess then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation failed selfWidgetName : %s AnimationName : %s", tostring(self.WidgetName), tostring(AnimationName))
    return false
  end
  _SP.UIManager:UILog("GameSubModuleControllerBase:PlayUserWidgetAnimation name : %s AnimationName : %s PlayBackId : %s", tostring(self.WidgetName), tostring(AnimationName), tostring(playBackId))
  self.CurrentPlayAnimationHandleIDMap[WidgetBP][AnimationName] = playBackId
  self.AnimationEndTypeCache[playBackId] = {
    AnimationEndType = ConstAnimationEndType.ByEvent,
    bPlaybackByCpp = true,
    AnimationName = args.AnimationName,
    WidgetBP = WidgetBP,
    bIsReusable = args.bIsReusable,
    LuaObject = args.LuaObject,
    Callback = args.Callback,
    CallbackParams = args.CallbackParams or {},
    AnimationParams = AnimationParams,
    EventName = args.EventName
  }
  self.AnimationHandleTypeMap[WidgetBP] = self.AnimationHandleTypeMap[WidgetBP] or {}
  self.AnimationHandleTypeMap[WidgetBP][AnimationName] = false
  return true
end

function GameSubModuleControllerBase:StopAnimation(AnimationName)
  self:BeginTimerAnimationOperation()
  if nil == AnimationName then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:StopAnimation AnimationName is nil")
    self:EndTimerAnimationOperation()
    return
  end
  WapTrace("STOP name=%s Anim=%s State=%s", tostring(self.WidgetName), tostring(AnimationName), tostring(self.CurrentInAnimationPlayState))
  self:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
  if AnimationName == AnimationPlayState.Common_In or AnimationName == AnimationPlayState.Common_Loop or AnimationName == AnimationPlayState.Common_Out or AnimationName == AnimationPlayState.Common_Out_Reverse then
    self:StopDescendantStateAnimation(AnimationName, false)
  end
  self:EndTimerAnimationOperation()
end

function GameSubModuleControllerBase:StopUserWidgetAnimation(WidgetBP, AnimationName)
  self:BeginTimerAnimationOperation()
  if not WidgetBP or not AnimationName then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:StopUserWidgetAnimation WidgetBP is nil or Animation is nil")
    self:EndTimerAnimationOperation()
    return
  end
  local HandleId = self.CurrentPlayAnimationHandleIDMap[WidgetBP] and self.CurrentPlayAnimationHandleIDMap[WidgetBP][AnimationName]
  WapTrace("STOP_WIDGET name=%s Widget=%s Anim=%s Id=%s", tostring(self.WidgetName), WidgetBP:GetName(), tostring(AnimationName), tostring(HandleId))
  if nil == HandleId then
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    if nil ~= Wap then
      local CancelledIds = Wap:StopUserWidgetAnimation(WidgetBP:GetWorld(), nil, WidgetBP, AnimationName)
      if type(CancelledIds) == "table" then
        for _, PlayBackId in ipairs(CancelledIds) do
          self:ClearPlayAnimationHandleByPlayBackId(PlayBackId)
        end
      end
    else
      UE.USPUIFunctionLibrary.StopUserWidgetAnimation(WidgetBP, AnimationName)
    end
    self:EndTimerAnimationOperation()
    return
  end
  local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule:GetViewModel()
  _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:StopUserWidgetAnimation selfName : %s AnimationName : %s id : %s", tostring(self.WidgetName), tostring(AnimationName), tostring(HandleId))
  self:InternalClearAnimationKey(WidgetBP, AnimationName, ViewModel)
  self:EndTimerAnimationOperation()
end

function GameSubModuleControllerBase:PauseAnimationEvent(_AnimationName)
  if not self.WidgetBP then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent WidgetBP is nil")
    return false
  end
  if not self.CurrentPlayAnimationHandleIDMap[self.WidgetBP] then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent CurrentPlayAnimationHandleIDMap is nil")
    return false
  end
  local AnimationHandleId = self.CurrentPlayAnimationHandleIDMap[self.WidgetBP][_AnimationName]
  if not AnimationHandleId then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent Animation[%s] HandleId not found", tostring(_AnimationName))
    return false
  end
  local ActiveInfo = self:GetAnimationEndInfo(AnimationHandleId, self.WidgetBP, _AnimationName)
  local ActivePausedCache = ActiveInfo and ActiveInfo.TimerHandleId ~= nil and self.TimerPausedAnimationInfoCache or self.PausedAnimationInfoCache
  if ActivePausedCache[AnimationHandleId] then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent Animation[%s] is already paused", tostring(_AnimationName))
    return false
  end
  local ViewModel = self:GetAnimationViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent ViewModel is nil")
    return false
  end
  local CurrentPlayTime = 0
  local AnimationInfo = self:GetAnimationEndInfo(AnimationHandleId, self.WidgetBP, _AnimationName)
  if not AnimationInfo then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent No AnimationInfo found for animation[%s]", tostring(_AnimationName))
    return false
  end
  local AnimationEndType = AnimationInfo.AnimationEndType or ConstAnimationEndType.ByEvent
  local bPauseSuccess = true
  local TimerElapsed = 0
  if AnimationInfo.AnimationEndType == ConstAnimationEndType.ByTimer then
    local PlaybackId = AnimationInfo.PlaybackId
    if nil ~= _SP.UIManager.WidgetAnimationPlayer and nil ~= PlaybackId then
      CurrentPlayTime, bPauseSuccess = _SP.UIManager.WidgetAnimationPlayer:PauseUserWidgetAnimation(self.WidgetBP:GetWorld(), PlaybackId)
      if not CurrentPlayTime then
        CurrentPlayTime = 0
      end
    else
      CurrentPlayTime = AnimationInfo.TimerHandleId ~= nil and (ViewModel:GetElapsedTimeByTimerID(AnimationInfo.TimerHandleId) or 0) or 0
      bPauseSuccess = true
    end
    if AnimationInfo.TimerHandleId ~= nil then
      TimerElapsed = ViewModel:GetElapsedTimeByTimerID(AnimationInfo.TimerHandleId) or 0
    end
  elseif AnimationInfo.bPlaybackByCpp == true and nil ~= _SP.UIManager.WidgetAnimationPlayer then
    CurrentPlayTime, bPauseSuccess = _SP.UIManager.WidgetAnimationPlayer:PauseUserWidgetAnimation(self.WidgetBP:GetWorld(), AnimationHandleId)
    if not CurrentPlayTime then
      CurrentPlayTime = 0
    end
  else
    UE.USPUIFunctionLibrary.StopUserWidgetAnimation(self.WidgetBP, _AnimationName)
    if AnimationEndType == ConstAnimationEndType.ByEvent then
      ViewModel:StopCheck_AnimationPlay(AnimationHandleId)
    else
      CurrentPlayTime = ViewModel:GetElapsedTimeByTimerID(AnimationHandleId) or 0
      ViewModel:ClearTimer(AnimationHandleId)
    end
  end
  if true ~= bPauseSuccess then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PauseAnimationEvent failed Animation[%s]", tostring(_AnimationName))
    return false
  end
  if AnimationEndType == ConstAnimationEndType.ByTimer and AnimationInfo.TimerHandleId ~= nil then
    ViewModel:PauseTimerByHandleID(AnimationInfo.TimerHandleId)
  end
  local PausedAnimationCache = AnimationInfo.TimerHandleId ~= nil and self.TimerPausedAnimationInfoCache or self.PausedAnimationInfoCache
  PausedAnimationCache[AnimationHandleId] = {
    CurrentPlayTime = CurrentPlayTime,
    AnimationEndType = AnimationEndType,
    bIsReusable = AnimationInfo.bIsReusable,
    LuaObject = AnimationInfo.LuaObject,
    Callback = AnimationInfo.Callback,
    CallbackParams = AnimationInfo.CallbackParams or {},
    EventVarArgs = AnimationInfo.EventVarArgs or {},
    AnimationParams = AnimationInfo.AnimationParams or {},
    EventName = AnimationInfo.EventName,
    TimerRemainingDuration = nil ~= AnimationInfo.TimerDuration and math.max(0, AnimationInfo.TimerDuration - TimerElapsed) or nil
  }
  _SP.UIManager:UILog("GameSubModuleControllerBase:PauseAnimationEvent name : %s AnimationName : %s CurrentPlayTime : %s", tostring(self.WidgetName), tostring(_AnimationName), tostring(CurrentPlayTime))
  return true
end

function GameSubModuleControllerBase:ResumeAnimationEvent(_AnimationName)
  if not self.WidgetBP then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent WidgetBP is nil")
    return false
  end
  local ViewModel = self:GetAnimationViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent ViewModel is nil")
    return false
  end
  if not self.CurrentPlayAnimationHandleIDMap[self.WidgetBP] then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent No animation handle found for animation[%s]", tostring(_AnimationName))
    return false
  end
  local AnimationHandleId = self.CurrentPlayAnimationHandleIDMap[self.WidgetBP][_AnimationName]
  if not AnimationHandleId then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent Animation[%s] HandleId not found", tostring(_AnimationName))
    return false
  end
  local AnimationInfo = self:GetAnimationEndInfo(AnimationHandleId, self.WidgetBP, _AnimationName)
  local PausedCache = self.PausedAnimationInfoCache
  if nil ~= AnimationInfo and nil ~= AnimationInfo.TimerHandleId then
    PausedCache = self.TimerPausedAnimationInfoCache
  end
  local PausedInfo = PausedCache and PausedCache[AnimationHandleId] or nil
  if not PausedInfo then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent No paused info found for animation[%s]", tostring(_AnimationName))
    return false
  end
  local EffectiveAnimationEndType = AnimationInfo and AnimationInfo.AnimationEndType or PausedInfo.AnimationEndType
  local bResumeSuccess = false
  if EffectiveAnimationEndType == ConstAnimationEndType.ByTimer then
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    bResumeSuccess = nil ~= AnimationInfo
    if nil ~= AnimationInfo.PlaybackId then
      bResumeSuccess = bResumeSuccess and false
    end
    if bResumeSuccess and nil ~= AnimationInfo.TimerHandleId then
      ViewModel:ContinueTimerByHandleID(AnimationInfo.TimerHandleId)
    end
  elseif AnimationInfo and AnimationInfo.bPlaybackByCpp == true and nil ~= _SP.UIManager.WidgetAnimationPlayer then
    bResumeSuccess = _SP.UIManager.WidgetAnimationPlayer:ResumeUserWidgetAnimation(self.WidgetBP:GetWorld(), AnimationHandleId) ~= false
  elseif PausedInfo.AnimationEndType == ConstAnimationEndType.ByEvent then
    bResumeSuccess = true == self:PlayAnimation(_AnimationName, PausedInfo.CurrentPlayTime, PausedInfo.AnimationParams.NumLoopsToPlay, PausedInfo.AnimationParams.PlayMode, PausedInfo.AnimationParams.PlaybackSpeed or 1, PausedInfo.AnimationParams.RestoreState or false, PausedInfo.EventName)
  else
    bResumeSuccess = true == self:PlayAnimation_ReceiveEndByTimer(_AnimationName, PausedInfo.CurrentPlayTime, PausedInfo.AnimationParams.NumLoopsToPlay, PausedInfo.AnimationParams.PlayMode, PausedInfo.AnimationParams.PlaybackSpeed or 1, PausedInfo.AnimationParams.RestoreState or false, PausedInfo.EventName)
  end
  if true ~= bResumeSuccess then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:ResumeAnimationEvent failed Animation[%s]", tostring(_AnimationName))
    return false
  end
  PausedCache[AnimationHandleId] = nil
  return true
end

function GameSubModuleControllerBase:PlayAnimation_ReceiveEndByTimer(_AnimationName, _StartAtTime, _NumLoopsToPlay, _PlayMode, _PlaybackSpeed, _bRestoreState, _EventName, ...)
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = _AnimationName or "",
    EventName = _EventName,
    EventVarArgs = table.pack(...),
    AnimationParams = {
      StartAtTime = _StartAtTime or 0,
      NumLoopsToPlay = _NumLoopsToPlay or 1,
      PlayMode = _PlayMode or 0,
      RestoreState = _bRestoreState or false,
      PlaybackSpeed = _PlaybackSpeed or 1
    }
  }
  return self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
end

function GameSubModuleControllerBase:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
  if self.bAnimationUnInitializing == true then
    return false
  end
  self:BeginTimerAnimationOperation()
  local bSuccess, TimerHandleId = self:InternalPlayUserWidgetAnimation_ReceiveEndByTimer(args)
  self:EndTimerAnimationOperation()
  return bSuccess, TimerHandleId
end

function GameSubModuleControllerBase:InternalPlayUserWidgetAnimation_ReceiveEndByTimer(args)
  if nil == args then
    return false
  end
  local WidgetBP = args.WidgetBP or self.WidgetBP
  local AnimationName = args.AnimationName or ""
  local AnimationParams = args.AnimationParams or {}
  AnimationParams = {
    StartAtTime = AnimationParams.StartAtTime or 0,
    NumLoopsToPlay = AnimationParams.NumLoopsToPlay or 1,
    PlayMode = AnimationParams.PlayMode or 0,
    RestoreState = AnimationParams.RestoreState or false,
    PlaybackSpeed = AnimationParams.PlaybackSpeed or 1,
    StallTimeoutSeconds = AnimationParams.StallTimeoutSeconds
  }
  if nil == WidgetBP then
    return false
  end
  local ViewModel = self:GetAnimationViewModel()
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  if nil == ViewModel or nil == Wap then
    return false
  end
  self.CurrentPlayAnimationHandleIDMap[WidgetBP] = self.CurrentPlayAnimationHandleIDMap[WidgetBP] or {}
  self:InternalClearAnimationKey(WidgetBP, AnimationName, ViewModel)
  local wArgs = {
    ViewModelID = ViewModel.ViewModelID,
    ControllerID = self.ControllerID,
    Widget = WidgetBP,
    WidgetBP = WidgetBP,
    MainWidget = args.MainWidget or self.WidgetBP,
    AnimationName = AnimationName,
    EventName = args.EventName,
    EventVarArgs = args.EventVarArgs,
    LuaObject = args.LuaObject,
    Callback = args.Callback,
    CallbackParams = args.CallbackParams or {},
    AnimationGeneration = args.AnimationGeneration,
    TimerOwner = self,
    AnimationParams = AnimationParams
  }
  local bPlaySuccess, PlaybackId, TimerDuration = Wap:PlayUserWidgetAnimationByTimer(wArgs)
  if true ~= bPlaySuccess or nil == PlaybackId or PlaybackId < 0 then
    return false
  end
  if AnimationParams.NumLoopsToPlay <= 0 then
    self.CurrentPlayAnimationHandleIDMap[WidgetBP][AnimationName] = PlaybackId
    self.AnimationHandleTypeMap[WidgetBP] = self.AnimationHandleTypeMap[WidgetBP] or {}
    self.AnimationHandleTypeMap[WidgetBP][AnimationName] = true
    self.InfiniteAnimationEndTypeCache[PlaybackId] = {
      AnimationEndType = ConstAnimationEndType.ByTimer,
      bPlaybackByCpp = true,
      PlaybackId = PlaybackId,
      TimerHandleId = nil,
      AnimationName = AnimationName,
      WidgetBP = WidgetBP,
      AnimationParams = AnimationParams,
      EventName = args.EventName,
      EventVarArgs = args.EventVarArgs or {}
    }
    return true
  end
  local Duration = tonumber(args.TimerDurationOverride)
  if nil == Duration then
    Duration = tonumber(TimerDuration) or 0
  end
  local EventName = args.EventName
  if nil == EventName or "" == EventName then
    if WidgetBP == (args.MainWidget or self.WidgetBP) then
      EventName = AnimationName .. "_OnAnimationEnd"
    else
      EventName = WidgetBP:GetName() .. "_" .. AnimationName .. "_OnAnimationEnd"
    end
    if AnimationName == AnimationPlayState.Common_Out_Reverse then
      EventName = AnimationPlayState.Common_Out .. "_OnAnimationEnd"
    end
  end
  local Info = {
    AnimationEndType = ConstAnimationEndType.ByTimer,
    PlaybackId = PlaybackId,
    PlaybackIdentity = PlaybackId,
    ControllerLifecycleGeneration = self.AnimationLifecycleGeneration,
    Generation = args.AnimationGeneration,
    EndFunction = self[EventName],
    TimerHandleId = nil,
    AnimationName = AnimationName,
    WidgetBP = WidgetBP,
    bIsReusable = args.bIsReusable,
    LuaObject = args.LuaObject,
    Callback = args.Callback,
    CallbackParams = table.pack(UnpackEventArgs(args.CallbackParams)),
    AnimationParams = AnimationParams,
    EventName = EventName,
    EventVarArgs = table.pack(UnpackEventArgs(args.EventVarArgs)),
    TimerDuration = Duration
  }
  local TimerHandleId
  if nil ~= args.LuaObject and type(args.Callback) == "function" then
    TimerHandleId = ViewModel:StartTimer_Callback(Duration, args.LuaObject, args.Callback, args.CallbackParams or {}, PlaybackId)
  else
    TimerHandleId = ViewModel:StartTimer_Event(Duration, self.ControllerID, EventName, UnpackEventArgs(args.EventVarArgs))
  end
  if nil == TimerHandleId then
    local StopWap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    if nil ~= StopWap then
      StopWap:StopUserWidgetAnimation(WidgetBP:GetWorld(), PlaybackId, WidgetBP, AnimationName)
    end
    return false
  end
  Info.TimerHandleId = TimerHandleId
  self.TimerAnimationEndTypeCache[TimerHandleId] = Info
  self.TimerAnimationPlaybackCache[PlaybackId] = Info
  self.AnimationTimerHandleByPlaybackId[PlaybackId] = TimerHandleId
  self.CurrentPlayAnimationHandleIDMap[WidgetBP][AnimationName] = TimerHandleId
  self.AnimationHandleTypeMap[WidgetBP] = self.AnimationHandleTypeMap[WidgetBP] or {}
  self.AnimationHandleTypeMap[WidgetBP][AnimationName] = true
  if nil ~= ViewModel.BindTimerPlaybackId then
    ViewModel:BindTimerPlaybackId(TimerHandleId, PlaybackId)
  elseif nil ~= ViewModel.RegisterTimerPlaybackId then
    ViewModel:RegisterTimerPlaybackId(TimerHandleId, PlaybackId)
  end
  if nil ~= ViewModel.BindTimerController then
    ViewModel:BindTimerController(TimerHandleId, self)
  end
  if nil ~= Wap.BindTimerHandle then
    Wap:BindTimerHandle(PlaybackId, TimerHandleId)
  end
  if Duration <= 0 or Duration ~= Duration or Duration == math.huge or Duration == -math.huge then
    self:CompleteTimerAnimation(TimerHandleId)
  end
  return true, TimerHandleId
end

function GameSubModuleControllerBase:GetOtherSubModule(TargetSubModule)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetOtherSubModule(TargetSubModule)
  end
end

function GameSubModuleControllerBase:GetEnableDebug()
end

function GameSubModuleControllerBase:SetWidgetLuaBindingValue(KeyName, Value)
  self.ViewModel:SetWidgetLuaBindingValue(self.ControllerID, KeyName, Value)
end

function GameSubModuleControllerBase:SetWidgetLuaBindingLocalizedText(KeyName, LocalizeID, LocalizeMark, ...)
  self.ViewModel:SetWidgetLuaBindingLocalizedText(self.ControllerID, KeyName, LocalizeID, LocalizeMark, ...)
end

function GameSubModuleControllerBase:SetWidgetLuaBindingScenarioLocalized(KeyName, ScenarioID)
  self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, KeyName, ScenarioID)
end

function GameSubModuleControllerBase:BindWidgetLuaBindingKeyToTargetKey(Key, TargetKey)
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, Key, TargetKey)
end

function GameSubModuleControllerBase:StopAllUserWidgetAnimationEvent()
  if self.CurrentPlayAnimationHandleIDMap == nil then
    return
  end
  _SP.UIManager:UILog("GameSubModuleControllerBase:StopAllUserWidgetAnimationEvent")
  self:BeginTimerAnimationOperation()
  local ViewModel = not self.ViewModel and self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
  for WidgetBP, KeyNameTbl in pairs(self.CurrentPlayAnimationHandleIDMap) do
    if type(KeyNameTbl) == "table" then
      for AnimationName, handleId in pairs(KeyNameTbl) do
        local info = self:GetAnimationEndInfo(handleId, WidgetBP, AnimationName)
        if info and info.AnimationEndType == ConstAnimationEndType.ByTimer then
          self:StopTimerAnimationPlayback(info)
        elseif info and info.bPlaybackByCpp == true and nil ~= Wap and nil ~= info.WidgetBP then
          Wap:StopUserWidgetAnimation(info.WidgetBP:GetWorld(), handleId, info.WidgetBP, info.AnimationName)
        elseif nil ~= ViewModel then
          ViewModel:StopCheck_AnimationPlay(handleId)
        end
      end
    end
  end
  self.CurrentPlayAnimationHandleIDMap = {}
  self.AnimationEndTypeCache = {}
  self.InfiniteAnimationEndTypeCache = {}
  self.AnimationHandleTypeMap = {}
  self.PausedAnimationInfoCache = {}
  self.TimerPausedAnimationInfoCache = {}
  self:StopRemainingTimerAnimationPlaybacks()
  self.bRootOutFinished = false
  self.PendingDescendantOutIds = {}
  if nil ~= self.WidgetBP and nil ~= Wap then
    local World = self.WidgetBP:GetWorld()
    Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, AnimationPlayState.Common_In)
    Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, AnimationPlayState.Common_Loop)
    Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, AnimationPlayState.Common_Out)
    Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, AnimationPlayState.Common_Out_Reverse)
  end
  self:EndTimerAnimationOperation()
end

function GameSubModuleControllerBase:CallSubControllerFunction(FunctionName)
  if self.ViewModel == nil then
    return
  end
  for SubControllerID, _ in pairs(self.SubControllerMap) do
    local SubController = self.ViewModel:GetWidgetLuaObjectByID(SubControllerID)
    if SubController and SubController[FunctionName] then
      if self.ViewModel:IsHomeBtnController(SubControllerID) then
        if "OnShow_ControllerBase" == FunctionName or "OnHide_ControllerBase" == FunctionName then
          local RootControllerID = _SP.UIManager:GetRootUserWidgetID(SubControllerID)
          local RootController = self.ViewModel:GetWidgetLuaObjectByID(RootControllerID)
          if RootController and RootController.bShowHomeButton then
            SubController[FunctionName](SubController)
          end
        end
      elseif not SubController.bListController then
        SubController[FunctionName](SubController)
      end
    end
  end
end

function GameSubModuleControllerBase:SetParentControllerID(ParentControllerID)
  self.ParentControllerID = ParentControllerID
end

function GameSubModuleControllerBase:RegisterSubController(SubControllerID)
  if SubControllerID == self.ControllerID then
    return
  end
  local SubController = self.ViewModel:GetWidgetLuaObjectByID(SubControllerID)
  if SubController then
    if SubController.UnregisterFromParentController then
      SubController:UnregisterFromParentController()
    end
    SubController:SetParentControllerID(self.ControllerID)
    self.SubControllerMap[SubControllerID] = true
  end
end

function GameSubModuleControllerBase:UnRegisterSubController(SubControllerID)
  self.SubControllerMap[SubControllerID] = nil
end

function GameSubModuleControllerBase:UnInitializeAllSubController()
  local CacheSubControllerMap = self.SubControllerMap
  for SubControllerID, _ in pairs(CacheSubControllerMap) do
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(SubControllerID)
  end
  self.SubControllerMap = {}
end

function GameSubModuleControllerBase:GetIconLoader()
  if self._icon_loader == nil then
    self._icon_loader = _SP.UIManager:CreateIconLoader(self.WidgetName)
    self._icon_handle_list = {}
  end
  return self._icon_loader
end

function GameSubModuleControllerBase:IsAllIconsLoadFinished()
  if self._icon_loader == nil then
    return false
  end
  return self._icon_loader:IsAllIconsLoadFinished()
end

function GameSubModuleControllerBase:LoadIconList(asset_path_list, lua_object, callback, ...)
  local icon_loader = self:GetIconLoader()
  if nil == icon_loader then
    _SP.Logger.LogWarn("GameSubModuleControllerBase:LoadIconList: Failed to get icon loader")
    return false
  end
  local handle = icon_loader:LoadIconList(asset_path_list, lua_object, callback, ...)
  if nil == handle then
    return false
  end
  self._icon_handle_list[#self._icon_handle_list + 1] = {
    handle = handle,
    asset_path = asset_path_list,
    lua_object = lua_object,
    callback = callback
  }
  return true
end

function GameSubModuleControllerBase:LoadIcon(asset_path, lua_object, callback, ...)
  local icon_loader = self:GetIconLoader()
  if nil == icon_loader then
    _SP.Logger.LogWarn("GameSubModuleControllerBase:LoadIcon: Failed to get icon loader")
    return false
  end
  local handle = icon_loader:LoadIcon(asset_path, lua_object, callback, ...)
  if nil == handle then
    return false
  end
  self._icon_handle_list[#self._icon_handle_list + 1] = {
    handle = handle,
    asset_path = asset_path,
    lua_object = lua_object,
    callback = callback
  }
  return true
end

function GameSubModuleControllerBase:SyncLoadIcon(asset_path, lua_object, callback, ...)
  local icon_loader = self:GetIconLoader()
  if nil == icon_loader then
    _SP.Logger.LogWarn("GameSubModuleControllerBase:SyncLoadIcon: Failed to get icon loader")
    return false
  end
  local handle = icon_loader:SyncLoadIcon(asset_path, lua_object, callback, ...)
  if nil == handle then
    return false
  end
  self._icon_handle_list[#self._icon_handle_list + 1] = {
    handle = handle,
    asset_path = asset_path,
    lua_object = lua_object,
    callback = callback
  }
  return true
end

function GameSubModuleControllerBase:CancelLoadIcon(lua_object, callback)
  if self._icon_loader == nil or nil == self._icon_handle_list then
    return
  end
  for i = #self._icon_handle_list, 1, -1 do
    local info = self._icon_handle_list[i]
    if info.lua_object == lua_object and info.callback == callback then
      self._icon_loader:ReleaseHandle(info.handle)
      table.remove(self._icon_handle_list, i)
    end
  end
end

function GameSubModuleControllerBase:CancelAllLoadIcon(lua_object)
  if self._icon_loader == nil or nil == self._icon_handle_list then
    return
  end
  if nil == lua_object then
    self._icon_loader:UnInitializeIconLoader()
    _SP.SPUtil.ResetTable(self._icon_handle_list)
    return
  end
  for i = #self._icon_handle_list, 1, -1 do
    local info = self._icon_handle_list[i]
    if info.lua_object == lua_object then
      self._icon_loader:ReleaseHandle(info.handle)
      table.remove(self._icon_handle_list, i)
    end
  end
end

return GameSubModuleControllerBase
