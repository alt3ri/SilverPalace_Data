local s_CSM_TOD_TODSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TOD_TODSystem:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnConstruct"))
  self.CurrentTODPeriod = 0
  self.CurrentTODWeather = 0
  self.TODMapPresetID = 0
  self.TODPresetID = 0
  self.OnTODPresetEnvironmentChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitingPreloadTODList = {}
  self.WaitingProbeGIUpdateList = nil
  self.WaitProbeGIUpdateEventID = nil
  self.WaitProbeGIUpdateTickHandle = nil
  self.WaitProbeGIUpdateElapsedTime = 0
  self.WaitProbeGIUpdateTimeout = 0
  self.TODSystemDALoadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTODSystemDALoadFinish, self, self.OnTODSystemDALoadFinish)
  local netMode = _SP.NetWork:IsNetMode()
  if netMode then
    self.TODSystemConfigInitEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTODSystemConfigLoadFinish, self, self.OnTODSystemConfigInitOver)
    self.TODMapPresetID = 0
  end
end

function s_CSM_TOD_TODSystem:Testfunction()
  self:PreloadTODByPreset(1, function()
    self:SetTODByPreset(1)
  end)
end

function s_CSM_TOD_TODSystem:OnInitializeNetworkData(WaitingList)
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegion then
    local MapData = WorldRegion:GetCurrentMapData()
    if nil ~= MapData then
      self.TODMapPresetID = MapData.PresetTOD
      _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnConstruct, set by MapData, TODMapPresetID=%d", self.TODMapPresetID))
    end
  end
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnInitializeNetworkData"))
  local TODSystem = self:GetTODSystemUE()
  if TODSystem then
    TODSystem:InitTODConfig(self.ParentSubModule.SubModuleConfig.SystemConfigPath, self.TODMapPresetID)
    local netMode = _SP.NetWork:IsNetMode()
    if netMode then
      self.TODConfigWaitHandle = WaitingList:RegisterWaitingList("TODConfigLoading")
    end
  end
end

function s_CSM_TOD_TODSystem:OnInitialize(WaitingList)
  local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegion then
    local MapData = WorldRegion:GetCurrentMapData()
    if nil ~= MapData then
      local TODMapPresetIDCache = MapData.PresetTOD
      if TODMapPresetIDCache ~= self.TODMapPresetID then
        _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnInitialize, TOD id has changed, TODMapPresetID=%d, new TODMapPresetID=%d", self.TODMapPresetID, TODMapPresetIDCache))
        self.TODMapPresetID = TODMapPresetIDCache
        local WaitingHandle = WaitingList:RegisterWaitingList("TODMapPresetLoading")
        self.InitializeTODMapPresetWaitHandle = WaitingHandle
        self:PreloadTODByPreset(self.TODMapPresetID, function()
          if self.TODMapPresetID == TODMapPresetIDCache then
            self:SetTODByPreset(TODMapPresetIDCache)
          end
          if nil ~= WaitingHandle and WaitingHandle == self.InitializeTODMapPresetWaitHandle then
            self.InitializeTODMapPresetWaitHandle = nil
            WaitingHandle:OnWaitingOver()
          end
        end)
      end
    end
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitModule then
    self.Handle_OnTransmitStateChangeDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
  end
end

function s_CSM_TOD_TODSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnUnInitialize"))
  self:ClearProbeGIUpdateWait()
  _SP.CppEventCenter:UnRegisterCppEvent(self.TODSystemConfigInitEventID)
  self.TODSystemConfigInitEventID = nil
  _SP.CppEventCenter:UnRegisterCppEvent(self.TODSystemDALoadEventID)
  self.TODSystemDALoadEventID = nil
  self.TODMapPresetID = 0
  local TODSystem = self:GetTODSystemUE()
  if TODSystem then
    TODSystem:UnInitTOD()
  end
  self.WaitingPreloadTODList = nil
  self.OnTODPresetEnvironmentChangeDelegate = nil
  if nil ~= self.InitializeTODMapPresetWaitHandle then
    self.InitializeTODMapPresetWaitHandle:OnWaitingOver()
    self.InitializeTODMapPresetWaitHandle = nil
  end
  if nil ~= self.TransmitTODMapPresetWaitHandle then
    self.TransmitTODMapPresetWaitHandle:OnWaitingOver()
    self.TransmitTODMapPresetWaitHandle = nil
  end
  if self.Handle_OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.Handle_OnTransmitStateChangeDelegate)
      self.Handle_OnTransmitStateChangeDelegate = nil
    end
  end
