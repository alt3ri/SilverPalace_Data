local SM_BW_Indoor = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Indoor.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Indoor/SMC_BW_Indoor"):New()
SM_BW_Indoor.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Indoor/SL_BW_Indoor"):New()
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap

function SM_BW_Indoor:OnConstruct(MainModuleConfig)
  self.Delegate_IndoorChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_UpdateMapZoom = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_Indoor:OnInitialize(MainModuleConfig)
end

function SM_BW_Indoor:OnUnInitialize()
end

function SM_BW_Indoor:NeedAutoTickSystem()
  return true
end

function SM_BW_Indoor:GetIndoorIDByFloorID(FloorID)
  return math.floor(FloorID / 100)
end

function SM_BW_Indoor:IsCurrentIndoor()
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem.CurrentFloorID ~= nil
end

function SM_BW_Indoor:GetCurrentFloorID()
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem.CurrentFloorID
end

function SM_BW_Indoor:GetFloorTileMap(FloorID)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorTileMap(FloorID)
end

function SM_BW_Indoor:GetFloorCfg(FloorID)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorCfg(FloorID)
end

function SM_BW_Indoor:GetFloorTileID(FloorID, Row, Col)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorTileID(FloorID, Row, Col)
end

function SM_BW_Indoor:GetFloorTileSize(FloorID)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorTileSize(FloorID)
end

function SM_BW_Indoor:GetFloorTileImagePath(FloorID)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorTileImagePath(FloorID)
end

function SM_BW_Indoor:GetFloorPixelSizeRate(FloorID, MapType)
  local FloorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FloorTable, FloorID)
  if not FloorCfg then
    _SP.Logger.LogError("SM_BW_Indoor:GetFloorPixelSizeRate FloorCfg is nil, FloorID: %q", FloorID)
    return 1
  end
  if MapType == MiniMapEnum then
    return FloorCfg.MiniPixelSizeRate
  end
  return FloorCfg.PixelSizeRate
end

function SM_BW_Indoor:GetFloorImageSize(FloorID, MapType)
  local IndoorSystem = self.SubSystems.Indoor
  return IndoorSystem:GetFloorImageSize(FloorID, MapType)
end

function SM_BW_Indoor:GetFloorImagePath(FloorID, MapType)
  local FloorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FloorTable, FloorID)
  if not FloorCfg then
    _SP.Logger.LogError("SM_BW_Indoor:GetFloorImagePath FloorCfg is nil, FloorID: %q", FloorID)
    return ""
  end
  if MapType == MiniMapEnum then
    return FloorCfg.MiniImagePath or ""
  end
  return FloorCfg.ImagePath or ""
end

return SM_BW_Indoor
