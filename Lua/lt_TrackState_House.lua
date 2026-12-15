local lt_TrackState_House = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Base")

function lt_TrackState_House:InitState()
  self.HouseModule = _SP.ModuleManager.CurrentModule:GetSubModule("House")
  if not self.HouseModule then
    _SP.Logger:LogError("HouseModule is nil")
  end
  self.BindID = self.HouseModule:RegisterHouseV2ChangeStateDelegate(self, self.OnHouseV2StageChanged)
  self:OnHouseV2StageChanged()
end

function lt_TrackState_House:OnDestroy()
  if self.HouseModule then
    self.HouseModule:UnRegisterHouseV2ChangeStateDelegate(self.BindID)
  end
end

function lt_TrackState_House:OnHouseV2StageChanged(HouseID, HouseState)
  if not self.HouseModule then
    _SP.Logger:LogError("HouseModule is nil")
  end
  local HouseV2Data = self.HouseModule:GetHouseV2Data(self.Controller.PointID)
  if not HouseV2Data then
    _SP.Logger:LogFormat("lt_TrackState_House>>>HouseV2Data is nil, NavType: %q, PointID: %q", self.Controller.NavType, self.Controller.PointID)
    return
  end
  local IconIndex = self.HouseModule:GetHouseIconID(self.Controller.PointID, HouseV2Data.HouseState)
  local IconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, IconIndex)
  local IconPath = IconRow and IconRow.IconPath or nil
  if IconPath then
    self:LoadImage(self.WidgetBP.NavPoint, IconPath)
  end
end

return lt_TrackState_House
