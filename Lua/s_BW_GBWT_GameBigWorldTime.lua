local s_BW_GBWT_GameBigWorldTime = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_GBWT_GameBigWorldTime:OnConstruct()
  self.GameTimePeriod = {}
  self.CurrentGameTime = 0
  self.CurrentGameTimePeriod = 0
  self.CurrentGameTimePeriodEndTime = 0
  self.CurrentGameWeather = 0
  self.ClientTimeRecordSeconds = 0
  self.ClientTimeRecordMinutes = 0
  self.OnGameTimeChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameTimePeriodChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameWeatherChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GameTimeChangeEventHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GAMETIME_SLIP_NTF.cmd, self, self.OnGameTimeChangeNtf)
  self.PushGameTimeWeatherHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GAMETIME_SETUP_RES.cmd, self, self.On_SC_GAMETIME_SETUP_RES_Rsp)
  self.Handle_SC_GAMETIME_ALIGN_RSP = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_GAMETIME_ALIGN_RSP.cmd, self, self.On_SC_GAMETIME_ALIGN_RSP_Rsp)
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule then
    self.Handle_OnTransmitStateChangeDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
  end
  self:InitDataTable()
  local TimeRate = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_GameTimeParamConfig, "GameTimeRate") or 1
  if nil ~= TimeRate then
    self.GameTimeRate = tonumber(TimeRate)
  end
  self.Timer_ClientTimeRecord = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ClientTimeRecord:Bind(self, self.RefreshTimeRecord)
  self.Delay_ClientTimeRecord = 30
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.bIsTODLocked = nil
end

function s_BW_GBWT_GameBigWorldTime:OnCoreTick(deltaTime)
  if self.Timer_ClientTimeRecord then
    self.Timer_ClientTimeRecord:TickEvent(deltaTime)
  end
  if self.BlackScreenTimer then
    self.BlackScreenTimer:TickEvent(deltaTime)
  end
end

function s_BW_GBWT_GameBigWorldTime:OnInitializeNetworkData(WaitingList)
  self:InitNetData(WaitingList)
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
  self.GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplaySystemDispatcher ~= nil then
    self.BigWorldPerformance_Handle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance)
    self.BigWorldPerformance_Handle:RegistSystemActivePrepare(self, self._OnBigWorldPerformanceActivePrepare)
    self.BigWorldPerformance_Handle:RegistSystemActiveStart(self, self._OnBigWorldPerformanceActiveStart)
    self.BigWorldPerformance_Handle:RegistSystemDeActivePrepare(self, self._OnBigWorldPerformanceDeActivePrepare)
    self.BigWorldPerformance_Handle:RegistSystemDeActiveStart(self, self._OnBigWorldPerformanceDeActiveStart)
    self.Action_LockTOD_Handle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.Action_LockTOD)
    self.Action_LockTOD_Handle:RegistSystemActivePrepare(self, self._OnAction_LockTODActivePrepare)
    self.Action_LockTOD_Handle:RegistSystemActiveStart(self, self._OnAction_LockTODActiveStart)
    self.Action_LockTOD_Handle:RegistSystemDeActivePrepare(self, self._OnAction_LockTODDeActivePrepare)
    self.Action_LockTOD_Handle:RegistSystemDeActiveStart(self, self._OnAction_LockTODDeActiveStart)
  else
    _SP.Logger.LogError("[GameBigWorldTime] OnInitializeNetworkData: GameplaySystemDispatcher module not found")
  end
end

function s_BW_GBWT_GameBigWorldTime:InitNetData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return
  end
  if not WaitingList then
    _SP.Logger.LogWarn("[GameBigWorldTime] InitNetData Invalid WaitingList")
  else
    self.WaitingListHandle = WaitingList:RegisterWaitingList("s_BW_GBWT_GameBigWorldTime")
  end
  _SP.Logger.Log("[GameBigWorldTime] InitNetData")
  self:Send_CS_GAMETIME_ALIGN_REQ_Req()
end

function s_BW_GBWT_GameBigWorldTime:OnEstablish()
  _SP.Logger.Log("[GameBigWorldTime] OnEstablish")
  if self.WaitingListHandle then
    self:Send_CS_GAMETIME_ALIGN_REQ_Req()
  end
  if self.Action_LockTOD_Handle and self.Action_LockTOD_Handle:IsProcessing() and self.CachePushTodParams then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
      _SP.Logger.LogFormat("[GameBigWorldTime] OnEstablish WorldRegionModule HasRequestedEnterMap, set Action_LockTOD OnSystemActiveFinished")
      self.Action_LockTOD_Handle:OnSystemActiveFinished()
      self.Action_LockTOD_Handle:TryExit()
      return
    end
    self:RequestPushGameTimeWeather(self.CachePushTodParams.SlipToTime, self.CachePushTodParams.TargetWeather, self.CachePushTodParams.PerformanceStyle, self.CachePushTodParams.bLock, self.CachePushTodParams.LockReason)
  end
end

function s_BW_GBWT_GameBigWorldTime:OnGameTimeChangeNtf(MsgInfo)
  local NowTime = MsgInfo.slip_to_time
  local NowWeather = MsgInfo.cur_weather
  _SP.Logger.LogFormat("[GameBigWorldTime] OnGameTimeChangeNtf slip_to_time = %s(%s), cur_weather = %s, CurrentGameTime = %s(%s), CurrentGameWeather = %s", tostring(NowTime), self:MinutesToHHMM(NowTime), tostring(NowWeather), tostring(self.CurrentGameTime), self:MinutesToHHMM(self.CurrentGameTime), tostring(self.CurrentGameWeather))
  self:UpdateGameTime(NowTime, NowWeather)
end

