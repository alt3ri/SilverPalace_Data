local c_UMG_Rex_StatusBar_New = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")

function c_UMG_Rex_StatusBar_New:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Consumption_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Consumption_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_MoreHalf_Lift_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_MoreHalf_Lift_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Consumption_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Consumption_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Half_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_MoreHalf_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_MoreHalf_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Lighting_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HighLight_Left_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_AddLight_Left_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_AddLight_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_AddLight_Right_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_AddLight_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Half_Right_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_HighLight_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CurBarPercent = 0
  self.LastBarPercent = 0
  self.bIsSkillPointFullReady = false
  self.SkillPointCount = 0
  self.SkillPointWidgetList = {}
  self.SkillPointStateList = {}
  self.bHalfAnimPlayed = false
  self.bFullAnimPlayed = false
  for i = 1, 10 do
    local PointWidget = self.WidgetBP["UMG_StarsItem0" .. i]
    if PointWidget then
      self.SkillPointWidgetList[i] = PointWidget
      self.SkillPointStateList[i] = nil
      self.SkillPointCount = i
    else
      break
    end
  end
  self.bNeedPlayEnergyBarAdd = false
  self.BarAddAnimNeedTime = 1
  self.AddAnimTargetBarPercent = 0
  self.AddAnimSpeed = self.WidgetBP.GrowthBarAddSpeed or 0.3
  self.bNeedPlayEnergyBarReduce = false
  self.BarReduceAnimDeltaTime = 0
  self.BarReduceAnimNeedTime = self.WidgetBP.ConsumptionBarTime or 1
  self.ReduceAnimTargetBarPercent = 0
  self.LeftHighLightBarMat = self.WidgetBP:GetBarStyleFillImageMaterial(true)
  self.RightHighLightBarMat = self.WidgetBP:GetBarStyleFillImageMaterial(false)
end

function c_UMG_Rex_StatusBar_New:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Rex_StatusBar_New:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:ResetData()
  self.bIsInitProgressBar = false
  self:SetWidgetLuaBindingValue("CanvasPanel_Ultimate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetKeyTipsShow(true)
  self:BindInputEvent()
end

function c_UMG_Rex_StatusBar_New:PlayResetAnim(percent)
  percent = percent or 0
  if percent > 0 then
    local TotalTime = self.WidgetBP.Anim_Energy_RecoveryAll:GetEndTime()
    self:PlayAnimation("Anim_Energy_RecoveryAll", TotalTime - 0.02)
  else
    self:PlayAnimation("Anim_Energy_Revert")
  end
end

function c_UMG_Rex_StatusBar_New:ResetData()
  self.bNeedPlayBarAnim = false
  self.CurPointCount = nil
  self.AnimTargetBarPercent = 0
  self.AnimStartBarPecent = 0
  self.LastPointCount = 0
  self.CurBarPercent = 0
  self.LastBarPercent = 0
  for i = 1, self.SkillPointCount do
    self.SkillPointStateList[i] = nil
  end
end

function c_UMG_Rex_StatusBar_New:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:ResetData()
  self:UnbindInputEvent()
end

function c_UMG_Rex_StatusBar_New:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    self:UpdateEnergyBarState(UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2])
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    self:UpdatePointState(UpdateUIInfoParamTab[3], UpdateUIInfoParamTab[4], UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2])
  end
  self:UpdateEnergyAnimBar(TickDeltaTime)
end

function c_UMG_Rex_StatusBar_New:UpdatePointState(curPointCount, totalPointCount, curEnergyPercent)
  local alivePetalCount = math.ceil(curPointCount / totalPointCount * self.SkillPointCount)
  alivePetalCount = math.min(alivePetalCount, self.SkillPointCount)
  for i = 1, self.SkillPointCount do
    local targetState
    if i <= alivePetalCount then
      targetState = self.ParentSubModule.SubModuleConfig.PointState.Full
    elseif i == alivePetalCount + 1 and curEnergyPercent >= 0.5 then
      targetState = self.ParentSubModule.SubModuleConfig.PointState.Ready
    else
      targetState = self.ParentSubModule.SubModuleConfig.PointState.Empty
    end
    local lastState = self.SkillPointStateList[i]
    if not lastState or lastState ~= targetState then
      self:_UpdatePointState(i, targetState)
      self.SkillPointStateList[i] = targetState
    end
  end
  local bIsPointFall = alivePetalCount >= self.SkillPointCount
  if self.bIsSkillPointFullReady ~= bIsPointFall then
    if bIsPointFall then
      self:StopAnimation("Anim_LockClose")
      self:PlayAnimation("Anim_NunchucksBar")
    else
      self:StopAnimation("Anim_NunchucksBar")
      self:PlayAnimation("Anim_LockClose")
    end
  end
  self.bIsSkillPointFullReady = bIsPointFall
  self.LastPointCount = self.CurPointCount or 0
  self.CurPointCount = alivePetalCount
