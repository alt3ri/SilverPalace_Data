local SM_Common_MonsterTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_MonsterTrack.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MonsterTrack/SMC_Common_MonsterTrack"):New()
SM_Common_MonsterTrack.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_MonsterTrack/SL_Common_MonsterTrack"):New()

function SM_Common_MonsterTrack:OnConstruct(MainModuleConfig)
  self:InitConstTable()
  self.TrackNum = math.floor(self.ConstCfgTable.TrackNum)
  self.TrackRadius = math.floor(self.ConstCfgTable.TrackRadius)
  self.ScaleMaxDistance = math.floor(self.ConstCfgTable.ScaleMaxDistance)
  self.ScaleMinDistance = math.floor(self.ConstCfgTable.ScaleMinDistance)
  self.ScaleMaxValue = self.ConstCfgTable.ScaleMaxValue
  self.ScaleMinValue = self.ConstCfgTable.ScaleMinValue
  self.DistanceDelta = self.ScaleMaxDistance - self.ScaleMinDistance
end

function SM_Common_MonsterTrack:OnInitialize(MainModuleConfig)
end

function SM_Common_MonsterTrack:OnUnInitialize()
end

function SM_Common_MonsterTrack:NeedAutoTickSystem()
  return true
end

function SM_Common_MonsterTrack:GetIsAttacking(MonsterUID)
  local System = self.SubSystems.MonsterTrack
  return System:GetIsAttacking(MonsterUID)
end

function SM_Common_MonsterTrack:GetMonsterType(MonsterUID)
  local System = self.SubSystems.MonsterTrack
  return System:GetMonsterType(MonsterUID)
end

function SM_Common_MonsterTrack:GetMonsterAttackWarningType(MonsterUID)
  local System = self.SubSystems.MonsterTrack
  return System:GetMonsterAttackWarningType(MonsterUID)
end

function SM_Common_MonsterTrack:InitConstTable()
  self.ConstCfgTable = {}
  local ConstTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterTrackConfig)
  for k, v in pairs(ConstTable) do
    self.ConstCfgTable[k] = tonumber(v)
  end
end

function SM_Common_MonsterTrack:GetScaleValueByDistance(Distance)
  if Distance >= self.ScaleMaxDistance then
    return self.ScaleMinValue
  elseif Distance <= self.ScaleMinDistance then
    return self.ScaleMaxValue
  end
  local ScaleValue = UE.UKismetMathLibrary.Lerp(self.ScaleMaxValue, self.ScaleMinValue, (Distance - self.ScaleMinDistance) / self.DistanceDelta)
  return ScaleValue
end

return SM_Common_MonsterTrack
