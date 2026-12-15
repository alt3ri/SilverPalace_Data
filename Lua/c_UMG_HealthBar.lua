local c_UMG_HealthBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HealthBar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Red_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Red_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Green_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Green_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_White_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Health_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Shield_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Shield_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_ShieldBorder_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.AttributeSystem = self.ParentSubModule:GetSubModuleSystem("AttributeSystem")
  self.OnWHPChangedHandle = self.AttributeSystem:RegisterOnWhiteHPChanged(self, self.OnWhiteHPChanged)
  self.OnGHPChangedHandle = self.AttributeSystem:RegisterOnGreenHPChanged(self, self.OnGreenHPChanged)
  self.OnRHPChangedHandle = self.AttributeSystem:RegisterOnRedHPChanged(self, self.OnRedHPChanged)
  self.OnShieldChangedHandle = self.AttributeSystem:RegisterOnRoleShieldChanged(self, self.OnShieldChanged)
  self.OnShieldBrokenHandle = self.AttributeSystem:RegisterOnRoleShieldBroken(self, self.OnShieldBroken)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogWarn("c_UMG_HealthBar : CharacterOperatorSystem is nil")
    end
  else
    _SP.Logger.LogWarn("c_UMG_HealthBar : RoleManagerModule is nil")
  end
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  self.bIsShieldInHighLight = false
  self.HightLightMat = self.WidgetBP.Image_Shield_Line:GetDynamicMaterial()
  self.ShieldBorderRangeMin = self.WidgetBP.ShieldBorderRangeMin or 0
  self.ShieldBorderRangeMax = self.WidgetBP.ShieldBorderRangeMax or 1
end

function c_UMG_HealthBar:OnUnInitialize()
  self.AttributeSystem:UnRegisterOnWhiteHPChanged(self.OnWHPChangedHandle)
  self.AttributeSystem:UnRegisterOnGreenHPChanged(self.OnGHPChangedHandle)
  self.AttributeSystem:UnRegisterOnRedHPChanged(self.OnRHPChangedHandle)
  self.AttributeSystem:UnRegisterOnRoleShieldChanged(self.OnShieldChangedHandle)
  self.AttributeSystem:UnRegisterOnRoleShieldBroken(self.OnShieldBrokenHandle)
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
  end
end

function c_UMG_HealthBar:OnShow()
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
  self:ShowCurRoleHP()
  self:UpdateRoleShield(false)
end

function c_UMG_HealthBar:OnHidden()
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
  end
end

function c_UMG_HealthBar:ShowCurRoleHP()
  local curHp, maxHp = self.AttributeSystem:GetCurMaxHp()
  if 0 ~= maxHp then
    local Percent = curHp / maxHp
    self.WhiteHPPercent = Percent
    self:CheckLowHPPerformance(Percent)
    self:SetWidgetLuaBindingValue("ProgressBar_White_Percent", Percent)
    self:SetWidgetLuaBindingValue("ProgressBar_Green_Percent", 0)
    self:SetWidgetLuaBindingValue("ProgressBar_Red_Percent", 0)
    self:SetHpText(curHp, maxHp)
  end
end

function c_UMG_HealthBar:OnRoleChanged(index)
  self:ShowCurRoleHP()
  self:UpdateRoleShield(false)
end

