local c_UMG_DetectiveGuide_WantedPoster_New_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local WeeklyPointIcon = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Hotel/T_Hotel_Img_PointsLevel.T_Hotel_Img_PointsLevel"
local WantedPosterID = 1001

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTextBlock_ProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Grade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_MaxPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_CurPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WeeklyPoints_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.DetectiveGuideWPSystem = self.ParentSubModule:GetSubModuleSystem("DetectiveGuideWantedPoster")
  self.RedDotWidgetRegisterID = nil
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1910000052)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_ProgressTitle_Text", 1910000150)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_WBPText", 1910000142)
  self:SetWidgetLuaBindingLocalizedText("WeeklyPoints_Title_Text", 1910000240)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Key_Console_WBPText", 1000001001)
  if self.DetectiveGuideWPSystem and self.DetectiveGuideWPSystem:IsWeeklyPointsUnlock() then
    self.WidgetBinding.Entrance_Reward_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local CurPoints, MaxPoints = self.DetectiveGuideWPSystem:GetWeeklyPointsInfo()
    self:SetWidgetLuaBindingValue("WeeklyPoints_CurPoints_Text", CurPoints or 0)
    self:SetWidgetLuaBindingValue("WeeklyPoints_MaxPoints_Text", "/" .. (MaxPoints or 0))
    self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
    if self.IconLoader then
      self.IconLoader:LoadIcon(WeeklyPointIcon, self, self.OnLoadIcon, self.WidgetBP.Entrance_Reward.Image_Icon)
    end
  else
    self.WidgetBinding.Entrance_Reward_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnUnInitialize()
  self:UnregisterWantedPosterEntryRedDot()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnShow()
  local BattlePass = self:GetOtherSubModule("BattlePass")
  if not BattlePass then
    return
  end
  local UserLevel = BattlePass:GetBattlePassLevel(WantedPosterID)
  local CurrentExp = BattlePass:GetBattlePassLevelExp(WantedPosterID)
  local RequiredExp = BattlePass:GetBattlePassLevelTotalExp(WantedPosterID)
  local MaxLevel = BattlePass:GetBattlePassMaxLevel(WantedPosterID)
  local BarRatio = self.SafeDiv(CurrentExp, RequiredExp)
  if UserLevel == MaxLevel then
    BarRatio = 1
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Progress_Text", 1910000163)
  else
    self:SetWidgetLuaBindingValue("SPTextBlock_Progress_Text", tostring(CurrentExp .. "/" .. RequiredExp))
  end
  self:SetWidgetLuaBindingValue("PBar_Percent", BarRatio)
  self:SetWidgetLuaBindingValue("SPTextBlock_Grade_Text", UserLevel)
  self:SetWidgetLuaBindingLocalizedText("Text_Lv_Text", 1910000308)
  self.RedDotUIModule = _SP.ModuleManager:GetSubModule("RedDotUI")
  if self.RedDotUIModule then
    self.RedDotWidgetRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.DetectiveGuide_WantedPoster_Entry, self.WidgetBP.Btn_Confirm.UMG_Common_RedDot)
  end
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnHidden()
  self:UnregisterWantedPosterEntryRedDot()
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:UnregisterWantedPosterEntryRedDot()
  if self.RedDotWidgetRegisterID then
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterID)
    end
    self.RedDotWidgetRegisterID = nil
  end
end

function c_UMG_DetectiveGuide_WantedPoster_New_New:OnClick_BtnJump()
  local tranSystemModule = self:GetOtherSubModule("TransmitSystem")
  if tranSystemModule then
    tranSystemModule:TransmitByID(self.ParentSubModule.SubModuleConfig.WantedPosterNPCID)
  end
end

function c_UMG_DetectiveGuide_WantedPoster_New_New.SafeDiv(a, b)
  if not b or 0 == b then
    return 0
  end
  return a / b
end

return c_UMG_DetectiveGuide_WantedPoster_New_New