end

function c_UMG_Rex_StatusBar_New:_UpdatePointState(index, targetState)
  local StarsWidget = self.SkillPointWidgetList[index]
  if not StarsWidget then
    return
  end
  if targetState == self.ParentSubModule.SubModuleConfig.PointState.Full then
    StarsWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    StarsWidget.Panel_Ready:SetVisibility(UE.ESlateVisibility.Collapsed)
    StarsWidget:PlayAnimation(StarsWidget.Anim_Finish)
  elseif targetState == self.ParentSubModule.SubModuleConfig.PointState.Ready then
    StarsWidget.Panel_Ready:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    StarsWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    StarsWidget:PlayAnimation(StarsWidget.Anim_Ready)
  else
    StarsWidget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    StarsWidget.Panel_Ready:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Rex_StatusBar_New:UpdateEnergyBarState(percent)
  if percent <= 0.5 then
    self.bHalfAnimPlayed = false
  elseif not self.bHalfAnimPlayed and self.LastBarPercent <= 0.5 then
    self:PlayAnimation("Anim_Energy_Half")
    self.bHalfAnimPlayed = true
  end
  self:SetHighLightProgressBarPercent(percent)
  if percent >= 1 or self.CurPointCount and self.SkillPointCount and self.CurPointCount >= self.SkillPointCount then
    self:SetWidgetLuaBindingValue("NS_UIFX_Lighting_Loop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.NS_UIFX_Lighting_Loop:SetRenderOpacity(1)
  else
    self:SetWidgetLuaBindingValue("NS_UIFX_Lighting_Loop_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.NS_UIFX_Lighting_Loop:SetRenderOpacity(0)
  end
  if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_NunchucksBar) and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_LockClose) then
    if percent >= 0.5 or self.CurPointCount and self.SkillPointCount and self.CurPointCount >= self.SkillPointCount then
      self.WidgetBP.LockRed:SetRenderOpacity(1)
      self.WidgetBP.LockGray:SetRenderOpacity(0)
    else
      self.WidgetBP.LockRed:SetRenderOpacity(0)
      self.WidgetBP.LockGray:SetRenderOpacity(1)
    end
  end
  if percent >= 0.99 and not self.bFullAnimPlayed then
    self:PlayAnimation("Anim_Energy_RecoveryAll")
    self.bFullAnimPlayed = true
  elseif percent < 0.99 then
    self.bFullAnimPlayed = false
    if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_RecoveryAll) then
      self:StopAnimation("Anim_Energy_RecoveryAll")
    end
  end
  if self.LastBarPercent ~= nil then
    if percent > self.LastBarPercent then
      self.bNeedPlayEnergyBarAdd = true
      self.AddAnimTargetBarPercent = percent
    elseif percent < self.LastBarPercent then
      self.bNeedPlayEnergyBarReduce = true
      self.BarReduceAnimDeltaTime = 0
      self.ReduceAnimTargetBarPercent = percent
      self.ReduceAnimStartBarPecent = self.LastBarPercent
      self.CurAddAnimPercent = percent
    end
  end
  self.LastBarPercent = self.CurBarPercent
  self.CurBarPercent = percent
end

function c_UMG_Rex_StatusBar_New:UpdateEnergyAnimBar(DeltaTime)
  DeltaTime = DeltaTime or 0
  if self.bNeedPlayEnergyBarAdd then
    if not self.CurAddAnimPercent then
      self.CurAddAnimPercent = self.AddAnimTargetBarPercent
    end
    if self.CurAddAnimPercent < self.AddAnimTargetBarPercent then
      self.CurAddAnimPercent = self.CurAddAnimPercent + DeltaTime * (self.AddAnimSpeed or 0.5)
    end
    if self.CurAddAnimPercent > self.AddAnimTargetBarPercent then
      self.bNeedPlayEnergyBarAdd = false
      self.CurAddAnimPercent = self.AddAnimTargetBarPercent
    end
    self:SetNormalProgressBarPercent(self.CurAddAnimPercent)
  end
  if self.bNeedPlayEnergyBarReduce then
    self.BarReduceAnimDeltaTime = self.BarReduceAnimDeltaTime + DeltaTime
    local CurPercent = self.ReduceAnimTargetBarPercent
    if self.BarReduceAnimDeltaTime >= self.BarReduceAnimNeedTime then
      self.bNeedPlayEnergyBarReduce = false
      self.BarReduceAnimDeltaTime = 0
    else
      CurPercent = UE.UKismetMathLibrary.Lerp(self.ReduceAnimStartBarPecent, self.ReduceAnimTargetBarPercent, self.BarReduceAnimDeltaTime / self.BarReduceAnimNeedTime)
    end
    self:SetConsumptionProgressBarPercent(CurPercent)
  end
