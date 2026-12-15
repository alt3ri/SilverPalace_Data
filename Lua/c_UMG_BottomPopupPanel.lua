local c_UMG_BottomPopupPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BottomPopupPanel:OnInitialize()
end

function c_UMG_BottomPopupPanel:OnUnInitialize()
end

function c_UMG_BottomPopupPanel:OnShow()
end

function c_UMG_BottomPopupPanel:OnHidden()
end

function c_UMG_BottomPopupPanel:SetHidden()
end

function c_UMG_BottomPopupPanel:OnAddChild(widget)
  local OverlaySlot = self.WidgetBP.Overlay:AddChild(widget)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
end

return c_UMG_BottomPopupPanel
