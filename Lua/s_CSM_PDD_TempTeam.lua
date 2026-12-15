local s_CSM_PDD_TempTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ETmpTeamType = {
  Invalid = 0,
  AreaChecker = 1,
  LA = 2,
  PlayerTeam = 3
}
local SystemFunctionType_SwitchTempTeam = _SP.SystemFunctionController.Config.SystemFunctionType.SwitchTempTeam
local TEMP_SKIN_EVENT_SETTLE_SECONDS = 0.2

function s_CSM_PDD_TempTeam:RegisterSwitchTempTeam(luaobject, callback, ...)
  return self.OnSwitchTempTeam:Register(luaobject, callback, ...)
end

function s_CSM_PDD_TempTeam:UnRegisterSwitchTempTeam(bindId)
  self.OnSwitchTempTeam:UnRegister(bindId)
end

function s_CSM_PDD_TempTeam:OnConstruct()
  self:InitParam()
  self.recycleTmpTeam = false
  self.bGameplaySystem = true
  self.OnSwitchTempTeam = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TempTeamUpdateEventId = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_SET_TMP_TEAM_RSP.cmd, self, self.OnTempTeamUpdateRsp)
  self.InInteractState = false
  self._bActiveStarted = false
  self.Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer:Bind(self, self.ShowErrorTip)
  self._b_temp_skin_waiting = false
  self._temp_skin_pending_map = {}
  self._temp_skin_reused_pawn_set = nil
  self._temp_skin_prev_pawn_skin_map = nil
  self._temp_skin_wait_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._temp_skin_wait_timer:Bind(self, self._OnTempSkinWaitTimeout)
  self._temp_skin_settle_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._temp_skin_settle_timer:Bind(self, self._OnTempSkinSettleTimeout)
  self._temp_skin_changed_event_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChanged, self, self._OnTeamCharacterSkinChanged)
  self._temp_skin_failed_event_id = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChangeFailed, self, self._OnTeamCharacterSkinChangeFailed)
end

function s_CSM_PDD_TempTeam:OnInitialize()
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PddTempTeam)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.recycleTmpTeam = false
end

function s_CSM_PDD_TempTeam:InitParam()
  self.Param = {
    tmpTeamType = ETmpTeamType.Invalid,
    team_type = 0,
    team_src = {src = 0, src_ext = 0}
  }
end

function s_CSM_PDD_TempTeam:OnUnInitialize()
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PddTempTeam)
  end
  if self.TempTeamUpdateEventId then
    _SP.NetWork:UnRegisterNetHandler(self.TempTeamUpdateEventId)
    self.TempTeamUpdateEventId = nil
  end
  if nil ~= self.Timer then
    self.Timer:UnBind()
    self.Timer:Reset()
    self.Timer = nil
  end
  self:_FinishTempSkinWait()
  if nil ~= self._temp_skin_wait_timer then
    self._temp_skin_wait_timer:UnBind()
    self._temp_skin_wait_timer:Reset()
    self._temp_skin_wait_timer = nil
  end
  if nil ~= self._temp_skin_settle_timer then
    self._temp_skin_settle_timer:UnBind()
    self._temp_skin_settle_timer:Reset()
    self._temp_skin_settle_timer = nil
  end
  if nil ~= self._temp_skin_changed_event_id then
    _SP.CppEventCenter:UnRegisterCppEvent(self._temp_skin_changed_event_id)
    self._temp_skin_changed_event_id = nil
  end
  if nil ~= self._temp_skin_failed_event_id then
    _SP.CppEventCenter:UnRegisterCppEvent(self._temp_skin_failed_event_id)
    self._temp_skin_failed_event_id = nil
  end
end

function s_CSM_PDD_TempTeam:UpdateParamData(tmpTeamType, team_type, team_src, team_src_ext)
  self.Param.tmpTeamType = tmpTeamType
  self.Param.team_type = team_type
  self.Param.team_src.src = team_src
  self.Param.team_src.src_ext = team_src_ext
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:UpdateParamData tmpTeamType %d team_type %d team_src %d team_src_ext %d", tmpTeamType, team_type, team_src, team_src_ext)
end

