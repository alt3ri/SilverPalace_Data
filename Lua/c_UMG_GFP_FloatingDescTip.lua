local c_UMG_GFP_FloatingDescTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GFP_FloatingDescTip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Backgroud_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_MainTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MainTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_SubTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SubTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Item_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BlackBackgroudTextColor = self.WidgetBP.BlackBackgroudTextColor:ToTable()
  self.WhiteBackgroudTextColor = self.WidgetBP.WhiteBackgroudTextColor:ToTable()
  self.LineColor = self.WidgetBP.LineColor:ToTable()
end

function c_UMG_GFP_FloatingDescTip:OnUnInitialize()
end

function c_UMG_GFP_FloatingDescTip:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader("c_UMG_GFP_FloatingDescTip")
end

function c_UMG_GFP_FloatingDescTip:OnHidden()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_GFP_FloatingDescTip:SetShowData(displayData)
  if not displayData then
    _SP.Logger.LogWarn("c_UMG_GFP_FloatingDescTip:SetShowData displayData is nil")
    return
  end
  local showStyle = tonumber(displayData.ShowStyle) or 0
  self.WidgetBinding.Switcher_Backgroud_ActiveWidgetIndex = showStyle
  local textColor = 0 == showStyle and self.BlackBackgroudTextColor or self.WhiteBackgroudTextColor
  self.WidgetBP.Text_MainTitle:SetDefaultColorAndOpacity(textColor[1])
  self.WidgetBP.Text_SubTitle:SetDefaultColorAndOpacity(textColor[2])
  self.WidgetBP.Text_Content:SetDefaultColorAndOpacity(textColor[3])
  self:ShowItem(displayData.ItemInfo)
  local bShowLine = false
  if displayData.MainTitle and displayData.MainTitle ~= "" then
    self.WidgetBinding.Text_MainTitle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Text_MainTitle_Text = displayData.MainTitle
    bShowLine = true
  else
    self.WidgetBinding.Text_MainTitle_Visibility = UE.ESlateVisibility.Collapsed
  end
  if displayData.SubTitle and "" ~= displayData.SubTitle then
    self.WidgetBinding.Text_SubTitle_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Text_SubTitle_Text = displayData.SubTitle
    bShowLine = true
  else
    self.WidgetBinding.Text_SubTitle_Visibility = UE.ESlateVisibility.Collapsed
  end
  if displayData.Content and "" ~= displayData.Content then
    self.WidgetBinding.Text_Content_Text = displayData.Content
  else
    _SP.Logger.LogWarn("c_UMG_Common_FloatingDescTip:SetData Content is nil")
  end
  if bShowLine and self.LineColor and self.LineColor[showStyle + 1] then
    self.WidgetBinding.Img_Line_ColorAndOpacity = self.LineColor[showStyle + 1]
  end
  self.WidgetBinding.Img_Line_Visibility = bShowLine and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_GFP_FloatingDescTip:ShowItem(itemInfo)
  if not (itemInfo and itemInfo.ItemType) or not itemInfo.ItemID then
    self.WidgetBinding.WidgetSwitcher_Item_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.WidgetSwitcher_Item_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.WidgetSwitcher_Item_ActiveWidgetIndex = itemInfo.ItemType
  if itemInfo.ItemType == self.ParentSubModule.SubModuleConfig.CommonDescTipItemType.Gem then
    local gemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Settlement_Item)
    if gemController and gemController.SetGemID then
      gemController:SetGemID(itemInfo.ItemID)
    end
  elseif itemInfo.ItemType == self.ParentSubModule.SubModuleConfig.CommonDescTipItemType.Bless then
    local blessController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Settlement_Bless)
    if blessController and blessController.SetBlessID then
      blessController:SetBlessID(itemInfo.ItemID)
    end
  elseif itemInfo.ItemType == self.ParentSubModule.SubModuleConfig.CommonDescTipItemType.Relic then
    local relicController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Settlement_Bless)
    if relicController and relicController.SetRelicID then
      relicController:SetRelicID(itemInfo.ItemID)
    end
  end
end

return c_UMG_GFP_FloatingDescTip
