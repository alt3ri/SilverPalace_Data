local c_UMG_GuideTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GuideTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GuideContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonLeftVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ButtonRightVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ButtonConfirmVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.ButtonLeftVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.ButtonRightVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.ButtonConfirmVis = UE.ESlateVisibility.Collapsed
  self.bind = {}
  self.index = 1
  self.GuideSystem = self.ParentSubModule.SubSystems.GuideData
end

function c_UMG_GuideTips:OnUnInitialize()
end

function c_UMG_GuideTips:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:SetWidgetLuaBindingValue("ButtonConfirm", _SP.MultiLanguageManager:GetLanguageTransData(11634))
end

function c_UMG_GuideTips:SetData(Data)
  if Data.content then
    self.Data = Data.content
  else
    _SP.Logger.LogError("GuideData is empty!")
    return
  end
  local Len = #self.Data
  self.WidgetBP.FallView_ButtonList:SetShowItemCount(Len)
  self:SetChoose()
  self:SetButtonVisibility()
  local buttonList = self.WidgetBP.FallView_ButtonList:GetAllContainerItem():ToTable()
  for i = 1, Len do
    local buttonItem = buttonList[i]
    if buttonItem then
      self.bind[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(buttonItem.Button.OnClicked, self, function()
        self:OnClickedButtonItem(i + self.WidgetBP.FallView_ButtonList.CurrentTopIndex)
      end)
    end
  end
end

function c_UMG_GuideTips:OnHidden()
  self.index = 1
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
end

function c_UMG_GuideTips:OnClickedButtonItem(index)
  self.index = index
  self:SetChoose()
  self:SetButtonVisibility()
end

function c_UMG_GuideTips:SetButtonVisibility()
  local len = #self.Data
  if len > 1 then
    if self.index > 1 and len > self.index then
      self:SetButtonVisible(UE.ESlateVisibility.Visible, UE.ESlateVisibility.Visible, UE.ESlateVisibility.Collapsed)
    elseif 1 == self.index then
      self:SetButtonVisible(UE.ESlateVisibility.Collapsed, UE.ESlateVisibility.Visible, UE.ESlateVisibility.Collapsed)
    elseif self.index == len then
      self:SetButtonVisible(UE.ESlateVisibility.Visible, UE.ESlateVisibility.Collapsed, UE.ESlateVisibility.Visible)
    end
  else
    self:SetButtonVisible(UE.ESlateVisibility.Collapsed, UE.ESlateVisibility.Collapsed, UE.ESlateVisibility.Visible)
  end
end

function c_UMG_GuideTips:SetButtonVisible(leftVisbility, rightVisbility, confirmVisbility)
  self:SetWidgetLuaBindingValue("ButtonLeftVis", leftVisbility)
  self:SetWidgetLuaBindingValue("ButtonRightVis", rightVisbility)
  self:SetWidgetLuaBindingValue("ButtonConfirmVis", confirmVisbility)
end

function c_UMG_GuideTips:SetChoose()
  local buttonList = self.WidgetBP.FallView_ButtonList:GetAllContainerItem():ToTable()
  local len = #self.Data
  for i = 1, len do
    local buttonItem = buttonList[i]
    if i ~= self.index then
      buttonItem.WidgetSwitcher:SetActiveWidgetIndex(0)
    else
      buttonItem.WidgetSwitcher:SetActiveWidgetIndex(1)
    end
  end
  if self.Data[self.index].GuideIcon then
    local icon = self.GuideSystem:OnGetGuideIcon(self.Data[self.index].GuideIcon)
    if icon then
      self.WidgetBP.Novice_window:SetBrushFromTexture(icon)
    end
  else
    _SP.Logger.LogError("GuideIcon is empty!")
  end
  if self.Data[self.index].GuideContent then
    self:SetWidgetLuaBindingValue("GuideContent", self.Data[self.index].GuideContent)
  else
    _SP.Logger.LogError("GuideContent is empty!")
  end
  if self.Data[self.index].GuideTitle then
    self:SetWidgetLuaBindingValue("GuideTitle", self.Data[self.index].GuideTitle)
  else
    _SP.Logger.LogError("GuideTitle is empty!")
  end
end

function c_UMG_GuideTips:Button_Left_OnButtonClicked()
  self.index = self.index - 1
  self:SetChoose()
  self:SetButtonVisibility()
end

function c_UMG_GuideTips:Button_Right_OnButtonClicked()
  self.index = self.index + 1
  self:SetChoose()
  self:SetButtonVisibility()
end

function c_UMG_GuideTips:Button_Confirm_OnButtonClicked()
  self.GuideSystem:OnSystemExit()
end

return c_UMG_GuideTips
