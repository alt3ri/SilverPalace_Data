local c_UMG_WPUI_ProgressTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_ProgressTips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Ending_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Schedule_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Kill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Timer_Show = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Show:Bind(self, self.OnEndShow)
  self.TimeOfShow = self.WidgetBP.TimeOfShow or 1
  self.MainSystem = self:GetSubModuleSystem("Main")
end

function c_UMG_WPUI_ProgressTips:OnUnInitialize()
end

function c_UMG_WPUI_ProgressTips:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_WPUI_ProgressTips:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WPUI_ProgressTips:OnCoreTick(DeltaTime)
  self.Timer_Show:TickEvent(DeltaTime)
end

function c_UMG_WPUI_ProgressTips:OnBattleStart()
  self.bOnBattleEnd = false
  self:SetWidgetLuaBindingLocalizedText("Text_Ending_Text", 1910000001)
  self.WidgetBinding.Overlay_Schedule_Visibility = UE.ESlateVisibility.Collapsed
  self.Timer_Show:Reset()
  self.Timer_Show:Start(false, self.TimeOfShow)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_WPUI_ProgressTips:OnBattleEnd()
  self.bOnBattleEnd = true
  self:SetWidgetLuaBindingLocalizedText("Text_Ending_Text", 1910000002)
  self.Timer_Show:Reset()
  self.Timer_Show:Start(false, self.TimeOfShow)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.CurZombieBattleInfo = self.MainSystem:GetCurZombieBattleInfo()
  if not self.CurZombieBattleInfo then
    self.WidgetBinding.Overlay_Schedule_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.Overlay_Schedule_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local Target_1 = self.CurZombieBattleInfo.TargetList[1] or 0
  local Target_2 = self.CurZombieBattleInfo.TargetList[2] or 0
  local Target_3 = self.CurZombieBattleInfo.TargetList[3] or 0
  local KillCount = self.CurZombieBattleInfo.CurCounter or 0
  if self.MainSystem.WantedPosterGameplayModule:IsZombieBattle() then
    self:SetWidgetLuaBindingLocalizedText("Text_Kill_Text", 1910000302, nil, KillCount)
  elseif self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    self:SetWidgetLuaBindingLocalizedText("Text_Kill_Text", 1000012232, nil, KillCount)
  end
  if self.MainSystem.WantedPosterGameplayModule:IsUninjuredBattle() then
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", Target_3)
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", Target_2)
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", Target_1)
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", Target_3)
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", Target_2)
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", Target_1)
  else
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_FinishNum_Text", Target_1)
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_FinishNum_Text", Target_2)
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_FinishNum_Text", Target_3)
    self:SetWidgetLuaBindingValue("UMG_StarIcon1_Text_UndoneNum_Text", Target_1)
    self:SetWidgetLuaBindingValue("UMG_StarIcon2_Text_UndoneNum_Text", Target_2)
    self:SetWidgetLuaBindingValue("UMG_StarIcon3_Text_UndoneNum_Text", Target_3)
  end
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
      if Target_1 > 0 then
        StarProgressVal1 = KillCount / Target_1
      end
    elseif KillStar < 2 then
      StarProgressVal1 = 1
      StarIconStateVal1 = 1
      local remainKill = KillCount - Target_1
      local needKill = Target_2 - Target_1
      if needKill > 0 then
        StarProgressVal2 = remainKill / needKill
      end
    elseif KillStar < 3 then
      StarProgressVal1 = 1
      StarProgressVal2 = 1
      StarIconStateVal1 = 1
      StarIconStateVal2 = 1
      local remainKill = KillCount - Target_2
      local needKill = Target_3 - Target_2
      if needKill > 0 then
        StarProgressVal3 = remainKill / needKill
      end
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

function c_UMG_WPUI_ProgressTips:OnEndShow()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_WPUI_ProgressTips:Common_Out_OnAnimationEnd()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.bOnBattleEnd then
    self.MainSystem.MulticastDelegate_OnBattleEndPopupEnd:Broadcast()
  end
end

return c_UMG_WPUI_ProgressTips
