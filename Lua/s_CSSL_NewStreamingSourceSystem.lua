local s_CSSL_NewStreamingSourceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSSL_NewStreamingSourceSystem:OnConstruct()
  _SP.Logger.LogWithGFrameNumber("[SPStreamingSource] s_CSSL_NewStreamingSourceSystem:OnConstruct")
  self.Delegate_NewStreamingSource_StateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SPStreamingSourceManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStreamingSourceManager.StaticClass())
  self.ActiveHandles = {}
  if self.SPStreamingSourceManager then
    self.SPStreamingSourceManager:EnableSystem()
  end
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform == _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    self.IsMobilePlatform = true
  else
    self.IsMobilePlatform = false
  end
  self.CPPStateHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnStreamingSourceStateUpdate, self, self.OnStreamingSourceStateUpdate)
  self.CPPLazyLIRequestHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnStreamingSourceLazyLIRequest, self, self.OnStreamingSourceLazyLIRequest)
  self.CPPLazyLIReleaseHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnStreamingSourceLazyLIRelease, self, self.OnStreamingSourceLazyLIRelease)
end

function s_CSSL_NewStreamingSourceSystem:OnInitialize()
end

function s_CSSL_NewStreamingSourceSystem:OnUnInitialize()
  _SP.Logger.LogWithGFrameNumber("[SPStreamingSource] s_CSSL_NewStreamingSourceSystem:OnUnInitialize")
  if self.SPStreamingSourceManager then
    for HandleID, Handle in pairs(self.ActiveHandles) do
      self.SPStreamingSourceManager:QuitStreamingSource(Handle)
      self:NotifyLazyLIHandleReleased(HandleID)
    end
  end
  self.ActiveHandles = nil
  if self.Delegate_NewStreamingSource_StateChange then
    self.Delegate_NewStreamingSource_StateChange:RemoveAll()
    self.Delegate_NewStreamingSource_StateChange = nil
  end
  if self.CPPStateHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPStateHandle)
    self.CPPStateHandle = nil
  end
  if self.CPPLazyLIRequestHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPLazyLIRequestHandle)
    self.CPPLazyLIRequestHandle = nil
  end
  if self.CPPLazyLIReleaseHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPLazyLIReleaseHandle)
    self.CPPLazyLIReleaseHandle = nil
  end
  if self.SPStreamingSourceManager then
    self.SPStreamingSourceManager:DisableSystem()
  end
end

function s_CSSL_NewStreamingSourceSystem:OnStreamingSourceStateUpdate(HandleID)
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] s_CSSL_NewStreamingSourceSystem:OnStreamingSourceStateUpdate, invalid SPStreamingSourceManager")
    return
  end
  local Handle = self.ActiveHandles and self.ActiveHandles[HandleID] or nil
  if not Handle then
    Handle = UE.FSPStreamingSourceHandle()
    Handle.HandleID = HandleID
  end
  local State = self.SPStreamingSourceManager:GetLoadingState(Handle)
  local bAutoDestroyOnComplete = self.SPStreamingSourceManager:ShouldAutoDestroyOnComplete(Handle)
  _SP.Logger.LogFormat("[SPStreamingSource] StateUpdate - HandleID:%d, State:%d, AutoDestroy:%s", HandleID, State, tostring(bAutoDestroyOnComplete))
  if self.Delegate_NewStreamingSource_StateChange ~= nil then
    self.Delegate_NewStreamingSource_StateChange:Broadcast(State, Handle)
  end
  if 2 == State or 3 == State then
    if bAutoDestroyOnComplete then
      _SP.Logger.LogWithGFrameNumber("[SPStreamingSource] AutoDestroyLua - HandleID:%d, State:%d", HandleID, State)
      self:QuitStreamingSource(Handle)
      return
    end
    if self.ActiveHandles then
      self.ActiveHandles[HandleID] = nil
    end
    self:NotifyLazyLIHandleReleased(HandleID)
  end
end

