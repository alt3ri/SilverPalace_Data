local s_CSM_UITG_UITrackableGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ETrackUIPhase = {
  None = 0,
  StartTip = 1,
  Tracking = 2,
  LostTarget = 3,
  Finished = 4
}
local GameStartShowDuration = 3

function s_CSM_UITG_UITrackableGameplaySystem:OnConstruct(waitingList)
  local EState = _SP.DataManager.DataEnumTypeConfig.ETrackGameplayState
  self.GamePlayStateFuncs = {
    [EState.Start] = self.OnTrackGameStateStart,
    [EState.End] = self.OnTrackGameFinished,
    [EState.SucessPlayShow] = self.OnTrackGameStateSuccess,
    [EState.Success] = self.TryExitSystem,
    [EState.FailedByFound] = self.OnTrackGameStateFailedByFound,
    [EState.FailedByLose] = self.OnTrackGameStateFailedByLose
  }
  self.WidgetNames = {
    GameStart = "UMG_Track_Start",
    Playing = "UMG_Track_Progress_New",
    CountDown = "UMG_Track_Countdown"
  }
  self.Track_End_States = {
    [EState.End] = true,
    [EState.SucessPlayShow] = true,
    [EState.Success] = true,
    [EState.FailedByFound] = true,
    [EState.FailedByLose] = true
  }
  self.Default_AlertValue = 0
  self.Last_AlertValue = self.Default_AlertValue
  self.CurUIPhase = ETrackUIPhase.None
end

function s_CSM_UITG_UITrackableGameplaySystem:OnInitialize(waitingList)
  self.SM_GamePlay_Track = self.ParentSubModule:GetOtherSubModule("TrackableGameplay")
  if self.SM_GamePlay_Track then
    self.S_GamePlay_TrackSys = self.SM_GamePlay_Track:GetSubModuleSystem("TrackableGameplaySystem")
    self.SM_ConfirmAndPause = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
    self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
      SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_UITrackableGameplay_Start
    })
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnActive()
end

function s_CSM_UITG_UITrackableGameplaySystem:OnClear(waitingList)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnUnInitialize()
  self:TryExitSystem()
end

function s_CSM_UITG_UITrackableGameplaySystem:GetTrackNPCInfo()
  return self.NPCID
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackStateChanged(State, ...)
  _SP.Logger.Log("s_CSM_UITG_UITrackableGameplaySystem:OnTrackStateChanged() StateChanged %s", tostring(State))
  self.CurState = State
  if self.GamePlayStateFuncs[State] then
    self.GamePlayStateFuncs[State](self, ...)
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:OnLostTarget(bLostingTarget, RemainTime)
  if self:IsFinished() then
    return
  end
  if bLostingTarget then
    self:EnterLostTargetPhase(RemainTime)
  else
    self:EnterTrackingPhase()
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:OnPauseGame(bPausing)
  self.bPauseGame = bPausing
end

function s_CSM_UITG_UITrackableGameplaySystem:ResetGameMark()
  self.bShowGameStarted = false
end

function s_CSM_UITG_UITrackableGameplaySystem:IsGameStarted()
  return self.S_GamePlay_TrackSys:IsGameStarted() and self.bShowGameStarted
end

function s_CSM_UITG_UITrackableGameplaySystem:OnSystemFunctionActive(Params)
  if not (Params and Params.ActiveParams) or not Params.ActiveParams.Normal then
    _SP.Logger.LogError("s_CSM_UITG_UITrackableGameplaySystem:OnSystemFunctionActive() Params.ActiveParams is nil Please Check")
    return
  end
  local InParams = Params.ActiveParams.Normal
  self.NPCID = InParams.NPCID
  self.ExitCallback = InParams.ExitCallback
  self.RestartCallback = InParams.RestartCallback
  self.CallbackObject = InParams.LuaObject
  self.OnStateChangedHandleID = self.SM_GamePlay_Track:RegisterStateChanged(self, self.OnTrackStateChanged)
  self.OnLostTarhgetHandleID = self.SM_GamePlay_Track:RegisterLostingtarget(self, self.OnLostTarget)
  self.PauseGameHandleID = self.SM_ConfirmAndPause:RegisterPauseFunction(self, self.OnPauseGame)
  if self.S_GamePlay_TrackSys:IsGameStarted() and not self.bShowGameStarted then
    self:OnTrackGameStateStart()
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:OnSystemFunctionDeActive(Params)
  if self.OnStateChangedHandleID then
    self.SM_GamePlay_Track:UnregisterStateChanged(self.OnStateChangedHandleID)
    self.OnStateChangedHandleID = nil
  end
  if self.OnLostTarhgetHandleID then
    self.SM_GamePlay_Track:UnregisterLostingtarget(self.OnLostTarhgetHandleID)
    self.OnLostTarhgetHandleID = nil
  end
  if self.PauseGameHandleID then
    self.SM_ConfirmAndPause:UnregisterPauseFunction(self.PauseGameHandleID)
    self.PauseGameHandleID = nil
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:EnterStartTipPhase()
  self.CurUIPhase = ETrackUIPhase.StartTip
  self.bTracking = false
  self.bLostingTarget = false
  self.ExitMark = false
  self.GameStartShowTime = 0
  self.NPCAlertValue = self.S_GamePlay_TrackSys:GetAlertValue()
  self:ControlGameStart(true)
  self:ControlGameProgress(false)
  self:ControlGameCountDown(false)
  self:ControlTick(true)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnStartShowComplete()
  self:ControlGameStart(false)
  if self.CurUIPhase == ETrackUIPhase.LostTarget and self.LostTargetRemainTime and self.LostTargetRemainTime > 0 then
    self:EnterLostTargetPhase(self.LostTargetRemainTime)
  else
    self:EnterTrackingPhase(true)
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:EnterTrackingPhase(bIgnoreUIPhase)
  if not bIgnoreUIPhase and self.CurUIPhase == ETrackUIPhase.Tracking then
    return
  end
  self.CurUIPhase = ETrackUIPhase.Tracking
  self.bTracking = true
  self.bLostingTarget = false
  self.bShowGameStarted = true
  self.Last_AlertValue = self.S_GamePlay_TrackSys:GetAlertValue()
  if not self:IsStartShowComplete() then
    return
  end
  if self:IsFinished() then
    return
  end
  self:ControlGameProgress(true)
  self:ControlGameCountDown(false)
