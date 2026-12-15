local lt_UITransitionController = {}
local BLACKBOARD_STYLE_ROW_ID = 1

function lt_UITransitionController:OnConstruct()
  self.NextTransitionID = 1
  self.ActiveTransitions = {}
  self.DynamicWidgetIDs = {}
  self.DynamicPreloads = {}
end

function lt_UITransitionController:MakeTransitionID()
  local TransitionID = self.NextTransitionID
  self.NextTransitionID = TransitionID + 1
  return TransitionID
end

function lt_UITransitionController:OnInitialize()
  self.bIsUninitializing = false
  self:BindDynamicDelegates()
  if self.Handle_AnimInEnd ~= nil or nil ~= self.Handle_AnimOutEnd then
    _SP.Logger.LogWarn("lt_UITransitionController:OnInitialize transition event already registered, AnimInEnd=%s, AnimOutEnd=%s", tostring(self.Handle_AnimInEnd), tostring(self.Handle_AnimOutEnd))
    return
  end
  self.Handle_AnimInEnd = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransAnimInEndDelegate, self, self.CPPCallBack_TransAnimInEnd)
  self.Handle_AnimOutEnd = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransAnimOutEndDelegate, self, self.CPPCallBack_TransAnimOutEnd)
  self:LogTransition("OnInitialize", nil, string.format("AnimInHandle=%s AnimOutHandle=%s", tostring(self.Handle_AnimInEnd), tostring(self.Handle_AnimOutEnd)))
end