function s_BW_GBWT_GameBigWorldTime:OnInitialize(WaitingList)
  self.bWaitingActive = true
  local TODModule = self:GetOtherSubModule("TODModule")
  if nil ~= TODModule then
    _SP.Logger.LogFormat("[GameBigWorldTime] OnInitialize, TimePeriod=%s, Weather=%s, SetTOD", tostring(self.CurrentGameTimePeriod), tostring(self.CurrentGameWeather))
    self.TODPresetEnvironmentChangeHandle = TODModule:RegisterTODPresetEnvironmentChange(self, self.OnTODPresetEnvironmentChange)
    TODModule:SetTOD(self.CurrentGameTimePeriod, self.CurrentGameWeather)
    if nil ~= WaitingList then
      self.WaitingListHandle_InitTODProbeGIUpdate = WaitingList:RegisterWaitingList("s_BW_GBWT_GameBigWorldTime_InitTODProbeGIUpdate")
      _SP.Logger.LogFormat("[GameBigWorldTime] OnInitialize register TOD ProbeGI wait handle, HandleValid=%s", tostring(nil ~= self.WaitingListHandle_InitTODProbeGIUpdate))
      TODModule:WaitProbeGIUpdate(self, self.OnInitializeTODWaitOver, "GameBigWorldTime.OnInitialize")
    else
      _SP.Logger.LogWarn("[GameBigWorldTime] OnInitialize skip TOD ProbeGI wait, WaitingList is nil")
    end
  end
  _SP.Logger.LogFormat("[GameBigWorldTime] OnInitialize, CurrentTime=%s(%s), CurrentWeather=%s, CurrentTimePeriod=%s", tostring(self.CurrentGameTime), self:MinutesToHHMM(self.CurrentGameTime), tostring(self.CurrentGameWeather), tostring(self.CurrentGameTimePeriod))
end

function s_BW_GBWT_GameBigWorldTime:OnInitializeTODWaitOver()
  if self.WaitingListHandle_InitTODProbeGIUpdate ~= nil then
    _SP.Logger.Log("[GameBigWorldTime] OnInitializeTODWaitOver release TOD ProbeGI wait handle")
    self.WaitingListHandle_InitTODProbeGIUpdate:OnWaitingOver()
    self.WaitingListHandle_InitTODProbeGIUpdate = nil
  end
end

function s_BW_GBWT_GameBigWorldTime:OnTODPresetEnvironmentChange(TimePeriod, Weather, bResolved, Source, PresetID)
  _SP.Logger.LogFormat("[GameBigWorldTime] OnTODPresetEnvironmentChange, TimePeriod=%s, Weather=%s, bResolved=%s, Source=%s, PresetID=%s", tostring(TimePeriod), tostring(Weather), tostring(bResolved), tostring(Source), tostring(PresetID))
  local NewGameTime = self:GetTimePeriodStartTime(TimePeriod)
  if not NewGameTime then
    _SP.Logger.LogWarn("[GameBigWorldTime] OnTODPresetEnvironmentChange, TimePeriod not found, ID=%s", tostring(TimePeriod))
    return
  end
  _SP.Logger.LogFormat("[GameBigWorldTime] OnTODPresetEnvironmentChange, UpdateGameTime=%s(%s), Weather=%s", tostring(NewGameTime), self:MinutesToHHMM(NewGameTime), tostring(Weather))
  self:UpdateGameTime(NewGameTime, Weather, false)
end

function s_BW_GBWT_GameBigWorldTime:GetTimePeriodStartTime(TimePeriodID)
  if self.GameTimePeriod == nil then
    return nil
  end
  for _, v in pairs(self.GameTimePeriod) do
    if v.ID == TimePeriodID then
      return v.StartTime
    end
  end
  return nil
end

function s_BW_GBWT_GameBigWorldTime:OnUnInitialize()
  self.bWaitingActive = false
  self.GameTimePeriod = nil
  self:OnInitializeTODWaitOver()
  self.WaitingListHandle = nil
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if nil ~= self.GameTimeChangeEventHandle then
    _SP.NetWork:UnRegisterNetHandler(self.GameTimeChangeEventHandle)
    self.GameTimeChangeEventHandle = nil
  end
  if nil ~= self.PushGameTimeWeatherHandle then
    _SP.NetWork:UnRegisterNetHandler(self.PushGameTimeWeatherHandle)
    self.PushGameTimeWeatherHandle = nil
  end
  if nil ~= self.Handle_SC_GAMETIME_ALIGN_RSP then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_SC_GAMETIME_ALIGN_RSP)
    self.Handle_SC_GAMETIME_ALIGN_RSP = nil
  end
  if self.Handle_OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.Handle_OnTransmitStateChangeDelegate)
      self.Handle_OnTransmitStateChangeDelegate = nil
    end
  end
  if self.TODPresetEnvironmentChangeHandle then
    local TODModule = self:GetOtherSubModule("TODModule")
    if TODModule then
      TODModule:UnregisterTODPresetEnvironmentChange(self.TODPresetEnvironmentChangeHandle)
    end
    self.TODPresetEnvironmentChangeHandle = nil
  end
  self.Timer_ClientTimeRecord = nil
  if nil ~= self.GameplaySystemDispatcher then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance)
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.Action_LockTOD)
  end
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
      self.OnTaskPersistentCreateBindID = nil
    end
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
      self.OnTaskPersistentDestroyBindID = nil
    end
  end
end

