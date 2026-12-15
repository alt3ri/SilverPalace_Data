local lt_WidgetAnimationPlayer = {}
lt_WidgetAnimationPlayer.AnimationStallTimeoutSeconds = 5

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

local function ResolveStallTimeout(Player, AnimationParams)
  local Timeout = AnimationParams and AnimationParams.StallTimeoutSeconds
  if nil == Timeout then
    Timeout = Player.AnimationStallTimeoutSeconds or 0
  end
  return Timeout
end

function lt_WidgetAnimationPlayer:ApplyAnimationStallTimeout(World)
  if nil == World or nil == UE.UWidgetAnimationPlayer.SetAnimationStallTimeout_CPP then
    return
  end
  local Timeout = self.AnimationStallTimeoutSeconds or 0
  if self.AppliedStallTimeoutWorld == World and self.AppliedStallTimeoutSeconds == Timeout then
    return
  end
  UE.UWidgetAnimationPlayer.SetAnimationStallTimeout_CPP(World, Timeout)
  self.AppliedStallTimeoutWorld = World
  self.AppliedStallTimeoutSeconds = Timeout
end

function lt_WidgetAnimationPlayer:OnConstruct()
  self.table_UIHandleMap = {}
  self.table_UIHandleIndex = {}
  self.RetiredPlaybacks = {}
  self.PendingControllerAnimationEnds = {}
  self.LatestAnimationEndIds = {}
  self.bUnInitializing = false
  local World = _SP.GetWorld and _SP.GetWorld() or nil
  self:ApplyAnimationStallTimeout(World)
  self.EventHandle_OnUIAnimationPlayOver = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnUIAnimationPlayOver, self, self.OnUIAnimationPlayOver)
  self.EventHandle_OnUIAnimationPlayCancelled = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnUIAnimationPlayCancelled, self, self.OnUIAnimationPlayCancelled)
end

function lt_WidgetAnimationPlayer:OnUnInitialize()
  self.bUnInitializing = true
  local TimerIds = {}
  for Id, Info in pairs(self.table_UIHandleMap or {}) do
    if Info.Mode == "Timer" then
      TimerIds[#TimerIds + 1] = Id
    end
  end
  table.sort(TimerIds)
  for _, Id in ipairs(TimerIds) do
    self:OnUIAnimationPlayCancelled(Id)
  end
  local Controllers = {}
  for Controller in pairs(self.PendingControllerAnimationEnds or {}) do
    Controllers[#Controllers + 1] = Controller
  end
  for _, Controller in ipairs(Controllers) do
    self:CompleteControllerAnimationEnds(Controller)
  end
  if self.EventHandle_OnUIAnimationPlayOver ~= nil and self.EventHandle_OnUIAnimationPlayOver > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EventHandle_OnUIAnimationPlayOver)
  end
  if nil ~= self.EventHandle_OnUIAnimationPlayCancelled and self.EventHandle_OnUIAnimationPlayCancelled > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EventHandle_OnUIAnimationPlayCancelled)
  end
  self.EventHandle_OnUIAnimationPlayOver = nil
  self.EventHandle_OnUIAnimationPlayCancelled = nil
  self.table_UIHandleMap = nil
  self.table_UIHandleIndex = nil
  self.RetiredPlaybacks = nil
  self.PendingControllerAnimationEnds = nil
  self.LatestAnimationEndIds = nil
  self.AppliedStallTimeoutWorld = nil
  self.AppliedStallTimeoutSeconds = nil
end

function lt_WidgetAnimationPlayer:OnUIAnimationPlayCancelled(AnimationPlayBackID)
  local Retired = self.RetiredPlaybacks and self.RetiredPlaybacks[AnimationPlayBackID]
  if nil == Retired then
    self:RemovePendingPlayBack(AnimationPlayBackID)
    Retired = self.RetiredPlaybacks and self.RetiredPlaybacks[AnimationPlayBackID]
  end
  if nil == Retired then
    return
  end
  self.RetiredPlaybacks[AnimationPlayBackID] = nil
  local SavedReplay = self:SuspendCallbackReplay()
  self:DispatchWidgetLifecycleEnd(Retired.Info, AnimationPlayBackID, Retired.bReplay and "Replaced" or "Cancelled")
  self:RestoreCallbackReplay(SavedReplay)
end

function lt_WidgetAnimationPlayer:OnUIAnimationPlayOver(AnimationPlayBackID)
  local Retired = self.RetiredPlaybacks and self.RetiredPlaybacks[AnimationPlayBackID]
  local Info = self.table_UIHandleMap and self.table_UIHandleMap[AnimationPlayBackID] or Retired and Retired.Info
  if nil == Info then
    WapTrace("OVER_MISS Id=%s Detail=end arrived after the lua entry was removed", tostring(AnimationPlayBackID))
    return
  end
  WapTrace("OVER Id=%s Anim=%s Mode=%s Ctrl=%s Gen=%s", tostring(AnimationPlayBackID), tostring(Info.AnimationName), tostring(Info.Mode), tostring(Info.ControllerID), tostring(Info.Generation))
  if Retired then
    self.RetiredPlaybacks[AnimationPlayBackID] = nil
  end
  if not Retired then
    self:UnregisterUIHandle(AnimationPlayBackID)
  end
  if Info.Mode == "Timer" then
    if not Retired and nil ~= Info.TimerOwner and nil ~= Info.TimerHandleId and nil ~= Info.TimerOwner.MarkTimerAnimationPlaybackFinished then
      Info.TimerOwner:MarkTimerAnimationPlaybackFinished(Info.TimerHandleId, AnimationPlayBackID)
    end
    return
  end
  local SavedReplay = self:SuspendCallbackReplay()
  if not Retired then
    self:ClearPlaybackHandle(Info, AnimationPlayBackID)
  end
  self:DispatchWidgetLifecycleEnd(Info, AnimationPlayBackID, "Completed")
  if not Retired then
    self:NotifyParentRegistrations(Info, AnimationPlayBackID)
  end
  self:RestoreCallbackReplay(SavedReplay)
