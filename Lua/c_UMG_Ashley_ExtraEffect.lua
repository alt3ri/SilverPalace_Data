local c_UMG_Ashley_ExtraEffect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ashley_ExtraEffect:OnInitialize()
end

function c_UMG_Ashley_ExtraEffect:OnUnInitialize()
end

function c_UMG_Ashley_ExtraEffect:OnShow()
end

function c_UMG_Ashley_ExtraEffect:OnHidden()
end

function c_UMG_Ashley_ExtraEffect:ActiveExtraEffect()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Bell_In)
end

return c_UMG_Ashley_ExtraEffect
