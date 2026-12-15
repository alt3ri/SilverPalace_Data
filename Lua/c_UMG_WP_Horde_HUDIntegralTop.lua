local cc_UMG_WP_Horde_HUDIntegralTop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function cc_UMG_WP_Horde_HUDIntegralTop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Main_TextStartAnim = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Main_BoxStartAnimVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_BoxScoreVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Main_ScoreTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingValue("Main_BoxStartAnimVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Main_BoxScoreVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("Main_TextStartAnim", 1010600002)
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.CommonUISubModule then
    self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(self.WidgetBP, "A3_TopInfo", UE.EHorizontalAlignment.HAlign_Center, UE.EVerticalAlignment.VAlign_Bottom)
  end
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.OnKilledMonsterCountChangeHandle = self.MainSystem:RegisterOnKilledMonsterCountChange(self, self.OnKillCountChange)
  self.OnPlayerTakenMonsterDamageHitCountChangeHandle = self.MainSystem:RegisterOnPlayerTakenMonsterDamageHitCountChange(self, self.OnHitedCountChange)
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnUnInitialize()
  if self.HUDHandle then
    self.CommonUISubModule:RemoveWidgetFromHUDByHandle(self.HUDHandle)
    self.HUDHandle = nil
  end
  if self.OnKilledMonsterCountChangeHandle then
    self.MainSystem:UnRegisterOnKilledMonsterCountChange(self.OnKilledMonsterCountChangeHandle)
    self.OnKilledMonsterCountChangeHandle = nil
  end
  if self.OnPlayerTakenMonsterDamageHitCountChangeHandle then
    self.MainSystem:UnRegisterOnPlayerTakenMonsterDamageHitCountChange(self.OnPlayerTakenMonsterDamageHitCountChangeHandle)
    self.OnPlayerTakenMonsterDamageHitCountChangeHandle = nil
  end
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnShow()
  self:OnShowKillCount()
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnHidden()
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnShowKillCount()
  if self.MainSystem.WantedPosterGameplayModule:IsZombieBattle() then
    self:SetWidgetLuaBindingLocalizedText("Main_ScoreTitle", 1930600002)
  elseif self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    self:SetWidgetLuaBindingLocalizedText("Main_ScoreTitle", 1000012221)
  end
  self.CurZombieBattleInfo = self.MainSystem:GetCurZombieBattleInfo()
  if not self.CurZombieBattleInfo then
    return
  end
  self:OnCountChanged(self.CurZombieBattleInfo.CurCounter)
  local KillConditon = self.CurZombieBattleInfo.TargetList
  if self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", tostring(KillConditon[3]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", tostring(KillConditon[2]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", tostring(KillConditon[1]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", tostring(KillConditon[3]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", tostring(KillConditon[2]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", tostring(KillConditon[1]))
  else
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", tostring(KillConditon[1]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", tostring(KillConditon[2]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", tostring(KillConditon[3]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", tostring(KillConditon[1]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", tostring(KillConditon[2]))
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", tostring(KillConditon[3]))
  end
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnKillCountChange(KillCount)
  if self.MainSystem.WantedPosterGameplayModule:IsZombieBattle() then
    self:OnCountChanged(KillCount)
  end
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnHitedCountChange(HitedCount)
  if self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    self:OnCountChanged(HitedCount)
  end
end

function cc_UMG_WP_Horde_HUDIntegralTop:OnCountChanged(KillCount)
  if not self.bIsShow or not self.CurZombieBattleInfo then
    return
  end
  if 0 == KillCount then
    self.WidgetBP.FlipNumber:SetCurValue(KillCount)
  else
    self.WidgetBP.FlipNumber:SetTargetValue(KillCount)
  end
  local Target_1 = self.CurZombieBattleInfo.TargetList[1]
  local Target_2 = self.CurZombieBattleInfo.TargetList[2]
  local Target_3 = self.CurZombieBattleInfo.TargetList[3]
  local StarProgressVal1, StarProgressVal2, StarProgressVal3 = 0, 0, 0
  local StarIconStateVal1, StarIconStateVal2, StarIconStateVal3 = 0, 0, 0
  if self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    local KillStar = 1
    for _, TargetData in pairs(self.CurZombieBattleInfo.TargetList) do
      if TargetData < KillCount then
        KillStar = KillStar + 1
      end
    end
    StarProgressVal1, StarProgressVal2, StarProgressVal3 = 1, 1, 1
    StarIconStateVal1, StarIconStateVal2, StarIconStateVal3 = 1, 1, 1
    if KillStar < 2 then
    elseif KillStar < 3 then
      StarIconStateVal3 = 0
      KillCount = KillCount - Target_1
      StarProgressVal3 = 1 - KillCount / (Target_2 - Target_1)
    elseif KillStar < 4 then
      StarProgressVal3 = 0
      KillCount = KillCount - Target_2
      StarProgressVal2 = 1 - KillCount / (Target_3 - Target_2)
      StarIconStateVal3 = 0
      StarIconStateVal2 = 0
    else
      StarProgressVal3 = 0
      StarProgressVal2 = 0
      KillCount = KillCount - Target_3
      StarProgressVal1 = 1 - KillCount / (15 - Target_3)
      StarIconStateVal1 = 0
      StarIconStateVal2 = 0
      StarIconStateVal3 = 0
    end
  else
    local KillStar = 0
    for _, TargetData in pairs(self.CurZombieBattleInfo.TargetList) do
      if TargetData <= KillCount then
        KillStar = KillStar + 1
      end
    end
    if KillStar < 1 then
      StarProgressVal1 = KillCount / Target_1
    elseif KillStar < 2 then
      StarProgressVal1 = 1
      KillCount = KillCount - Target_1
      StarProgressVal2 = KillCount / (Target_2 - Target_1)
      StarIconStateVal1 = 1
    elseif KillStar < 3 then
      StarProgressVal1 = 1
      StarProgressVal2 = 1
      KillCount = KillCount - Target_2
      StarProgressVal3 = KillCount / (Target_3 - Target_2)
      StarIconStateVal1 = 1
      StarIconStateVal2 = 1
    else
      StarProgressVal1 = 1
      StarProgressVal2 = 1
      StarProgressVal3 = 1
      StarIconStateVal1 = 1
      StarIconStateVal2 = 1
      StarIconStateVal3 = 1
    end
  end
  self:SetWidgetLuaBindingValue("StarProgress1_Percent", StarProgressVal1)
  self:SetWidgetLuaBindingValue("StarProgress2_Percent", StarProgressVal2)
  self:SetWidgetLuaBindingValue("StarProgress3_Percent", StarProgressVal3)
  self:SetWidgetLuaBindingValue("UMG_StarIcon1_StateSwitch_ActiveWidgetIndex", StarIconStateVal1)
  self:SetWidgetLuaBindingValue("UMG_StarIcon2_StateSwitch_ActiveWidgetIndex", StarIconStateVal2)
  self:SetWidgetLuaBindingValue("UMG_StarIcon3_StateSwitch_ActiveWidgetIndex", StarIconStateVal3)
end

return cc_UMG_WP_Horde_HUDIntegralTop
