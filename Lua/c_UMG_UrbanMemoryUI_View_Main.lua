local c_UMG_UrbanMemoryUI_View_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UrbanMemoryUI_View_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Quality_Line_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Quality_Line_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    WidgetSwitcher_Type_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Image_Infomation_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    WidgetSwitcher_Prop_Text_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Bg_Image_bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_SPRichTextBlock_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_SPRichTextBlock_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_Text_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPTextBlock_Author_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPTextBlock_Author_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPTextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPTextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPTextBlock_Author_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPTextBlock_Author_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StoneTablet_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StoneTablet_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MI_UIFX_Glow_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UrbanMemoryBookUIModule = self:GetOtherSubModule("UrbanMemoryBookUI")
  if not self.UrbanMemoryBookUIModule then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:OnInitialize UrbanMemoryUI is nil")
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Bg_Image_bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IsNeedScrollBar = false
  self.BindScrollBarChangedList = {}
  self.BindScrollBarChangedList[#self.BindScrollBarChangedList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Infomation_Text.SPScrollBox.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged, self.UrbanMemoryBookUIModule.SubModuleConfig.BookWidgetType.Painting)
  self.BindScrollBarChangedList[#self.BindScrollBarChangedList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Letter_Text.SPScrollBox.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged, self.UrbanMemoryBookUIModule.SubModuleConfig.BookWidgetType.Letter)
  self.BindScrollBarChangedList[#self.BindScrollBarChangedList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.StoneTablet_Text.SPScrollBox.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged, self.UrbanMemoryBookUIModule.SubModuleConfig.BookWidgetType.Stone)
  self.BindScrollBarChangedList[#self.BindScrollBarChangedList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Book_Text.SPScrollBox_61.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged, self.UrbanMemoryBookUIModule.SubModuleConfig.BookWidgetType.Book)
end

function c_UMG_UrbanMemoryUI_View_Main:OnUnInitialize()
  self.UrbanMemoryViewSystem = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindScrollBarChangedList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindScrollBarChangedList = nil
  self.BookConfig = nil
  self.BookTextPosToWidget = nil
  self.IsNeedScrollBar = nil
end

function c_UMG_UrbanMemoryUI_View_Main:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
end

function c_UMG_UrbanMemoryUI_View_Main:Common_In_OnAnimationEnd()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.IsNeedScrollBar and 1 or 0, true)
end

function c_UMG_UrbanMemoryUI_View_Main:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
end

function c_UMG_UrbanMemoryUI_View_Main:InitView(bActiveBySystemFunctionController)
  _SP.Logger.Log("c_UMG_UrbanMemoryUI_View_Main:InitView")
  self.UrbanMemoryViewSystem = self.UrbanMemoryBookUIModule:GetSubModuleSystem("UrbanMemoryViewSystem")
  if not self.UrbanMemoryViewSystem then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:OnInitialize UrbanMemoryViewSystem is nil")
    return
  end
  self.BookConfig = self.UrbanMemoryViewSystem:GetCurBookUIConfig()
  if not self.BookConfig then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:InitView BookConfig is nil")
    return
  end
  self.BookTextPosToWidget = self.UrbanMemoryBookUIModule.SubModuleConfig.BookTextPosToWidget[self.BookConfig.BookUIType]
  if not self.BookTextPosToWidget then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:InitView BookTextPosToWidget is nil")
    return
  end
  self:UpdateMainContext()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_UrbanMemoryUI_View_Main:OnImageLoadedFinish(TargetTexture, ImageLoadType)
  if TargetTexture then
    if ImageLoadType == self.UrbanMemoryBookUIModule.SubModuleConfig.ImageLoadType.IconImage then
      self:SetWidgetLuaBindingValue("Image_Infomation_Icon_SetBrushFromTexture", TargetTexture)
    end
  else
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:OnImageLoadedFinish TargetTexture is nil")
  end
end

function c_UMG_UrbanMemoryUI_View_Main:UpdateMainContext()
  if self.BookConfig.BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Painting then
    self:UpdatePaintingContext()
  else
    self:UpdatePropContext()
  end
  local Quality = self.BookConfig.Quality or 1
  local Color = self.WidgetBP.QualityColor[Quality]
  self:SetWidgetLuaBindingValue("Image_Quality_Line_1_ColorAndOpacity", Color)
  self:SetWidgetLuaBindingValue("Image_Quality_Line_2_ColorAndOpacity", Color)
  local MIColor = self.WidgetBP.MI_UIFX_Glow_Color[Quality]
  if MIColor then
    self:SetWidgetLuaBindingValue("MI_UIFX_Glow_1_ColorAndOpacity", MIColor)
  end
end

function c_UMG_UrbanMemoryUI_View_Main:UpdatePaintingContext()
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Type_ActiveWidgetIndex", 0)
  for BookTextType, ComponentInfo in pairs(self.BookTextPosToWidget) do
    local BookTextID = self.BookConfig.BookTextGroup[BookTextType]
    if BookTextID then
      local Text = self:ReplacePlayerName(BookTextID)
      self:SetWidgetLuaBindingValue(ComponentInfo[1], Text)
      self:SetWidgetLuaBindingValue(ComponentInfo[2], UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue(ComponentInfo[2], UE.ESlateVisibility.Collapsed)
    end
  end
  if self.BookConfig.BookImageGroup[1] then
    local ImgPath = self.BookConfig.BookImageGroup[1].BookImagePath
    self.IconLoader:LoadIcon(ImgPath, self, self.OnImageLoadedFinish, self.UrbanMemoryBookUIModule.SubModuleConfig.ImageLoadType.IconImage)
  end
  local IsHidden = self:IsHiddenImageLine(self.BookConfig.BookUIType)
  local VisibilityValue = IsHidden and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.Infomation_Text.Image_Line:SetVisibility(VisibilityValue)
end

function c_UMG_UrbanMemoryUI_View_Main:UpdatePropContext()
  local BookUIType = self.BookConfig.BookUIType
  self:SetWidgetLuaBindingValue("WidgetSwitcher_Type_ActiveWidgetIndex", 1)
  for BookTextType, ComponentInfo in pairs(self.BookTextPosToWidget) do
    local BookTextID = self.BookConfig.BookTextGroup[BookTextType]
    if BookTextID then
      local Text = self:ReplacePlayerName(BookTextID)
      self:SetWidgetLuaBindingValue(ComponentInfo[1], Text)
      self:SetWidgetLuaBindingValue(ComponentInfo[2], UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue(ComponentInfo[2], UE.ESlateVisibility.Collapsed)
    end
  end
  local IsHidden = self:IsHiddenImageLine(BookUIType)
  local VisibilityValue = IsHidden and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  if BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Book or BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Paper then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Prop_Text_ActiveWidgetIndex", 0)
    self.WidgetBP.Book_Text.Image_Line:SetVisibility(VisibilityValue)
  elseif BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Letter then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Prop_Text_ActiveWidgetIndex", 1)
    self.WidgetBP.Letter_Text.Image_Line:SetVisibility(VisibilityValue)
  elseif BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Stone then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_Prop_Text_ActiveWidgetIndex", 2)
  end
end

function c_UMG_UrbanMemoryUI_View_Main:IsHiddenImageLine(BookUIType)
  local BookTextGroup = self.BookConfig.BookTextGroup
  if BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Painting then
    return BookTextGroup[_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] == nil
  elseif BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Book or BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Paper then
    return BookTextGroup[_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] == nil and nil == BookTextGroup[_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Title]
  elseif BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Letter then
    return BookTextGroup[_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] == nil
  elseif BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Stone then
    return false
  else
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main:IsHiddenImageLine BookUIType is invalid")
    return false
  end
end

function c_UMG_UrbanMemoryUI_View_Main:OnScrollBarVisibilityChanged(DelegateID, WidgetType)
  local BookUIType = self.BookConfig and self.BookConfig.BookUIType or -1
  local BookWidgetType = self.UrbanMemoryBookUIModule.SubModuleConfig.BookUITypeToWidgetTypeMap[BookUIType]
  if not BookWidgetType or BookWidgetType ~= WidgetType then
    return
  end
  local ScrollWidgetInfo = self.UrbanMemoryBookUIModule.SubModuleConfig.BookWidgetTypeParam[BookWidgetType]
  local ScrollWidget = self.WidgetBP[ScrollWidgetInfo.WidgetNameInView][ScrollWidgetInfo.ScrollName]
  if ScrollWidget then
    ScrollWidget:ScrollToStart()
    local TempVal = ScrollWidget:GetViewFraction()
    self.IsNeedScrollBar = 1 ~= TempVal
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1 == TempVal and 0 or 1, true)
  end
end

function c_UMG_UrbanMemoryUI_View_Main:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.UrbanMemoryViewSystem then
    local systemFunctionControllerHandleIsValid = self.UrbanMemoryViewSystem:HandleProxyIsValid()
    if systemFunctionControllerHandleIsValid then
      self.UrbanMemoryViewSystem:TryExitSystem()
    elseif self.UrbanMemoryViewSystem and self.UrbanMemoryViewSystem.UrbanMemoryModule and self.UrbanMemoryViewSystem.UrbanMemoryModule.BookCollectionSystem then
      self.UrbanMemoryViewSystem:ExitUI()
      self.UrbanMemoryViewSystem.UrbanMemoryModule.BookCollectionSystem:TryExitGameSystem()
    end
  end
end

function c_UMG_UrbanMemoryUI_View_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  if self.UrbanMemoryViewSystem then
    local systemFunctionControllerHandleIsValid = self.UrbanMemoryViewSystem:HandleProxyIsValid()
    if systemFunctionControllerHandleIsValid then
      self.UrbanMemoryViewSystem:TryExitSystem()
    elseif self.UrbanMemoryViewSystem and self.UrbanMemoryViewSystem.UrbanMemoryModule and self.UrbanMemoryViewSystem.UrbanMemoryModule.BookCollectionSystem then
      self.UrbanMemoryViewSystem:ExitUI()
      self.UrbanMemoryViewSystem.UrbanMemoryModule.BookCollectionSystem:TryExitGameSystem()
    end
  end
end

function c_UMG_UrbanMemoryUI_View_Main:ReplacePlayerName(BookTextID)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(BookTextID)
  if not Text or "" == Text then
    return ""
  end
  local PlayerName = self.UrbanMemoryViewSystem:GetPlayerName()
  PlayerName = PlayerName:gsub("%%", "%%%%")
  Text = string.gsub(Text, "{PlayerName}", PlayerName)
  Text = Text:gsub("<player>", PlayerName)
  return Text
end

return c_UMG_UrbanMemoryUI_View_Main
