local s_CSM_MT_MonsterTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MT_MonsterTrack:OnConstruct()
  self.bCanHandleTrack = false
end

function s_CSM_MT_MonsterTrack:OnInitialize()
  self.CppMonsterTrackSys = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPMonsterTrackSystem.StaticClass())
  if not self.CppMonsterTrackSys then
    _SP.Logger.LogError("s_CSM_MT_MonsterTrack:OnInitialize CppMonsterTrackSys is nil")
  else
    self.CppMonsterTrackSys:SetTrackNum(self.ParentSubModule.TrackNum)
    self.CppMonsterTrackSys:SetTrackRadius(self.ParentSubModule.TrackRadius)
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not self.WorldRegionModule then
    _SP.Logger.LogWarn("s_CSM_MT_MonsterTrack:OnInitialize WorldRegionModule is nil")
  else
    self.Bind_MapIDChange = self.WorldRegionModule:RegisterMapIDChange(self, self.OnMapIDChanged)
    self.CurrentWorldID = self.WorldRegionModule:GetCurrentWorldID()
  end
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  if not self.NavigationModule then
    _SP.Logger.LogWarn("s_CSM_MT_MonsterTrack:OnInitialize NavigationModule is nil")
  else
    self.NavSys = self.NavigationModule.SubSystems.Navigation
  end
  self.TrackMonsterInfoMap = {}
  self.MonsterInfoPool = _SP.BaseType.SimpleObjectPool:new({})
  self.MonsterInfoPool:Prepare(10)
  self.Bind_WorldStateEnter = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self:OnWorldStateEnter(nil, {
    EWS = _SP.WorldStateSystem:GetCurrentWorldState()
  })
end

function s_CSM_MT_MonsterTrack:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bind_WorldStateEnter)
  if self.Bind_MapIDChange then
    self.WorldRegionModule:UnregisterMapIDChange(self.Bind_MapIDChange)
    self.Bind_MapIDChange = nil
  end
end

function s_CSM_MT_MonsterTrack:OnCoreTick(DeltaTime)
  if not (self.CppMonsterTrackSys and self.WorldRegionModule) or not self.NavigationModule then
    return
  end
  if not self.CurrentWorldID then
    return
  end
  if not self.bCanHandleTrack then
    return
  end
  self.CppMonsterTrackSys:CalcCurrentMonsterTrackData()
  local CurMonsterTrackData = self.CppMonsterTrackSys.CurMonsterTrackData
  local TrackDataList = CurMonsterTrackData.TrackDataList
  local RemoveMonsterUIDList = CurMonsterTrackData.RemoveMonsterUIDList
  local NavSys = self.NavSys
  local RemoveNavPointFunc = NavSys.RemoveNavigationPoint
  local MonsterNavType = _SP.DataManager.DataEnumTypeConfig.NavType.Monster
  for i = 1, RemoveMonsterUIDList:Num() do
    local UID = RemoveMonsterUIDList:Get(i)
    RemoveNavPointFunc(NavSys, MonsterNavType, UID, true)
  end
  local WorldID = self.CurrentWorldID
  local SetNavigationFunc = NavSys.SetNavigationPoint
  self:ResetMonsterInfoMap()
  for i = 1, TrackDataList:Num() do
    local TrackData = TrackDataList:GetRef(i)
    if TrackData then
      local MonsterParam = self.NavigationModule:GetNavParam()
      MonsterParam.WorldID = WorldID
      MonsterParam.LocationX = TrackData.Location.X
      MonsterParam.LocationY = TrackData.Location.Y
      MonsterParam.LocationZ = TrackData.Location.Z
      MonsterParam.bAutoExitNav = false
      MonsterParam.bShowArrow = false
      MonsterParam.bDisableNewLog = true
      local MonsterInfo = self.TrackMonsterInfoMap[TrackData.MonsterUID]
      MonsterInfo = MonsterInfo or self.MonsterInfoPool:PopObject()
      MonsterInfo.IsAttacking = TrackData.IsAttacking
      MonsterInfo.MonsterType = TrackData.MonsterType
      MonsterInfo.AttackWarningType = TrackData.AttackWarningType
      self.TrackMonsterInfoMap[TrackData.MonsterUID] = MonsterInfo
      SetNavigationFunc(NavSys, MonsterNavType, TrackData.MonsterUID, MonsterParam)
    end
  end
end

function s_CSM_MT_MonsterTrack:ResetMonsterInfoMap()
  for _, Tbl in pairs(self.TrackMonsterInfoMap) do
    self.MonsterInfoPool:PushObject(Tbl)
  end
  _SP.SPUtil.ResetTable(self.TrackMonsterInfoMap)
end

function s_CSM_MT_MonsterTrack:GetIsAttacking(MonsterUID)
  local MonsterInfo = self.TrackMonsterInfoMap[MonsterUID]
  if MonsterInfo then
    return MonsterInfo.IsAttacking
  end
  return false
end

function s_CSM_MT_MonsterTrack:GetMonsterType(MonsterUID)
  local MonsterInfo = self.TrackMonsterInfoMap[MonsterUID]
  if MonsterInfo then
    return MonsterInfo.MonsterType
  end
  return nil
end

function s_CSM_MT_MonsterTrack:GetMonsterAttackWarningType(MonsterUID)
  local MonsterInfo = self.TrackMonsterInfoMap[MonsterUID]
  if MonsterInfo then
    return MonsterInfo.AttackWarningType
  end
  return nil
end

function s_CSM_MT_MonsterTrack:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.bCanHandleTrack = true
  elseif FromWorldState and FromWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.bCanHandleTrack = false
    self:ResetMonsterInfoMap()
    self.NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.Monster)
    self.CppMonsterTrackSys:ClearCacheTrackData()
  end
end

function s_CSM_MT_MonsterTrack:OnMapIDChanged(MapID)
  self.CurrentWorldID = self.WorldRegionModule:GetWorldID(MapID)
end

return s_CSM_MT_MonsterTrack
