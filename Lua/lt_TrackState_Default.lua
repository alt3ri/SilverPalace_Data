local lt_TrackState_Default = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/TrackState/lt_TrackState_Base")

function lt_TrackState_Default:InitState()
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if not NavSubModule then
    return
  end
  local NavPoint = NavSubModule:GetNavPointInfo(self.Controller.NavType, self.Controller.PointID)
  if not NavPoint then
    _SP.Logger.LogWarn("lt_TrackState_Default:InitState NavPoint is nil")
    return
  end
  local IconPath = NavPoint.IconPath
  if not IconPath then
    _SP.Logger.LogWarn("lt_TrackState_Default:InitState IconPath is nil")
    return
  end
  self:LoadImage(self.WidgetBP.NavPoint, IconPath)
end

function lt_TrackState_Default:OnDestroy()
end

return lt_TrackState_Default