end

function s_CSM_TOD_TODSystem:OnTransmitStateChanged(TransmitState, WaitingList)
  if TransmitState ~= UE.ESPTransmitState.OnFadeIn then
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil == TransmitModule then
    return
  end
  if TransmitModule:GetTransmitToSubLevel() ~= true then
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    return
  end
  local CurrentMapID = WorldRegionModule:GetCurrentMapID()
  local CurrentWorldID = WorldRegionModule:GetCurrentWorldID()
  local TargetMapID = TransmitModule:GetTargetMapID()
  local TargetWorldID = WorldRegionModule:GetWorldID(TargetMapID)
  if CurrentWorldID ~= TargetWorldID or CurrentMapID == TargetMapID then
    return
  end
  local TargetMapData = WorldRegionModule:GetMapDataForID(TargetMapID)
  if nil == TargetMapData then
    return
  end
  if TargetMapData.PresetTOD == self.TODMapPresetID then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:Change TOD from %s to %s", self.TODMapPresetID, TargetMapData.PresetTOD))
  self.TODMapPresetID = TargetMapData.PresetTOD
  local TODMapPresetIDCache = self.TODMapPresetID
  local WaitingHandle = WaitingList:RegisterWaitingList("TODTransmitMapPresetLoading")
  self.TransmitTODMapPresetWaitHandle = WaitingHandle
  self:PreloadTODByPreset(self.TODMapPresetID, function()
    if self.TODMapPresetID == TODMapPresetIDCache then
      self:SetTODByPreset(TODMapPresetIDCache)
    end
    if nil ~= WaitingHandle and WaitingHandle == self.TransmitTODMapPresetWaitHandle then
      self.TransmitTODMapPresetWaitHandle = nil
      WaitingHandle:OnWaitingOver()
    end
  end)
end

function s_CSM_TOD_TODSystem:GetTODSystemUE()
  local TODSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTODSystem.StaticClass())
  if nil == TODSystem then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:GetTODSystemUE, not found!"))
    return nil
  end
  return TODSystem
end

function s_CSM_TOD_TODSystem:OnTODSystemConfigInitOver()
  if self.TODConfigWaitHandle ~= nil then
    self.TODConfigWaitHandle:OnWaitingOver()
    self.TODConfigWaitHandle = nil
  end
end

function s_CSM_TOD_TODSystem:GetCurrentTODPeriod()
  return self.CurrentTODPeriod
end

function s_CSM_TOD_TODSystem:GetCurrentTODWeather()
  return self.CurrentTODWeather
end

function s_CSM_TOD_TODSystem:GetWindFieldIntensity()
  local TODSystem = self:GetTODSystemUE()
  if nil == TODSystem then
    _SP.Logger.LogWarn("s_CSM_TOD_TODSystem:GetWindFieldIntensity, TODSystem is invalid")
    return
  end
  return TODSystem:GetWindFieldIntensity()
end

function s_CSM_TOD_TODSystem:SetWindFieldIntensity(Intensity, TransitionTime)
  local TODSystem = self:GetTODSystemUE()
  if nil == TODSystem then
    _SP.Logger.LogWarn("s_CSM_TOD_TODSystem:SetWindFieldIntensity, TODSystem is invalid")
    return
  end
  TODSystem:SetWindFieldIntensity(Intensity, TransitionTime)
  _SP.Logger.LogWithGFrameNumber("s_CSM_TOD_TODSystem:SetWindFieldIntensity, Intensity: %s, TransitionTime: %s", tostring(Intensity), tostring(TransitionTime))
end

function s_CSM_TOD_TODSystem:RegisterTODPresetEnvironmentChange(LuaObject, Callback)
  if self.OnTODPresetEnvironmentChangeDelegate == nil then
    _SP.Logger.LogWarn("s_CSM_TOD_TODSystem:RegisterTODPresetEnvironmentChange, delegate is nil")
    return nil
  end
  return self.OnTODPresetEnvironmentChangeDelegate:Register(LuaObject, Callback)
end

function s_CSM_TOD_TODSystem:UnregisterTODPresetEnvironmentChange(BindID)
  if self.OnTODPresetEnvironmentChangeDelegate == nil or nil == BindID then
    return
  end
  self.OnTODPresetEnvironmentChangeDelegate:UnRegister(BindID)
end

