local s_CSM_BR_BattleRadar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MonsterTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.Monster

function s_CSM_BR_BattleRadar:OnConstruct()
  self.bCanHandleRadar = false
end

function s_CSM_BR_BattleRadar:OnInitialize()
  self.CppBattleRadarSys = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleRadarSystem.StaticClass())
  if not self.CppBattleRadarSys then
    _SP.Logger.LogWarn("s_CSM_MT_MonsterTrack:OnInitialize CppBattleRadarSys is nil")
  end
  self.MapModule = self:GetOtherSubModule("MapSubModule")
  if not self.MapModule then
    _SP.Logger.LogWarn("s_CSM_BR_BattleRadar:OnInitialize MapModule is nil")
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.WorldRegionModule then
    self.Bind_MapIDChange = self.WorldRegionModule:RegisterMapIDChange(self, self.OnMapIDChanged)
    self.CurrentWorldID = self.WorldRegionModule:GetCurrentWorldID()
  else
    self.CurrentWorldID = 1
    _SP.Logger.LogWarn("s_CSM_BR_BattleRadar:OnInitialize WorldRegionModule is nil")
  end
  self.RadarMonsterInfoMap = {}
  self.MonsterInfoPool = _SP.BaseType.SimpleObjectPool:new({})
  self.MonsterInfoPool:Prepare(35)
end

function s_CSM_BR_BattleRadar:OnUnInitialize()
  self:ResetData()
end

function s_CSM_BR_BattleRadar:OnCoreTick(DeltaTime)
  if not self.CppBattleRadarSys or not self.MapModule then
    return
  end
  if not self.CurrentWorldID then
    return
  end
  if not self.bCanHandleRadar then
    return
  end
  self.CppBattleRadarSys:CalcCurrentRadarData()
  local CurRadarData = self.CppBattleRadarSys.CurRadarData
  local RadarDataList = CurRadarData.CurDataList
  local RemoveMonsterUIDList = CurRadarData.RemoveMonsterUIDList
  local RemoveMapTagFunc = self.MapModule.RemoveTagData
  local SetMapTagFunc = self.MapModule.SetTagData
  local HasTagDataFunc = self.MapModule.HasTagData
  local UpdateTagLocationFunc = self.MapModule.UpdateTagLocationInTrack
  local GetTagParamFunc = self.MapModule.GetTagParam
  local FixedSystemIndex = self.MapModule.SubModuleConfig.FixedSystemIndex
  for i = 1, RemoveMonsterUIDList:Num() do
    local UID = RemoveMonsterUIDList:Get(i)
    RemoveMapTagFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, UID, true)
  end
  local MonsterUID, MonsterInfo, MonsterData
  for i = 1, RadarDataList:Num() do
    MonsterData = RadarDataList:GetRef(i)
    if MonsterData then
      MonsterUID = MonsterData.MonsterUID
      MonsterInfo = self.RadarMonsterInfoMap[MonsterUID]
      MonsterInfo = MonsterInfo or self.MonsterInfoPool:PopObject()
      MonsterInfo.MonsterType = MonsterData.MonsterType
      MonsterInfo.AttackWarningType = MonsterData.AttackWarningType
      self.RadarMonsterInfoMap[MonsterData.MonsterUID] = MonsterInfo
      if HasTagDataFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, MonsterUID) then
        UpdateTagLocationFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, MonsterUID, MonsterData.Location.X, MonsterData.Location.Y, MonsterData.Location.Z)
      else
        local TagParam = GetTagParamFunc(self.MapModule)
        TagParam.SystemIndex = FixedSystemIndex
        TagParam.LocationX = MonsterData.Location.X
        TagParam.LocationY = MonsterData.Location.Y
        TagParam.LocationZ = MonsterData.Location.Z
        SetMapTagFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, MonsterUID, TagParam)
      end
    end
  end
end

function s_CSM_BR_BattleRadar:RemoveAllMonsterFromRadar()
  if not self.CppBattleRadarSys or not self.MapModule then
    return
  end
  local CurRadarData = self.CppBattleRadarSys.CurRadarData
  local RadarDataList = CurRadarData.CurDataList
  local RemoveMonsterUIDList = CurRadarData.RemoveMonsterUIDList
  local RemoveMapTagFunc = self.MapModule.RemoveTagData
  for i = 1, RadarDataList:Num() do
    local MonsterData = RadarDataList:GetRef(i)
    if MonsterData then
      RemoveMapTagFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, MonsterData.MonsterUID, true)
    end
  end
  for i = 1, RemoveMonsterUIDList:Num() do
    local UID = RemoveMonsterUIDList:Get(i)
    RemoveMapTagFunc(self.MapModule, self.CurrentWorldID, MonsterTagType, UID, true)
  end
end

function s_CSM_BR_BattleRadar:StartBattleRadar()
  self.bCanHandleRadar = true
end

function s_CSM_BR_BattleRadar:EndBattleRadar()
  self:ResetData()
end

function s_CSM_BR_BattleRadar:ResetData()
  self.bCanHandleRadar = false
  self:RemoveAllMonsterFromRadar()
  self.CppBattleRadarSys:ClearCacheTrackData()
  for _, Tbl in pairs(self.RadarMonsterInfoMap) do
    self.MonsterInfoPool:PushObject(Tbl)
  end
  _SP.SPUtil.ResetTable(self.RadarMonsterInfoMap)
end

function s_CSM_BR_BattleRadar:OnMapIDChanged(MapID)
  self.CurrentWorldID = self.WorldRegionModule:GetWorldID(MapID)
end

function s_CSM_BR_BattleRadar:GetMonsterType(MonsterUID)
  local MonsterInfo = self.RadarMonsterInfoMap[MonsterUID]
  if MonsterInfo then
    return MonsterInfo.MonsterType
  end
  return 0
end

function s_CSM_BR_BattleRadar:GetMonsterAttackWarningType(MonsterUID)
  local MonsterInfo = self.RadarMonsterInfoMap[MonsterUID]
  if MonsterInfo then
    return MonsterInfo.AttackWarningType
  end
  return UE.ESPAttackWarningType.None
end

return s_CSM_BR_BattleRadar