function s_BW_GBWT_GameBigWorldTime:OnActive()
  self.bWaitingActive = false
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    local MapData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapDataTable, WorldRegionModule:GetCurrentMapID())
    if not MapData then
      _SP.Logger.Log("[GameBigWorldTime] OnActive Failed to get mapdata:%s", tostring(WorldRegionModule:GetCurrentMapID()))
      return
    end
    if 0 ~= MapData.PresetTOD then
      _SP.Logger.Log("[GameBigWorldTime] OnActive Disable GameTimeControlUI by MapDataConfig")
      _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.GameTimeControlUI, "InvalidMap", {ToastID = 1000100034})
    end
  end
  self.Timer_ClientTimeRecord:Start(true, 1)
end

function s_BW_GBWT_GameBigWorldTime:InitDataTable()
  local RawGameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable)
  if not RawGameTimeTable then
    _SP.Logger.LogWarn("[GameBigWorldTime] InitDataTable RawGameTimeTable is nil")
    return
  end
  for _, v in pairs(RawGameTimeTable) do
    local TimePeriodData = {
      ID = v.ID,
      StartTime = self:HHMMToMinutes(v.Start),
      EndTime = self:HHMMToMinutes(v.End),
      WeatherList = {}
    }
    for _, v2 in pairs(v.Weather or {}) do
      local Weather = string.match(v2, "^(%d+):(%d+)$")
      if nil ~= Weather then
        Weather = tonumber(Weather)
        table.insert(TimePeriodData.WeatherList, Weather)
      end
    end
    table.insert(self.GameTimePeriod, TimePeriodData)
  end
end

function s_BW_GBWT_GameBigWorldTime:InitGameTime(NewTime, NewWeather)
  self.ClientTimeRecordSeconds = 0
  self.ClientTimeRecordMinutes = 0
  self.CurrentGameTime = NewTime % 1440
  self.CurrentGameWeather = NewWeather
  self.CurrentGameTimePeriod, self.CurrentGameTimePeriodEndTime = self:CalcTimePeriod(NewTime)
end

function s_BW_GBWT_GameBigWorldTime:UpdateGameTime(NewTime, NewWeather, bShowUI)
  _SP.Logger.LogFormat("[GameBigWorldTime] UpdateGameTime NewTime=%s(%s), NewWeather=%s, bShowUI=%s", tostring(NewTime), self:MinutesToHHMM(NewTime), tostring(NewWeather), tostring(bShowUI))
  self.ClientTimeRecordSeconds = 0
  self.ClientTimeRecordMinutes = 0
  if self.CurrentGameTime ~= NewTime then
    local TempTime = NewTime
    if TempTime < self.CurrentGameTime then
      TempTime = TempTime + 1440
    end
    local TempPassTime = TempTime - self.CurrentGameTime
    self.OnGameTimeChangeDelegate:Broadcast(NewTime, self.CurrentGameTime)
    self.CurrentGameTime = NewTime % 1440
    if true == bShowUI and self.GameplaySystemDispatcher then
      self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance, {NewTime = NewTime, PassTime = TempPassTime})
    end
  end
  local NewTimePeriod, NewEndTime = self:CalcTimePeriod(NewTime)
  if NewTimePeriod ~= self.CurrentGameTimePeriod or self.CurrentGameWeather ~= NewWeather then
    self.CurrentGameTimePeriod = NewTimePeriod
    self.CurrentGameTimePeriodEndTime = NewEndTime
    self.OnGameTimePeriodChangeDelegate:Broadcast(self.CurrentGameTimePeriod, NewWeather)
  end
  if self.CurrentGameWeather ~= NewWeather then
    self.CurrentGameWeather = NewWeather
    self.OnGameWeatherChangeDelegate:Broadcast(self.CurrentGameWeather)
    if true == bShowUI and self.GameplaySystemDispatcher and not self.BigWorldPerformance_Handle:IsPrepared() then
      self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance, {NewTime = NewTime, PassTime = 0})
    end
  end
end

function s_BW_GBWT_GameBigWorldTime:_PushLockTODPerformance(SlipToTime, Weather, bLockTOD, LockReason, PerformanceStyle)
  if not self.GameplaySystemDispatcher then
    return
  end
  local PerformanceType = _SP.SystemFunctionController.Config.SystemFunctionType.BigWorldPerformance
  _SP.Logger.LogFormat("[GameBigWorldTime] _PushLockTODPerformance SlipToTime = %s(%s), Weather = %s, bLockTOD = %s, LockReason = %s, PerformanceStyle = %s, CurrentGameTime = %s(%s), CurrentGameWeather = %s", tostring(SlipToTime), self:MinutesToHHMM(SlipToTime), tostring(Weather), tostring(bLockTOD), tostring(LockReason), tostring(PerformanceStyle), tostring(self.CurrentGameTime), self:MinutesToHHMM(self.CurrentGameTime), tostring(self.CurrentGameWeather))
  if false == bLockTOD then
    _SP.Logger.Log("[GameBigWorldTime] _PushLockTODPerformance Skip: unlock needs no performance")
    return
  end
  if true == bLockTOD and self:CalcTimePeriod(SlipToTime) == self.CurrentGameTimePeriod and self.CurrentGameWeather == Weather then
    _SP.Logger.Log("[GameBigWorldTime] _PushLockTODPerformance Skip: lock target period and weather equal current")
    return
  end
  if true == self.bWaitingActive then
    local TODModule = self:GetOtherSubModule("TODModule")
    local TargetTimePeriod = self:CalcTimePeriod(SlipToTime)
    if nil ~= TODModule and nil ~= TargetTimePeriod then
      _SP.Logger.LogFormat("[GameBigWorldTime] _PushLockTODPerformance Between Initialize and Active, SetTOD directly TimePeriod = %s, Weather = %s", tostring(TargetTimePeriod), tostring(Weather))
      self:UpdateGameTime(SlipToTime, Weather, false)
      self:UpdateTOD()
    else
      _SP.Logger.LogWarn("[GameBigWorldTime] _PushLockTODPerformance Between Initialize and Active, SetTOD skipped: TODModule or TimePeriod invalid")
    end
    return
  end
  if self.CurrentGameTime ~= SlipToTime then
    local TempTime = SlipToTime
    if TempTime < self.CurrentGameTime then
      TempTime = TempTime + 1440
    end
    local PassTime = TempTime - self.CurrentGameTime
    _SP.Logger.LogFormat("[GameBigWorldTime] _PushLockTODPerformance Push BigWorldPerformance NewTime = %s(%s), PassTime = %s(%s)", tostring(SlipToTime), self:MinutesToHHMM(SlipToTime), tostring(PassTime), self:MinutesToHHMM(PassTime))
    self.TempPerformanceStyle = PerformanceStyle or 1
    self.GameplaySystemDispatcher:PushRequest(PerformanceType, {
      NewTime = SlipToTime,
      PassTime = PassTime,
      PerformanceStyle = PerformanceStyle
    })
  elseif self.CurrentGameWeather ~= Weather and not self.BigWorldPerformance_Handle:IsPrepared() then
    _SP.Logger.LogFormat("[GameBigWorldTime] _PushLockTODPerformance Push BigWorldPerformance (weather only) NewTime = %s(%s), PassTime = 0", tostring(SlipToTime), self:MinutesToHHMM(SlipToTime))
    self.TempPerformanceStyle = PerformanceStyle or 1
    self.GameplaySystemDispatcher:PushRequest(PerformanceType, {
      NewTime = SlipToTime,
      PassTime = 0,
      PerformanceStyle = PerformanceStyle
    })
  else
    _SP.Logger.Log("[GameBigWorldTime] _PushLockTODPerformance Skip: time and weather unchanged or performance already prepared")
  end
