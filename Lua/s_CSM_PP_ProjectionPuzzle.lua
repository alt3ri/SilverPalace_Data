local s_CSM_PP_ProjectionPuzzle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PP_ProjectionPuzzle:OnConstruct()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_PP_ProjectionPuzzle:OnInitialize()
  self.PuzzleState = self.SubModuleConfig.PuzzleState.Invalid
  self.CompletionTimeMS = 0
end

function s_CSM_PP_ProjectionPuzzle:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.NetEstablishHandle)
  if self.FinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.FinishRspHandle)
    self.FinishRspHandle = nil
  end
  self:_SetTickEnable(false)
  self:_SetHUDOpen(false)
  self:_StopCameraAnimation()
  self:_SetPauseEnable(false)
  self.ActivityID = nil
  self.LevelID = nil
  self.SettlementData = nil
  self.AnimCameraID = nil
  self.TimerEvent_CameraAnimation = nil
end

function s_CSM_PP_ProjectionPuzzle:OnEstablish()
  if self.FinishRspHandle then
    _SP.Logger.LogFormat("[ProjectionPuzzle] OnEstablish resend finish request ActivityID=%s LevelID=%s", tostring(self.ActivityID), tostring(self.LevelID))
    _SP.NetWork:UnRegisterNetHandler(self.FinishRspHandle)
    self.FinishRspHandle = nil
    self:_RequestFinishPuzzle()
  end
end

function s_CSM_PP_ProjectionPuzzle:OnCoreTick(DeltaTime)
  if self.PuzzleState == self.SubModuleConfig.PuzzleState.Playing then
    self.CompletionTimeMS = self.CompletionTimeMS + DeltaTime * 1000
  end
  if self.TimerEvent_CameraAnimation then
    self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
  end
end

function s_CSM_PP_ProjectionPuzzle:EnterProjectionPuzzle(LevelID)
  _SP.Logger.LogFormat("[ProjectionPuzzle] EnterProjectionPuzzle LevelID=%s", tostring(LevelID))
  local bContinuePuzzle = self.PuzzleState == self.SubModuleConfig.PuzzleState.Settled
  if self.PuzzleState ~= self.SubModuleConfig.PuzzleState.Invalid and not bContinuePuzzle then
    _SP.Logger.LogFormat("[ProjectionPuzzle] EnterProjectionPuzzle return false")
    return false
  end
  self.LevelID = LevelID
  self.CompletionTimeMS = 0
  self.SettlementData = nil
  self:_SetTickEnable(true)
  self:_SetupMechanism()
  if bContinuePuzzle then
    self:_StartPlaying("Continue projection puzzle without camera animation")
  else
    self:_StartCameraAnimation()
  end
  if self.TimerEvent_CameraAnimation then
    self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.CameraAnimation, "CameraAnimation started")
  else
    self:_StartPlaying("CameraAnimation skipped")
  end
  _SP.Logger.LogFormat("[ProjectionPuzzle] EnterProjectionPuzzle success")
  return true
end

function s_CSM_PP_ProjectionPuzzle:_SetupMechanism()
end

function s_CSM_PP_ProjectionPuzzle:_StartCameraAnimation()
  _SP.Logger.Log("[ProjectionPuzzle] StartCameraAnimation")
  if self.TimerEvent_CameraAnimation then
    _SP.Logger.Log("[ProjectionPuzzle] StartCameraAnimation skipped already started")
    return
  end
  local TargetInstanceID = self.SubModuleConfig.CameraTargetInstanceID
  if not TargetInstanceID then
    _SP.Logger.LogWarn("[ProjectionPuzzle] camera target is not configured")
    return
  end
  local InteractingObjectModule = self:GetOtherSubModule("InteractingObjectSubModule")
  local PlayLocation = InteractingObjectModule and InteractingObjectModule:GetInteractingObjectTransform(TargetInstanceID)
  if not PlayLocation then
    _SP.Logger.LogWarn("[ProjectionPuzzle] camera target transform is not available")
    return
  end
  local CameraPosition = self.SubModuleConfig.CameraRelativeLocation
  local CameraRotation = self.SubModuleConfig.CameraRelativeRotation
  if not (CameraPosition and CameraRotation) or not self.SubModuleConfig.CameraFOV then
    _SP.Logger.LogWarn("[ProjectionPuzzle] camera parameters are not configured")
    return
  end
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self._OnCameraAnimationEnd)
  self.TimerEvent_CameraAnimation:Start(false, 1)
  local StartPoint = _SP.TypeConversion.NewTransform(CameraPosition, CameraRotation)
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, self.SubModuleConfig.CameraFOV, StartPoint, self.SubModuleConfig.CameraBlendInTime, self.SubModuleConfig.CameraBlendOutTime)
end

