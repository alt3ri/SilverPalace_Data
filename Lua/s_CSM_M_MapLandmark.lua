local s_CSM_M_MapLandmark = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_M_MapLandmark:OnConstruct()
  self:InitLandmarkConfigData()
end

function s_CSM_M_MapLandmark:OnInitialize()
  self.MapSystem = self:GetSubModuleOtherSystem("Map")
  self.BindOnOpenBigMap = self.ParentSubModule.Delegate_OnOpenBigMap:Register(self, self.OnOpenBigMap)
  self.BindOnCloseBigMap = self.ParentSubModule.Delegate_OnCloseBigMap:Register(self, self.OnCloseBigMap)
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
end

function s_CSM_M_MapLandmark:OnUnInitialize()
  if self.BindOnOpenBigMap then
    self.ParentSubModule.Delegate_OnOpenBigMap:UnRegister(self.BindOnOpenBigMap)
    self.BindOnOpenBigMap = nil
  end
  if self.BindOnCloseBigMap then
    self.ParentSubModule.Delegate_OnCloseBigMap:UnRegister(self.BindOnCloseBigMap)
    self.BindOnCloseBigMap = nil
  end
end

function s_CSM_M_MapLandmark:InitLandmarkConfigData()
  self.LandmarkCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapLandmark)
end

function s_CSM_M_MapLandmark:ReloadLandmarkConfigData()
  _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType.C_MapLandmark)
  self:InitLandmarkConfigData()
end

function s_CSM_M_MapLandmark:OnOpenBigMap()
  self:RegisterLandmarkTags()
end

function s_CSM_M_MapLandmark:OnCloseBigMap()
  self:UnRegisterLandmarkTags()
end

function s_CSM_M_MapLandmark:RegisterLandmarkTags()
  if not self.LandmarkCfgTable then
    _SP.Logger.LogWarn("MapLandmark:OnOpenBigMap, LandmarkCfgTable is nil")
    return
  end
  if not self.WorldRegionModule then
    _SP.Logger.LogWarn("MapLandmark:OnOpenBigMap, WorldRegionModule is nil")
    return
  end
  if not self.MapSystem then
    _SP.Logger.LogWarn("MapLandmark:OnOpenBigMap, MapSystem is nil")
    return
  end
  for _, LandmarkCfg in pairs(self.LandmarkCfgTable) do
    local TagType = LandmarkCfg.TagType
    local WorldID = self.WorldRegionModule:GetWorldID(LandmarkCfg.MapID)
    local Param = self.MapSystem:GetTagParam()
    Param.LocationX = LandmarkCfg.Position.x
    Param.LocationY = LandmarkCfg.Position.y
    Param.LocationZ = LandmarkCfg.Position.z
    Param.SubRegionID = LandmarkCfg.MapID
    self.MapSystem:SetTagData(WorldID, TagType, LandmarkCfg.ID, Param)
  end
end

function s_CSM_M_MapLandmark:UnRegisterLandmarkTags()
  if not self.LandmarkCfgTable then
    _SP.Logger.LogWarn("MapLandmark:OnCloseBigMap, LandmarkCfgTable is nil")
    return
  end
  if not self.WorldRegionModule then
    _SP.Logger.LogWarn("MapLandmark:OnCloseBigMap, WorldRegionModule is nil")
    return
  end
  if not self.MapSystem then
    _SP.Logger.LogWarn("MapLandmark:OnCloseBigMap, MapSystem is nil")
    return
  end
  for _, LandmarkCfg in pairs(self.LandmarkCfgTable) do
    local TagType = LandmarkCfg.TagType
    local WorldID = self.WorldRegionModule:GetWorldID(LandmarkCfg.MapID)
    self.MapSystem:RemoveTagData(WorldID, TagType, LandmarkCfg.ID)
  end
end

return s_CSM_M_MapLandmark