end

function s_BW_GBWT_GameBigWorldTime:RequestPushGameTimeWeather(SlipToTime, NewWeather, PerformanceStyle, bLockTOD, LockReason)
  if nil == SlipToTime then
    _SP.Logger.LogWarn("[GameBigWorldTime] RequestPushGameTimeWeather Param SlipToTime is nil")
    return
  end
  local CurrentTime = self:GetCurrentGameTime()
  if SlipToTime < CurrentTime then
    _SP.Logger.LogFormat("[GameBigWorldTime] RequestPushGameTimeWeather CurrentTime > SlipToTime, CurrentTime = %s(%s), SlipToTime = %s(%s)", tostring(CurrentTime), self:MinutesToHHMM(CurrentTime), tostring(SlipToTime), self:MinutesToHHMM(SlipToTime))
    SlipToTime = SlipToTime + 1440
  end
  local MsgBody = {
    slip_to_time = SlipToTime,
    weather = NewWeather or 0
  }
  if true == bLockTOD then
    MsgBody.lock = LockReason
  elseif false == bLockTOD then
    MsgBody.unlock = LockReason
  end
  self.TempPerformanceStyle = PerformanceStyle or 1
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GAMETIME_SETUP_REQ, MsgBody, false)
  self.CachePushTodParams = {
    SlipToTime = SlipToTime,
    TargetWeather = NewWeather,
    PerformanceStyle = PerformanceStyle,
    bLock = bLockTOD,
    LockReason = LockReason
  }
  _SP.Logger.LogFormat("[GameBigWorldTime] RequestPushGameTimeWeather SlipToTime = %s(%s), NewWeather = %s, PerformanceStyle = %s, bLockTOD = %s, LockReason = %s", tostring(MsgBody.slip_to_time), self:MinutesToHHMM(MsgBody.slip_to_time), tostring(MsgBody.weather), tostring(self.TempPerformanceStyle), tostring(bLockTOD), tostring(LockReason))
end

function s_BW_GBWT_GameBigWorldTime:NpcTimeCheck(TargetTime)
  if nil == TargetTime then
    _SP.Logger.LogWarn("[GameBigWorldTime] NpcTimeCheck Param TargetTime is nil")
    return
  end
  local NormalizedTarget = TargetTime % 1440
  local CurrentTime = self:GetCurrentGameTime()
  local ForwardDist = (NormalizedTarget - CurrentTime + 1440) % 1440
  if ForwardDist > 0 and ForwardDist <= 720 then
    local PopUpModule = self:GetOtherSubModule("Popup")
    if not PopUpModule then
      return
    end
    self.TargetTime = NormalizedTarget
    local TargetGamePeriodTextID, TargetGamePeriod = self:GetTimePeriodNameTextID(NormalizedTarget)
    local Text_TargetTime = _SP.MultiLanguageManager:GetLanguageTransData(TargetGamePeriodTextID)
    local Hour = math.floor(NormalizedTarget / 60)
    if Hour >= 24 then
      Hour = Hour - 24
    end
    local Text_TargetTimeNumber = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1830500056), Text_TargetTime, Hour)
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    args.content = Text_TargetTimeNumber
    args.luaObject = self
    args.confirmCallBack = self.TryPushTime
    args.cancelCallBack = self.CloseExitPopup
    PopUpModule:OnOpenDialog(args)
    _SP.Logger.LogFormat("[GameBigWorldTime] NpcTimeCheck TargetTime = %s(%s), NormalizedTarget = %s(%s), CurrentTime = %s(%s)", tostring(TargetTime), self:MinutesToHHMM(TargetTime), tostring(NormalizedTarget), self:MinutesToHHMM(NormalizedTarget), tostring(CurrentTime), self:MinutesToHHMM(CurrentTime))
  end
end

function s_BW_GBWT_GameBigWorldTime:TryPushTime()
  if self.TargetTime ~= nil then
    self:RequestPushGameTimeWeather(self.TargetTime)
  end
end

function s_BW_GBWT_GameBigWorldTime:CloseExitPopup()
end