end

function lt_WidgetAnimationPlayer:RemovePendingPlayBack(AnimationPlayBackID)
  local Info = self.table_UIHandleMap and self.table_UIHandleMap[AnimationPlayBackID]
  if nil == Info then
    return
  end
  self.RetiredPlaybacks = self.RetiredPlaybacks or {}
  self.RetiredPlaybacks[AnimationPlayBackID] = {
    Info = Info,
    Reason = "Cancelled",
    Generation = Info.Generation,
    bReplay = self:IsActiveCallbackReplay(Info)
  }
  self:UnregisterUIHandle(AnimationPlayBackID)
  self:ClearPlaybackHandle(Info, AnimationPlayBackID)
  if nil ~= Info then
    if Info.Mode == "Timer" and nil ~= Info.TimerOwner and nil ~= Info.TimerHandleId then
      Info.TimerOwner:MarkTimerAnimationPlaybackFinished(Info.TimerHandleId, AnimationPlayBackID, true)
    end
    self:NotifyParentRegistrations(Info, AnimationPlayBackID)
  end
end

local function NormalizeAnimationName(AnimationName)
  if type(AnimationName) == "string" then
    return AnimationName
  end
  if nil ~= AnimationName and nil ~= AnimationName.ToString then
    return AnimationName:ToString()
  end
  return tostring(AnimationName or "")
end

local function IsSameAnimationName(Left, Right)
  return string.lower(Left or "") == string.lower(Right or "")
end

local function AnimationIndexName(AnimationName)
  return string.lower(NormalizeAnimationName(AnimationName))
end

