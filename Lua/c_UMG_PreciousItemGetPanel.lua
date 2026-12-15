local c_UMG_PreciousItemGetPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PreciousItemGetPanel:OnInitialize()
end

function c_UMG_PreciousItemGetPanel:OnUnInitialize()
end

function c_UMG_PreciousItemGetPanel:OnShow()
end

function c_UMG_PreciousItemGetPanel:OnHidden()
end

function c_UMG_PreciousItemGetPanel:OnAddChild(widget)
  local OverlaySlot = self.WidgetBP.VerticalBox:AddChild(widget)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Left)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Top)
end

return c_UMG_PreciousItemGetPanel