function lt_UITransitionController:OnUnInitialize()
  self.bIsUninitializing = true
  local UIManager = self:GetCppUIManager()
  if nil ~= UIManager then
    if nil ~= UIManager.DynamicTransitionWidgetController then
      UIManager.DynamicTransitionWidgetController:ResetScope()
    end
    if nil ~= UIManager.BlackBoardController then
      UIManager.BlackBoardController:ForceEndCurrentAnimation()
    end
    if nil ~= UIManager.SpecialTopBlackBoardController then
      UIManager.SpecialTopBlackBoardController:ForceEndCurrentAnimation()
    end
    if nil ~= UIManager.WhiteBoardController then
      UIManager.WhiteBoardController:ForceEndCurrentAnimation()
    end
    if nil ~= UIManager.TransitionWidgetController then
      UIManager.TransitionWidgetController:ForceEndCurrentTransition()
    end
  end
  if nil ~= self.Handle_AnimInEnd then
    _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_AnimInEnd)
    self.Handle_AnimInEnd = nil
  end
  if nil ~= self.Handle_AnimOutEnd then
    _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_AnimOutEnd)
    self.Handle_AnimOutEnd = nil
  end
  local PendingIDs = {}
  for TransitionID in pairs(self.ActiveTransitions or {}) do
    table.insert(PendingIDs, TransitionID)
  end
  for _, TransitionID in ipairs(PendingIDs) do
    self:RemoveTransitionRecord(TransitionID, "OnUnInitialize")
  end
  self.ActiveTransitions = {}
  for _, Handle in pairs(self.DynamicDelegateHandles or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.DynamicDelegateHandles = nil
  self.DynamicPreloads = {}
  self.DynamicWidgetIDs = {}
end

function lt_UITransitionController:GetCppUIManager()
  if _SP.UIManager == nil or _SP.UIManager.UIManager == nil then
    _SP.Logger.LogWarn("lt_UITransitionController:GetCppUIManager UIManager is nil")
    return nil
  end
  return _SP.UIManager.UIManager
end

function lt_UITransitionController:GetTransitionStyleName(TransitionStyleID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, TransitionStyleID)
  if nil == Config then
    return "Unknown"
  end
  local Style = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  if Config.StyleID == Style.BlackBoard then
    return "BlackBoard"
  elseif Config.StyleID == Style.SpecialTopBlackBoard then
    return "SpecialTopBlackBoard"
  elseif Config.StyleID == Style.BlackBoardFocus then
    return "BlackBoardFocus"
  elseif Config.StyleID == Style.Bird then
    return "Bird"
  elseif Config.StyleID == Style.WhiteBoard then
    return "WhiteBoard"
  elseif Config.StyleID == Style.Dynamic then
    return "Dynamic"
  end
  return string.format("Unknown(%s)", tostring(Config.StyleID))
end

function lt_UITransitionController:TransitionExpectsAnimDelegate(TransitionStyleID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, TransitionStyleID)
  if nil == Config then
    return false
  end
  local Style = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  return Config.StyleID == Style.Bird or Config.StyleID == Style.BlackBoardFocus or Config.StyleID == Style.Dynamic
end

function lt_UITransitionController:HasMulticastListener(MulticastDelegate)
  return nil ~= MulticastDelegate and nil ~= MulticastDelegate.BindInfo and nil ~= next(MulticastDelegate.BindInfo)
end

function lt_UITransitionController:GetActiveTransitionCount()
  local Count = 0
  for _, Record in pairs(self.ActiveTransitions or {}) do
    if Record.bEndRequested ~= true then
      Count = Count + 1
    end
  end
  return Count
end

function lt_UITransitionController:GetPendingTransitionRecordCount()
  local Count = 0
  for _ in pairs(self.ActiveTransitions or {}) do
    Count = Count + 1
  end
  return Count
end

function lt_UITransitionController:IsTransitioning()
  if self:GetActiveTransitionCount() > 0 then
    return true
  end
  return self:IsAnyTransitionWidgetVisible()
end

function lt_UITransitionController:IsAnyTransitionWidgetVisible()
  local UIManager = self:GetCppUIManager()
  if nil == UIManager then
    return false
  end
  local BlackBoard = UIManager.BlackBoardController
  if nil ~= BlackBoard and BlackBoard:IsBlackBoardWidgetVisible() then
    return true
  end
  local SpecialTopBlackBoard = UIManager.SpecialTopBlackBoardController
  if nil ~= SpecialTopBlackBoard and SpecialTopBlackBoard:IsBlackBoardWidgetVisible() then
    return true
  end
  local WhiteBoard = UIManager.WhiteBoardController
  if nil ~= WhiteBoard and WhiteBoard:IsWhiteBoardWidgetVisible() then
    return true
  end
  local Bird = UIManager.TransitionWidgetController
  if nil ~= Bird and Bird:IsTransitionWidgetVisible() then
    return true
  end
  local Dynamic = UIManager.DynamicTransitionWidgetController
  if nil ~= Dynamic and Dynamic:IsAnyTransitionWidgetVisible() then
    return true
  end
  return false
end

function lt_UITransitionController:IsRecordVisualHidden(Record)
  local UIManager = self:GetCppUIManager()
  if nil == UIManager or nil == Record then
    return true
  end
  if Record.VisualStyle == "Dynamic" then
    local Dynamic = UIManager.DynamicTransitionWidgetController
    return nil == Dynamic or Dynamic:IsTransitionWidgetVisible(Record.DynamicStyleRowID) ~= true
  elseif Record.VisualStyle == "SpecialTopBlackBoard" then
    local SpecialTopBlackBoard = UIManager.SpecialTopBlackBoardController
    return nil == SpecialTopBlackBoard or true ~= SpecialTopBlackBoard:IsBlackBoardWidgetVisible()
  elseif Record.VisualStyle == "WhiteBoard" then
    local WhiteBoard = UIManager.WhiteBoardController
    return nil == WhiteBoard or true ~= WhiteBoard:IsWhiteBoardWidgetVisible()
  elseif true == Record.bUsesTransitionWidget then
    local Bird = UIManager.TransitionWidgetController
    return nil == Bird or Bird:IsTransitionWidgetVisible() ~= true
  end
  local BlackBoard = UIManager.BlackBoardController
  return nil == BlackBoard or true ~= BlackBoard:IsBlackBoardWidgetVisible()
end

function lt_UITransitionController:OnCoreTick(DeltaTime)
  if nil == DeltaTime then
    return
  end
  local UnlockIDs
  for TransitionID, Record in pairs(self.ActiveTransitions or {}) do
    if Record.bEndRequested == true and true == Record.bInputLocked and self:IsRecordVisualHidden(Record) then
      UnlockIDs = UnlockIDs or {}
      table.insert(UnlockIDs, TransitionID)
    end
  end
  if nil == UnlockIDs then
    return
  end
  for _, TransitionID in ipairs(UnlockIDs) do
    local Record = self:GetTransitionRecord(TransitionID)
    if nil ~= Record then
      self:ReleaseInputLock(TransitionID, Record)
    end
  end
end

function lt_UITransitionController:HasActiveTransition(TransitionID)
  local Record = nil ~= TransitionID and self.ActiveTransitions[TransitionID] or nil
  return nil ~= Record and Record.bEndRequested ~= true
end

function lt_UITransitionController:GetTransitionSnapshot(TransitionID)
  if nil == TransitionID then
    return string.format("activeCount=%s pendingCount=%s", tostring(self:GetActiveTransitionCount()), tostring(self:GetPendingTransitionRecordCount()))
  end
  local Record = self.ActiveTransitions[TransitionID]
  if nil == Record then
    return string.format("TransitionID=%s missing activeCount=%s pendingCount=%s", tostring(TransitionID), tostring(self:GetActiveTransitionCount()), tostring(self:GetPendingTransitionRecordCount()))
  end
  return string.format("TransitionID=%s StyleID=%s Style=%s VisualStyle=%s DynamicRow=%s BlackScreenAudio=%s Tag=%s EndRequested=%s InReceived=%s OutReceived=%s InputLocked=%s activeCount=%s pendingCount=%s", tostring(TransitionID), tostring(Record.StyleID), self:GetTransitionStyleName(Record.StyleID), tostring(Record.VisualStyle), tostring(Record.DynamicStyleRowID), tostring(Record.bPlayBlackScreenAudio), tostring(Record.Tag), tostring(Record.bEndRequested), tostring(Record.bInCallbackReceived), tostring(Record.bOutCallbackReceived), tostring(Record.bInputLocked), tostring(self:GetActiveTransitionCount()), tostring(self:GetPendingTransitionRecordCount()))
end

function lt_UITransitionController:LogTransition(Phase, TransitionID, Detail)
  local Snapshot = self:GetTransitionSnapshot(TransitionID)
  if nil ~= Detail and "" ~= Detail then
    _SP.Logger.LogWithGFrameNumber("lt_UITransitionController:%s [%s] %s", Phase, Snapshot, Detail)
  else
    _SP.Logger.LogWithGFrameNumber("lt_UITransitionController:%s [%s]", Phase, Snapshot)
  end
end

function lt_UITransitionController:GetTransitionRecord(TransitionID)
  if nil == TransitionID then
    return nil
  end
  return self.ActiveTransitions[TransitionID]
end

function lt_UITransitionController:GetInputLockSource(TransitionID)
  return "lt_UITransitionController_TransitionID_" .. tostring(TransitionID)
end

function lt_UITransitionController:AcquireInputLock(TransitionID, Record)
  if Record.bInputLocked == true then
    return
  end
  Record.bInputLocked = true
  Record.InputLockSource = Record.InputLockSource or self:GetInputLockSource(TransitionID)
  if _SP.UIManager ~= nil then
    _SP.UIManager:DisableInput(Record.InputLockSource)
  end
end

function lt_UITransitionController:ReleaseInputLock(TransitionID, Record)
  if Record.bInputLocked ~= true then
    return
  end
  Record.bInputLocked = false
  local Source = Record.InputLockSource or self:GetInputLockSource(TransitionID)
  if _SP.UIManager ~= nil then
    _SP.UIManager:EnableInput(Source)
  end
end

function lt_UITransitionController:CreateTransitionRecord(TransitionID, StyleID, Tag, Args, Duration)
  local Record = {
    StyleID = StyleID,
    Tag = Tag,
    Args = Args,
    Duration = Duration,
    bEndRequested = false,
    bInCallbackReceived = false,
    bOutCallbackReceived = false,
    bInputLocked = false,
    bUsesTransitionWidget = false,
    VisualStyle = nil,
    bPlayBlackScreenAudio = false,
    InputLockSource = self:GetInputLockSource(TransitionID),
    MulticastIn = _SP.DeclarationUtil:LuaMultiCastDelegate(),
    MulticastOut = _SP.DeclarationUtil:LuaMultiCastDelegate()
  }
  self.ActiveTransitions[TransitionID] = Record
  return Record
end

function lt_UITransitionController:RemoveTransitionRecord(TransitionID, Reason)
  local Record = self.ActiveTransitions[TransitionID]
  if nil == Record then
    return
  end
  self:ReleaseInputLock(TransitionID, Record)
  self:ReleaseTransitionAudio(TransitionID)
  self:LogTransition("RemoveTransitionRecord", TransitionID, string.format("reason=%s", tostring(Reason or "unknown")))
  if nil ~= Record.MulticastIn then
    Record.MulticastIn:RemoveAll()
  end
  if nil ~= Record.MulticastOut then
    Record.MulticastOut:RemoveAll()
  end
  self.ActiveTransitions[TransitionID] = nil
end

function lt_UITransitionController:TryFinalizeTransitionRecord(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil ~= Record and Record.bEndRequested == true and true == Record.bInCallbackReceived and true == Record.bOutCallbackReceived then
    self:RemoveTransitionRecord(TransitionID, "CallbacksComplete")
  end
end

function lt_UITransitionController:ForceCompleteTransitionRecord(TransitionID, Reason)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    return
  end
  if Record.bEndRequested ~= true then
    Record.bEndRequested = true
  end
  self:ReleaseTransitionAudio(TransitionID)
  self:LogTransition("ForceCompleteTransitionRecord", TransitionID, string.format("reason=%s", tostring(Reason or "unknown")))
  if true ~= Record.bInCallbackReceived then
    self:CPPCallBack_TransAnimInEnd(TransitionID)
  end
  Record = self:GetTransitionRecord(TransitionID)
  if nil ~= Record and true ~= Record.bOutCallbackReceived then
    self:CPPCallBack_TransAnimOutEnd(TransitionID)
  end
end

function lt_UITransitionController:OnGeneralTransitionWidgetUnregistered()
  local PendingIDs = {}
  for TransitionID, Record in pairs(self.ActiveTransitions or {}) do
    if Record.bUsesTransitionWidget == true then
      table.insert(PendingIDs, TransitionID)
    end
  end
  for _, TransitionID in ipairs(PendingIDs) do
    self:ForceCompleteTransitionRecord(TransitionID, "GeneralTransitionWidgetUnregistered")
  end
end

function lt_UITransitionController:BindDynamicDelegates()
  if self.DynamicDelegateHandles ~= nil then
    return
  end
  local Manager = self:GetCppUIManager()
  local Dynamic = Manager and Manager.DynamicTransitionWidgetController
  if nil == Dynamic then
    return
  end
  self.DynamicDelegateHandles = {
    _SP.DelegateEntry:RegisterMulticastCPPDelegate(Dynamic.OnPreloadCompleted, self, self.OnDynamicPreloadCompleted),
    _SP.DelegateEntry:RegisterMulticastCPPDelegate(Dynamic.OnScopeClosed, self, self.OnDynamicScopeClosed),
    _SP.DelegateEntry:RegisterMulticastCPPDelegate(Dynamic.OnOwnerTeardownStarted, self, self.OnDynamicOwnerTeardownStarted)
  }
end

function lt_UITransitionController:OnDynamicOwnerTeardownStarted(DelegateID)
  self.bIsUninitializing = true
end

function lt_UITransitionController:SetDynamicTransitionScopeActive(bActive)
  self:BindDynamicDelegates()
  local Manager = self:GetCppUIManager()
  if Manager and Manager.DynamicTransitionWidgetController then
    Manager.DynamicTransitionWidgetController:SetScopeActive(bActive)
  end
end

function lt_UITransitionController:OnDynamicScopeClosed(DelegateID)
  local IDs = {}
  for ID, Record in pairs(self.ActiveTransitions) do
    if Record.VisualStyle == "Dynamic" then
      table.insert(IDs, ID)
    end
  end
  for _, ID in ipairs(IDs) do
    self:ForceCompleteTransitionRecord(ID, "DynamicScopeClosed")
  end
  self.DynamicWidgetIDs = {}
end

function lt_UITransitionController:GetDynamicWidgetID(StyleRowID)
  local ID = self.DynamicWidgetIDs[StyleRowID]
  if nil == ID then
    ID = _SP.UIManager.UILoader:MakeHandleID()
    self.DynamicWidgetIDs[StyleRowID] = ID
  end
  return ID
end

function lt_UITransitionController:PreloadDynamicTransition(StyleRowID, LuaObject, Callback)
  if self.bIsUninitializing or nil == LuaObject or type(Callback) ~= "function" then
    return nil
  end
  self:BindDynamicDelegates()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, StyleRowID)
  local Manager = self:GetCppUIManager()
  local Dynamic = Manager and Manager.DynamicTransitionWidgetController
  if nil == Config or Config.StyleID ~= _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Dynamic or nil == Dynamic then
    return nil
  end
  local RequestID = tonumber(Dynamic:PreloadTransition(StyleRowID, self:GetDynamicWidgetID(StyleRowID), Config.WidgetPath or "", Config.ShowAudioID or 0, Config.HideAudioID or 0))
  if nil == RequestID or RequestID <= 0 then
    return nil
  end
  self.DynamicPreloads[RequestID] = {Object = LuaObject, Callback = Callback}
  return RequestID
end

function lt_UITransitionController:OnDynamicPreloadCompleted(DelegateID, RequestID, StyleRowID, bSuccess, ErrorMessage)
  RequestID = tonumber(RequestID)
  local Request = self.DynamicPreloads[RequestID]
  if nil == Request then
    return
  end
  self.DynamicPreloads[RequestID] = nil
  local OK, Error = pcall(Request.Callback, Request.Object, tonumber(StyleRowID), bSuccess, ErrorMessage)
  if not OK then
    _SP.Logger.LogError("Dynamic preload callback failed: %s", tostring(Error))
  end
end

function lt_UITransitionController:IsDynamicTransitionReady(StyleRowID)
  local Manager = self:GetCppUIManager()
  return nil ~= Manager and nil ~= Manager.DynamicTransitionWidgetController and Manager.DynamicTransitionWidgetController:IsDynamicTransitionReady(StyleRowID) == true
end

function lt_UITransitionController:ReleaseDynamicTransitionCache(StyleRowID)
  local Manager = self:GetCppUIManager()
  local Released = nil ~= Manager and nil ~= Manager.DynamicTransitionWidgetController and Manager.DynamicTransitionWidgetController:ReleaseDynamicTransitionCache(StyleRowID) == true
  if Released then
    self.DynamicWidgetIDs[StyleRowID] = nil
  end
  return Released
end

function lt_UITransitionController:AcquireTransitionAudio(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  if Record and Record.bPlayBlackScreenAudio and not Record.bAudioOwned and not Record.bEndRequested then
    Record.bAudioOwned = true
    _SP.MusicManager:PushOverlay("BlackScreen", "Transition:" .. tostring(TransitionID))
  end
end

function lt_UITransitionController:ReleaseTransitionAudio(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  if Record and Record.bAudioOwned and _SP.MusicManager ~= nil then
    Record.bAudioOwned = false
    _SP.MusicManager:PopOverlay("BlackScreen", "Transition:" .. tostring(TransitionID))
  end
end

function lt_UITransitionController:StartFadeInUIBlackBoard(TransitionID, FadeInTime, Tag)
  if self.bIsUninitializing or self:GetTransitionRecord(TransitionID) == nil then
    return false
  end
  local UIManager = self:GetCppUIManager()
  if nil == UIManager or nil == UIManager.BlackBoardController then
    _SP.Logger.LogWarn("lt_UITransitionController:StartFadeInUIBlackBoard failed, TransitionID=%s Tag=%s", tostring(TransitionID), tostring(Tag))
    return false
  end
  if UIManager.BlackBoardController:StartFadeInBlackBoard(FadeInTime, Tag or "None", TransitionID) ~= true then
    return false
  end
  self:SetTransitionVisualRoute(TransitionID, "BlackBoard")
  return true
end

function lt_UITransitionController:SetTransitionVisualRoute(TransitionID, VisualStyle)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil ~= Record then
    Record.VisualStyle = VisualStyle
    Record.bUsesTransitionWidget = "Bird" == VisualStyle
    Record.bPlayBlackScreenAudio = "WhiteBoard" ~= VisualStyle
  end
end

function lt_UITransitionController:ShouldPlayBlackScreenAudio(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  return nil ~= Record and Record.bPlayBlackScreenAudio == true
end

function lt_UITransitionController:StartFadeOutUIBlackBoard(TransitionID, FadeOutTime, Tag)
  local UIManager = self:GetCppUIManager()
  if nil == UIManager or nil == UIManager.BlackBoardController then
    _SP.Logger.LogWarn("lt_UITransitionController:StartFadeOutUIBlackBoard failed, TransitionID=%s Tag=%s", tostring(TransitionID), tostring(Tag))
    return false
  end
  return UIManager.BlackBoardController:StartFadeOutBlackBoard(FadeOutTime, Tag or "None", TransitionID) == true
end

function lt_UITransitionController:StartTransitionVisual(TransitionID, TransitionStyleID, Duration, Tag, Args)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable, TransitionStyleID)
  local UIManager = self:GetCppUIManager()
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Config then
    _SP.Logger.LogCfgError("C_TransitionWidgetStyleTable", TransitionStyleID, nil, "lt_UITransitionController:StartTransitionVisual config missing, TransitionID=%s", tostring(TransitionID))
    _SP.Logger.LogError("lt_UITransitionController:StartTransitionVisual config missing, TransitionID=%s StyleRowID=%s Tag=%s; transition rejected", tostring(TransitionID), tostring(TransitionStyleID), tostring(Tag))
    return false
  end
  local Style = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  if Config.StyleID == Style.Dynamic then
    local Dynamic = UIManager and UIManager.DynamicTransitionWidgetController
    local bPrepared = nil ~= Dynamic and Dynamic:PrepareTransition(TransitionStyleID, self:GetDynamicWidgetID(TransitionStyleID), Config.WidgetPath or "", Config.ShowAudioID or 0, Config.HideAudioID or 0) == true
    if self.bIsUninitializing or self:GetTransitionRecord(TransitionID) ~= Record then
      return false
    end
    if bPrepared then
      Record.DynamicStyleRowID = TransitionStyleID
      self:SetTransitionVisualRoute(TransitionID, "Dynamic")
      if true == Dynamic:StartTransition_Dynamic(TransitionStyleID, Tag, TransitionID) then
        return true
      end
    end
    if self.bIsUninitializing or self:GetTransitionRecord(TransitionID) ~= Record then
      return false
    end
    _SP.Logger.LogWarn("Dynamic transition row=%s failed; falling back to BlackBoard", tostring(TransitionStyleID))
    return self:StartFadeInUIBlackBoard(TransitionID, Duration, Tag .. " DynamicFallback")
  elseif Config.StyleID == Style.BlackBoard then
    return self:StartFadeInUIBlackBoard(TransitionID, Duration, Tag)
  elseif Config.StyleID == Style.SpecialTopBlackBoard then
    local Controller = UIManager and UIManager.SpecialTopBlackBoardController
    if nil ~= Controller and true == Controller:StartFadeInBlackBoard(Duration, Tag, TransitionID) then
      self:SetTransitionVisualRoute(TransitionID, "SpecialTopBlackBoard")
      return true
    end
    _SP.Logger.LogError("lt_UITransitionController:StartTransitionVisual SpecialTopBlackBoard unavailable or failed to start, TransitionID=%s StyleRowID=%s Tag=%s; transition rejected", tostring(TransitionID), tostring(TransitionStyleID), tostring(Tag))
    return false
  elseif Config.StyleID == Style.WhiteBoard then
    local bWhiteStarted = nil ~= UIManager and nil ~= UIManager.WhiteBoardController and true == UIManager.WhiteBoardController:StartFadeInWhiteBoard(Duration, Tag, TransitionID)
    if bWhiteStarted then
      self:SetTransitionVisualRoute(TransitionID, "WhiteBoard")
      return true
    end
    _SP.Logger.LogError("lt_UITransitionController:StartTransitionVisual WhiteBoard unavailable or failed to start, TransitionID=%s StyleRowID=%s Tag=%s; transition rejected", tostring(TransitionID), tostring(TransitionStyleID), tostring(Tag))
    return false
  elseif Config.StyleID == Style.BlackBoardFocus then
    local TargetWidget = Args[1]
    if nil == UIManager or nil == UIManager.BlackBoardController or nil == TargetWidget then
      _SP.Logger.LogWarn("lt_UITransitionController:StartTransitionVisual BlackBoardFocus unavailable, TransitionID=%s", tostring(TransitionID))
      return false
    end
    UIManager.BlackBoardController:StartFocusFadeIn(Duration, Tag, TargetWidget, TransitionID)
    self:SetTransitionVisualRoute(TransitionID, "BlackBoardFocus")
    return true
  elseif Config.StyleID == Style.Bird then
    local bBirdStarted = nil ~= UIManager and nil ~= UIManager.TransitionWidgetController and UIManager.TransitionWidgetController:StartTransition_General(Tag, TransitionID)
    if true == bBirdStarted then
      self:SetTransitionVisualRoute(TransitionID, "Bird")
      return true
    end
    _SP.Logger.LogWarn("lt_UITransitionController:StartTransitionVisual Bird unavailable, fallback BlackBoard, TransitionID=%s", tostring(TransitionID))
    Record.StyleID = BLACKBOARD_STYLE_ROW_ID
    return self:StartFadeInUIBlackBoard(TransitionID, Duration, string.format("%s BirdFallback", Tag))
  end
  _SP.Logger.LogCfgError("C_TransitionWidgetStyleTable", TransitionStyleID, "StyleID", "lt_UITransitionController:StartTransitionVisual unknown style, TransitionID=%s StyleID=%s", tostring(TransitionID), tostring(Config.StyleID))
  return false
end

function lt_UITransitionController:StartTransition(TransitionStyleID, Duration, Tag, Args)
  if self.bIsUninitializing then
    return nil
  end
  TransitionStyleID = TransitionStyleID or BLACKBOARD_STYLE_ROW_ID
  Duration = Duration or 0.2
  Tag = Tag or string.format("lt_UITransitionController:StartTransition StyleID=%s", tostring(TransitionStyleID))
  Args = Args or {}
  local TransitionID = self:MakeTransitionID()
  self:CreateTransitionRecord(TransitionID, TransitionStyleID, Tag, Args, Duration)
  self:LogTransition("StartTransitionBegin", TransitionID, string.format("Duration=%s Tag=%s", tostring(Duration), tostring(Tag)))
  if self:StartTransitionVisual(TransitionID, TransitionStyleID, Duration, Tag, Args) ~= true then
    _SP.Logger.LogWarn("lt_UITransitionController:StartTransition failed, TransitionID=%s StyleID=%s Tag=%s", tostring(TransitionID), tostring(TransitionStyleID), tostring(Tag))
    self:RemoveTransitionRecord(TransitionID, "StartTransitionFailed")
    return nil
  end
  local Record = self:GetTransitionRecord(TransitionID)
  if nil ~= Record then
    self:AcquireInputLock(TransitionID, Record)
  end
  self:LogTransition("StartTransitionDone", TransitionID, nil)
  return TransitionID
end

function lt_UITransitionController:SetTransitionDelegate(TransitionID, LuaObj, CallbackAnimInEnd, CallbackAnimOutEnd)
  if nil == TransitionID or nil == LuaObj then
    _SP.Logger.LogWarn("lt_UITransitionController:SetTransitionDelegate invalid argument, TransitionID=%s LuaObj=%s", tostring(TransitionID), tostring(LuaObj))
    return
  end
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    _SP.Logger.LogWarn("lt_UITransitionController:SetTransitionDelegate record not found, TransitionID=%s", tostring(TransitionID))
    return
  end
  Record.MulticastIn:RemoveAll()
  Record.MulticastOut:RemoveAll()
  if nil ~= CallbackAnimInEnd then
    local Handle = Record.MulticastIn:Register(LuaObj, CallbackAnimInEnd)
    if nil == Handle or Handle < 0 then
      _SP.Logger.LogWarn("lt_UITransitionController:SetTransitionDelegate register InEnd failed, TransitionID=%s", tostring(TransitionID))
    end
  end
  if nil ~= CallbackAnimOutEnd then
    local Handle = Record.MulticastOut:Register(LuaObj, CallbackAnimOutEnd)
    if nil == Handle or Handle < 0 then
      _SP.Logger.LogWarn("lt_UITransitionController:SetTransitionDelegate register OutEnd failed, TransitionID=%s", tostring(TransitionID))
    end
  end
end

function lt_UITransitionController:EndTransitionVisual(TransitionID, Duration, Tag, Args)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    return false
  end
  local UIManager = self:GetCppUIManager()
  if Record.VisualStyle == "BlackBoard" then
    return self:StartFadeOutUIBlackBoard(TransitionID, Duration, Tag)
  elseif Record.VisualStyle == "SpecialTopBlackBoard" then
    return nil ~= UIManager and nil ~= UIManager.SpecialTopBlackBoardController and UIManager.SpecialTopBlackBoardController:StartFadeOutBlackBoard(Duration, Tag, TransitionID) == true
  elseif Record.VisualStyle == "WhiteBoard" then
    return nil ~= UIManager and nil ~= UIManager.WhiteBoardController and true == UIManager.WhiteBoardController:StartFadeOutWhiteBoard(Duration, Tag, TransitionID)
  elseif Record.VisualStyle == "BlackBoardFocus" then
    if nil == UIManager or nil == UIManager.BlackBoardController then
      return false
    end
    return true == UIManager.BlackBoardController:StartFocusFadeOut(Duration, Tag, nil ~= Args and Args[1] or nil, TransitionID)
  elseif Record.VisualStyle == "Dynamic" then
    return nil ~= UIManager and nil ~= UIManager.DynamicTransitionWidgetController and true == UIManager.DynamicTransitionWidgetController:FinishTransition_Dynamic(Record.DynamicStyleRowID, Tag, TransitionID)
  elseif Record.VisualStyle == "Bird" then
    return nil ~= UIManager and nil ~= UIManager.TransitionWidgetController and true == UIManager.TransitionWidgetController:FinishTransition_General(Tag, TransitionID)
  end
  return false
end

function lt_UITransitionController:EndTransition(TransitionID, Duration, Tag, Args)
  if nil == TransitionID then
    _SP.Logger.LogWarn("lt_UITransitionController:EndTransition TransitionID is nil")
    return false
  end
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    _SP.Logger.LogWarn("lt_UITransitionController:EndTransition record not found, TransitionID=%s Tag=%s", tostring(TransitionID), tostring(Tag))
    return false
  end
  if Record.bEndRequested == true then
    _SP.Logger.LogWarn("lt_UITransitionController:EndTransition already requested, TransitionID=%s Tag=%s", tostring(TransitionID), tostring(Tag))
    return false
  end
  Duration = Duration or Record.Duration or 0.2
  Tag = Tag or Record.Tag or string.format("lt_UITransitionController:EndTransition StyleID=%s", tostring(Record.StyleID))
  Args = Args or Record.Args or {}
  Record.bEndRequested = true
  self:ReleaseTransitionAudio(TransitionID)
  self:LogTransition("EndTransitionBegin", TransitionID, string.format("Duration=%s Tag=%s", tostring(Duration), tostring(Tag)))
  if true ~= self:EndTransitionVisual(TransitionID, Duration, Tag, Args) then
    _SP.Logger.LogWarn("lt_UITransitionController:EndTransition visual release failed, force completing callbacks, TransitionID=%s", tostring(TransitionID))
    self:ForceCompleteTransitionRecord(TransitionID, "VisualReleaseFailed")
    return false
  end
  self:TryFinalizeTransitionRecord(TransitionID)
  return true
end

function lt_UITransitionController:CPPCallBack_TransAnimInEnd(TransitionID)
  TransitionID = tonumber(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    _SP.Logger.LogWarn("lt_UITransitionController:CPPCallBack_TransAnimInEnd stale callback, TransitionID=%s", tostring(TransitionID))
    return
  end
  if Record.bInCallbackReceived == true then
    _SP.Logger.LogWarn("lt_UITransitionController:CPPCallBack_TransAnimInEnd duplicate callback, TransitionID=%s", tostring(TransitionID))
    return
  end
  Record.bInCallbackReceived = true
  local bHasListener = self:HasMulticastListener(Record.MulticastIn)
  self:LogTransition("CPPCallBack_TransAnimInEnd", TransitionID, string.format("bHasListener=%s", tostring(bHasListener)))
  if not bHasListener and self:TransitionExpectsAnimDelegate(Record.StyleID) then
    _SP.Logger.LogWithGFrameNumber("lt_UITransitionController:CPPCallBack_TransAnimInEnd no listener, TransitionID=%s Style=%s Tag=%s", tostring(TransitionID), self:GetTransitionStyleName(Record.StyleID), tostring(Record.Tag))
  end
  _SP.UIManager:TryCompactLayerRootOrderBands()
  if bHasListener then
    Record.MulticastIn:Broadcast()
  end
  self:TryFinalizeTransitionRecord(TransitionID)
end

function lt_UITransitionController:CPPCallBack_TransAnimOutEnd(TransitionID)
  TransitionID = tonumber(TransitionID)
  local Record = self:GetTransitionRecord(TransitionID)
  if nil == Record then
    _SP.Logger.LogWarn("lt_UITransitionController:CPPCallBack_TransAnimOutEnd stale callback, TransitionID=%s", tostring(TransitionID))
    return
  end
  if Record.bOutCallbackReceived == true then
    _SP.Logger.LogWarn("lt_UITransitionController:CPPCallBack_TransAnimOutEnd duplicate callback, TransitionID=%s", tostring(TransitionID))
    return
  end
  if true ~= Record.bInCallbackReceived then
    self:CPPCallBack_TransAnimInEnd(TransitionID)
    Record = self:GetTransitionRecord(TransitionID)
    if nil == Record then
      return
    end
  end
  Record.bOutCallbackReceived = true
  self:ReleaseInputLock(TransitionID, Record)
  local bHasListener = self:HasMulticastListener(Record.MulticastOut)
  self:LogTransition("CPPCallBack_TransAnimOutEnd", TransitionID, string.format("bHasListener=%s", tostring(bHasListener)))
  if not bHasListener and self:TransitionExpectsAnimDelegate(Record.StyleID) then
    _SP.Logger.LogWithGFrameNumber("lt_UITransitionController:CPPCallBack_TransAnimOutEnd no listener, TransitionID=%s Style=%s Tag=%s", tostring(TransitionID), self:GetTransitionStyleName(Record.StyleID), tostring(Record.Tag))
  end
  if bHasListener then
    Record.MulticastOut:Broadcast()
  end
  self:TryFinalizeTransitionRecord(TransitionID)
end

return lt_UITransitionController
