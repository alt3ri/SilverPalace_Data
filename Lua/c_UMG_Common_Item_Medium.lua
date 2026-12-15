local c_UMG_Common_Item_Medium = _SP.MakeClass("Global/GlobalSystem/UIManager/SubDynamicController/Controller/CommonItem/c_UMG_Common_Item_Base")

function c_UMG_Common_Item_Medium:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemContent_Img_Bg_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Img_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemContent_Overlay_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemContent_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Frame_Marked_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:OnInitialize_Base(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common)
end

function c_UMG_Common_Item_Medium:OnUnInitialize()
  self:ClearCustomClick()
  self:OnUnInitialize_Base()
end

function c_UMG_Common_Item_Medium:OnShow()
  self:OnShow_Base()
end

function c_UMG_Common_Item_Medium:OnHidden()
  self:OnHidden_Base()
end

function c_UMG_Common_Item_Medium:SetCustomIcon(IconPath, bSelected, EnemyLevel)
  self:InitView()
  self:SetItemCountText(EnemyLevel)
  self:SetWidgetLuaBindingValue("ItemContent_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if type(IconPath) == "string" and "" ~= IconPath and self.IconLoader then
    self:SetIconPath(IconPath)
  end
  if bSelected then
    self:SetSelect(true)
  end
end

function c_UMG_Common_Item_Medium:BindCustomClick(LuaObject, Callback, ...)
  self:ClearCustomClick()
  self:BindClickedEvent_Btn_ClickArea(LuaObject, Callback, ...)
  local Button = self.WidgetBP and self.WidgetBP.Btn_ClickArea
  if Button and Button.OnClicked and _SP.DelegateEntry then
    self.NativeClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, self.OnNativeClickArea)
  end
end

function c_UMG_Common_Item_Medium:OnNativeClickArea(DelegateID)
  if self.Delegate_ButtonClicked_Btn_ClickArea then
    self.Delegate_ButtonClicked_Btn_ClickArea:ExecuteIfBind()
  end
end

function c_UMG_Common_Item_Medium:ClearCustomClick()
  if self.Delegate_ButtonClicked_Btn_ClickArea then
    self:UnBindClickedEvent_Btn_ClickArea()
  end
  if self.NativeClickHandle and _SP.DelegateEntry then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.NativeClickHandle)
    self.NativeClickHandle = nil
  end
end

return c_UMG_Common_Item_Medium