function s_CSM_PDD_TempTeam:MakeParamData(tmpTeamType, team_type, team_src, team_src_ext)
  local Param = {
    tmpTeamType = ETmpTeamType.Invalid,
    team_type = 0,
    team_src = {src = 0, src_ext = 0}
  }
  Param.tmpTeamType = tmpTeamType
  Param.team_type = team_type
  Param.team_src.src = team_src
  Param.team_src.src_ext = team_src_ext
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:MakeParamData tmpTeamType %d team_type %d team_src %d team_src_ext %d", tmpTeamType, team_type, team_src, team_src_ext)
  return Param
end

function s_CSM_PDD_TempTeam:OnSystemFuncEnable(system_function_type, params)
  if system_function_type ~= SystemFunctionType_SwitchTempTeam then
    return
  end
  local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker
  local PersistData = params.EnableParams[Source_AreaChecker].PersistData
  if not PersistData then
    _SP.Logger.LogError("s_CSM_PDD_TempTeam:OnSystemFuncEnable PersistData is nil")
    return
  end
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnSystemFuncEnable ")
  local Param = self:MakeParamData(ETmpTeamType.AreaChecker, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WORLD, PersistData.ID, PersistData.TaskType)
  self:TrySwitchTempTeam(Param)
end

function s_CSM_PDD_TempTeam:OnSystemFuncDisable(system_function_type, params)
  if system_function_type ~= SystemFunctionType_SwitchTempTeam then
    return
  end
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnSystemFuncDisable ")
  self:SwitchTempTeamToMainTeam()
end

function s_CSM_PDD_TempTeam:SwitchTempTeamFromLA(Params)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:SwitchTempTeamFromLA ")
  local Param = self:MakeParamData(ETmpTeamType.LA, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_MAP, Params.src, Params.src_ext)
  self:TrySwitchTempTeam(Param)
end

function s_CSM_PDD_TempTeam:SwitchTempTeamToMainTeam(Params)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:SwitchTempTeamToMainTeam ")
  local Param = self:MakeParamData(ETmpTeamType.PlayerTeam, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE, 0, 0)
  self:TrySwitchTempTeam(Param)
end

function s_CSM_PDD_TempTeam:TrySwitchTempTeam(Param)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:TrySwitchTempTeam ")
  self:StartSystem(Param)
end

function s_CSM_PDD_TempTeam:SendSwitchTempTeamMsg(msg)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
    _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:SendSwitchTempTeamMsg skip, enter map requested, bActiveStarted = %s", tostring(self._bActiveStarted))
    self:UnRegisterCharacterCreateEvt()
    if self._bActiveStarted then
      self._bActiveStarted = false
      self.GameplaySystemHandle:OnSystemActiveFinished()
      self.GameplaySystemHandle:TryExit()
    end
    return
  end
  local req = {
    team_type = msg.team_type,
    team_src = msg.team_src
  }
  if not self.TeamDataSystem then
    self.TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  end
  self.TeamDataSystem:UpdateTmpTeamMsg(req, true)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_SET_TMP_TEAM_REQ, req, false)
  _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:SendSwitchTempTeamMsg, team_type = %d, team_src = %d, team_src_ext = %d", req.team_type, req.team_src.src, req.team_src.src_ext)
end

function s_CSM_PDD_TempTeam:RegisterCharacterCreateEvt()
  self.TeamDataSystem = self:GetSubModuleOtherSystem("TeamData")
  if self.TeamDataSystem then
    if self.OnTeamDataChangeHandle then
      self.TeamDataSystem:UnRegisterOnTmpTeamCharacterChange(self.OnTeamDataChangeHandle)
      self.OnTeamDataChangeHandle = nil
    end
    self.OnTeamDataChangeHandle = self.TeamDataSystem:RegisterOnTmpTeamCharacterChange(self, self.OnTmpTeamCharacterChange)
  end
end

function s_CSM_PDD_TempTeam:UnRegisterCharacterCreateEvt()
  if self.OnTeamDataChangeHandle then
    self.TeamDataSystem:UnRegisterOnTmpTeamCharacterChange(self.OnTeamDataChangeHandle)
    self.OnTeamDataChangeHandle = nil
  end
end

