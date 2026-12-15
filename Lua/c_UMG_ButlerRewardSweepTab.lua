local c_UMG_ButlerRewardSweepTab = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ButlerRewardSweepTab:OnInitialize()
end

function c_UMG_ButlerRewardSweepTab:OnUnInitialize()
end

function c_UMG_ButlerRewardSweepTab:OnShow()
end

function c_UMG_ButlerRewardSweepTab:OnHidden()
end

function c_UMG_ButlerRewardSweepTab:AddContentToSlotPlay(InWidget, ControllerID)
  if not InWidget then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepTab:AddContentToSlotPlay() InWidget is nil")
    return
  end
  self.WidgetBP.Slot_Play:ClearChildren()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Play, self.WidgetBP, self.ControllerID, InWidget, ControllerID)
end

return c_UMG_ButlerRewardSweepTab
