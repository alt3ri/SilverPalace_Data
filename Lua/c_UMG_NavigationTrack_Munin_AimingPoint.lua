local c_UMG_NavigationTrack_Munin_AimingPoint = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")

function c_UMG_NavigationTrack_Munin_AimingPoint:OnInitialize()
end

function c_UMG_NavigationTrack_Munin_AimingPoint:OnUnInitialize()
end

function c_UMG_NavigationTrack_Munin_AimingPoint:OnShow()
  if self.WidgetBP and self.WidgetBP.Navigation_In then
    self:PlayAnimation("Navigation_In")
  end
end

function c_UMG_NavigationTrack_Munin_AimingPoint:OnHidden()
end

return c_UMG_NavigationTrack_Munin_AimingPoint
