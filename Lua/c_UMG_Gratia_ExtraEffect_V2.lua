local c_UMG_Gratia_ExtraEffect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gratia_ExtraEffect_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Shield_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Energy_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HightLight_Smoke_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HightLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  local UIHitStateModule = self:GetOtherSubModule("UIHitState")
  if UIHitStateModule then
    self.HitStateSys = UIHitStateModule:GetSubModuleSystem("HitState")
  end
  if self.HitStateSys and self.HitStateSys.LuaHitHandle then
    self.LuaHitHandle = self.HitStateSys.LuaHitHandle:Register(self, self.OnAffected)
  end
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
  self.CurBarPercent = 0
  self.ActivateState = true
  self.IsFull = false
  self.IsHidden = true
  self.WorldLocation = UE.FVector(0, 0, 0)
  self.ScreenPosition = UE.FVector2D(0, 0)
  self.WidgetPosition = UE.FVector2D(0, 0)
  self.StaminaBarOffset = self.WidgetBP.StaminaBarOffset or UE.FVector2D(0, 0)
  if self.WidgetBP.CP_Shield then
    self.CanvasSlot_Shield = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CP_Shield)
  end
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_Gratia_ExtraEffect_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("Energy_Bar_Percent", 0)
  self:SetWidgetLuaBindingValue("CP_Shield_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gratia_ExtraEffect_V2:OnUnInitialize()
  if self.HitStateSys and self.HitStateSys.LuaHitHandle then
    self.HitStateSys.LuaHitHandle:UnRegister(self.LuaHitHandle)
  end
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function c_UMG_Gratia_ExtraEffect_V2:OnShow()
end

function c_UMG_Gratia_ExtraEffect_V2:OnHidden()
end

function c_UMG_Gratia_ExtraEffect_V2:SetShieldState()
  if self.IsHidden then
    self:SetWidgetLuaBindingValue("CP_Shield_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  if self.ActivateState then
    self:SetWidgetLuaBindingValue("CP_Shield_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif not self.ActivateState and self.IsFull then
    self:SetWidgetLuaBindingValue("CP_Shield_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    local IsPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Release)
    if not IsPlaying then
      self:SetWidgetLuaBindingValue("CP_Shield_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Gratia_ExtraEffect_V2:UpdateShieldActiveState(bActivate)
  if self.ActivateState == bActivate then
    return
  end
  if bActivate then
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Energy_Switch)
  else
    self.WidgetBP:PlayAnimation(self.WidgetBP.Energy_Switch)
  end
  self.ActivateState = bActivate
  self:SetShieldState()
end

function c_UMG_Gratia_ExtraEffect_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    self:UpdateBarState(UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2])
  end
end

function c_UMG_Gratia_ExtraEffect_V2:UpdateBarState(percent)
  if self.IsHidden and percent > 0 then
    self.IsHidden = false
    self:SetShieldState()
  end
  if 0 == self.CurBarPercent and 0 == percent then
    return
  elseif 1 == self.CurBarPercent and percent < 1 then
    self:StopAnimation("Anim_Energy_Full_Loop")
    self:PlayAnimation("Anim_Energy_Release")
    self:SetWidgetLuaBindingValue("Img_HightLight_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Img_HightLight_Smoke_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.IsFull = false
    self:SetShieldState()
  elseif self.CurBarPercent < 1 and 1 == percent then
    self:StopAnimation("Anim_Energy_Release")
    self:PlayAnimation("Anim_Energy_Full_Loop")
    self:SetWidgetLuaBindingValue("Img_HightLight_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Img_HightLight_Smoke_Visibility", UE.ESlateVisibility.Collapsed)
    self.IsFull = true
    self:SetShieldState()
  end
  local left, right = 0.19, 0.2
  self:SetWidgetLuaBindingValue("Energy_Bar_Percent", percent * (1 - left - right) + left)
  local HLMat = self.WidgetBP.Img_HightLight:GetDynamicMaterial()
  if HLMat then
    local bottom, top = -0.34, 0.27
    local matPer = percent * (top - bottom) + bottom
    HLMat:SetScalarParameterValue("BaseColor_Offset_V", matPer)
  end
  local HLSMat = self.WidgetBP.Img_HightLight_Smoke:GetDynamicMaterial()
  if HLSMat then
    local bottom, top = -0.62, 0.6
    local matPer = percent * (top - bottom) + bottom
    HLSMat:SetScalarParameterValue("Mask2_Offset_V", matPer)
  end
  self.CurBarPercent = percent
end

function c_UMG_Gratia_ExtraEffect_V2:OnFastCoreTick(DeltaTime)
  if self.IsHidden then
    return
  end
  self:UpdateShieldPos()
end

function c_UMG_Gratia_ExtraEffect_V2:UpdateShieldPos()
  if not self.RoleManagerModule then
    return
  end
  local X, Y, Z, Offset = self.RoleManagerModule:GetSocketLocationAndOffset()
  self.WorldLocation.X = X
  self.WorldLocation.Y = Y
  self.WorldLocation.Z = Z
  if 0 == X and 0 == Y and 0 == Z then
    local player = UE.UGameplayStatics.GetPlayerCharacter(_SP.GetWorld(), 0)
    if player then
      local location = player:K2_GetActorLocation()
      self.WorldLocation.X = location.X
      self.WorldLocation.Y = location.Y
      self.WorldLocation.Z = location.Z
    end
  end
  local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if not PlayerController then
    return
  end
  local bRet = UE.UGameplayStatics.ProjectWorldToScreen(PlayerController, self.WorldLocation, self.ScreenPosition, false)
  if not bRet then
    return
  end
  if not self.CanvasSlot_Shield or not self.WidgetBP.CanvasPanel_Screen then
    return
  end
  local Geometry = self.WidgetBP.CanvasPanel_Screen:GetCachedGeometry()
  if not Geometry then
    return
  end
  UE.USlateBlueprintLibrary.ScreenToWidgetLocal(_SP.GetWorld(), Geometry, self.ScreenPosition, self.WidgetPosition, false)
  self.WidgetPosition.X = self.WidgetPosition.X + self.StaminaBarOffset.X
  self.WidgetPosition.Y = self.WidgetPosition.Y + self.StaminaBarOffset.Y
  self.CanvasSlot_Shield:SetPosition(self.WidgetPosition)
end

function c_UMG_Gratia_ExtraEffect_V2:OnAffected(damageVal)
  self:PlayAnimation("Anim_Hit")
end

function c_UMG_Gratia_ExtraEffect_V2:Anim_Energy_Release_OnAnimationEnd()
  if 0 == self.CurBarPercent then
    self.IsHidden = true
    self:SetShieldState()
  end
end

return c_UMG_Gratia_ExtraEffect_V2