function s_CSM_TOD_TODSystem:BroadcastTODPresetEnvironmentChange(Source, PresetID)
  if self.OnTODPresetEnvironmentChangeDelegate == nil then
    return
  end
  local TimePeriod = 0
  local Weather = 0
  local bResolved = false
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    TimePeriod = TODSystem:GetCurrentEffectiveTimePeriod()
    Weather = TODSystem:GetCurrentEffectiveWeather()
    bResolved = TODSystem:IsCurrentEffectiveEnvironmentValid()
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:BroadcastTODPresetEnvironmentChange, TODSystem is invalid, Source=%s, PresetID=%s", tostring(Source), tostring(PresetID)))
  end
  if not bResolved then
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:BroadcastTODPresetEnvironmentChange unresolved, Source=%s, PresetID=%s, TimePeriod=%s, Weather=%s", tostring(Source), tostring(PresetID), tostring(TimePeriod), tostring(Weather)))
  end
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:BroadcastTODPresetEnvironmentChange, Source=%s, PresetID=%s, TimePeriod=%s, Weather=%s, bResolved=%s", tostring(Source), tostring(PresetID), tostring(TimePeriod), tostring(Weather), tostring(bResolved)))
  self.OnTODPresetEnvironmentChangeDelegate:Broadcast(TimePeriod, Weather, bResolved, Source, PresetID or 0)
  self.CurrentTODPeriod = TimePeriod
  self.CurrentTODWeather = Weather
end

function s_CSM_TOD_TODSystem:SetTOD(period, weather)
  if self.CurrentTODPeriod == period and self.CurrentTODWeather == weather then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTOD, TODPeriod=%d, Weather=%d, same as current, skip!", self.CurrentTODPeriod, self.CurrentTODWeather))
    return
  end
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTOD before, TODPeriod=%d, Weather=%d", self.CurrentTODPeriod, self.CurrentTODWeather))
    if TODSystem:SetTOD(period, weather) then
      self.CurrentTODPeriod = period
      self.CurrentTODWeather = weather
      _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTOD after, TODPeriod=%d, Weather=%d", self.CurrentTODPeriod, self.CurrentTODWeather))
      if 0 ~= self.TODPresetID then
        _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTOD, override PresetID from %d to 0", self.TODPresetID))
        self.TODPresetID = 0
        TODSystem.TODPresetID = 0
      end
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:SetTOD, TODSystem is invalid! SetTOD fail!"))
  end
end

function s_CSM_TOD_TODSystem:GetProbeGIUpdateWaitTimeout()
  local Timeout
  if self.ParentSubModule ~= nil and nil ~= self.ParentSubModule.SubModuleConfig then
    Timeout = tonumber(self.ParentSubModule.SubModuleConfig.ProbeGIUpdateWaitTimeout)
  end
  if nil == Timeout or Timeout <= 0 then
    return 30
  end
  return Timeout
end

function s_CSM_TOD_TODSystem:ExecuteProbeGIUpdateCallback(CallbackObject, CallbackFunc)
  if type(CallbackFunc) ~= "function" then
    return
  end
  if nil ~= CallbackObject then
    CallbackFunc(CallbackObject)
  else
    CallbackFunc()
  end
end

function s_CSM_TOD_TODSystem:GetProbeGIUpdateWaitReasonText()
  if self.WaitingProbeGIUpdateList == nil then
    return ""
  end
  local ReasonList = {}
  for _, WaitInfo in ipairs(self.WaitingProbeGIUpdateList) do
    ReasonList[#ReasonList + 1] = tostring(WaitInfo.Reason)
  end
  return table.concat(ReasonList, ",")
end

function s_CSM_TOD_TODSystem:WaitProbeGIUpdate(CallbackObject, CallbackFunc, Reason)
  local TODSystem = self:GetTODSystemUE()
  if nil == TODSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate skip, TODSystem is invalid, Reason=%s", tostring(Reason)))
    self:ExecuteProbeGIUpdateCallback(CallbackObject, CallbackFunc)
    return
  end
  if not TODSystem:IsNeedWaitProbeGIUpdate() then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate no need wait, Reason=%s", tostring(Reason)))
    self:ExecuteProbeGIUpdateCallback(CallbackObject, CallbackFunc)
    return
  end
  self.WaitingProbeGIUpdateList = self.WaitingProbeGIUpdateList or {}
  self.WaitingProbeGIUpdateList[#self.WaitingProbeGIUpdateList + 1] = {
    CallbackObject = CallbackObject,
    CallbackFunc = CallbackFunc,
    Reason = Reason
  }
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate add wait, Reason=%s, PendingCount=%d", tostring(Reason), #self.WaitingProbeGIUpdateList))
  if nil == self.WaitProbeGIUpdateEventID then
    self.WaitProbeGIUpdateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnProbeGIUpdateSuccess, self, self.OnProbeGIUpdateSuccess)
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate register event, EventID=%s", tostring(self.WaitProbeGIUpdateEventID)))
  end
  if nil == self.WaitProbeGIUpdateTickHandle then
    self.WaitProbeGIUpdateElapsedTime = 0
    self.WaitProbeGIUpdateTimeout = self:GetProbeGIUpdateWaitTimeout()
    self.WaitProbeGIUpdateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnProbeGIUpdateWaitTick)
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate start timeout tick, Timeout=%s, TickHandle=%s", tostring(self.WaitProbeGIUpdateTimeout), tostring(self.WaitProbeGIUpdateTickHandle)))
  end
