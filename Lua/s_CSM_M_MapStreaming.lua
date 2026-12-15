local s_CSM_M_MapStreaming = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HandleSystemNum = 1
local HalfMiniMapZSize = 100000

function s_CSM_M_MapStreaming:OnConstruct()
  self.SystemPendingList = _SP.BaseType.LuaQueue:new()
  self.AttentSystemIndexMap = {}
  self.InstanceCacheMap = {}
  self.bEnableStreaming = false
  self.bNeedTagStreaming = false
end

function s_CSM_M_MapStreaming:OnInitializeNetworkData()
  self.MapSys = self:GetSubModuleOtherSystem("Map")
  self.InstanceModule = self:GetOtherSubModule("InstanceSystemModule")
  if not self.InstanceModule then
    _SP.Logger.Log("s_CSM_M_MapStreaming:OnInitializeNetworkData InstanceSystemModule not found")
  end
end

function s_CSM_M_MapStreaming:OnInitialize()
end

function s_CSM_M_MapStreaming:OnUnInitialize()
  self:DisableMiniMapStreaming()
end

function s_CSM_M_MapStreaming:EnableMiniMapStreaming(MapWorldSizeX, MapWorldSizeY)
  if not self.InstanceModule then
    return
  end
  self.bEnableStreaming = true
  if not self.BindID_MiniMapInstance then
    self.BindID_MiniMapInstance = self.InstanceModule:RegisterOnMiniMapInstanceStateChangeEvent(self, self.OnMiniMapInstanceStateChange)
  end
  local HalfMiniMapWorldSizeX = MapWorldSizeX / 2
  local HalfMiniMapWorldSizeY = MapWorldSizeY / 2
  local RangeExtent = UE.FVector(HalfMiniMapWorldSizeX, HalfMiniMapWorldSizeY, HalfMiniMapZSize)
  self.InstanceModule:InitMiniMapRange(RangeExtent)
  _SP.Logger.LogFormat("s_CSM_M_MapStreaming:EnableMiniMapStreaming MiniMapWorldSize: %s", tostring(MiniMapWorldSize))
end

function s_CSM_M_MapStreaming:DisableMiniMapStreaming()
  if not self.InstanceModule then
    return
  end
  self.bEnableStreaming = false
  self.InstanceModule:InitMiniMapRange(UE.FVector(0, 0, 0))
  if self.BindID_MiniMapInstance then
    self.InstanceModule:UnRegisterOnMiniMapInstanceStateChangeEvent(self.BindID_MiniMapInstance)
    self.BindID_MiniMapInstance = nil
  end
  self.InstanceCacheMap = {}
  self.SystemPendingList:Clear()
  _SP.Logger.Log("s_CSM_M_MapStreaming:DisableMiniMapStreaming")
end

function s_CSM_M_MapStreaming:OnMiniMapInstanceStateChange(State, SystemIndex, InstanceIDList)
  local NewInstanceIDList
  if State then
    NewInstanceIDList = {}
    local SystemCache = self.InstanceCacheMap[SystemIndex]
    if not SystemCache then
      SystemCache = {}
      self.InstanceCacheMap[SystemIndex] = SystemCache
    end
    for _, InstanceID in ipairs(InstanceIDList) do
      if not SystemCache[InstanceID] then
        SystemCache[InstanceID] = true
        NewInstanceIDList[#NewInstanceIDList + 1] = InstanceID
      end
    end
  else
    NewInstanceIDList = InstanceIDList
  end
  self.SystemPendingList:Enqueue({
    SystemIndex = SystemIndex,
    InstanceIDs = NewInstanceIDList,
    State = State
  })
end

function s_CSM_M_MapStreaming:OnCoreTick(DeltaTime)
  self:HandlePendingList()
end

function s_CSM_M_MapStreaming:HandlePendingList()
  if 0 == self.SystemPendingList:Length() then
    return
  end
  for i = 1, HandleSystemNum do
    local Handle = self.SystemPendingList:Dequeue()
    if Handle then
      self:HandleSystemInstanceData(Handle)
    end
  end
end

function s_CSM_M_MapStreaming:HandleSystemInstanceData(Handle)
  if Handle.State then
    self:SetDelegateBroadcast(Handle.SystemIndex, Handle.InstanceIDs)
  else
    self:RemoveDelegateBroadcast(Handle.SystemIndex, Handle.InstanceIDs)
    local SystemInstanceMap = self.InstanceCacheMap[Handle.SystemIndex]
    if SystemInstanceMap then
      for _, InstanceID in ipairs(Handle.InstanceIDs) do
        SystemInstanceMap[InstanceID] = nil
      end
      if nil == next(SystemInstanceMap) then
        self.InstanceCacheMap[Handle.SystemIndex] = nil
      end
    end
  end
end

function s_CSM_M_MapStreaming:SetDelegateBroadcast(SystemIndex, InstanceIDs)
  local Delegate = self.ParentSubModule.SetTagNotifyMap[SystemIndex]
  if not Delegate then
    _SP.Logger.LogWarn("s_CSM_M_MapStreaming:SetDelegateBroadcast SystemIndex not found in SetTagNotifyMap, SystemIndex: %q", SystemIndex)
    return
  end
  self.bNeedTagStreaming = true
  Delegate:Broadcast(false, InstanceIDs)
  self.bNeedTagStreaming = nil
end

function s_CSM_M_MapStreaming:RemoveDelegateBroadcast(SystemIndex, InstanceIDs)
  local Delegate = self.ParentSubModule.RemoveTagNotifyMap[SystemIndex]
  if not Delegate then
    _SP.Logger.LogWarn("s_CSM_M_MapStreaming:RemoveDelegateBroadcast SystemIndex not found in RemoveTagNotifyMap, SystemIndex: %q", SystemIndex)
    return
  end
  self.bNeedTagStreaming = true
  Delegate:Broadcast(InstanceIDs)
  self.bNeedTagStreaming = nil
end

function s_CSM_M_MapStreaming:AddAttentSystemIndex(SystemIndex)
  self.AttentSystemIndexMap[SystemIndex] = true
  if self.InstanceModule then
    self.InstanceModule:RegisterMiniMapSystem(SystemIndex)
  end
end

function s_CSM_M_MapStreaming:RemoveAttentSystemIndex(SystemIndex)
  self.AttentSystemIndexMap[SystemIndex] = nil
  if self.InstanceModule then
    self.InstanceModule:UnregisterMiniMapSystem(SystemIndex)
  end
end

return s_CSM_M_MapStreaming