function lt_WidgetAnimationPlayer:RegisterUIHandle(PlayBackId, Info)
  if self.table_UIHandleMap == nil or nil == PlayBackId or nil == Info then
    return
  end
  self:UnregisterUIHandle(PlayBackId)
  self:CaptureControllerAnimationEnd(PlayBackId, Info)
  self.table_UIHandleMap[PlayBackId] = Info
  if nil == Info.Widget then
    return
  end
  self.table_UIHandleIndex = self.table_UIHandleIndex or {}
  local ByWidget = self.table_UIHandleIndex[Info.Widget]
  if nil == ByWidget then
    ByWidget = {}
    self.table_UIHandleIndex[Info.Widget] = ByWidget
  end
  local NameKey = AnimationIndexName(Info.AnimationName)
  local Ids = ByWidget[NameKey]
  if nil == Ids then
    Ids = {}
    ByWidget[NameKey] = Ids
  end
  Ids[#Ids + 1] = PlayBackId
end

function lt_WidgetAnimationPlayer:UnregisterUIHandle(PlayBackId)
  if nil == PlayBackId or nil == self.table_UIHandleMap then
    return
  end
  local Info = self.table_UIHandleMap[PlayBackId]
  self.table_UIHandleMap[PlayBackId] = nil
  if nil == Info or nil == Info.Widget or nil == self.table_UIHandleIndex then
    return
  end
  local ByWidget = self.table_UIHandleIndex[Info.Widget]
  if nil == ByWidget then
    return
  end
  local NameKey = AnimationIndexName(Info.AnimationName)
  local Ids = ByWidget[NameKey]
  if nil == Ids then
    return
  end
  for Index = #Ids, 1, -1 do
    if Ids[Index] == PlayBackId then
      table.remove(Ids, Index)
    end
  end
  if 0 == #Ids then
    ByWidget[NameKey] = nil
    if nil == next(ByWidget) then
      self.table_UIHandleIndex[Info.Widget] = nil
    end
  end
end

function lt_WidgetAnimationPlayer:CollectUIHandleIds(Widget, AnimationName)
  local Ids = {}
  local ByWidget = self.table_UIHandleIndex and nil ~= Widget and self.table_UIHandleIndex[Widget] or nil
  local Bucket = ByWidget and ByWidget[AnimationIndexName(AnimationName)] or nil
  if nil ~= Bucket then
    for Index = 1, #Bucket do
      Ids[Index] = Bucket[Index]
    end
  end
  return Ids
end

local function IsWidgetLifecycleCallback(AnimationName, NumLoopsToPlay)
  local Name = string.lower(NormalizeAnimationName(AnimationName))
  return "common_in" == Name or "common_out" == Name or "common_out_reverse" == Name
end

local function LifecycleEndEventName(AnimationName)
  local Name = NormalizeAnimationName(AnimationName)
  if string.lower(Name) == "common_out_reverse" then
    return "Common_Out_OnAnimationEnd"
  end
  return Name .. "_OnAnimationEnd"
end

function lt_WidgetAnimationPlayer:CaptureControllerAnimationEnd(PlayBackId, Info)
  if Info.Mode ~= "Event" and Info.Mode ~= "Callback" then
    return
  end
  local Controller = Info.Controller
  if nil == Controller then
    local ViewModel = _SP.UIManager:GetViewModel(Info.ViewModelID)
    Controller = nil ~= ViewModel and ViewModel:GetWidgetLuaObjectByID(Info.ControllerID) or nil
  end
  Info.Controller = Controller
  if nil == Controller then
    return
  end
  Info.ControllerLifecycleGeneration = Controller.AnimationLifecycleGeneration
  if Info.Mode == "Event" then
    Info.EndFunction = Controller[Info.EventName]
  end
  self.PendingControllerAnimationEnds = self.PendingControllerAnimationEnds or {}
  local Pending = self.PendingControllerAnimationEnds[Controller]
  if nil == Pending then
    Pending = {}
    self.PendingControllerAnimationEnds[Controller] = Pending
  end
  Pending[PlayBackId] = Info
  if nil ~= Info.Widget then
    self.LatestAnimationEndIds = self.LatestAnimationEndIds or {}
    local Latest = self.LatestAnimationEndIds[Info.Widget]
    if nil == Latest then
      Latest = {}
      self.LatestAnimationEndIds[Info.Widget] = Latest
    end
    local NameKey = AnimationIndexName(Info.AnimationName)
    local PreviousInfo = Pending[Latest[NameKey]]
    if nil ~= PreviousInfo and PreviousInfo ~= Info then
      PreviousInfo.bSuperseded = true
    end
    Latest[NameKey] = PlayBackId
  end
end

function lt_WidgetAnimationPlayer:CompleteControllerAnimationEnds(Controller, Reason)
  local Pending = self.PendingControllerAnimationEnds and self.PendingControllerAnimationEnds[Controller]
  if nil == Pending then
    return
  end
  local Ids = {}
  for Id in pairs(Pending) do
    Ids[#Ids + 1] = Id
  end
  table.sort(Ids)
  for _, Id in ipairs(Ids) do
    local Info = Pending[Id]
    if nil ~= Info then
      local World
      if nil ~= Info.Widget and (nil == Info.Widget.IsValid or Info.Widget:IsValid()) then
        World = Info.Widget:GetWorld()
      end
      self:StopUserWidgetAnimation(World, Id, Info.Widget, Info.AnimationName)
      self:DispatchWidgetLifecycleEnd(Info, Id, Reason or "UnInitialize")
      if nil ~= self.RetiredPlaybacks then
        self.RetiredPlaybacks[Id] = nil
      end
    end
  end
end

local function InvokeRegisteredAnimationEnd(Info)
  if Info.Mode == "Callback" then
    if Info.LuaObject ~= nil and type(Info.Callback) == "function" then
      Info.Callback(Info.LuaObject, UnpackEventArgs(Info.CallbackParams))
    end
  elseif nil ~= Info.Controller then
    if "function" == type(Info.EndFunction) then
      Info.EndFunction(Info.Controller, UnpackEventArgs(Info.EventVarArgs))
    else
      local UIManager = _SP.UIManager
      if nil ~= UIManager and UIManager.bEnableUIDebug == true then
        _SP.Logger.LogWarn("[WAP] animation end function missing Controller=%s Event=%s", tostring(Info.ControllerID), tostring(Info.EventName))
      end
    end
  else
    local ViewModel = _SP.UIManager:GetViewModel(Info.ViewModelID)
    if nil ~= ViewModel and nil ~= Info.EventName then
      ViewModel:ExecuteVMEvent(Info.ControllerID, Info.EventName, UnpackEventArgs(Info.EventVarArgs))
    end
  end
end

local function FindControllerOnViewModel(Map, ViewModelID, Widget)
  local Info = Map[ViewModelID]
  local ViewModel = Info and Info.ViewModel
  if nil ~= ViewModel and nil ~= ViewModel.GetWidgetLuaObjectByUserWidget then
    local Controller = ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if nil ~= Controller and nil ~= Controller.ControllerID then
      return Controller, ViewModelID
    end
  end
  return nil, nil
end

local function FindOwningController(Widget)
  local Loader = _SP.UIManager and _SP.UIManager.UILoader
  local Map = Loader and Loader.ViewModelInfoMap
  if nil == Widget or nil == Map then
    return nil, nil
  end
  if nil ~= UE.UWidgetAnimationPlayer.GetUserWidgetViewModelID_CPP and nil ~= Widget.GetWorld then
    local ViewModelID = UE.UWidgetAnimationPlayer.GetUserWidgetViewModelID_CPP(Widget:GetWorld(), Widget)
    if nil ~= ViewModelID then
      local Controller, OwnerViewModelID = FindControllerOnViewModel(Map, ViewModelID, Widget)
      if nil ~= Controller then
        return Controller, OwnerViewModelID
      end
    end
  end
  for ViewModelID, _ in pairs(Map) do
    local Controller, OwnerViewModelID = FindControllerOnViewModel(Map, ViewModelID, Widget)
    if nil ~= Controller then
      return Controller, OwnerViewModelID
    end
  end
  return nil, nil
end

local function LookupPlaybackWidget(World, PlayBackId)
  if nil == World or nil == PlayBackId or nil == UE.UWidgetAnimationPlayer.GetPlaybackWidget_CPP then
    return nil
  end
  return UE.UWidgetAnimationPlayer.GetPlaybackWidget_CPP(World, PlayBackId)
end

function lt_WidgetAnimationPlayer:PushCallbackReplay(Widget, Root, AnimationName)
  self.CallbackReplayStack = self.CallbackReplayStack or {}
  self.CallbackReplayStack[#self.CallbackReplayStack + 1] = {
    Widget = self.ReplayWidget,
    Root = self.ReplayRoot,
    Anim = self.ReplayAnim
  }
  self.ReplayWidget = Widget
  self.ReplayRoot = Root
  self.ReplayAnim = NormalizeAnimationName(AnimationName)
end

function lt_WidgetAnimationPlayer:PopCallbackReplay()
  local Stack = self.CallbackReplayStack
  local Prev = Stack and Stack[#Stack] or nil
  if nil ~= Stack then
    Stack[#Stack] = nil
  end
  if nil ~= Prev then
    self.ReplayWidget = Prev.Widget
    self.ReplayRoot = Prev.Root
    self.ReplayAnim = Prev.Anim
  else
    self.ReplayWidget = nil
    self.ReplayRoot = nil
    self.ReplayAnim = nil
  end
end

function lt_WidgetAnimationPlayer:BeginSameWidgetCallbackReplay(Widget, AnimationName, NumLoopsToPlay)
  if not IsWidgetLifecycleCallback(AnimationName, NumLoopsToPlay) then
    return false
  end
  self:PushCallbackReplay(Widget, nil, AnimationName)
  return true
end

function lt_WidgetAnimationPlayer:BeginDescendantCallbackReplay(Root, AnimationName, NumLoopsToPlay)
  if not IsWidgetLifecycleCallback(AnimationName, NumLoopsToPlay) then
    return false
  end
  self:PushCallbackReplay(nil, Root, AnimationName)
  return true
end

function lt_WidgetAnimationPlayer:EndCallbackReplay(bBegan)
  if true == bBegan then
    self:PopCallbackReplay()
  end
end

function lt_WidgetAnimationPlayer:SuspendCallbackReplay()
  local Saved = {
    Widget = self.ReplayWidget,
    Root = self.ReplayRoot,
    Anim = self.ReplayAnim
  }
  self.ReplayWidget = nil
  self.ReplayRoot = nil
  self.ReplayAnim = nil
  return Saved
end

function lt_WidgetAnimationPlayer:RestoreCallbackReplay(Saved)
  if nil == Saved then
    return
  end
  self.ReplayWidget = Saved.Widget
  self.ReplayRoot = Saved.Root
  self.ReplayAnim = Saved.Anim
end

function lt_WidgetAnimationPlayer:IsActiveCallbackReplay(Info)
  if nil == Info or nil == self.ReplayAnim then
    return false
  end
  if not IsWidgetLifecycleCallback(Info.AnimationName, 1) then
    return false
  end
  if not IsSameAnimationName(Info.AnimationName, self.ReplayAnim) then
    return false
  end
  if nil ~= self.ReplayWidget then
    return Info.Widget == self.ReplayWidget
  end
  return nil ~= self.ReplayRoot
end

function lt_WidgetAnimationPlayer:ClearPlaybackHandle(Info, AnimationPlayBackID)
  if nil == Info then
    return
  end
  local Controller = Info.Controller
  if nil == Controller then
    local ViewModel = _SP.UIManager:GetViewModel(Info.ViewModelID)
    Controller = nil ~= ViewModel and ViewModel:GetWidgetLuaObjectByID(Info.ControllerID) or nil
  end
  if nil ~= Controller and nil ~= Controller.ClearPlayAnimationHandleByPlayBackId then
    Controller:ClearPlayAnimationHandleByPlayBackId(AnimationPlayBackID)
  end
end

function lt_WidgetAnimationPlayer:BindTimerHandle(AnimationPlayBackID, TimerHandleId)
  local Info = self.table_UIHandleMap and self.table_UIHandleMap[AnimationPlayBackID]
  if nil ~= Info and Info.Mode == "Timer" then
    Info.TimerHandleId = TimerHandleId
  end
end

function lt_WidgetAnimationPlayer:DispatchWidgetLifecycleEnd(Info, AnimationPlayBackID, Reason)
  if nil == Info or Info.Mode == "DescendantState" then
    return
  end
  if Info.Mode ~= "Event" and Info.Mode ~= "Callback" then
    return
  end
  if Info.bEndDispatched == true then
    return
  end
  Info.bEndDispatched = true
  local Controller = Info.Controller
  local Pending = self.PendingControllerAnimationEnds and self.PendingControllerAnimationEnds[Controller]
  if nil ~= Pending then
    Pending[AnimationPlayBackID] = nil
    if nil == next(Pending) then
      self.PendingControllerAnimationEnds[Controller] = nil
    end
  end
  local Latest = self.LatestAnimationEndIds and self.LatestAnimationEndIds[Info.Widget]
  local NameKey = AnimationIndexName(Info.AnimationName)
  local bLatest = nil == Latest or Latest[NameKey] == AnimationPlayBackID
  if nil ~= Latest and Latest[NameKey] == AnimationPlayBackID then
    Latest[NameKey] = nil
    if nil == next(Latest) then
      self.LatestAnimationEndIds[Info.Widget] = nil
    end
  end
  local PreviousContext = Controller and Controller.AnimationEndContext
  if nil ~= Controller then
    Controller.AnimationEndContext = {
      PlaybackId = AnimationPlayBackID,
      AnimationName = Info.AnimationName,
      Generation = Info.Generation,
      Reason = Reason or "Completed",
      bCurrentPlayback = bLatest and true ~= Info.bSuperseded and Info.ControllerLifecycleGeneration == Controller.AnimationLifecycleGeneration and (nil == Info.Generation or Info.Generation == Controller.CommonOutGeneration)
    }
  end
  local bOk, Error = xpcall(InvokeRegisteredAnimationEnd, debug.traceback, Info)
  if nil ~= Controller then
    Controller.AnimationEndContext = PreviousContext
  end
  if true ~= bOk then
    _SP.Logger.LogError("[WAP] animation end failed Id=%s Controller=%s Animation=%s Reason=%s: %s", tostring(AnimationPlayBackID), tostring(Info.ControllerID), tostring(Info.AnimationName), tostring(Reason), tostring(Error))
  end
end

function lt_WidgetAnimationPlayer:NotifyParentRegistrations(Info, AnimationPlayBackID)
  if nil == Info then
    return
  end
  local Notified = {}
  
  local function Notify(ViewModelID, ControllerID, Generation, Controller)
    if nil == ControllerID then
      return
    end
    local Key = tostring(ViewModelID) .. ":" .. tostring(ControllerID)
    if true == Notified[Key] then
      return
    end
    Notified[Key] = true
    if nil == Controller then
      local ViewModel = _SP.UIManager:GetViewModel(ViewModelID)
      Controller = nil ~= ViewModel and ViewModel:GetWidgetLuaObjectByID(ControllerID) or nil
    end
    if nil ~= Controller and nil ~= Controller.OnDescendantStateAnimationEnd then
      local bOk, Error = xpcall(Controller.OnDescendantStateAnimationEnd, debug.traceback, Controller, Info.AnimationName, AnimationPlayBackID, Generation)
      if true ~= bOk then
        _SP.Logger.LogError("[WAP] parent animation join failed Id=%s Controller=%s: %s", tostring(AnimationPlayBackID), tostring(ControllerID), tostring(Error))
      end
    end
  end
  
  if type(Info.ParentJoins) == "table" then
    for _, Join in ipairs(Info.ParentJoins) do
      Notify(Join.ViewModelID, Join.ControllerID, Join.Generation, Join.Controller)
    end
  end
  if Info.Mode == "DescendantState" and (type(Info.ParentJoins) ~= "table" or 0 == #Info.ParentJoins) then
    Notify(Info.ViewModelID, Info.ControllerID, Info.Generation)
  end
end

local function NormalizeLoopCount(NumLoopsToPlay)
  NumLoopsToPlay = NumLoopsToPlay or 1
  if NumLoopsToPlay < 0 then
    return 0
  end
  return NumLoopsToPlay
end

function lt_WidgetAnimationPlayer:StopUserWidgetAnimation(World, AnimationPlayBackID, Widget, AnimationName)
  local NameStr = NormalizeAnimationName(AnimationName)
  if nil == World and nil ~= Widget then
    World = Widget:GetWorld()
  end
  if nil == AnimationPlayBackID then
    local CancelledIds = {}
    local CancelledIdSet = {}
    
    local function RemoveCancelledId(PlayBackId)
      self:RemovePendingPlayBack(PlayBackId)
      if nil == World then
        self:OnUIAnimationPlayCancelled(PlayBackId)
      end
      if not CancelledIdSet[PlayBackId] then
        CancelledIdSet[PlayBackId] = true
        table.insert(CancelledIds, PlayBackId)
      end
    end
    
    WapTrace("LUA_STOP_NAME Widget=%s Anim=%s Detail=stop by widget and name", nil ~= Widget and Widget:GetName() or "nil", NameStr)
    if nil ~= World and nil ~= Widget then
      local StoppedIds = UE.UWidgetAnimationPlayer.StopUserWidgetAnimationByName_CPP(World, Widget, NameStr)
      if type(StoppedIds) == "table" then
        for _, PlayBackId in ipairs(StoppedIds) do
          RemoveCancelledId(PlayBackId)
        end
      end
    elseif nil ~= Widget then
      UE.USPUIFunctionLibrary.StopUserWidgetAnimation(Widget, NameStr)
    end
    if nil ~= Widget and nil ~= self.table_UIHandleMap then
      for _, PlayBackId in ipairs(self:CollectUIHandleIds(Widget, NameStr)) do
        RemoveCancelledId(PlayBackId)
      end
    end
    return CancelledIds
  end
  if nil == World then
    WapTrace("LUA_STOP_ID Id=%s Anim=%s Detail=world is nil, only the lua entry is removed", tostring(AnimationPlayBackID), NameStr)
    self:RemovePendingPlayBack(AnimationPlayBackID)
    self:OnUIAnimationPlayCancelled(AnimationPlayBackID)
    return
  end
  WapTrace("LUA_STOP_ID Id=%s Widget=%s Anim=%s", tostring(AnimationPlayBackID), nil ~= Widget and Widget:GetName() or "nil", NameStr)
  UE.UWidgetAnimationPlayer.StopUserWidgetAnimation_CPP(World, AnimationPlayBackID, Widget, NameStr)
  self:RemovePendingPlayBack(AnimationPlayBackID)
end

function lt_WidgetAnimationPlayer:BeginControllerHide(World)
  if nil == World or nil == UE.UWidgetAnimationPlayer.ControllerHideScope_CPP or nil == UE.UWidgetAnimationPlayer.ControllerHideRootScope_CPP or nil == UE.UWidgetAnimationPlayer.CaptureControllerHidePlaybacks_CPP or nil == UE.UWidgetAnimationPlayer.StopStateAnimationsOnDescendantUserWidgets_CPP then
    return false
  end
  local Depth = self.ControllerHideDepth or 0
  if Depth > 0 and self.ControllerHideWorld ~= World then
    return false
  end
  if 0 == Depth then
    if UE.UWidgetAnimationPlayer.ControllerHideScope_CPP(World, true) ~= true then
      return false
    end
    self.ControllerHideWorld = World
    self.ControllerHideRecords = {}
    self.bControllerHideReuseInvalidated = false
  end
  self.ControllerHideDepth = Depth + 1
  return true
end

function lt_WidgetAnimationPlayer:EndControllerHide()
  local Depth = self.ControllerHideDepth or 0
  if Depth <= 0 then
    return
  end
  self.ControllerHideDepth = Depth - 1
  if 1 == Depth then
    local World = self.ControllerHideWorld
    self.ControllerHideWorld = nil
    self.ControllerHideRecords = nil
    self.bControllerHideReuseInvalidated = nil
    UE.UWidgetAnimationPlayer.ControllerHideScope_CPP(World, false)
  end
end

function lt_WidgetAnimationPlayer:BeginControllerHideRoot(Widget)
  UE.UWidgetAnimationPlayer.ControllerHideRootScope_CPP(self.ControllerHideWorld, Widget, self:GetControllerHideReusableIds())
end

function lt_WidgetAnimationPlayer:EndControllerHideRoot(Widget)
  UE.UWidgetAnimationPlayer.ControllerHideRootScope_CPP(self.ControllerHideWorld, Widget, nil)
end

local function IsControllerHideOwnerCurrent(Controller, Generation, LifecycleGeneration)
  return nil ~= Controller and Controller.bIsShow ~= true and true ~= Controller.bAnimationUnInitializing and Controller.CurrentInAnimationPlayState == "Common_Out" and Controller.CommonOutGeneration == Generation and Controller.AnimationLifecycleGeneration == LifecycleGeneration
end

function lt_WidgetAnimationPlayer:CaptureControllerHidePlaybacks(Controller, Ids)
  if self.ControllerHideRecords == nil or self.bControllerHideReuseInvalidated == true or nil == Controller or type(Ids) ~= "table" then
    return
  end
  local Captured = {}
  for _, Id in ipairs(Ids) do
    local Info = self.table_UIHandleMap and self.table_UIHandleMap[Id]
    local Owner = Info and (Info.Controller or Controller)
    if nil ~= Info and nil ~= Owner and Info.AnimationName == "Common_Out" and true ~= Info.bEndDispatched and IsControllerHideOwnerCurrent(Owner, Info.Generation, Owner.AnimationLifecycleGeneration) then
      self.ControllerHideRecords[Id] = {
        Info = Info,
        Owner = Owner,
        Generation = Owner.CommonOutGeneration,
        LifecycleGeneration = Owner.AnimationLifecycleGeneration,
        Source = Controller,
        SourceGeneration = Controller.CommonOutGeneration,
        SourceLifecycleGeneration = Controller.AnimationLifecycleGeneration
      }
      Captured[#Captured + 1] = Id
    end
  end
  UE.UWidgetAnimationPlayer.CaptureControllerHidePlaybacks_CPP(self.ControllerHideWorld, Captured)
end

function lt_WidgetAnimationPlayer:GetControllerHideReusableIds()
  local Ids = {}
  if self.bControllerHideReuseInvalidated == true then
    return Ids
  end
  for Id, Record in pairs(self.ControllerHideRecords or {}) do
    if type(Record) == "table" and "table" == type(Record.Info) and self.table_UIHandleMap ~= nil and self.table_UIHandleMap[Id] == Record.Info and true ~= Record.Info.bEndDispatched and IsControllerHideOwnerCurrent(Record.Owner, Record.Generation, Record.LifecycleGeneration) and IsControllerHideOwnerCurrent(Record.Source, Record.SourceGeneration, Record.SourceLifecycleGeneration) then
      Ids[#Ids + 1] = Id
    end
  end
  table.sort(Ids)
  return Ids
end

function lt_WidgetAnimationPlayer:InvalidateControllerHideReuse()
  if (self.ControllerHideDepth or 0) > 0 then
    self.bControllerHideReuseInvalidated = true
    self.ControllerHideRecords = {}
  end
end

function lt_WidgetAnimationPlayer:StopStateAnimationsOnDescendantUserWidgets(World, Widget, Names, bAllowReuse)
  local Ids = UE.UWidgetAnimationPlayer.StopStateAnimationsOnDescendantUserWidgets_CPP(World, Widget, Names, false ~= bAllowReuse and self:GetControllerHideReusableIds() or {})
  if type(Ids) ~= "table" then
    return {}
  end
  for _, Id in ipairs(Ids) do
    self:RemovePendingPlayBack(Id)
  end
  return Ids
end

function lt_WidgetAnimationPlayer:StopStateAnimationOnDescendantUserWidgets(World, Widget, AnimationName)
  if nil == World and nil ~= Widget then
    World = Widget:GetWorld()
  end
  if nil == World then
    return
  end
  local NameStr = NormalizeAnimationName(AnimationName)
  local CancelledIds = UE.UWidgetAnimationPlayer.StopStateAnimationOnDescendantUserWidgets_CPP(World, Widget, NameStr)
  if type(CancelledIds) == "table" then
    for _, PlayBackId in ipairs(CancelledIds) do
      self:RemovePendingPlayBack(PlayBackId)
    end
  end
  return CancelledIds
end

function lt_WidgetAnimationPlayer:PauseUserWidgetAnimation(World, AnimationPlayBackID)
  if nil == World or nil == AnimationPlayBackID then
    return 0, false
  end
  local PausedAt, bSuccess = UE.UWidgetAnimationPlayer.PauseUserWidgetAnimation_CPP(World, AnimationPlayBackID)
  return PausedAt or 0, true == bSuccess
end

function lt_WidgetAnimationPlayer:ResumeUserWidgetAnimation(World, AnimationPlayBackID)
  if nil == World or nil == AnimationPlayBackID then
    return false
  end
  return UE.UWidgetAnimationPlayer.ResumeUserWidgetAnimation_CPP(World, AnimationPlayBackID) == true
end

function lt_WidgetAnimationPlayer:PlayUserWidgetAnimationByTimer(args)
  if nil == args or self.bUnInitializing == true or nil == args.ViewModelID or nil == args.ControllerID then
    return false, -1
  end
  local Widget = args.Widget or args.WidgetBP
  local AnimationName = args.AnimationName
  local AnimationParams = args.AnimationParams or {}
  if nil == Widget or nil == AnimationName then
    return false, -1, 0
  end
  local World = Widget:GetWorld()
  if nil == World then
    return false, -1, 0
  end
  local AnimNameStr = NormalizeAnimationName(AnimationName)
  local StartAtTime = AnimationParams.StartAtTime or 0
  local NumLoopsToPlay = NormalizeLoopCount(AnimationParams.NumLoopsToPlay)
  local PlayMode = AnimationParams.PlayMode or 0
  local RestoreState = AnimationParams.RestoreState or false
  local PlaybackSpeed = AnimationParams.PlaybackSpeed or 1
  local StallTimeout = ResolveStallTimeout(self, AnimationParams)
  self:ApplyAnimationStallTimeout(World)
  local PlayBackId, bPlaySuccess = UE.UWidgetAnimationPlayer.PlayWidgetAnimation_CPP(World, args.ControllerID, Widget, AnimNameStr, StartAtTime, NumLoopsToPlay, PlayMode, PlaybackSpeed, RestoreState, StallTimeout)
  if true ~= bPlaySuccess or nil == PlayBackId or PlayBackId < 0 then
    return false, PlayBackId or -1, 0
  end
  if NumLoopsToPlay > 0 then
    self:RegisterUIHandle(PlayBackId, {
      Mode = "Timer",
      Widget = Widget,
      AnimationName = AnimNameStr,
      TimerOwner = args.TimerOwner
    })
  end
  local TimerDuration = 0
  if nil ~= UE.UWidgetAnimationPlayer.GetAnimationDuration_CPP then
    TimerDuration = UE.UWidgetAnimationPlayer.GetAnimationDuration_CPP(World, Widget, AnimNameStr, StartAtTime, NumLoopsToPlay, PlayMode, PlaybackSpeed) or 0
  end
  return true, PlayBackId, TimerDuration
end

function lt_WidgetAnimationPlayer:GetWidgetAnimationConfig(Widget)
  if nil == Widget then
    return {
      bAutoPlayCommonIn = true,
      bAutoPlayCommonLoop = true,
      bAutoPlayCommonOut = true
    }
  end
  local bAutoPlayCommonIn, bAutoPlayCommonLoop, bAutoPlayCommonOut = UE.UWidgetAnimationPlayer.GetWidgetAnimationConfig_CPP(Widget)
  return {
    bAutoPlayCommonIn = true == bAutoPlayCommonIn,
    bAutoPlayCommonLoop = true == bAutoPlayCommonLoop,
    bAutoPlayCommonOut = true == bAutoPlayCommonOut
  }
end

function lt_WidgetAnimationPlayer:PlayUserWidgetAnimation(args)
  if nil == args or self.bUnInitializing == true or nil ~= args.Controller and true == args.Controller.bAnimationUnInitializing then
    return false, -1
  end
  local ViewModelID = args.ViewModelID
  local ControllerID = args.ControllerID
  local Widget = args.Widget or args.WidgetBP
  local AnimationName = args.AnimationName
  local AnimationParams = args.AnimationParams or {}
  local StartAtTime = AnimationParams.StartAtTime or 0
  local NumLoopsToPlay = NormalizeLoopCount(AnimationParams.NumLoopsToPlay)
  local PlayMode = AnimationParams.PlayMode or 0
  local RestoreState = AnimationParams.RestoreState or false
  local PlaybackSpeed = AnimationParams.PlaybackSpeed or 1
  if nil == Widget or nil == AnimationName or nil == ViewModelID or nil == ControllerID then
    _SP.Logger.LogWithGFrameNumber("lt_WidgetAnimationPlayer:PlayUserWidgetAnimation missing ViewModelID/ControllerID/Widget/AnimationName")
    return false, -1
  end
  local AnimNameStr = NormalizeAnimationName(AnimationName)
  local World = Widget:GetWorld()
  if nil == World then
    WapTrace("LUA_PLAY_FAIL Widget=%s Anim=%s Detail=widget world is nil", Widget:GetName(), AnimNameStr)
    _SP.Logger.LogWithGFrameNumber("lt_WidgetAnimationPlayer:PlayUserWidgetAnimation Widget:GetWorld() nil")
    return false, -1
  end
  local StallTimeout = ResolveStallTimeout(self, AnimationParams)
  self:ApplyAnimationStallTimeout(World)
  local bReplay = self:BeginSameWidgetCallbackReplay(Widget, AnimNameStr, NumLoopsToPlay)
  local playBackId, bPlaySuccess = UE.UWidgetAnimationPlayer.PlayWidgetAnimation_CPP(World, ControllerID, Widget, AnimNameStr, StartAtTime, NumLoopsToPlay, PlayMode, PlaybackSpeed, RestoreState, StallTimeout)
  self:EndCallbackReplay(bReplay)
  if true ~= bPlaySuccess or nil == playBackId or playBackId < 0 then
    WapTrace("LUA_PLAY_FAIL Widget=%s Anim=%s Start=%.3f Loops=%s Mode=%s Speed=%.3f Id=%s", Widget:GetName(), AnimNameStr, StartAtTime, tostring(NumLoopsToPlay), tostring(PlayMode), PlaybackSpeed, tostring(playBackId))
    _SP.Logger.LogWithGFrameNumber("lt_WidgetAnimationPlayer:PlayUserWidgetAnimation PlayWidgetAnimation_CPP failed Anim=%s", tostring(AnimNameStr))
    return false, playBackId or -1
  end
  if nil ~= self.table_UIHandleMap then
    local ReplacedIds = self:CollectUIHandleIds(Widget, AnimNameStr)
    for _, PendingId in ipairs(ReplacedIds) do
      local Info = self.table_UIHandleMap[PendingId]
      self:UnregisterUIHandle(PendingId)
      if nil ~= Info then
        WapTrace("REPLAY_END Id=%s Widget=%s Anim=%s Detail=new callback play ended the current id", tostring(PendingId), Widget:GetName(), AnimNameStr)
        local SavedReplay = self:SuspendCallbackReplay()
        self:ClearPlaybackHandle(Info, PendingId)
        self:DispatchWidgetLifecycleEnd(Info, PendingId, "Replaced")
        self:NotifyParentRegistrations(Info, PendingId)
        self:RestoreCallbackReplay(SavedReplay)
      else
        WapTrace("LUA_REPLACE Id=%s Widget=%s Anim=%s Detail=new play retired the previous lua entry", tostring(PendingId), Widget:GetName(), AnimNameStr)
      end
    end
  end
  WapTrace("LUA_PLAY Id=%s Widget=%s Anim=%s Ctrl=%s Loops=%s Speed=%.3f Mode=%s Start=%.3f Gen=%s Callback=%s", tostring(playBackId), Widget:GetName(), AnimNameStr, tostring(ControllerID), tostring(NumLoopsToPlay), PlaybackSpeed, tostring(PlayMode), StartAtTime, tostring(args.AnimationGeneration), nil ~= args.LuaObject and nil ~= args.Callback and "func" or "event")
  if NumLoopsToPlay <= 0 and not IsWidgetLifecycleCallback(AnimNameStr, NumLoopsToPlay) and nil == args.Callback and nil == args.EventName then
    return true, playBackId
  end
  local Info = {
    ViewModelID = ViewModelID,
    ControllerID = ControllerID,
    Controller = args.Controller,
    Widget = Widget,
    AnimationName = AnimNameStr,
    Generation = args.AnimationGeneration
  }
  if nil ~= args.LuaObject and nil ~= args.Callback then
    Info.Mode = "Callback"
    Info.LuaObject = args.LuaObject
    Info.Callback = args.Callback
    Info.CallbackParams = args.CallbackParams or {}
  else
    Info.Mode = "Event"
    local EventName = args.EventName
    if nil == EventName then
      local MainWidget = args.MainWidget
      if nil ~= MainWidget and Widget == MainWidget then
        EventName = AnimNameStr .. "_OnAnimationEnd"
      else
        EventName = Widget:GetName() .. "_" .. AnimNameStr .. "_OnAnimationEnd"
      end
    end
    Info.EventName = EventName
    Info.EventVarArgs = args.EventVarArgs or {}
  end
  self:RegisterUIHandle(playBackId, Info)
  return true, playBackId
end

function lt_WidgetAnimationPlayer:PlayStateAnimationOnDescendantUserWidgets(args)
  if self.bUnInitializing == true then
    return {}
  end
  if nil == args then
    return 0
  end
  local Widget = args.Widget or args.WidgetBP
  local AnimationName = args.AnimationName
  local AnimationParams = args.AnimationParams or {}
  local StartAtTime = AnimationParams.StartAtTime or 0
  local NumLoopsToPlay = NormalizeLoopCount(AnimationParams.NumLoopsToPlay)
  local PlayMode = AnimationParams.PlayMode or 0
  local RestoreState = AnimationParams.RestoreState or false
  local PlaybackSpeed = AnimationParams.PlaybackSpeed or 1
  if nil == Widget or nil == AnimationName or nil == args.ControllerID then
    _SP.Logger.LogWithGFrameNumber("lt_WidgetAnimationPlayer:PlayStateAnimationOnDescendantUserWidgets missing ControllerID/Widget/AnimationName")
    return 0
  end
  local World = Widget:GetWorld()
  if nil == World then
    return 0
  end
  local AnimNameStr = NormalizeAnimationName(AnimationName)
  local StallTimeout = ResolveStallTimeout(self, AnimationParams)
  self:ApplyAnimationStallTimeout(World)
  local playBackIds
  if true == args.bControllerHideReuse then
    playBackIds = UE.UWidgetAnimationPlayer.PlayStateAnimationOnDescendantUserWidgets_CPP(World, args.ControllerID, Widget, AnimNameStr, StartAtTime, NumLoopsToPlay, PlayMode, PlaybackSpeed, RestoreState, StallTimeout, self:GetControllerHideReusableIds())
  else
    playBackIds = UE.UWidgetAnimationPlayer.PlayStateAnimationOnDescendantUserWidgets_CPP(World, args.ControllerID, Widget, AnimNameStr, StartAtTime, NumLoopsToPlay, PlayMode, PlaybackSpeed, RestoreState, StallTimeout)
  end
  if type(playBackIds) ~= "table" then
    playBackIds = {}
  end
  if (NumLoopsToPlay > 0 or IsWidgetLifecycleCallback(AnimNameStr, NumLoopsToPlay)) and nil ~= args.ViewModelID and nil ~= args.ControllerID then
    local bLifecycle = IsWidgetLifecycleCallback(AnimNameStr, NumLoopsToPlay)
    for _, playBackId in ipairs(playBackIds) do
      local ExistingInfo = true == args.bControllerHideReuse and self.table_UIHandleMap and self.table_UIHandleMap[playBackId] or nil
      if nil ~= ExistingInfo then
        ExistingInfo.ParentJoins = ExistingInfo.ParentJoins or {}
        local bJoined = false
        for _, Join in ipairs(ExistingInfo.ParentJoins) do
          if Join.Controller == args.Controller and Join.Generation == args.AnimationGeneration then
            bJoined = true
            break
          end
        end
        if true ~= bJoined then
          ExistingInfo.ParentJoins[#ExistingInfo.ParentJoins + 1] = {
            ViewModelID = args.ViewModelID,
            ControllerID = args.ControllerID,
            Controller = args.Controller,
            Generation = args.AnimationGeneration
          }
        end
      else
        local PlayedWidget = LookupPlaybackWidget(World, playBackId)
        local Owner, OwnerViewModelID
        if bLifecycle then
          Owner, OwnerViewModelID = FindOwningController(PlayedWidget)
        end
        local Info
        if nil ~= Owner and nil ~= OwnerViewModelID then
          local Generation = args.AnimationGeneration
          if nil ~= Owner.IsCommonOutAnimationState and true == Owner:IsCommonOutAnimationState(AnimNameStr) then
            Generation = Owner.CommonOutGeneration
          end
          Info = {
            Mode = "Event",
            ViewModelID = OwnerViewModelID,
            ControllerID = Owner.ControllerID,
            Controller = Owner,
            Widget = PlayedWidget,
            AnimationName = AnimNameStr,
            Generation = Generation,
            EventName = LifecycleEndEventName(AnimNameStr),
            EventVarArgs = {},
            ParentJoins = {}
          }
          WapTrace("DESCENDANT_OWNER Id=%s Widget=%s Anim=%s OwnerCtrl=%s ParentCtrl=%s", tostring(playBackId), nil ~= PlayedWidget and PlayedWidget:GetName() or "nil", AnimNameStr, tostring(Owner.ControllerID), tostring(args.ControllerID))
        else
          Info = {
            Mode = "DescendantState",
            ViewModelID = args.ViewModelID,
            ControllerID = args.ControllerID,
            Widget = PlayedWidget,
            AnimationName = AnimNameStr,
            Generation = args.AnimationGeneration,
            ParentJoins = {}
          }
        end
        Info.ParentJoins[#Info.ParentJoins + 1] = {
          ViewModelID = args.ViewModelID,
          ControllerID = args.ControllerID,
          Controller = args.Controller,
          Generation = args.AnimationGeneration
        }
        self:RegisterUIHandle(playBackId, Info)
      end
    end
  end
  return playBackIds
end

function lt_WidgetAnimationPlayer:PlayAnimation(ViewModelID, ControllerID, Widget, MainWidget, _AnimationName, _StartAtTime, _NumLoopsToPlay, _PlayMode, _PlaybackSpeed, _bRestoreState, _EventName)
  return self:PlayUserWidgetAnimation({
    ViewModelID = ViewModelID,
    ControllerID = ControllerID,
    Widget = Widget,
    MainWidget = MainWidget,
    AnimationName = _AnimationName or "",
    EventName = _EventName,
    AnimationParams = {
      StartAtTime = _StartAtTime or 0,
      NumLoopsToPlay = _NumLoopsToPlay or 1,
      PlayMode = _PlayMode or 0,
      RestoreState = _bRestoreState or false,
      PlaybackSpeed = _PlaybackSpeed or 1
    }
  })
end

return lt_WidgetAnimationPlayer
