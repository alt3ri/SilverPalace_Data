local c_MiddlePopup_UIBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_MiddlePopup_UIBase:PauseAnimation()
  if not self.AnimationPlaying or not self.CurrentAnimationName then
    return
  end
  self:PauseAnimationEvent(self.CurrentAnimationName)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_MiddlePopup_UIBase:ResumeAnimation()
  if not self.AnimationPlaying or not self.CurrentAnimationName then
    return
  end
  self:ResumeAnimationEvent(self.CurrentAnimationName)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

return c_MiddlePopup_UIBase