function s_CSM_PP_ProjectionPuzzle:_OnCameraAnimationEnd()
  _SP.Logger.Log("[ProjectionPuzzle] OnCameraAnimationEnd")
  if self.PuzzleState == self.SubModuleConfig.PuzzleState.CameraAnimation then
    self:_StartPlaying()
  end
  self.TimerEvent_CameraAnimation = nil
end

function s_CSM_PP_ProjectionPuzzle:_StartPlaying(Reason)
  _SP.Logger.Log("[ProjectionPuzzle] StartPlaying")
  self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Playing, Reason or "CameraAnimation finished")
  self:_SetHUDOpen(true)
  self:_SetPauseEnable(true)
end

function s_CSM_PP_ProjectionPuzzle:_SetPauseEnable(bEnable)
  local ConfirmAndPauseModule = self.ParentSubModule:GetOtherSubModule("ConfirmAndPause")
  if not ConfirmAndPauseModule then
    return
  end
  if bEnable then
    if not self.PauseHandle then
      local PopupDialogParams = {
        PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.ProjectionPuzzle,
        LuaObject = self,
        PauseButtonCallback = self._PauseButtonCallBack
      }
      self.PauseHandle = ConfirmAndPauseModule:SetPauseParam(PopupDialogParams)
    end
    if not self.PauseBindID then
      self.PauseBindID = ConfirmAndPauseModule:RegisterPauseFunction(self, self.OnGameplayPaused)
    end
  else
    if self.PauseHandle then
      ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
      self.PauseHandle = nil
    end
    if self.PauseBindID then
      ConfirmAndPauseModule:UnregisterPauseFunction(self.PauseBindID)
      self.PauseBindID = nil
    end
  end
end

function s_CSM_PP_ProjectionPuzzle:_PauseButtonCallBack(PauseButtonEnum)
  _SP.Logger.LogFormat("[ProjectionPuzzle] PauseButtonCallBack Button=%s", tostring(PauseButtonEnum))
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self:LeavePuzzle()
  end
end

function s_CSM_PP_ProjectionPuzzle:OnGameplayPaused(bPaused)
  _SP.Logger.LogFormat("[ProjectionPuzzle] OnGameplayPaused Paused=%s", tostring(bPaused))
  if bPaused then
    if self.PuzzleState == self.SubModuleConfig.PuzzleState.Playing then
      self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Paused, "ConfirmAndPause callback paused gameplay")
    end
  elseif self.PuzzleState == self.SubModuleConfig.PuzzleState.Paused then
    self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Playing, "ConfirmAndPause callback resumed gameplay")
  end
end

function s_CSM_PP_ProjectionPuzzle:LeavePuzzle()
  _SP.Logger.Log("[ProjectionPuzzle] LeavePuzzle")
  if self.PuzzleState == self.SubModuleConfig.PuzzleState.Invalid then
    _SP.Logger.Log("[ProjectionPuzzle] LeavePuzzle return false")
    return
  end
  self:_SetPauseEnable(false)
  self:_SetHUDOpen(false)
  self:_StopCameraAnimation()
  self:_SetTickEnable(false)
  self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Invalid, "Leave Puzzle")
  self.SettlementData = nil
  self.LevelID = nil
end

function s_CSM_PP_ProjectionPuzzle:_StopCameraAnimation()
  _SP.Logger.Log("[ProjectionPuzzle] StopCameraAnimation")
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
  self.TimerEvent_CameraAnimation = nil
end