function s_CSM_PDD_TempTeam:OnTempTeamUpdateRsp(msg)
  _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:OnTempTeamUpdateRsp, result = %d", msg.result)
  self.TeamDataSystem:UpdateTmpTeamMsg({}, false)
  if 0 ~= msg.result then
    self:ShowErrorMsg(msg.result)
    self:OnTmpTeamCharacterChange()
  end
  if not msg or msg.cur_team == nil then
    self:OnTmpTeamCharacterChange()
  end
  self.TeamDataSystem:OnTempTeamNtf(msg)
end

function s_CSM_PDD_TempTeam:ShowErrorMsg(result)
  if -24 == result then
    _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:OnTempTeamUpdateRsp result = %d, %s", result, tostring(_SP.NetWork:GetErrorMessage(result)))
    return
  end
  _SP.Logger.LogError("s_CSM_PDD_TempTeam:OnTempTeamUpdateRsp result = %q", _SP.NetWork:GetErrorMessage(result))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(result)
  end
end

function s_CSM_PDD_TempTeam:OnTeamDataUpdate()
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnTeamDataUpdate ")
  if self._bActiveStarted then
    self:_ApplyReusedTeamCharacterSkins()
  end
  if self:_HasPendingTeamCharacterSkinApply() then
    self._b_temp_skin_waiting = true
    self._temp_skin_wait_timer:Start(false, 15)
    _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:OnTeamDataUpdate wait temp skin apply")
    return
  end
  self:DeActiveSystem()
end

function s_CSM_PDD_TempTeam:BroadcastSwitchTempTeamEvent()
  _SP.Logger.Log("s_CSM_PDD_TempTeam:BroadcastSwitchTempTeamEvent ")
  if self.Param.tmpTeamType == ETmpTeamType.LA then
    self.OnSwitchTempTeam:Broadcast()
  end
end

function s_CSM_PDD_TempTeam:OnTmpTeamCharacterChange()
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnTmpTeamCharacterChange")
  self:CheckSelectMainCharacter()
  self:UnRegisterCharacterCreateEvt()
  self:OnTeamDataUpdate()
end

function s_CSM_PDD_TempTeam:CheckSelectMainCharacter()
  if not self.TeamDataSystem then
    return
  end
  local teamType = self.TeamDataSystem:GetCurrentTeamType()
  if teamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WORLD and self:GetSelectMainCharacter() then
    self.TeamDataSystem:SelectMainCharacter(1)
  end
end

function s_CSM_PDD_TempTeam:GetSelectMainCharacter()
  local teamID = self.TeamDataSystem:GetCurTeamID()
  local tmpTeamConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpTeamTable, teamID)
  if not tmpTeamConfig then
    return false
  end
  if tmpTeamConfig.SelectMainCharacter and tmpTeamConfig.SelectMainCharacter > 0 then
    return true
  end
  return false
end

function s_CSM_PDD_TempTeam:CheckCurrentWorldState()
  local worldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if worldState == UE.EWorldState.EWS_PreInteractive or worldState == UE.EWorldState.EWS_Interactive then
    _SP.Logger.Log("s_CSM_PDD_TempTeam:CheckCurrentWorldState, Interactive world state")
    return false
  end
  return true
end

function s_CSM_PDD_TempTeam:CheckRoleState()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    return true
  end
  local roleOutState = RoleManagerModule:GetRoleOuterState()
  if roleOutState ~= UE.ESPRoleState.Interact then
    return true
  else
    return false
  end
end

function s_CSM_PDD_TempTeam:OnSystemFunctionDisableInTmpTeam(relParam)
  if relParam.team_type ~= _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RomanticDate, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam, nil)
    _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PhotoUI, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam, nil)
  else
    _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RomanticDate, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
    _SP.SystemFunctionController:StopSystemFunctionDisable(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PhotoUI, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.TempTeam)
  end
end

