local lt_RealtySystem_AttrList = {}

function lt_RealtySystem_AttrList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.AttrUniFallView = WidgetBP
  self.HouseModule = self.ParentController:GetOtherSubModule("House")
  self.RealtyMainUI = self.ParentController:GetSubModuleSystem("RealtyMainUI")
  self:InitUniFallView()
end

function lt_RealtySystem_AttrList:OnDestruct()
  self:UnInitUniFallView()
end

function lt_RealtySystem_AttrList:RefreshUI()
  self.AttrUniFallView:BP_ResetItems(3)
end

function lt_RealtySystem_AttrList:InitUniFallView()
  self.AttrUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrUniFallView.BP_OnEntryInitialized, self, self.OnAttrUniFallViewInitialized)
  self.AttrUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AttrUniFallView.BP_OnEntryReleased, self, self.OnAttrUniFallViewReleased)
end

function lt_RealtySystem_AttrList:UnInitUniFallView()
  if self.AttrUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrUniFallViewInitHandle)
    self.AttrUniFallViewInitHandle = nil
  end
  if self.AttrUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AttrUniFallViewReleaseHandle)
    self.AttrUniFallViewReleaseHandle = nil
  end
end

function lt_RealtySystem_AttrList:OnAttrUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local AttrValue = self.HouseModule:GetPropertyValue(ItemIndex)
  if AttrValue then
    local LinearColor = _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.Text_Num:SetText(tostring(AttrValue))
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
    local AttrIconPath = self.HouseModule:GetPropertyIcon(ItemIndex)
    self.ParentController.IconLoader:LoadIcon(AttrIconPath, self.ParentController, self.ParentController.OnLoadIcon, Widget.Img_Attribute)
  end
end

function lt_RealtySystem_AttrList:OnAttrUniFallViewReleased(DelegateID, Index, Widget)
end

return lt_RealtySystem_AttrList
