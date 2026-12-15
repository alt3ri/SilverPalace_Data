local s_BW_SM_SmallMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_SM_SmallMap:OnConstruct()
  self.RadarKind2Config = {}
  self:InitRadarConfig()
  self.AudioIdTab = {14304, 14305}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_BW_SM_SmallMap:InitRadarConfig()
  local RadarCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RadarConfigTable)
  for _, Row in pairs(RadarCfgTable) do
    self.RadarKind2Config[Row.RadarKind] = Row
  end
end

function s_BW_SM_SmallMap:OnInitialize(WaitingList)
  self.MiniMapController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_MiniMap")
  if not self.MiniMapController then
    _SP.Logger.LogError("s_BW_SM_SmallMap:OnInitialize MiniMapController is nil")
    return
  end
  self.WaitingList = WaitingList
  self.WaitingHandle = WaitingList:RegisterWaitingList("SmallMapInitWait")
end

function s_BW_SM_SmallMap:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_BW_SM_SmallMap:OnCoreTick(DeltaTime)
  if self.WaitingHandle then
    self.WaitingHandle:OnWaitingOver()
    self.WaitingHandle = nil
    self:HandleSmallMapData(self.WaitingList)
  end
  if self.MiniMapController then
    self.MiniMapController:UpdateMap(DeltaTime)
  end
end

function s_BW_SM_SmallMap:HandleSmallMapData(WaitingList)
  if not self.MiniMapController then
    return
  end
  self.MiniMapController:InitAndLoadMapData(WaitingList)
end

function s_BW_SM_SmallMap:GetRadarKindConfig(RadarKind)
  return self.RadarKind2Config[RadarKind]
end

return s_BW_SM_SmallMap