function s_BW_GBWT_GameBigWorldTime:On_SC_GAMETIME_SETUP_RES_Rsp(MsgInfo)
  _SP.Logger.LogFormat("[GameBigWorldTime] On_SC_GAMETIME_SETUP_RES_Rsp, MsgInfo: lock:%s, unlock:%s, slip_to_time:%s(%s), weather:%s", tostring(MsgInfo.lock), tostring(MsgInfo.unlock), tostring(MsgInfo.slip_to_time), self:MinutesToHHMM(MsgInfo.slip_to_time), tostring(MsgInfo.weather))
  if 0 == MsgInfo.result then
    local bNeedShowUI = true
    if MsgInfo.lock then
      self.bIsTODLocked = true
    elseif MsgInfo.unlock then
      self.bIsTODLocked = false
    end
    if self.Action_LockTOD_Handle:IsProcessing() then
      bNeedShowUI = false
      _SP.Logger.Log("[GameBigWorldTime] On_SC_GAMETIME_SETUP_RES_Rsp Action_LockTOD processing, performance already pushed on request")
    end
    self:UpdateGameTime(MsgInfo.slip_to_time, MsgInfo.weather, bNeedShowUI)
  else
    local ErrorCode = MsgInfo.result
    local EnmTextCode = _SP.MsgEnum.EnmTextCode
    local ErrorCodeEnumMap = {
      [EnmTextCode.ENM_TEXT_TASK_TRACK_NOT_TRACKED] = true,
      [EnmTextCode.ENM_TEXT_TASK_TRACK_TOD_CONF_NOT_FOUND] = true,
      [EnmTextCode.ENM_TEXT_TASK_TRACK_TOD_TIME_INVALID] = true,
      [EnmTextCode.ENM_TEXT_TASK_TRACK_TOD_STEP_INVALID] = true,
      [EnmTextCode.ENM_TEXT_TASK_TRACK_TOD_NOT_LOCKED] = true
    }
    if true == ErrorCodeEnumMap[ErrorCode] then
      local Params = self.Action_LockTOD_Handle:GetExecuteParams() and self.Action_LockTOD_Handle:GetExecuteParams()[1]
      if Params then
        local TaskID = Params.TaskID
        local TaskType = Params.TaskType
        if TaskID and TaskType then
          local TaskModule = self:GetOtherSubModule("GameTaskSystem")
          if TaskModule then
            local TaskState = TaskModule:GetTaskPersistentState(TaskType, TaskID)
            if TaskState ~= TaskModule.SubModuleConfig.CommonState.Processing then
              _SP.Logger.LogFormat("[GameBigWorldTime] On_SC_GAMETIME_SETUP_RES_Rsp TaskID=%s TaskType=%s TaskState=%s ~= Processing(2), skip error toast", tostring(TaskID), tostring(TaskType), tostring(TaskState))
              ErrorCode = nil
            end
          end
        else
          _SP.Logger.Log("[GameBigWorldTime] On_SC_GAMETIME_SETUP_RES_Rsp Action_LockTOD_Params TaskID or TaskType is nil, skip error toast")
          ErrorCode = nil
        end
      end
    end
    if ErrorCode then
      _SP.Logger.LogWarn("[GameBigWorldTime] On_SC_GAMETIME_SETUP_RES_Rsp result = %s", tostring(_SP.NetWork:GetErrorMessage(ErrorCode)))
      local PopupModule = self:GetOtherSubModule("Popup")
      if nil ~= PopupModule then
      end
    end
  end
  if self.Action_LockTOD_Handle:IsProcessing() then
    self.Action_LockTOD_Handle:OnSystemActiveFinished()
    self.Action_LockTOD_Handle:TryExit()
  end
  self.CachePushTodParams = nil
end

function s_BW_GBWT_GameBigWorldTime:Send_CS_GAMETIME_ALIGN_REQ_Req()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_GAMETIME_ALIGN_REQ, {}, false)
end

function s_BW_GBWT_GameBigWorldTime:On_SC_GAMETIME_ALIGN_RSP_Rsp(MsgInfo)
  _SP.Logger.Log("[GameBigWorldTime] On_SC_GAMETIME_ALIGN_RSP_Rsp --- Enter")
  local NowTime = MsgInfo.cur_time
  local NowWeather = MsgInfo.cur_weather
  self:UpdateGameTime(NowTime, NowWeather)
  if self.WaitingListHandle ~= nil then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_GBWT_GameBigWorldTime:RefreshTimeRecord()
  if self.CurrentGameTime == nil or nil == self.ClientTimeRecordMinutes or nil == self.CurrentGameTimePeriod then
    return
  end
  if self.bIsTODLocked == true then
    return
  end
  if self.Delay_ClientTimeRecord > 0 then
    self.Delay_ClientTimeRecord = self.Delay_ClientTimeRecord - 1
    return
  end
  local PredictedSeconds = self.ClientTimeRecordSeconds + 1 * self.GameTimeRate
  local PredictedMinutes = PredictedSeconds // 60
  local PredictedTime = (self.CurrentGameTime + PredictedMinutes) % 1440
  local PredictedPeriod = self:CalcTimePeriod(PredictedTime)
  if PredictedPeriod ~= self.CurrentGameTimePeriod then
    return
  end
  self.ClientTimeRecordSeconds = PredictedSeconds
  if 0 == self.ClientTimeRecordSeconds % 60 then
    self.ClientTimeRecordMinutes = PredictedMinutes
  end
end

function s_BW_GBWT_GameBigWorldTime:UpdateTOD()
  local TODModule = self:GetOtherSubModule("TODModule")
  if nil ~= TODModule then
    _SP.Logger.LogFormat("[GameBigWorldTime] UpdateTOD, CurrentTimePeriod=%s, CurrentWeather=%s", tostring(self.CurrentGameTimePeriod), tostring(self.CurrentGameWeather))
    TODModule:SetTOD(self.CurrentGameTimePeriod, self.CurrentGameWeather)
  end
