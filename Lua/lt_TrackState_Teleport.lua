local lt_TrackState_Teleport = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Base")

function lt_TrackState_Teleport:InitState()
  self.LocationPointModule = _SP.ModuleManager.CurrentModule:GetSubModule("LocationPointModule")
  if not self.LocationPointModule then
    _SP.Logger:LogError("LocationPointModule is nil")
    return
  end
  self.BindID = self.LocationPointModule:RegisterTeleportPointStateChange(self, self.OnStateChange)
  self:OnStateChange()
end

function lt_TrackState_Teleport:OnDestroy()
  if self.LocationPointModule then
    self.LocationPointModule:UnregisterTeleportPointStateChange(self.BindID)
  end
end

function lt_TrackState_Teleport:OnStateChange()
  if not self.LocationPointModule then
    _SP.Logger:LogError("LocationPointModule is nil")
    return
  end
  local TeleportPointState = self.LocationPointModule:GetTeleportPointState(self.Controller.PointID)
  if not TeleportPointState then
    _SP.Logger.LogError("lt_TrackState_Teleport:OnStateChange, TeleportPointState is nil, NavType: %q, PointID: %q", self.Controller.NavType, self.Controller.PointID)
    return
  end
  local TagTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TeleportPointStateConfigTable)
  local MapIconID = TagTables[TeleportPointState].MapIconID
  local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
  local IconPath = IconCfg.TopIconPath
  self:LoadImage(self.WidgetBP.NavPoint, IconPath)
end

return lt_TrackState_Teleport