end

function s_CSM_TOD_TODSystem:OnProbeGIUpdateWaitTick(DeltaTime)
  if self.WaitProbeGIUpdateTickHandle == nil then
    return
  end
  self.WaitProbeGIUpdateElapsedTime = (self.WaitProbeGIUpdateElapsedTime or 0) + DeltaTime
  local Timeout = self.WaitProbeGIUpdateTimeout or self:GetProbeGIUpdateWaitTimeout()
  if Timeout > 0 and Timeout <= self.WaitProbeGIUpdateElapsedTime then
    local PendingCount = nil ~= self.WaitingProbeGIUpdateList and #self.WaitingProbeGIUpdateList or 0
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:WaitProbeGIUpdate timeout, Reason=%s, Timeout=%s, Elapsed=%s, PendingCount=%d", self:GetProbeGIUpdateWaitReasonText(), tostring(Timeout), tostring(self.WaitProbeGIUpdateElapsedTime), PendingCount))
    self:FinishProbeGIUpdateWait()
  end
end

function s_CSM_TOD_TODSystem:OnProbeGIUpdateSuccess()
  local PendingCount = self.WaitingProbeGIUpdateList ~= nil and #self.WaitingProbeGIUpdateList or 0
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:OnProbeGIUpdateSuccess, Reason=%s, Elapsed=%s, PendingCount=%d", self:GetProbeGIUpdateWaitReasonText(), tostring(self.WaitProbeGIUpdateElapsedTime), PendingCount))
  self:FinishProbeGIUpdateWait()
end

function s_CSM_TOD_TODSystem:FinishProbeGIUpdateWait()
  local WaitingProbeGIUpdateList = self.WaitingProbeGIUpdateList
  local PendingCount = nil ~= WaitingProbeGIUpdateList and #WaitingProbeGIUpdateList or 0
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:FinishProbeGIUpdateWait, Reason=%s, Elapsed=%s, PendingCount=%d", self:GetProbeGIUpdateWaitReasonText(), tostring(self.WaitProbeGIUpdateElapsedTime), PendingCount))
  self:ClearProbeGIUpdateWait()
  if nil == WaitingProbeGIUpdateList then
    return
  end
  for _, WaitInfo in ipairs(WaitingProbeGIUpdateList) do
    self:ExecuteProbeGIUpdateCallback(WaitInfo.CallbackObject, WaitInfo.CallbackFunc)
  end
end

function s_CSM_TOD_TODSystem:ClearProbeGIUpdateWait()
  if self.WaitProbeGIUpdateEventID ~= nil then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:ClearProbeGIUpdateWait unregister event, EventID=%s", tostring(self.WaitProbeGIUpdateEventID)))
    _SP.CppEventCenter:UnRegisterCppEvent(self.WaitProbeGIUpdateEventID)
    self.WaitProbeGIUpdateEventID = nil
  end
  if nil ~= self.WaitProbeGIUpdateTickHandle then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:ClearProbeGIUpdateWait unregister tick, TickHandle=%s", tostring(self.WaitProbeGIUpdateTickHandle)))
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.WaitProbeGIUpdateTickHandle)
    self.WaitProbeGIUpdateTickHandle = nil
  end
  self.WaitingProbeGIUpdateList = nil
  self.WaitProbeGIUpdateElapsedTime = 0
  self.WaitProbeGIUpdateTimeout = 0
end