function s_CSM_PDD_TempTeam:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnGameSystemActivePrepare")
  OutActivePrepareParams.PlayFadeIn = true
  OutActivePrepareParams.FadeInDuration = 0
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.ExecuteAll = true
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_PDD_TempTeam:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnGameSystemActiveStart")
  self._bActiveStarted = true
  self:_CaptureTempSkinReusedPawnSet()
  local relParam = Params[#Params]
  if #Params > 1 then
    for i = 1, #Params - 1 do
      local SkipParam = Params[i]
      _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:OnGameSystemActiveStart, Skip, tmpTeamType %d team_type %d team_src %d team_src_ext %d", SkipParam.tmpTeamType, SkipParam.team_type, SkipParam.team_src.src, SkipParam.team_src.src_ext)
    end
  end
  self:RegisterCharacterCreateEvt()
  self:UpdateParamData(relParam.tmpTeamType, relParam.team_type, relParam.team_src.src, relParam.team_src.src_ext)
  if not self:CheckRoleState() then
    self.InInteractState = true
    self.Timer:Start(false, 1)
    return
  end
  self:SendSwitchTempTeamMsg(relParam)
end

function s_CSM_PDD_TempTeam:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.PlayFadeIn = false
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
    OutDeActivePrepareParams.PlayFadeIn = true
  end
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_PDD_TempTeam:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_PDD_TempTeam:OnGameSystemDeActiveStart")
  self:BroadcastSwitchTempTeamEvent()
  self:InitParam()
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_CSM_PDD_TempTeam:OnGameSystemUpdate(Params)
  self:RegisterCharacterCreateEvt()
  self:SendSwitchTempTeamMsg(self.Param)
end

function s_CSM_PDD_TempTeam:StartSystem(Param)
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    local params = Param
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.PddTempTeam, params)
    _SP.Logger.Log("s_CSM_PDD_TempTeam:StartSystem, PushRequest")
    GameplaySystemDispatcher:Start(true)
  end
end

function s_CSM_PDD_TempTeam:DeActiveSystem()
  self:_FinishTempSkinWait()
  if not self._bActiveStarted then
    _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:DeActiveSystem skip, system is not active started")
    return
  end
  _SP.Logger.Log("s_CSM_PDD_TempTeam:DeActiveSystem")
  self._bActiveStarted = false
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.GameplaySystemHandle:TryExit()
end

function s_CSM_PDD_TempTeam:AbortPendingSwitchOnReconnect()
  _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:AbortPendingSwitchOnReconnect, bActiveStarted = %s, team_type = %d, team_src = %d", tostring(self._bActiveStarted), self.Param.team_type, self.Param.team_src.src)
  if not self._bActiveStarted then
    return
  end
  self.InInteractState = false
  self.Timer:Reset()
  self:UnRegisterCharacterCreateEvt()
  self:DeActiveSystem()
end

function s_CSM_PDD_TempTeam:PrepareAssembleOnReconnect()
  _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:PrepareAssembleOnReconnect, bActiveStarted = %s", tostring(self._bActiveStarted))
  self.InInteractState = false
  self.Timer:Reset()
  self:_CaptureTempSkinReusedPawnSet()
  self:_CaptureTempSkinPrevSkinByFormal()
  self:RegisterCharacterCreateEvt()
end

function s_CSM_PDD_TempTeam:ResendPendingSwitchOnReconnect(req)
  _SP.Logger.LogFormat("s_CSM_PDD_TempTeam:ResendPendingSwitchOnReconnect, bActiveStarted = %s, team_type = %d, team_src = %d", tostring(self._bActiveStarted), req.team_type, req.team_src and req.team_src.src or 0)
  self.InInteractState = false
  self.Timer:Reset()
  self:_CaptureTempSkinReusedPawnSet()
  self:RegisterCharacterCreateEvt()
  self:SendSwitchTempTeamMsg(req)
end

function s_CSM_PDD_TempTeam:RecycleTmpTeam(Value)
  self.recycleTmpTeam = Value
end

function s_CSM_PDD_TempTeam:GetRecycleTmpTeam()
  return self.recycleTmpTeam
end

function s_CSM_PDD_TempTeam:OnCoreTick(DeltaTime)
  if self.InInteractState then
    if self:CheckRoleState() then
      self.Timer:Reset()
      self.InInteractState = false
      self:SendSwitchTempTeamMsg(self.Param)
    end
    self.Timer:TickEvent(DeltaTime)
  end
  if self._b_temp_skin_waiting then
    self._temp_skin_wait_timer:TickEvent(DeltaTime)
    self._temp_skin_settle_timer:TickEvent(DeltaTime)
  end
end

