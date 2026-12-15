local c_UMG_NavigationTrack_WantedPosterDiff = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Default")

function c_UMG_NavigationTrack_WantedPosterDiff:SwitchToTaskBranchView()
  if self.WidgetBP.Overlay_TrackStayer then
    self.WidgetBP.Overlay_TrackStayer:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  if self.WidgetBP.Overlay_Arrow then
    self.WidgetBP.Overlay_Arrow:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_NavigationTrack_WantedPosterDiff:Reset()
  if self.WidgetBP.Overlay_TrackStayer then
    self.WidgetBP.Overlay_TrackStayer:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Overlay_Arrow then
    self.WidgetBP.Overlay_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_NavigationTrack_WantedPosterDiff
