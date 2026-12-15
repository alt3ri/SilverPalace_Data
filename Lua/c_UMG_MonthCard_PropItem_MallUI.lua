local c_UMG_MonthCard_PropItem_MallUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_MonthCard_PropItem_MallUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Num2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_Num1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.MonthCard = self:GetOtherSubModule("StoreModule")
  self.MonthCardBuyUI = self:GetSubModuleSystem("MonthCardBuyUISys")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.RewardType = nil
  self:InitRewardType()
  self:RegisterDelegateEvents()
end

function c_UMG_MonthCard_PropItem_MallUI:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_MonthCard_PropItem_MallUI:OnShow()
  self:RefreshUI()
end

function c_UMG_MonthCard_PropItem_MallUI:OnHidden()
end

function c_UMG_MonthCard_PropItem_MallUI:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_MonthCard_PropItem_MallUI:OnMonthCardDisplayInfoChanged()
  self:RefreshUI()
end

function c_UMG_MonthCard_PropItem_MallUI:InitRewardType()
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  local DynamicWidgetList = SubModuleConfig.DynamicWidgetList
  for _, WidgetInfo in pairs(DynamicWidgetList) do
    if WidgetInfo.ControllerName == self.WidgetName then
      self.RewardType = WidgetInfo.RewardType
      break
    end
  end
end

function c_UMG_MonthCard_PropItem_MallUI:SetRewardType(RewardType)
  self.RewardType = RewardType
end

function c_UMG_MonthCard_PropItem_MallUI:RegisterDelegateEvents()
  if self.MonthCardBuyUI and not self.OnMonthCardDisplayInfoChangedBindID then
    self.OnMonthCardDisplayInfoChangedBindID = self.MonthCardBuyUI:RegisterOnMonthCardDisplayInfoChanged(self, self.OnMonthCardDisplayInfoChanged)
  end
end

function c_UMG_MonthCard_PropItem_MallUI:UnRegisterDelegateEvents()
  if self.MonthCardBuyUI and self.OnMonthCardDisplayInfoChangedBindID then
    self.MonthCardBuyUI:UnRegisterOnMonthCardDisplayInfoChanged(self.OnMonthCardDisplayInfoChangedBindID)
    self.OnMonthCardDisplayInfoChangedBindID = nil
  end
end

function c_UMG_MonthCard_PropItem_MallUI:RefreshUI()
  self:RefreshTitle()
  self:RefreshRewards()
end

function c_UMG_MonthCard_PropItem_MallUI:RefreshTitle()
  local TitleTextID
  if self.RewardType == self.ParentSubModule.SubModuleConfig.EMonthlyCardRewardType.Once then
    TitleTextID = 1010700250
  elseif self.RewardType == self.ParentSubModule.SubModuleConfig.EMonthlyCardRewardType.Daily then
    TitleTextID = 1010700251
  end
  if TitleTextID then
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tips_Text", TitleTextID)
  end
end

function c_UMG_MonthCard_PropItem_MallUI:RefreshRewards()
  local Rewards
  local IconLoader = self:GetIconLoader()
  local IconWidgetNames = {
    "Image_Icon",
    "Image_Icon_1"
  }
  local EMonthlyCardRewardType = self.ParentSubModule.SubModuleConfig.EMonthlyCardRewardType
  if self.MonthCard then
    local ActiveMonthCardID = self.MonthCardBuyUI:GetActiveMonthCardID()
    local MonthCardDisplayInfo = self.MonthCard:GetMonthCardDisplayInfo(ActiveMonthCardID) or {}
    if self.RewardType == EMonthlyCardRewardType.Once then
      Rewards = MonthCardDisplayInfo.OnceRewards
    elseif self.RewardType == EMonthlyCardRewardType.Daily then
      Rewards = MonthCardDisplayInfo.DailyRewards
    end
  end
  if Rewards then
    for Index = 1, 2 do
      local RewardStr = Rewards[Index]
      local PanelName = string.format("Panel_%s", Index)
      local PanelVisVMBinding = string.format("%s_%s", PanelName, "Visibility")
      if not RewardStr then
        self:SetWidgetLuaBindingValue(PanelVisVMBinding, UE.ESlateVisibility.Collapsed)
        break
      end
      self:SetWidgetLuaBindingValue(PanelVisVMBinding, UE.ESlateVisibility.SelfHitTestInvisible)
      local RewardInfo = _SP.SPUtil.split(RewardStr, "=") or {}
      local ItemID = tonumber(RewardInfo[1]) or 0
      local IconWidgetName = IconWidgetNames[Index] or ""
      if self.ItemTableReader then
        local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID)
        if ItemInfo then
          local Icon = ItemInfo.Icon
          if Icon and IconLoader then
            IconLoader:LoadIcon(Icon, self, self.OnLoadIcon, self.WidgetBP[IconWidgetName])
          end
          if RewardInfo[2] then
            local TextName_Num = string.format("SPTextBlock_Num%s", Index)
            local VMBinding_Num = string.format("%s_%s", TextName_Num, "Text")
            self:SetWidgetLuaBindingValue(VMBinding_Num, tonumber(RewardInfo[2]))
          end
        end
      end
    end
  end
end

return c_UMG_MonthCard_PropItem_MallUI
