local c_UMG_BigMonthCard_LevelUp = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_LevelUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_BigBoy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BigGirl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SmallGirl_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SmallBoy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_LevelUp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelUpNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self:InitTransText()
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_LevelUp:OnUnInitialize()
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_LevelUp:OnShow()
  self:UpdateContent()
end

function c_UMG_BigMonthCard_LevelUp:OnHidden()
end

function c_UMG_BigMonthCard_LevelUp:OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_LevelUp:OnBigMonthCardLevelChange(OldLevel, NewLevel)
  if OldLevel ~= NewLevel then
    self:SetWidgetLuaBindingValue("Text_LevelUpNum_Text", string.format("%s>%s", OldLevel, NewLevel))
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function c_UMG_BigMonthCard_LevelUp:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Text_LevelUp_Text", 1010700294)
end

function c_UMG_BigMonthCard_LevelUp:UpdateContent()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if not PlayerInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_LevelUp:UpdateContent PlayerInfo is nil")
    return
  end
  local bIsMale = PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  local bIsFemale = PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE
  self:SetWidgetLuaBindingValue("Img_BigBoy_Visibility", bIsMale and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_SmallBoy_Visibility", bIsMale and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_BigGirl_Visibility", bIsFemale and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_SmallGirl_Visibility", bIsFemale and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMonthCard_LevelUp:RegisterDelegateEvents()
  if not self.CommonInEndDelegateID then
    self.CommonInEndDelegateID = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInAnimationEnd)
  end
  if self.BigMonthCardModule and not self.OnBigMonthCardLevelChangeBindID then
    self.OnBigMonthCardLevelChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelChangeDelegate(self, self.OnBigMonthCardLevelChange)
  end
end

function c_UMG_BigMonthCard_LevelUp:UnRegisterDelegateEvents()
  if self.OnBigMonthCardLevelChangeBindID and self.BigMonthCardModule then
    self.BigMonthCardModule:UnRegisterBigMonthCardLevelChangeDelegate(self.OnBigMonthCardLevelChangeBindID)
    self.OnBigMonthCardLevelChangeBindID = nil
  end
  if self.CommonInEndDelegateID then
    self:UnRegisterCommonInAnimationEndDelegate(self.CommonInEndDelegateID)
    self.CommonInEndDelegateID = nil
  end
end

return c_UMG_BigMonthCard_LevelUp