function s_CSM_PDD_TempTeam:ShowErrorTip()
  self.InInteractState = false
  self:UnRegisterCharacterCreateEvt()
  _SP.UIManager:ShowErrorPanel(string.format("[s_CSM_PDD_TempTeam] Can Not Switch Temp Team, CurrentRoleState: InInteract"), debug.traceback())
  self:DeActiveSystem()
end

function s_CSM_PDD_TempTeam:_CaptureTempSkinReusedPawnSet()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_CaptureTempSkinReusedPawnSet")
  self._temp_skin_reused_pawn_set = {}
  self._temp_skin_prev_pawn_skin_map = {}
  local TeamData = self.TeamDataSystem or self:GetSubModuleOtherSystem("TeamData")
  local PlayerDetailData = self.ParentSubModule
  if nil == TeamData or nil == PlayerDetailData then
    _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_CaptureTempSkinReusedPawnSet skip, TeamData or PlayerDetailData is nil")
    return
  end
  local InstIDList = TeamData:GetCurrentTeamCharacterIDsConst()
  for _, InstID in pairs(InstIDList or {}) do
    local NumericInstID = math.tointeger(InstID) or 0
    if NumericInstID > 0 then
      local CharacterData = PlayerDetailData:GetCharacterData(NumericInstID, nil, true)
      local PawnID = nil ~= CharacterData and math.tointeger(CharacterData.pawn_id) or nil
      if nil ~= PawnID and PawnID > 0 then
        self._temp_skin_reused_pawn_set[PawnID] = math.tointeger(CharacterData.character_id) or 0
        self._temp_skin_prev_pawn_skin_map[PawnID] = PlayerDetailData:GetCharacterPawnSkinID(math.tointeger(CharacterData.skin_id) or 0)
      end
    end
  end
end

function s_CSM_PDD_TempTeam:_CaptureTempSkinPrevSkinByFormal()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_CaptureTempSkinPrevSkinByFormal")
  local ReusedPawnSet = self._temp_skin_reused_pawn_set
  local PlayerDetailData = self.ParentSubModule
  if nil == ReusedPawnSet or nil == PlayerDetailData then
    return
  end
  self._temp_skin_prev_pawn_skin_map = {}
  local DataSource = PlayerDetailData.CharacterDataSource
  if nil == DataSource then
    return
  end
  for PawnID, CharacterID in pairs(ReusedPawnSet) do
    local NumericCharacterID = math.tointeger(CharacterID) or 0
    if NumericCharacterID > 0 then
      local FormalData = PlayerDetailData:GetCharacterDataByTID(NumericCharacterID, DataSource.Server, true)
      if nil ~= FormalData then
        self._temp_skin_prev_pawn_skin_map[PawnID] = PlayerDetailData:GetCharacterPawnSkinID(math.tointeger(FormalData.skin_id) or 0)
      end
    end
  end
end

function s_CSM_PDD_TempTeam:_ApplyReusedTeamCharacterSkins()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_ApplyReusedTeamCharacterSkins")
  local ReusedPawnSet = self._temp_skin_reused_pawn_set
  if nil == ReusedPawnSet or nil == next(ReusedPawnSet) then
    return
  end
  local TeamData = self.TeamDataSystem or self:GetSubModuleOtherSystem("TeamData")
  local PlayerDetailData = self.ParentSubModule
  if nil == TeamData or nil == PlayerDetailData then
    _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_ApplyReusedTeamCharacterSkins skip, TeamData or PlayerDetailData is nil")
    return
  end
  local InstIDList = TeamData:GetCurrentTeamCharacterIDsConst()
  for _, InstID in pairs(InstIDList or {}) do
    local NumericInstID = math.tointeger(InstID) or 0
    if NumericInstID > 0 then
      local CharacterData = PlayerDetailData:GetCharacterData(NumericInstID, nil, true)
      if nil == CharacterData then
        _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_ApplyReusedTeamCharacterSkins character data not found, InstID=" .. tostring(InstID))
      else
        local PawnID = math.tointeger(CharacterData.pawn_id) or 0
        if PawnID > 0 and ReusedPawnSet[PawnID] then
          local PawnSkinID = PlayerDetailData:GetCharacterPawnSkinID(math.tointeger(CharacterData.skin_id) or 0)
          if self:_IsTempSkinSameAsPrev(PawnID, PawnSkinID) then
            _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_ApplyReusedTeamCharacterSkins skip, prev skin same. PawnID=" .. tostring(PawnID) .. " PawnSkinID=" .. tostring(PawnSkinID))
          else
            self:_RequestTeamCharacterSkinApply(PawnID, PawnSkinID)
          end
        end
      end
    end
  end
