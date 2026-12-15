local lt_MUI_Icon_BorderMask = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconType/lt_MUI_Icon_Base")

function lt_MUI_Icon_BorderMask:InitWidget(MaskCfg)
  local ImagePath = MaskCfg.ImagePath
  self.MapViewMgr.IconLoader:LoadIcon(ImagePath, self, self.OnLoadMask)
  self:PlayIn(true)
end

function lt_MUI_Icon_BorderMask:RefreshWidget()
end

function lt_MUI_Icon_BorderMask:AddToParent(Parent)
  self.WidgetParent = Parent
  local OrderWeight = self.MapSys:GetOrderByTagType(self.TagType)
  Parent:AddOrderChild(self.Widget, OrderWeight)
  self.MapViewMgr.MapView:AddMaskWidget(self.Widget)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.Widget)
  Slot:SetAutoSize(true)
end

function lt_MUI_Icon_BorderMask:OnLoadMask(IconObject)
  self.Widget.Image_Mask:SetBrushFromTexture(IconObject)
end

function lt_MUI_Icon_BorderMask:OnDestroy()
  self.MapViewMgr.MapView:RemoveMaskWidget(self.Widget)
end

return lt_MUI_Icon_BorderMask