end

function s_CSM_UITG_UITrackableGameplaySystem:EnterLostTargetPhase(RemainTime)
  if not RemainTime or RemainTime < 0 then
    _SP.Logger.LogError("s_CSM_UITG_UITrackableGameplaySystem:OnLostTarget() Param RemainTime is not valid Please Check")
    return
  end
  self.CurUIPhase = ETrackUIPhase.LostTarget
  self.bLostingTarget = true
  self.LostTargetRemainTime = RemainTime
  self.LostTargetTimeMark = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  self.CountDownController:SetLostTargetCountDownTime(RemainTime)
  if not self:IsStartShowComplete() then
    return
  end
  if self:IsFinished() then
    return
  end
  self:ControlGameProgress(false)
  self:ControlGameCountDown(true)
end

function s_CSM_UITG_UITrackableGameplaySystem:EnterFinishedPhase()
  self.CurUIPhase = ETrackUIPhase.Finished
  self.bTracking = false
  self.bLostingTarget = false
  self:ControlTick(false)
  self:ControlGameStart(false)
  self:ControlGameProgress(false)
  self:ControlGameCountDown(false)
  self:ResetGameMark()
end

function s_CSM_UITG_UITrackableGameplaySystem:IsFinished()
  return self.CurUIPhase == ETrackUIPhase.Finished
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameStateStart()
  if self.CurUIPhase == ETrackUIPhase.StartTip then
    return
  end
  self:InitGameStartController()
  self:InitGameProgressController()
  self:InitGameCountController()
  local TrackNpcTransID = self:GetTrackNPCInfo()
  local TipParam = {
    GmaePlayTipTitleID = 1760100001,
    GamePlayTipParams = {
      1760100012,
      _SP.LocalizeUtil.LocalizeMark(0),
      TrackNpcTransID
    },
    bGmaePlayShowContent = true
  }
  self.StartController:ShowSuccessAnim(false)
  self.StartController:ShowGamePlayTip(TipParam)
  self:EnterStartTipPhase()
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameStateSuccess()
  self:EnterFinishedPhase()
  self.StartController:ShowSuccessAnim(true)
  self:ControlGameStart(true)
  local SuccessParam = {GmaePlayTipTitleID = 1760100002, bGmaePlayShowContent = false}
  self.StartController:ShowGamePlayTip(SuccessParam)
  local SuccessOutTime = self.StartController:GetSuccessTimeConfig()
  local TotalShowTime = self.SM_GamePlay_Track.SubModuleConfig.SuccessShowDuration
  local PlayOutAnimTime = TotalShowTime - SuccessOutTime
  self.Timer_StartSuccessOutAnim = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_StartSuccessOutAnim:Bind(self, self.OnTrackGameStateSuccessShowEnd)
  self.Timer_StartSuccessOutAnim:Reset()
  self.Timer_StartSuccessOutAnim:Start(false, PlayOutAnimTime)
  self.OnSuccessShow_CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnSuccessShowCoreTick)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnSuccessShowCoreTick(DeltaTime)
  if self.Timer_StartSuccessOutAnim and self.Timer_StartSuccessOutAnim:IsStart() then
    self.Timer_StartSuccessOutAnim:TickEvent(DeltaTime)
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameStateSuccessShowEnd()
  self.ParentSubModule:CloseWidget(self.WidgetNames.GameStart)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameStateFailedByFound()
  self:EnterFinishedPhase()
  self:ShowFailUI(_SP.DataManager.DataEnumTypeConfig.CommonFailType.TrackFail, 1760100014)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameStateFailedByLose()
  self:EnterFinishedPhase()
  self:ShowFailUI(_SP.DataManager.DataEnumTypeConfig.CommonFailType.TrackLose, 1760100013)
