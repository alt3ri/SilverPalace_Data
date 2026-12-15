local c_UMG_NavigationTrack_Encounter = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")

function c_UMG_NavigationTrack_Encounter:OnInitialize()
  local NavSubModule = self:GetOtherSubModule("NavigationSubModule")
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  if self.WidgetBP and self.NavSys then
    self.PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
    if self.PointInfo then
    end
  end
end

function c_UMG_NavigationTrack_Encounter:OnUnInitialize()
end

function c_UMG_NavigationTrack_Encounter:OnShow()
  if self.WidgetBP and self.WidgetBP.Common_In then
    self:PlayAnimation("Common_In")
  end
end

function c_UMG_NavigationTrack_Encounter:OnHidden()
end

return c_UMG_NavigationTrack_Encounter
