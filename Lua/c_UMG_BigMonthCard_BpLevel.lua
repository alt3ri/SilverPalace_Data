local c_UMG_BigMonthCard_BpLevel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_BpLevel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_LevelNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AllExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_WeekExp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelNum_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyLevel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_BuyLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_BuyLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BuyLevelMax_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_BpLevel:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_BpLevel:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Key_Console_WBPText", 1000001010)
  self:RefreshLevelState()
  self:UpdateBuyLevelBtnState()
end

function c_UMG_BigMonthCard_BpLevel:OnHidden()
end

function c_UMG_BigMonthCard_BpLevel:OnBigMonthCardLevelChange(OldLevel, NewLevel)
  if OldLevel ~= NewLevel then
    self:SetWidgetLuaBindingValue("Text_LevelNum_New_Text", NewLevel)
    local Args = {
      WidgetBP = self.WidgetBP,
      AnimationName = "Up",
      bIsReusable = false,
      LuaObject = self,
      Callback = self.OnUpAnimPlayEnd,
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(Args)
    self:UpdateBuyLevelBtnState(NewLevel)
  end
end

function c_UMG_BigMonthCard_BpLevel:OnUpAnimPlayEnd()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo() or {}
  local Level = BigMonthCardInfo.level or 0
  self:SetWidgetLuaBindingValue("Text_LevelNum_Text", Level)
end

function c_UMG_BigMonthCard_BpLevel:OnBigMonthCardInfoChange()
  self:RefreshLevelState()
  self:UpdateBuyLevelBtnState()
end

function c_UMG_BigMonthCard_BpLevel:OnBigMonthCardExpChange()
  self:RefreshLevelState()
end

function c_UMG_BigMonthCard_BpLevel:RegisterDelegateEvents()
  if self.BigMonthCardModule then
    if not self.OnBigMonthCardLevelChangeBindID then
      self.OnBigMonthCardLevelChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelChangeDelegate(self, self.OnBigMonthCardLevelChange)
    end
    if not self.OnBigMonthCardInfoChangeBindID then
      self.OnBigMonthCardInfoChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardInfoChangeDelegate(self, self.OnBigMonthCardInfoChange)
    end
    if not self.OnBigMonthCardExpChangeBindID then
      self.OnBigMonthCardExpChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardExpChangeDelegate(self, self.OnBigMonthCardExpChange)
    end
  end
end

function c_UMG_BigMonthCard_BpLevel:UnRegisterDelegateEvents()
  if self.BigMonthCardModule then
    if self.OnBigMonthCardLevelChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardLevelChangeDelegate(self.OnBigMonthCardLevelChangeBindID)
      self.OnBigMonthCardLevelChangeBindID = nil
    end
    if self.OnBigMonthCardInfoChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardInfoChangeDelegate(self.OnBigMonthCardInfoChangeBindID)
      self.OnBigMonthCardInfoChangeBindID = nil
    end
    if self.OnBigMonthCardExpChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardExpChangeDelegate(self.OnBigMonthCardExpChangeBindID)
      self.OnBigMonthCardExpChangeBindID = nil
    end
  end
end

function c_UMG_BigMonthCard_BpLevel:RefreshLevelState()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo() or {}
  local BigMonthCardLevelData = self.UISystem:GetBigMonthCardLevelData() or {}
  local Level = BigMonthCardInfo.level or 0
  local CurrExp = BigMonthCardInfo.exp or 0
  local CurrWeekExp = BigMonthCardInfo.total_weekly_exp or 0
  local LevelData = BigMonthCardLevelData[Level] or {}
  local NextLevelData = BigMonthCardLevelData[Level + 1] or {}
  local NextLevelExp = NextLevelData.NeedExp or 0
  local MaxBigMonthCardLevel = self.UISystem:GetMaxBigMonthCardLevel()
  local bIsAtMaxBigMonthCardLevel = MaxBigMonthCardLevel > 0 and Level == MaxBigMonthCardLevel
  local CurrExpText = string.format("%s/%s", CurrExp, NextLevelExp)
  if bIsAtMaxBigMonthCardLevel then
    CurrExpText = string.format("%s/%s", LevelData.NeedExp, LevelData.NeedExp)
  end
  local WeekExpLimit = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, "WeeklyEventExpLimit")
  WeekExpLimit = WeekExpLimit and tonumber(WeekExpLimit)
  local WeekExpLimitText = string.format("%s:%s/%s", _SP.MultiLanguageManager:GetLanguageTransData(1010700162), CurrWeekExp, WeekExpLimit)
  if bIsAtMaxBigMonthCardLevel then
    WeekExpLimitText = string.format("%s:%s/%s", _SP.MultiLanguageManager:GetLanguageTransData(1010700162), 0, WeekExpLimit)
  end
  self:SetWidgetLuaBindingValue("Text_LevelNum_Text", Level)
  self:SetWidgetLuaBindingValue("Text_LevelNum_New_Text", Level)
  self:SetWidgetLuaBindingValue("Text_AllExp_Text", CurrExpText)
  self:SetWidgetLuaBindingValue("Text_WeekExp_Text", WeekExpLimitText)
  self.WidgetBP.PB_EXP:SetSPPercent(0 ~= NextLevelExp and CurrExp / NextLevelExp or 1)
end

function c_UMG_BigMonthCard_BpLevel:UpdateBuyLevelBtnState(NewLevel)
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo() or {}
  local Level = NewLevel and NewLevel or BigMonthCardInfo.level
  local MaxBigMonthCardLevel = self.UISystem:GetMaxBigMonthCardLevel()
  if Level == MaxBigMonthCardLevel then
    self:SetWidgetLuaBindingValue("Img_BuyLevel_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_BuyLevelMax_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Text_BuyLevel_Text", 1910000163)
    self:SetWidgetLuaBindingValue("Btn_BuyLevel_bIsEnabled", false)
  else
    self:SetWidgetLuaBindingValue("Img_BuyLevel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_BuyLevelMax_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Text_BuyLevel_Text", 1010700163)
    self:SetWidgetLuaBindingValue("Btn_BuyLevel_bIsEnabled", true)
  end
end

function c_UMG_BigMonthCard_BpLevel:BindEvent_Btn_BuyLevel_OnClicked()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if BigMonthCardInfo then
    local Level = BigMonthCardInfo.level
    if Level then
      local MaxLevel = self.UISystem:GetMaxBigMonthCardLevel()
      if Level == MaxLevel then
        if self.PopupModule then
          self.PopupModule:ShowToastWidgetByID(1910000163)
        end
        _SP.Logger.Log("c_UMG_BigMonthCard_BpLevel:BindEvent_Btn_BuyLevel_OnClicked \229\164\167\230\156\136\229\141\161\231\173\137\231\186\167\229\183\178\230\187\161")
        return
      end
      local upLevelParentController = self:GetParentController()
      local mainUI = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard_Main")
      local missionUI = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard_Mission")
      local buyLevelOriginal
      if upLevelParentController then
        if upLevelParentController == mainUI then
          buyLevelOriginal = 1
        elseif upLevelParentController == missionUI then
          buyLevelOriginal = 2
        end
      end
      self.ViewModel:OpenWidget("UMG_BigMonthCard_Popup_BuyLevel")
      local buyLevelUI = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard_Popup_BuyLevel")
      if buyLevelUI then
        buyLevelUI:SetOpenOriginal(buyLevelOriginal)
      end
    end
  end
end

return c_UMG_BigMonthCard_BpLevel