end

function c_UMG_Rex_StatusBar_New:SetHighLightProgressBarPercent(percent)
  local curLeftPercent, curRightPercent
  if percent <= 0.5 then
    curLeftPercent = percent * 2
    curRightPercent = 0
  else
    curLeftPercent = 1.0
    curRightPercent = (percent - 0.5) * 2
  end
  self:SetWidgetLuaBindingValue("ProgressBar_HighLight_Left_Percent", 1)
  self:SetWidgetLuaBindingValue("ProgressBar_Half_Right_1_Percent", 1)
  self:SetWidgetLuaBindingValue("ProgressBar_AddLight_Left_Percent", curLeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_AddLight_Right_Percent", curRightPercent)
  if self.LeftHighLightBarMat then
    self.LeftHighLightBarMat:SetScalarParameterValue("Percent", curLeftPercent)
  end
  if self.RightHighLightBarMat then
    self.RightHighLightBarMat:SetScalarParameterValue("Percent", curRightPercent)
  end
  self:SetWidgetLuaBindingValue("ProgressBar_HighLight_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_Half_Right_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_AddLight_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_AddLight_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Rex_StatusBar_New:SetNormalProgressBarPercent(percent)
  local leftPercent, rightPercent
  if percent <= 0.5 then
    leftPercent = percent * 2
    rightPercent = 0
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Lift_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Lift_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Right_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Lift_Percent", leftPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Right_Percent", rightPercent)
    self.bHalfAnimPlayed = false
  else
    leftPercent = 1.0
    rightPercent = (percent - 0.5) * 2
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Lift_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("ProgressBar_Half_Right_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Lift_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Lift_Percent", leftPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_MoreHalf_Right_Percent", rightPercent)
  end
end

function c_UMG_Rex_StatusBar_New:SetConsumptionProgressBarPercent(percent)
  local curLeftPercent, curRightPercent
  if percent <= 0.5 then
    curLeftPercent = percent * 2
    curRightPercent = 0
  else
    curLeftPercent = 1.0
    curRightPercent = (percent - 0.5) * 2
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Lift_Percent", curLeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Right_Percent", curRightPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Lift_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Rex_StatusBar_New:_UpdateGrowthProgressBar(lastPercent, currentPercent)
  local lastLeftPercent, lastRightPercent, curLeftPercent, curRightPercent
  if lastPercent <= 0.5 then
    lastLeftPercent = lastPercent * 2
    lastRightPercent = 0
  else
    lastLeftPercent = 1.0
    lastRightPercent = (lastPercent - 0.5) * 2
  end
  if currentPercent <= 0.5 then
    curLeftPercent = currentPercent * 2
    curRightPercent = 0
  else
    curLeftPercent = 1.0
    curRightPercent = (currentPercent - 0.5) * 2
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Growth_Lift_Percent", lastLeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Growth_Right_Percent", lastRightPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Growth_Lift_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_Growth_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Rex_StatusBar_New:_UpdateConsumptionProgressBar(lastPercent, currentPercent)
  local lastLeftPercent, lastRightPercent, curLeftPercent, curRightPercent
  if lastPercent <= 0.5 then
    lastLeftPercent = lastPercent * 2
    lastRightPercent = 0
  else
    lastLeftPercent = 1.0
    lastRightPercent = (lastPercent - 0.5) * 2
  end
  if currentPercent <= 0.5 then
    curLeftPercent = currentPercent * 2
    curRightPercent = 0
  else
    curLeftPercent = 1.0
    curRightPercent = (currentPercent - 0.5) * 2
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Lift_Percent", lastLeftPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Right_Percent", lastRightPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Lift_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_Consumption_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Rex_StatusBar_New:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Rex_StatusBar_New:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
  self:SetWidgetLuaBindingValue("HandleKey_Btn_Text", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
end

function c_UMG_Rex_StatusBar_New:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_Mouse2_Handle then
    self.LK_Key_Mouse2_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.OnPlayerInputE)
  end
end

function c_UMG_Rex_StatusBar_New:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_Mouse2_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Mouse2_Handle)
    self.LK_Key_Mouse2_Handle = nil
  end
end

function c_UMG_Rex_StatusBar_New:OnPlayerInputE()
  if not self.LastPointCount then
    return
  end
  if not self.LastPointCount or not self.SkillPointCount then
    return
  end
  if self.LastPointCount >= self.SkillPointCount then
    return
  end
  if not self.LastBarPercent then
    return
  end
  if self.LastBarPercent >= 0.5 then
    return
  end
  self:PlayAnimation("Anim_Energy_Empty")
end

return c_UMG_Rex_StatusBar_New