function s_CSSL_NewStreamingSourceSystem:OnStreamingSourceLazyLIRequest(HandleID)
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource][SP_LI_LAZY] OnStreamingSourceLazyLIRequest failed, SPStreamingSourceManager is nil, HandleID:%d", HandleID or 0)
    return
  end
  local bValid, SubLevelID = self.SPStreamingSourceManager:GetStreamingSourceLazyLISubLevelID(HandleID)
  if not bValid or nil == SubLevelID or SubLevelID <= 0 then
    _SP.Logger.LogWarn("[SPStreamingSource][SP_LI_LAZY] OnStreamingSourceLazyLIRequest ignored, invalid dependency, HandleID:%d", HandleID or 0)
    return
  end
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if not WorldRegionModule then
    _SP.Logger.LogError("[SPStreamingSource][SP_LI_LAZY] OnStreamingSourceLazyLIRequest failed, WorldRegionModule is nil, HandleID:%d, SubLevelID:%d", HandleID, SubLevelID)
    self.SPStreamingSourceManager:NotifyStreamingSourceLazyLIFailed(HandleID, SubLevelID)
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SPStreamingSource][SP_LI_LAZY] RequestLua - HandleID:%d, SubLevelID:%d", HandleID, SubLevelID)
  WorldRegionModule:RequestStreamingSourceLazyLILoad(HandleID, SubLevelID)
end

function s_CSSL_NewStreamingSourceSystem:OnStreamingSourceLazyLIRelease(HandleID)
  self:NotifyLazyLIHandleReleased(HandleID)
end

function s_CSSL_NewStreamingSourceSystem:NotifyLazyLIHandleReleased(HandleID)
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if WorldRegionModule then
    WorldRegionModule:RemoveStreamingSourceLazyLIWaitingHandle(HandleID)
  end
end

function s_CSSL_NewStreamingSourceSystem:RequestStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] RequestStreamingSource failed, SPStreamingSourceManager is nil")
    return false, nil
  end
  Location = Location or _SP.BaseType.FVector:new(0, 0, 0)
  Radius = Radius or 2000
  if nil == bAutoDestroyOnComplete then
    bAutoDestroyOnComplete = true
  end
  MaxWaitingTime = MaxWaitingTime or 10
  if nil == bRegisterToLESystem then
    bRegisterToLESystem = true
  end
  if nil == bOnlyBuildings then
    bOnlyBuildings = false
  end
  local Params = UE.FSPStreamingSourceRequestParams()
  Params.Location = _SP.TypeConversion.toUEVector(Location)
  Params.Radius = Radius
  Params.bAutoDestroyOnComplete = bAutoDestroyOnComplete
  Params.MaxWaitingTime = MaxWaitingTime
  Params.bRegisterToLESystem = bRegisterToLESystem
  if true == bOnlyBuildings and true == self.IsMobilePlatform then
    Params.TargetGrids:Add("MainGrid")
    Params.TargetGrids:Add("ProbeGI")
    Params.TargetGrids:Add("HLOD0_64m_399m")
    Params.TargetGrids:Add("HLOD1_256m_599m")
  end
  local Handle = self.SPStreamingSourceManager:RequestStreamingSource(RequestSystem, Params)
  if Handle and Handle.HandleID > 0 then
    self.ActiveHandles[Handle.HandleID] = Handle
    _SP.Logger.LogFormat("[SPStreamingSource] Request - System:%s, HandleID:%d, Location=%s, Radius=%.1f, AutoDestroy:%s, MaxWait:%.1f, LESystem:%s", RequestSystem, Handle.HandleID, tostring(Location), Radius, tostring(bAutoDestroyOnComplete), MaxWaitingTime, tostring(bRegisterToLESystem))
    return true, Handle
  end
  _SP.Logger.LogError("[SPStreamingSource] RequestStreamingSource failed, invalid handle returned")
  return false, nil
end

function s_CSSL_NewStreamingSourceSystem:QuitStreamingSource(Handle)
  if not Handle then
    _SP.Logger.LogWarn("[SPStreamingSource] QuitStreamingSource, invalid handle")
    return
  end
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] QuitStreamingSource, SPStreamingSourceManager is nil")
    return
  end
  local HandleID = Handle.HandleID
  self.SPStreamingSourceManager:QuitStreamingSource(Handle)
  if self.ActiveHandles then
    self.ActiveHandles[HandleID] = nil
  end
  self:NotifyLazyLIHandleReleased(HandleID)
  _SP.Logger.LogWithGFrameNumber("[SPStreamingSource] QuitLua - HandleID:%d", HandleID)
end

