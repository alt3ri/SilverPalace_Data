local s_CSSL_LogicSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSSL_LogicSystem:OnConstruct()
  self.Delegate_StreamingLoad_StateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SPStreamingSourceActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPStreamingSourceActorManager.StaticClass())
  self.LoadingStreamingSourceHandles = {}
end

function s_CSSL_LogicSystem:OnInitialize()
  self.CPPStateHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransmitStreamingSourceStateUpdate, self, self.OnLoadingActorStateUpdate)
end

function s_CSSL_LogicSystem:OnUnInitialize()
  if self.SPStreamingSourceActorManager then
    for _, Handle in ipairs(self.LoadingStreamingSourceHandles) do
      self.SPStreamingSourceActorManager:QuitPutStreamingSourceActor(Handle)
    end
  end
  self.LoadingStreamingSourceHandles = nil
  if self.Delegate_StreamingLoad_StateChange then
    self.Delegate_StreamingLoad_StateChange:RemoveAll()
    self.Delegate_StreamingLoad_StateChange = nil
  end
  if self.CPPStateHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPStateHandle)
    self.CPPStateHandle = nil
  end
end

function s_CSSL_LogicSystem:OnLoadingActorStateUpdate(HandleIndex)
  if not self.SPStreamingSourceActorManager then
    _SP.Logger.LogError("s_CSSL_LogicSystem:OnLoadingActorStateUpdate, invalid SPStreamingSourceActorManager")
    return
  end
  if not self.LoadingStreamingSourceHandles then
    _SP.Logger.LogError("s_CSSL_LogicSystem:OnLoadingActorStateUpdate, invalid LoadingStreamingSourceHandles")
    return
  end
  local FoundHandle
  for _, Handle in ipairs(self.LoadingStreamingSourceHandles) do
    if Handle.Index == HandleIndex then
      FoundHandle = Handle
      break
    end
  end
  if not FoundHandle then
    _SP.Logger.LogError("s_CSSL_LogicSystem:OnLoadingActorStateUpdate, invalid handle")
    return
  end
  local LoadState = self.SPStreamingSourceActorManager:GetLoadingStateByHandle(FoundHandle)
  self.Delegate_StreamingLoad_StateChange:Broadcast(LoadState, FoundHandle)
  _SP.Logger.LogFormat("s_CSSL_LogicSystem:OnLoadingActorStateUpdate, handle index:%d, state:%d", FoundHandle.Index, LoadState)
  local HasLoading = false
  for _, Handle in ipairs(self.LoadingStreamingSourceHandles) do
    local State = self.SPStreamingSourceActorManager:GetLoadingStateByHandle(Handle)
    if State == UE.ESPLoadingStateType.Loading then
      HasLoading = true
      break
    end
  end
  if not HasLoading then
    _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  end
end

function s_CSSL_LogicSystem:RequestPutStreamingSourceActor(Location, MaxWaitingTime, Radius)
  local ret, Handle = false
  Location = Location or _SP.BaseType.FVector:new(0, 0, 0)
  MaxWaitingTime = MaxWaitingTime or self.ParentSubModule.SubModuleConfig.DefaultMaxWaitingTime
  Radius = Radius or 2000
  local Transform = _SP.TypeConversion.NewTransform(Location, _SP.BaseType.FRotator:new(0, 0, 0))
  if self.SPStreamingSourceActorManager then
    ret, Handle = self.SPStreamingSourceActorManager:RequestPutStreamingSourceActor(Transform, MaxWaitingTime, Radius)
  end
  if true == ret then
    if Handle then
      table.insert(self.LoadingStreamingSourceHandles, Handle)
      _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadTransmit)
      _SP.Logger.LogFormat("s_CSSL_LogicSystem:RequestPutStreamingSourceActor, Index:%s", tostring(Handle.Index))
    else
      _SP.Logger.LogError("s_CSSL_LogicSystem:RequestPutStreamingSourceActor, invalid handle, location:%s", tostring(Location))
    end
  end
  return ret, Handle
end

function s_CSSL_LogicSystem:QuitPutStreamingSourceActor(HandleToRemove)
  if not HandleToRemove then
    _SP.Logger.LogWarn("s_CSSL_LogicSystem:QuitPutStreamingSourceActor invalid handle")
    return
  end
  if not self.LoadingStreamingSourceHandles then
    _SP.Logger.Log("s_CSSL_LogicSystem:QuitPutStreamingSourceActor, invalid LoadingStreamingSourceHandles")
    return
  end
  local ret = false
  if self.SPStreamingSourceActorManager then
    ret = self.SPStreamingSourceActorManager:QuitPutStreamingSourceActor(HandleToRemove)
    for Idx, Handle in ipairs(self.LoadingStreamingSourceHandles) do
      if Handle.Index == HandleToRemove.Index then
        table.remove(self.LoadingStreamingSourceHandles, Idx)
        _SP.Logger.LogFormat("s_CSSL_LogicSystem:QuitPutStreamingSourceActor, Index:%s", tostring(Handle.Index))
        break
      end
    end
  end
  if next(self.LoadingStreamingSourceHandles) == nil then
    _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  end
  return ret
end

function s_CSSL_LogicSystem:Register_Delegate_StreamingLoad_StateChange(luaObject, callback)
  return self.Delegate_StreamingLoad_StateChange:Register(luaObject, callback)
end

function s_CSSL_LogicSystem:Unregister_Delegate_StreamingLoad_StateChange(BindID)
  if self.Delegate_StreamingLoad_StateChange then
    self.Delegate_StreamingLoad_StateChange:UnRegister(BindID)
  end
end

return s_CSSL_LogicSystem