end

function s_BW_GBWT_GameBigWorldTime:GetPeriodWeather(TimePeriod)
  if nil == TimePeriod then
    _SP.Logger.LogWarn("[GameBigWorldTime] GetPeriodWeather, TimePeriod is nil")
    return nil
  end
  if nil == self.GameTimePeriod then
    _SP.Logger.LogWarn("[GameBigWorldTime] GetPeriodWeather, self.GameTimePeriod is nil")
    return nil
  end
  for _, v in pairs(self.GameTimePeriod) do
    if v.ID == TimePeriod then
      return v.WeatherList
    end
  end
  return {}
end

function s_BW_GBWT_GameBigWorldTime:GetRandomWeatherByTimePeriod(TimePeriodID)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, TimePeriodID)
  if not Row then
    _SP.Logger.LogCfgError("P_GameTimeTable", TimePeriodID, nil, "[GameBigWorldTime] GetRandomWeatherByTimePeriod GameTimeTable Row not found for ID %s", tostring(TimePeriodID))
    return nil
  end
  local WeightList = {}
  for _, v in pairs(Row.Weather or {}) do
    local Weather, Weight = string.match(v, "^(%d+):(%d+)$")
    if nil ~= Weather then
      table.insert(WeightList, {
        Weather = tonumber(Weather),
        Weight = tonumber(Weight)
      })
    end
  end
  local TotalWeight = 0
  for _, v in ipairs(WeightList) do
    TotalWeight = TotalWeight + v.Weight
  end
  if TotalWeight <= 0 then
    _SP.Logger.LogCfgError("P_GameTimeTable", TimePeriodID, "Weather", "[GameBigWorldTime] GetRandomWeatherByTimePeriod no valid weather weight for ID %s", tostring(TimePeriodID))
    return nil
  end
  local Rand = _SP.Random(1, TotalWeight)
  local Current = 0
  for _, v in ipairs(WeightList) do
    Current = Current + v.Weight
    if Rand <= Current then
      _SP.Logger.LogFormat("[GameBigWorldTime] GetRandomWeatherByTimePeriod TimePeriodID = %s, Weather = %s, Rand = %s/%s", tostring(TimePeriodID), tostring(v.Weather), tostring(Rand), tostring(TotalWeight))
      return v.Weather
    end
  end
  return nil
end

function s_BW_GBWT_GameBigWorldTime:CalcTimePeriod(Time)
  if nil == Time then
    _SP.Logger.LogWarn("[GameBigWorldTime] CalcTimePeriod, Time is nil")
    return nil, nil
  end
  Time = Time % 1440
  if nil == self.GameTimePeriod then
    _SP.Logger.LogWarn("[GameBigWorldTime] CalcTimePeriod, self.GameTimePeriod is nil")
    return nil, nil
  end
  for _, v in pairs(self.GameTimePeriod) do
    if v.StartTime > v.EndTime then
      if Time >= v.StartTime and Time < 1440 then
        return v.ID, v.EndTime
      end
      if Time <= v.EndTime and Time >= 0 then
        return v.ID, v.EndTime
      end
    elseif Time >= v.StartTime and Time <= v.EndTime then
      return v.ID, v.EndTime
    end
  end
  _SP.Logger.LogWarn("[GameBigWorldTime] CalcTimePeriod, TimePeriod not found, Time = %s(%s)", tostring(Time), self:MinutesToHHMM(Time))
  return nil, nil
end

function s_BW_GBWT_GameBigWorldTime:HHMMToMinutes(TimeStr)
  if nil == TimeStr then
    _SP.Logger.Log("[GameBigWorldTime] HHMMToMinutes Param is nil")
    return 0
  end
  local Hour, Minute = TimeStr:match("^(%d+):(%d+)$")
  if not Hour or not Minute then
    _SP.Logger.LogWarn("[GameBigWorldTime] HHMMToMinutes Param Hour or Minute not found in TimeStr:%s", TimeStr)
    return 0
  end
  return tonumber(Hour) * 60 + tonumber(Minute)
end

function s_BW_GBWT_GameBigWorldTime:MinutesToHHMM(Minutes)
  if type(Minutes) ~= "number" then
    return "nil"
  end
  local DayCount = math.floor(Minutes / 1440)
  local DayMinutes = Minutes - DayCount * 1440
  local Text = string.format("%02d:%02d", math.floor(DayMinutes / 60), math.floor(DayMinutes % 60))
  if 0 ~= DayCount then
    Text = string.format("%s(%+dd)", Text, DayCount)
  end
  return Text
end

function s_BW_GBWT_GameBigWorldTime:OnTransmitStateChanged(TransmitState)
  if TransmitState >= UE.ESPTransmitState.OnFadeIn then
    self:Send_CS_GAMETIME_ALIGN_REQ_Req()
  end
end

function s_BW_GBWT_GameBigWorldTime:GetCurrentGameTime()
  return (self.CurrentGameTime + self.ClientTimeRecordMinutes) % 1440
end

function s_BW_GBWT_GameBigWorldTime:GetCurrentGameTimePeriod()
  return self.CurrentGameTimePeriod
end

function s_BW_GBWT_GameBigWorldTime:GetCurrentGameWeather()
  return self.CurrentGameWeather
end