function s_CSSL_NewStreamingSourceSystem:RequestGlobalStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] RequestGlobalStreamingSource failed, SPStreamingSourceManager is nil")
    return false, nil
  end
  Location = Location or _SP.BaseType.FVector:new(0, 0, 0)
  Radius = Radius or 2000
  if nil == bAutoDestroyOnComplete then
    bAutoDestroyOnComplete = true
  end
  MaxWaitingTime = MaxWaitingTime or 10
  if nil == bRegisterToLESystem then
    bRegisterToLESystem = true
  end
  if nil == bOnlyBuildings then
    bOnlyBuildings = false
  end
  local Params = UE.FSPStreamingSourceRequestParams()
  Params.Location = _SP.TypeConversion.toUEVector(Location)
  Params.Radius = Radius
  Params.bAutoDestroyOnComplete = bAutoDestroyOnComplete
  Params.MaxWaitingTime = MaxWaitingTime
  Params.bRegisterToLESystem = bRegisterToLESystem
  Params.bIsGlobal = true
  if true == bOnlyBuildings and true == self.IsMobilePlatform then
    Params.TargetGrids:Add("MainGrid")
    Params.TargetGrids:Add("ProbeGI")
    Params.TargetGrids:Add("HLOD0_64m_399m")
    Params.TargetGrids:Add("HLOD1_256m_599m")
  end
  local Handle = self.SPStreamingSourceManager:RequestStreamingSource(RequestSystem, Params)
  if Handle and Handle.HandleID > 0 then
    _SP.Logger.LogFormat("[SPStreamingSource] RequestGlobal - System:%s, HandleID:%d, Location=%s, Radius=%.1f, AutoDestroy:%s, MaxWait:%.1f, LESystem:%s", RequestSystem, Handle.HandleID, tostring(Location), Radius, tostring(bAutoDestroyOnComplete), MaxWaitingTime, tostring(bRegisterToLESystem))
    return true, Handle
  end
  _SP.Logger.LogError("[SPStreamingSource] RequestGlobalStreamingSource failed, invalid handle returned")
  return false, nil
end

function s_CSSL_NewStreamingSourceSystem:UpdateStreamingSourceLocation(Handle, NewLocation)
  if not Handle or not NewLocation then
    return
  end
  if self.SPStreamingSourceManager then
    self.SPStreamingSourceManager:UpdateStreamingSourceLocation(Handle, NewLocation)
  end
end

function s_CSSL_NewStreamingSourceSystem:GetLoadingState(Handle)
  if not Handle or not self.SPStreamingSourceManager then
    return UE.ESPStreamingSourceState.None
  end
  return self.SPStreamingSourceManager:GetLoadingState(Handle)
end

function s_CSSL_NewStreamingSourceSystem:IsStreamingCompleted(Handle)
  if not Handle or not self.SPStreamingSourceManager then
    return true
  end
  return self.SPStreamingSourceManager:IsStreamingCompleted(Handle)
end

function s_CSSL_NewStreamingSourceSystem:EnablePlayerFollowStreamingSource(Radius)
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] EnablePlayerFollowStreamingSource, SPStreamingSourceManager is nil")
    return
  end
  Radius = Radius or 2000
  self.SPStreamingSourceManager:EnablePlayerFollowStreamingSource(Radius)
  _SP.Logger.LogFormat("[SPStreamingSource] EnablePlayerFollow - Radius=%.1f", Radius)
end

function s_CSSL_NewStreamingSourceSystem:DisablePlayerFollowStreamingSource()
  if not self.SPStreamingSourceManager then
    _SP.Logger.LogError("[SPStreamingSource] DisablePlayerFollowStreamingSource, SPStreamingSourceManager is nil")
    return
  end
  self.SPStreamingSourceManager:DisablePlayerFollowStreamingSource()
  _SP.Logger.Log("[SPStreamingSource] DisablePlayerFollow")
end

function s_CSSL_NewStreamingSourceSystem:Register_Delegate_NewStreamingSource_StateChange(luaObject, callback)
  return self.Delegate_NewStreamingSource_StateChange:Register(luaObject, callback)
end

function s_CSSL_NewStreamingSourceSystem:Unregister_Delegate_NewStreamingSource_StateChange(BindID)
  if self.Delegate_NewStreamingSource_StateChange then
    self.Delegate_NewStreamingSource_StateChange:UnRegister(BindID)
  end
end

return s_CSSL_NewStreamingSourceSystem