end

function s_CSM_PDD_TempTeam:_IsTempSkinSameAsPrev(PawnID, PawnSkinID)
  local PrevSkinMap = self._temp_skin_prev_pawn_skin_map
  if nil == PrevSkinMap then
    return false
  end
  local PrevPawnSkinID = PrevSkinMap[PawnID]
  return nil ~= PrevPawnSkinID and PrevPawnSkinID == PawnSkinID
end

function s_CSM_PDD_TempTeam:_RequestTeamCharacterSkinApply(PawnID, PawnSkinID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_RequestTeamCharacterSkinApply PawnID=" .. tostring(PawnID) .. " PawnSkinID=" .. tostring(PawnSkinID))
  if nil == PawnID or nil == PawnSkinID or PawnID <= 0 then
    return
  end
  if self._temp_skin_pending_map[PawnID] == PawnSkinID then
    return
  end
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == RoleManager then
    _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_RequestTeamCharacterSkinApply skip, RoleManager is nil, PawnID=" .. tostring(PawnID))
    return
  end
  local bAccepted = RoleManager:ApplyCharacterSkin(PawnID, PawnSkinID)
  if bAccepted then
    self._temp_skin_pending_map[PawnID] = PawnSkinID
  else
    _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_RequestTeamCharacterSkinApply rejected, PawnID=" .. tostring(PawnID) .. " PawnSkinID=" .. tostring(PawnSkinID))
  end
end

function s_CSM_PDD_TempTeam:_OnTeamCharacterSkinChanged(Param)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_OnTeamCharacterSkinChanged PawnID=%s, PawnSkinID=%s", tostring(Param >> 32), tostring(Param & 4294967295))
  self:_OnTempSkinEvent(Param >> 32, Param & 4294967295)
end

function s_CSM_PDD_TempTeam:_OnTeamCharacterSkinChangeFailed(Param)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_OnTeamCharacterSkinChangeFailed PawnID=%s, PawnSkinID=%s", tostring(Param >> 32), tostring(Param & 4294967295))
end

function s_CSM_PDD_TempTeam:_OnTempSkinEvent(PawnID, PawnSkinID)
  if nil == PawnID or nil == PawnSkinID then
    return
  end
  if self._temp_skin_pending_map[PawnID] ~= PawnSkinID then
    return
  end
  self._temp_skin_settle_timer:Reset()
  self._temp_skin_settle_timer:Start(false, TEMP_SKIN_EVENT_SETTLE_SECONDS)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_OnTempSkinEvent reset settle timer, PawnID=" .. tostring(PawnID) .. " PawnSkinID=" .. tostring(PawnSkinID))
end

function s_CSM_PDD_TempTeam:_OnTempSkinSettleTimeout()
  if not self._b_temp_skin_waiting then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_TempTeam:_OnTempSkinSettleTimeout exit")
  self:DeActiveSystem()
end

function s_CSM_PDD_TempTeam:_HasPendingTeamCharacterSkinApply()
  return self._temp_skin_pending_map ~= nil and nil ~= next(self._temp_skin_pending_map)
end

function s_CSM_PDD_TempTeam:_FinishTempSkinWait()
  if self._temp_skin_wait_timer ~= nil then
    self._temp_skin_wait_timer:Reset()
  end
  if nil ~= self._temp_skin_settle_timer then
    self._temp_skin_settle_timer:Reset()
  end
  self._b_temp_skin_waiting = false
  self._temp_skin_pending_map = {}
  self._temp_skin_reused_pawn_set = nil
  self._temp_skin_prev_pawn_skin_map = nil
end

function s_CSM_PDD_TempTeam:_OnTempSkinWaitTimeout()
  if not self._b_temp_skin_waiting then
    return
  end
  _SP.Logger.LogWarn("s_CSM_PDD_TempTeam:_OnTempSkinWaitTimeout force exit")
  self:DeActiveSystem()
end

return s_CSM_PDD_TempTeam