function s_BW_GBWT_GameBigWorldTime:GetTimePeriodNameTextID(Time)
  local TargetGamePeriod = self:CalcTimePeriod(Time)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GameTimeTable, TargetGamePeriod)
  if Row then
    return Row.Name, TargetGamePeriod
  end
  _SP.Logger.LogCfgError("P_GameTimeTable", TargetGamePeriod, nil, "[GameBigWorldTime] GetTimePeriodNameTextID GameTimeTable Row not found for ID %s", tostring(TargetGamePeriod))
  return nil, TargetGamePeriod
end

function s_BW_GBWT_GameBigWorldTime:_OnBigWorldPerformanceActivePrepare(execute_params, out_prepare_params)
  if 1 == self.TempPerformanceStyle then
    if self.BigWorldPerformanceUIModules == nil then
      self.BigWorldPerformanceUIModules = {
        "BigWorldPerformance"
      }
    end
    out_prepare_params.LoadSubModules = self.BigWorldPerformanceUIModules
  end
  out_prepare_params.EnterWorldState = UE.EWorldState.EWS_UISystem
  out_prepare_params.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  out_prepare_params.PlayFadeIn = true
end

function s_BW_GBWT_GameBigWorldTime:_OnBigWorldPerformanceActiveStart(execute_params)
  self.BigWorldPerformance_Handle:OnSystemActiveFinished()
  if 1 == self.TempPerformanceStyle then
    local BigWorldPerformance = self:GetOtherSubModule("BigWorldPerformance")
    if nil ~= BigWorldPerformance then
      local TimePassSystem = BigWorldPerformance:GetTimePassSystem()
      if nil ~= TimePassSystem then
        TimePassSystem:StartTimePass(self.BigWorldPerformance_Handle, execute_params[1])
      end
    end
  elseif 2 == self.TempPerformanceStyle then
    self.BlackBoardTransitionID = _SP.UIManager:StartTransition(1, 0.2, "[GameBigWorldTime] BigWorldPerformance BlackBoard Transition")
    self.BlackScreenTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.BlackScreenTimer:Bind(self, self._OnBlackScreenTimerEnd)
    self.BlackScreenTimer:Start(false, 0.2)
  else
    _SP.Logger.LogWarn("[GameBigWorldTime] _OnBigWorldPerformanceActiveStart Invalid PerformanceStyle = %s", tostring(self.TempPerformanceStyle))
    self.BigWorldPerformance_Handle:TryExit()
  end
end

function s_BW_GBWT_GameBigWorldTime:_OnBlackScreenTimerEnd()
  self:UpdateTOD()
  self.BlackScreenTimer = nil
  self.BlackScreenTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.BlackScreenTimer:Bind(self, self.TryExitBlackScreen)
  self.BlackScreenTimer:Start(false, 2)
end

function s_BW_GBWT_GameBigWorldTime:TryExitBlackScreen()
  if self.BigWorldPerformance_Handle:IsProcessing() then
    self.BigWorldPerformance_Handle:TryExit()
  end
end

function s_BW_GBWT_GameBigWorldTime:_OnBigWorldPerformanceDeActivePrepare(execute_params, out_prepare_params)
  if 1 == self.TempPerformanceStyle then
    if self.BigWorldPerformanceUIModules == nil then
      self.BigWorldPerformanceUIModules = {
        "BigWorldPerformance"
      }
    end
    local BigWorldPerformance = self:GetOtherSubModule("BigWorldPerformance")
    if nil ~= BigWorldPerformance then
      local TimePassSystem = BigWorldPerformance:GetTimePassSystem()
      if nil ~= TimePassSystem then
        TimePassSystem:StopTimePass()
      end
    end
    out_prepare_params.UnLoadSubModules = self.BigWorldPerformanceUIModules
  elseif 2 == self.TempPerformanceStyle and self.BlackBoardTransitionID then
    _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0.2, "[GameBigWorldTime] BigWorldPerformance BlackBoard Transition")
  end
  out_prepare_params.LeaveWorldState = UE.EWorldState.EWS_UISystem
  out_prepare_params.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_BW_GBWT_GameBigWorldTime:_OnBigWorldPerformanceDeActiveStart(execute_params)
  self.BigWorldPerformance_Handle:OnSystemDeActiveFinished()
end

function s_BW_GBWT_GameBigWorldTime:OnTaskPersistentCreate(Data)
  if not self.GameplaySystemDispatcher then
    _SP.Logger.LogWarn("[GameBigWorldTime] OnTaskPersistentCreate GameplaySystemDispatcher not found")
    return
  end
  if Data.SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.LockTOD then
    local SplitObjectParam1 = _SP.SPUtil.split(Data.ObjectParam, "#")
    local TargetBeginTime, TargetEndTime, TargetWeather = self:HHMMToMinutes(SplitObjectParam1[1]), self:HHMMToMinutes(SplitObjectParam1[2]), tonumber(SplitObjectParam1[3])
    local PerformanceStyle = tonumber(Data.ObjectParam2) or 1
    local CurrentTime = self:GetCurrentGameTime()
    _SP.Logger.LogFormat("[GameBigWorldTime] OnTaskPersistentCreate, TaskID:%s, TargetBeginTime = %s(%s), TargetEndTime = %s(%s), TargetWeather = %s", Data.ID, TargetBeginTime, self:MinutesToHHMM(TargetBeginTime), TargetEndTime, self:MinutesToHHMM(TargetEndTime), TargetWeather)
    if TargetBeginTime <= CurrentTime and TargetEndTime >= CurrentTime then
      _SP.Logger.LogFormat("[GameBigWorldTime] OnTaskPersistentCreate CurrentTime %s(%s) is in TargetTimeRange[%s, %s]", CurrentTime, self:MinutesToHHMM(CurrentTime), self:MinutesToHHMM(TargetBeginTime), self:MinutesToHHMM(TargetEndTime))
      TargetBeginTime = CurrentTime
    end
    if not TargetWeather then
      local TempTimePeriod = self:CalcTimePeriod(TargetBeginTime)
      local Weather = self:GetRandomWeatherByTimePeriod(TempTimePeriod)
      TargetWeather = Weather or 1
      _SP.Logger.LogFormat("[GameBigWorldTime] OnTaskPersistentCreate random weather, TaskID:%s, TimePeriod = %s, RandomWeather = %s, TargetWeather = %s", Data.ID, tostring(TempTimePeriod), tostring(Weather), tostring(TargetWeather))
    end
    self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.Action_LockTOD, {
      TargetBeginTime = TargetBeginTime,
      TargetEndTime = TargetEndTime,
      TargetWeather = TargetWeather,
      bLock = true,
      LockReason = 1,
      PerformanceStyle = PerformanceStyle,
      TaskID = Data.ID,
      TaskType = Data.TaskType
    })
    local SlipToTime = TargetBeginTime
    if CurrentTime > SlipToTime then
      SlipToTime = SlipToTime + 1440
    end
    self:_PushLockTODPerformance(SlipToTime, TargetWeather, true, 1, PerformanceStyle)
    self.GameplaySystemDispatcher:Start(true)
  end