function c_UMG_HealthBar:CheckLowHPPerformance(HPPrecent)
  if HPPrecent <= 0.1 then
    self:PlayAnimation("BeAboutToDie")
    self:SetWidgetLuaBindingValue("Image_Hit_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:StopAnimation("BeAboutToDie")
    self:SetWidgetLuaBindingValue("Image_Hit_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_HealthBar:OnShieldChanged()
  self:UpdateRoleShield(true)
end

function c_UMG_HealthBar:GetShieldShowRate()
  local Rate = 1
  if not self.AttributeSystem then
    return Rate
  end
  Rate = self.AttributeSystem:GetCharacterShieldShowRate()
  if not Rate or Rate <= 0 then
    Rate = 1
  end
  return Rate
end

function c_UMG_HealthBar:UpdateRoleShield(bPlayAnim)
  if self.TweenToolRegisterID and self.TweenTool then
    self.TweenTool:StopTweenProgressBarAnim(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield)
    if self.TweenValueChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.TweenValueChangeID)
      self.TweenValueChangeID = nil
    end
  end
  local curShield = self.AttributeSystem:GetCurShield()
  curShield = curShield * self:GetShieldShowRate()
  local curHp, maxHp = self.AttributeSystem:GetCurMaxHp()
  local percent = 0
  if curShield and maxHp and maxHp > 0 then
    percent = curShield / maxHp
  end
  local BorderPercent = UE.UKismetMathLibrary.Lerp(self.ShieldBorderRangeMin, self.ShieldBorderRangeMax, percent)
  if percent >= 1 then
    BorderPercent = 1
  end
  if bPlayAnim then
    if self.curShield and self.curShield > 0 and curShield <= 0 then
      self:PlayAnimation("Shield_Out")
    elseif (not self.curShield or self.curShield <= 0) and curShield > 0 then
      self:SetWidgetLuaBindingValue("CanvasPanel_Shield_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:PlayAnimation("Shield_In")
    end
    if self.TweenToolRegisterID and self.TweenTool and curShield > 0 then
      self.TweenTool:TweenProgressBarPercent(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield, percent, 0.1)
      self.TweenTool:TweenProgressBarPercent(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_ShieldBorder, BorderPercent, 0.1)
      self.TweenValueChangeID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield.Percent, percent, 0.1, 0, self.UpdateShieldHighLightPercent)
    end
  else
    if curShield and curShield > 0 and maxHp and maxHp > 0 then
      self:SetWidgetLuaBindingValue("CanvasPanel_Shield_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:PlayAnimation("Shield_In", self.WidgetBP.Shield_In:GetEndTime() - 0.02)
    else
      self:PlayAnimation("Shield_Out", self.WidgetBP.Shield_Out:GetEndTime() - 0.02)
    end
    self:SetWidgetLuaBindingValue("ProgressBar_Shield_Percent", percent)
    self:SetWidgetLuaBindingValue("ProgressBar_ShieldBorder_Percent", BorderPercent)
    if self.HightLightMat then
      self.HightLightMat:SetScalarParameterValue("Percent", percent)
    end
  end
  if curShield and maxHp then
    if curShield >= maxHp and not self.bIsShieldInHighLight then
      self:StopAnimation("Shield_Light_Out")
      self:PlayAnimation("Shield_Light_In")
      self.bIsShieldInHighLight = true
    elseif curShield < maxHp and self.bIsShieldInHighLight then
      self:StopAnimation("Shield_Light_In")
      self:PlayAnimation("Shield_Light_Out")
      self.bIsShieldInHighLight = false
    end
  end
  self.curShield = curShield
end

function c_UMG_HealthBar:UpdateShieldHighLightPercent(CurPercent)
  if self.HightLightMat then
    self.HightLightMat:SetScalarParameterValue("Percent", CurPercent)
  end
end

function c_UMG_HealthBar:OnShieldBroken()
  self:StopAnimation("Shield_Out")
  self:PlayAnimation("Shield_Broken")
end

function c_UMG_HealthBar:SetHpText(curHp, maxHp)
  local currentHp = math.floor(curHp)
  local currentMAXHP = math.floor(maxHp)
  local hpString = tostring(currentHp) .. "/" .. tostring(currentMAXHP)
  self:SetWidgetLuaBindingValue("Text_Health_Text", hpString)
end

function c_UMG_HealthBar:RefreshHitMarkPosition()
  local MarkSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Image_Mark)
  if not MarkSlot then
    return
  end
  local WhiteHPPercent = math.max(0, math.min(1, self.WhiteHPPercent or 0))
  local MarkPos = MarkSlot:GetPosition()
  MarkPos.X = 582.0 * WhiteHPPercent
  MarkSlot:SetPosition(MarkPos)
end

function c_UMG_HealthBar:OnWhiteHPChanged(HP, MAXHP, bAnim)
  _SP.Logger.LogFormat("c_UMG_HealthBar:OnWhiteHPChanged %s/%s", HP, MAXHP)
  local Percent = HP / MAXHP
  self.WhiteHPPercent = Percent
  self:SetWidgetLuaBindingValue("ProgressBar_White_Percent", Percent)
  self:SetHpText(HP, MAXHP)
  self:CheckLowHPPerformance(Percent)
end

function c_UMG_HealthBar:OnGreenHPChanged(HP, MAXHP, bAnim)
  _SP.Logger.LogFormat("c_UMG_HealthBar:OnGreenHPChanged %s/%s", HP, MAXHP)
  local Percent = HP / MAXHP
  self:SetWidgetLuaBindingValue("ProgressBar_Green_Percent", Percent)
  if HP > 0 then
    self:PlayAnimation("Heal")
  end
end

function c_UMG_HealthBar:OnRedHPChanged(HP, MAXHP, bAnim)
  _SP.Logger.LogFormat("c_UMG_HealthBar:OnRedHPChanged %s/%s", HP, MAXHP)
  local Percent = HP / MAXHP
  self:SetWidgetLuaBindingValue("ProgressBar_Red_Percent", Percent)
  if Percent > (self.WhiteHPPercent or 0) then
    self:RefreshHitMarkPosition()
    self:PlayAnimation("Hit")
  end
end

return c_UMG_HealthBar
