local c_UMG_Ashley_ExtraEffect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ashley_ExtraEffect_V2:OnInitialize()
  self.WeaponIndex = 1
end

function c_UMG_Ashley_ExtraEffect_V2:OnUnInitialize()
end

function c_UMG_Ashley_ExtraEffect_V2:OnShow()
  if 1 == self.WeaponIndex then
    self.WidgetBP:StopAllAnimations()
    local AnimTime = self.WidgetBP.FullScreen_Out:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.FullScreen_Out, AnimTime)
  elseif 2 == self.WeaponIndex then
    self.WidgetBP:StopAllAnimations()
    local AnimTime = self.WidgetBP.FullScreen_In:GetEndTime() - 0.01
    self.WidgetBP:PlayAnimation(self.WidgetBP.FullScreen_In, AnimTime)
  end
end

function c_UMG_Ashley_ExtraEffect_V2:OnHidden()
end

function c_UMG_Ashley_ExtraEffect_V2:ActiveExtraEffect()
  _SP.Logger.LogFormat("c_UMG_Ashley_ExtraEffect_V2: ActiveExtraEffect")
  self.WeaponIndex = 2
  self.WidgetBP:StopAnimation(self.WidgetBP.FullScreen_Out)
  self.WidgetBP:PlayAnimation(self.WidgetBP.FullScreen_In)
end

function c_UMG_Ashley_ExtraEffect_V2:DeActiveExtraEffect()
  _SP.Logger.LogFormat("c_UMG_Ashley_ExtraEffect_V2: DeActiveExtraEffect")
  self.WeaponIndex = 1
  self.WidgetBP:StopAnimation(self.WidgetBP.FullScreen_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.FullScreen_Out)
end

return c_UMG_Ashley_ExtraEffect_V2