function s_CSM_TOD_TODSystem:PreloadTODByPreset(PresetID, Callback)
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:PreloadTODByPreset, PreloadPresetID=%d", PresetID))
    self.WaitingPreloadTODList[#self.WaitingPreloadTODList + 1] = {PresetID = PresetID, Callback = Callback}
    TODSystem:PreloadTODByPreset(PresetID)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:PreloadTODByPreset, TODSystem is invalid! self.TODMapPresetID fail!"))
    Callback()
  end
end

function s_CSM_TOD_TODSystem:OnTODSystemDALoadFinish(EventType)
  if self.WaitingPreloadTODList ~= nil then
    for i, v in ipairs(self.WaitingPreloadTODList) do
      if v.PresetID == EventType then
        v.Callback()
        table.remove(self.WaitingPreloadTODList, i)
        break
      end
    end
  end
end

function s_CSM_TOD_TODSystem:SetTODByPreset(PresetID, bForce)
  if not bForce and self.TODPresetID == PresetID then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTODByPreset, PresetID=%d, same as current, skip!", PresetID))
    return
  end
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetTODByPreset, PresetID=%d, bForce=%d", PresetID, bForce and 1 or 0))
    if TODSystem:SetTODByPreset(PresetID) then
      self.TODPresetID = PresetID
      self:BroadcastTODPresetEnvironmentChange("SetTODByPreset", PresetID)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:SetTODByPreset, TODSystem is invalid! SetTODByPreset fail!"))
  end
end

function s_CSM_TOD_TODSystem:RemoveTODByPresetID(PresetID)
  if 0 ~= self.TODMapPresetID then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveTODByPresetID, self.TODMapPresetID=%d, Cant Set other TOD", self.TODMapPresetID))
    return
  end
  if self.TODPresetID ~= PresetID then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveTODByPresetID, PresetID=%d, CurPresetID=%d, skip!", PresetID or 0, self.TODPresetID or 0))
    return
  end
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveTODByPresetID, PresetID=%d", PresetID))
    if TODSystem:RemoveTODByPresetID(PresetID) then
      self.TODPresetID = 0
      self:BroadcastTODPresetEnvironmentChange("RemoveTODByPresetID", PresetID)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:RemoveTODByPresetID, TODSystem is invalid! RemoveTODByPresetID fail!"))
  end
end

function s_CSM_TOD_TODSystem:RemoveAnyPreset()
  if 0 ~= self.TODMapPresetID then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveAnyPreset, self.TODMapPresetID=%d, Cant Set other TOD", self.TODMapPresetID))
    return
  end
  if 0 == self.TODPresetID then
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveAnyPreset, PresetID=%d, same as current, skip!", self.TODPresetID))
    return
  end
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    local RemovedPresetID = self.TODPresetID
    _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:RemoveAnyPreset, PresetID=%d", RemovedPresetID))
    if TODSystem:RemoveAnyPreset() then
      self.TODPresetID = 0
      self:BroadcastTODPresetEnvironmentChange("RemoveAnyPreset", RemovedPresetID)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:RemoveAnyPreset, TODSystem is invalid! RemoveAnyPreset fail!"))
  end
end

function s_CSM_TOD_TODSystem:SetBattleTOD(bEnterBattle, LerpTime)
  if not self:IsCurrentTODValid() then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:SetBattleTOD, bEnterBattle=%s, LerpTime=%s", tostring(bEnterBattle), tostring(LerpTime)))
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    TODSystem:SetBattleTOD(bEnterBattle, LerpTime)
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:SetBattleTOD, TODSystem is invalid! SetBattleTOD fail!"))
  end
end

function s_CSM_TOD_TODSystem:IsCurrentTODValid()
  if self.CurrentTODPeriod == nil or nil == self.CurrentTODWeather then
    return false
  end
  return true
end

function s_CSM_TOD_TODSystem:ReloadTODConfigs()
  _SP.Logger.Log(string.format("s_CSM_TOD_TODSystem:ReloadTODConfigs"))
  local TODSystem = self:GetTODSystemUE()
  if nil ~= TODSystem then
    TODSystem:ReloadTODConfigs()
    if self:IsCurrentTODValid() then
      TODSystem:SetTOD(self.CurrentTODPeriod, self.CurrentTODWeather)
    end
  else
    _SP.Logger.LogWarn(string.format("s_CSM_TOD_TODSystem:ReloadTODConfigs, TODSystem is invalid! ReloadTODConfigs fail!"))
  end
end

return s_CSM_TOD_TODSystem
