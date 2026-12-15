local lt_TrackState_Duct = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Base")

function lt_TrackState_Duct:InitState()
  self.DuctModule = _SP.ModuleManager.CurrentModule:GetSubModule("Duct")
  if not self.DuctModule then
    _SP.Logger:LogError("lt_TrackState_Duct:InitState DuctModule is nil")
    return
  end
  self.BindID = self.DuctModule:RegisterDuctStateChange(self, self.OnDuctStateChange)
  self:OnDuctStateChange()
end

function lt_TrackState_Duct:OnDestroy()
  if self.DuctModule and self.BindID then
    self.DuctModule:UnregisterDuctStateChange(self.BindID)
    self.BindID = nil
  end
  self.DuctModule = nil
end

function lt_TrackState_Duct:OnDuctStateChange(DuctID, DuctState)
  local TargetID = self.Controller and self.Controller.PointID or nil
  if nil ~= DuctID and nil ~= TargetID and DuctID ~= TargetID then
    return
  end
  if not self.DuctModule or not self.DuctModule.GetDuctIconID then
    return
  end
  local IconID = self.DuctModule:GetDuctIconID(TargetID)
  if not IconID then
    return
  end
  local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, IconID)
  local IconPath = IconCfg and IconCfg.TopIconPath or nil
  if not IconPath then
    return
  end
  self:LoadImage(self.WidgetBP.NavPoint, IconPath)
end

return lt_TrackState_Duct
