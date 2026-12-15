local c_UMG_WP_HilbertPauseInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertPauseInfo:OnInitialize()
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if self.PlatformUIModule then
    self.HUDInfoController = self.PlatformUIModule:GetWidgetController("WantedPoster_HUDInfo", self.WidgetBP)
  end
end

function c_UMG_WP_HilbertPauseInfo:OnUnInitialize()
  if self.HUDInfoController then
    self.HUDInfoController:Release()
    self.HUDInfoController = nil
  end
end

function c_UMG_WP_HilbertPauseInfo:OnShow()
end

function c_UMG_WP_HilbertPauseInfo:OnHidden()
end

return c_UMG_WP_HilbertPauseInfo