end

function s_CSM_UITG_UITrackableGameplaySystem:OnTrackGameFinished()
  self:EnterFinishedPhase()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
  if self.ExitMark then
    self:TryExitSystem()
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:ShowFailUI(FailType, FailReasonTextID)
  local TrackNpcTransID = self:GetTrackNPCInfo()
  local StringTipsTable = {}
  if TrackNpcTransID then
    table.insert(StringTipsTable, _SP.MultiLanguageManager:TryGetLocalizedText(1760100017, _SP.LocalizeUtil.LocalizeMark(0), TrackNpcTransID))
  end
  table.insert(StringTipsTable, _SP.MultiLanguageManager:TryGetLocalizedText(FailReasonTextID))
  local Param = {
    ID = FailType,
    StringTips = StringTipsTable,
    HideSuggest = true,
    BtnParams = {
      {
        Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
        Luaobject = self,
        Callback = self.QuitTrackGame
      },
      {
        Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Retry,
        Luaobject = self,
        Callback = self.RestartTrackGame
      }
    }
  }
  self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
  if not self.DeathUIHandle then
    _SP.Logger.LogWarn("s_CSM_UITG_UITrackableGameplaySystem:ShowFailUI Switch Death SystemFunction Failed, FailType=%s", tostring(FailType))
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:QuitTrackGame()
  self:ResetGameMark()
  if self.ExitCallback then
    self.ExitCallback(self.CallbackObject)
  end
  self.ExitMark = true
end

function s_CSM_UITG_UITrackableGameplaySystem:RestartTrackGame()
  self:ResetGameMark()
  if self.RestartCallback then
    self.RestartCallback(self.CallbackObject)
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
  if self.OnSuccessShow_CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnSuccessShow_CoreTickHandle)
    self.OnSuccessShow_CoreTickHandle = nil
  end
  self:ControlTick(false)
  self:ResetGameMark()
end

function s_CSM_UITG_UITrackableGameplaySystem:ControlTick(bTick)
  if bTick then
    if not self.OnCoreTickHandle then
      self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
  elseif self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:IsStartShowComplete()
  return self.GameStartShowTime >= GameStartShowDuration
end

function s_CSM_UITG_UITrackableGameplaySystem:OnCoreTick(DeltaTime)
  if self.bPauseGame then
    return
  end
  if self:IsFinished() then
    return
  end
  if self.CurUIPhase == ETrackUIPhase.LostTarget then
    self.LostTargetRemainTime = math.max(self.LostTargetRemainTime - DeltaTime, 0)
    self.CountDownController:SetLostTargetCountDownTime(self.LostTargetRemainTime)
    if 0 == self.LostTargetRemainTime then
      self:ControlGameCountDown(false)
    end
  end
  if not self:IsStartShowComplete() then
    self.GameStartShowTime = math.min(self.GameStartShowTime + DeltaTime, GameStartShowDuration)
    if self.GameStartShowTime >= GameStartShowDuration then
      self:OnStartShowComplete()
    end
    return
  end
  if self.CurUIPhase == ETrackUIPhase.Tracking then
    local AlertValue = self.S_GamePlay_TrackSys:GetAlertValue() / 100
    if self.ProgressController then
      self.ProgressController:SetTrackingProgress(AlertValue, self.Last_AlertValue)
    end
    self.Last_AlertValue = AlertValue
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:_InitControllerByName(WidgetName)
  self:ControlWidget(WidgetName, false)
  local Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(WidgetName)
  return Controller
end

function s_CSM_UITG_UITrackableGameplaySystem:InitGameStartController()
  self.StartController = self:_InitControllerByName(self.WidgetNames.GameStart)
end

function s_CSM_UITG_UITrackableGameplaySystem:InitGameProgressController()
  self.ProgressController = self:_InitControllerByName(self.WidgetNames.Playing)
end

function s_CSM_UITG_UITrackableGameplaySystem:InitGameCountController()
  self.CountDownController = self:_InitControllerByName(self.WidgetNames.CountDown)
end

function s_CSM_UITG_UITrackableGameplaySystem:ControlWidget(WidgetName, bShow)
  if bShow then
    self.ParentSubModule:OpenWidget(WidgetName)
  else
    self.ParentSubModule:CloseWidget(WidgetName)
  end
end

function s_CSM_UITG_UITrackableGameplaySystem:ControlGameStart(bShow)
  self:ControlWidget(self.WidgetNames.GameStart, bShow)
end

function s_CSM_UITG_UITrackableGameplaySystem:ControlGameProgress(bShow)
  self:ControlWidget(self.WidgetNames.Playing, bShow)
end

function s_CSM_UITG_UITrackableGameplaySystem:ControlGameCountDown(bShow)
  self:ControlWidget(self.WidgetNames.CountDown, bShow)
end

return s_CSM_UITG_UITrackableGameplaySystem