end

function s_BW_GBWT_GameBigWorldTime:OnTaskPersistentDestroy(Data)
  if not self.GameplaySystemDispatcher then
    _SP.Logger.LogWarn("[GameBigWorldTime] OnTaskPersistentDestroy GameplaySystemDispatcher not found")
    return
  end
  if Data.SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.LockTOD then
    local SplitObjectParam1 = _SP.SPUtil.split(Data.ObjectParam, "#")
    local TargetBeginTime, TargetEndTime, TargetWeather = self:HHMMToMinutes(SplitObjectParam1[1]), self:HHMMToMinutes(SplitObjectParam1[2]), tonumber(SplitObjectParam1[3])
    local PerformanceStyle = tonumber(Data.ObjectParam2) or 1
    local CurrentTime = self:GetCurrentGameTime()
    _SP.Logger.LogFormat("[GameBigWorldTime] OnTaskPersistentDestroy, TaskID:%s,  TargetBeginTime = %s(%s), TargetEndTime = %s(%s), TargetWeather = %s", Data.ID, TargetBeginTime, self:MinutesToHHMM(TargetBeginTime), TargetEndTime, self:MinutesToHHMM(TargetEndTime), TargetWeather)
    if TargetBeginTime <= CurrentTime and TargetEndTime >= CurrentTime then
      _SP.Logger.LogFormat("[GameBigWorldTime] OnTaskPersistentDestroy CurrentTime %s(%s) is in TargetTimeRange[%s, %s]", CurrentTime, self:MinutesToHHMM(CurrentTime), self:MinutesToHHMM(TargetBeginTime), self:MinutesToHHMM(TargetEndTime))
      TargetBeginTime = CurrentTime
    end
    self.GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.Action_LockTOD, {
      TargetBeginTime = TargetBeginTime,
      TargetEndTime = TargetEndTime,
      TargetWeather = TargetWeather,
      bLock = false,
      LockReason = 1,
      PerformanceStyle = PerformanceStyle,
      TaskID = Data.ID,
      TaskType = Data.TaskType
    })
    self.GameplaySystemDispatcher:Start(true)
  end
end

function s_BW_GBWT_GameBigWorldTime:_OnAction_LockTODActivePrepare(execute_params, out_prepare_params)
  out_prepare_params.EnterWorldState = UE.EWorldState.EWS_UISystem
  out_prepare_params.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  out_prepare_params.PlayFadeIn = true
  out_prepare_params.FadeInDuration = 0.0
end

function s_BW_GBWT_GameBigWorldTime:_OnAction_LockTODActiveStart(execute_params)
  _SP.Logger.Log("[GameBigWorldTime] Action_LockTOD active")
  local LockParam = execute_params[1]
  if not LockParam then
    _SP.Logger.LogWarn("[GameBigWorldTime] _OnAction_LockTODActiveStart Action_LockTOD execute_params is empty")
    self.Action_LockTOD_Handle:OnSystemActiveFinished()
    self.Action_LockTOD_Handle:TryExit()
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
    _SP.Logger.LogFormat("[GameBigWorldTime] _OnAction_LockTODActiveStart WorldRegionModule HasRequestedEnterMap, set Action_LockTOD OnSystemActiveFinished")
    self.Action_LockTOD_Handle:OnSystemActiveFinished()
    self.Action_LockTOD_Handle:TryExit()
    return
  end
  self:RequestPushGameTimeWeather(LockParam.TargetBeginTime, LockParam.TargetWeather, LockParam.PerformanceStyle, LockParam.bLock, LockParam.LockReason)
end

function s_BW_GBWT_GameBigWorldTime:_OnAction_LockTODDeActivePrepare(execute_params, out_prepare_params)
  out_prepare_params.LeaveWorldState = UE.EWorldState.EWS_UISystem
  out_prepare_params.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  out_prepare_params.PlayFadeIn = false
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule and WorldRegionModule:HasRequestedEnterMap() then
    out_prepare_params.PlayFadeIn = true
  end
end

function s_BW_GBWT_GameBigWorldTime:_OnAction_LockTODDeActiveStart(execute_params)
  _SP.Logger.Log("[GameBigWorldTime] Action_LockTOD Deactive")
  self.Action_LockTOD_Handle:OnSystemDeActiveFinished()
end

function s_BW_GBWT_GameBigWorldTime:IsCurrentTodMatched(BeginTime, EndTime, Weather)
  return BeginTime <= self.CurrentGameTime and EndTime >= self.CurrentGameTime and (nil == Weather or self.CurrentGameWeather == Weather)
end

return s_BW_GBWT_GameBigWorldTime