function s_CSM_PP_ProjectionPuzzle:FinishPuzzle()
  _SP.Logger.Log("[ProjectionPuzzle] FinishPuzzle")
  if self.PuzzleState ~= self.SubModuleConfig.PuzzleState.Playing and self.PuzzleState ~= self.SubModuleConfig.PuzzleState.Paused then
    _SP.Logger.Log("[ProjectionPuzzle] FinishPuzzle return false")
    return
  end
  self:_SetPauseEnable(false)
  self:_SetHUDOpen(false)
  self:_SetTickEnable(false)
  self:_RequestFinishPuzzle()
end

function s_CSM_PP_ProjectionPuzzle:_RequestFinishPuzzle()
  _SP.Logger.LogFormat("[ProjectionPuzzle] RequestFinishPuzzle ActivityID=%s LevelID=%s CompletionTimeMS=%s", tostring(self.ActivityID), tostring(self.LevelID), tostring(self.CompletionTimeMS))
  local ReqBody = {
    activity_id = self.ActivityID,
    level_id = self.LevelID,
    score = math.floor(self.CompletionTimeMS / 1000)
  }
  if not self.FinishRspHandle then
    self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Settling, "sending puzzle settlement")
    self.FinishRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHALLENGE_STAGE_FINISH_LEVEL_RSP.cmd, self, self.OnFinishPuzzleRsp)
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHALLENGE_STAGE_FINISH_LEVEL_REQ, ReqBody, false)
  end
end

function s_CSM_PP_ProjectionPuzzle:OnFinishPuzzleRsp(MsgInfo)
  _SP.Logger.LogFormat("[ProjectionPuzzle] OnFinishPuzzleRsp Result=%s", tostring(MsgInfo and MsgInfo.result))
  if self.FinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.FinishRspHandle)
    self.FinishRspHandle = nil
  end
  if 0 == MsgInfo.result then
    self.SettlementData = {
      ActivityID = MsgInfo.activity_id,
      LevelID = MsgInfo.level_id,
      bNewBest = MsgInfo.is_new_best == true or false,
      CompletionTimeMS = math.floor(self.CompletionTimeMS / 1000)
    }
    if self.PuzzleState == self.SubModuleConfig.PuzzleState.Settling then
      self:_ChangePuzzleState(self.SubModuleConfig.PuzzleState.Settled, "Finish response handled and puzzle context kept")
      local SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("ProjectionPuzzleMainUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Settlement")
      if not SwitcherHandle then
        _SP.Logger.LogWarn("[ProjectionPuzzle] OnFinishPuzzleRsp open settlementui failed")
      end
    end
  else
    _SP.Logger.LogWarn("[ProjectionPuzzle] OnFinishPuzzleRsp failed, MsgInfo.result=%s", tostring(_SP.NetWork:GetErrorMessage(MsgInfo.result)))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_PP_ProjectionPuzzle:_ChangePuzzleState(PuzzleState, Reason)
  _SP.Logger.LogFormat("[ProjectionPuzzle] StateChanged %s -> %s Reason=%s", self:_GetPuzzleStateName(self.PuzzleState), self:_GetPuzzleStateName(PuzzleState), tostring(Reason))
  self.PuzzleState = PuzzleState
end

function s_CSM_PP_ProjectionPuzzle:_GetPuzzleStateName(PuzzleState)
  return self.SubModuleConfig.PuzzleStateNameMap[PuzzleState] or string.format("Unknown(%s)", tostring(PuzzleState))
end

function s_CSM_PP_ProjectionPuzzle:GetProjectionPuzzleSettlementData()
  return self.SettlementData
end

function s_CSM_PP_ProjectionPuzzle:_SetHUDOpen(bOpen)
  _SP.Logger.LogFormat("[ProjectionPuzzle] SetHUDOpen Open=%s", tostring(bOpen))
  if bOpen then
    if self.HUDHandle then
      return
    else
      self.HUDHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_ProjectionPuzzle", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "MainHUD_ProjectionPuzzle")
      if not self.HUDHandle then
        _SP.Logger.LogWarn("[ProjectionPuzzle] failed to switch HUD group")
      end
    end
  elseif self.HUDHandle then
    self.HUDHandle:OnSystemExit()
    self.HUDHandle = nil
  end
end

function s_CSM_PP_ProjectionPuzzle:_SetTickEnable(bEnable)
  if bEnable and not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bEnable and self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

return s_CSM_PP_ProjectionPuzzle
