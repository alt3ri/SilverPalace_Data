local c_UMG_TrackTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrackTest:OnInitialize()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_TrackTest:OnUnInitialize()
end

function c_UMG_TrackTest:OnShow()
end

function c_UMG_TrackTest:OnHidden()
end

return c_UMG_TrackTest
