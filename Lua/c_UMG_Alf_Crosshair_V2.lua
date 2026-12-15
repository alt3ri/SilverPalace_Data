local c_UMG_Alf_Crosshair_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_Crosshair_V2")
local ShowHitImgTime = 0.2
local DefCircleScale = 2.5
local ChangeScale = 2
local MinCircleScale = 1
local killIDs = {
  [0] = {1004400101, 1004200102},
  [1] = {1004400201}
}

function c_UMG_Alf_Crosshair_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairPanelVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairSGVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairFTVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_ClipHight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BulletBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_FrontSight_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    image_CenterPoint_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.WeponIndex = -1
  self.canPlaySGHitAnim = true
  self.canPlayFTHitAnim = true
  self.isKilledHit = false
  self.IsChargingState = false
  self.IsShot = false
end

function c_UMG_Alf_Crosshair_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CrosshairBarVal", 0)
end

function c_UMG_Alf_Crosshair_V2:OnUnInitialize()
end

function c_UMG_Alf_Crosshair_V2:OnShow()
  self:SetWidgetLuaBindingValue("CrosshairPanelVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local AnimTime = self.WidgetBP.Shotgun_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Out, AnimTime)
  local AnimTime = self.WidgetBP.Flamethrower_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Out, AnimTime)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Alf_Crosshair_V2:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Alf_Crosshair_V2:OnCoreTick(DeltaTime)
  if self.IsChargingState and not self.IsShot then
    if self.CircleScale > ChangeScale then
      self:UpdateChargingPos(DeltaTime)
    elseif self.CircleScale <= ChangeScale and self.CircleScale > MinCircleScale then
      self:UpdateCircle(DeltaTime)
    end
  end
end

function c_UMG_Alf_Crosshair_V2:UpdateChargingPos(DeltaTime)
  local DeltaScale = DeltaTime / self.WidgetBP.CircleScaleTime * MinCircleScale
  local DeltaPos = DeltaScale * 34
  self.ChargingPos = self.ChargingPos + DeltaPos
  self.CircleScale = self.CircleScale - DeltaScale
  if self.CircleScale < ChangeScale then
    self.CircleScale = ChangeScale
    self:ChangeSGState(3)
  end
end

function c_UMG_Alf_Crosshair_V2:UpdateCircle(DeltaTime)
  local DeltaScale = DeltaTime / self.WidgetBP.CircleScaleTime * MinCircleScale
  self.CircleScale = self.CircleScale - DeltaScale
  self.CircleScale = self.CircleScale < MinCircleScale and MinCircleScale or self.CircleScale
  self.WidgetBP.image_CenterPoint_Circle:SetRenderScale(UE.FVector2D(self.CircleScale, self.CircleScale))
end

function c_UMG_Alf_Crosshair_V2:UpdateChargingState(IsChargingState)
  if self.IsChargingState ~= IsChargingState then
    self:ResetCircleScale()
    self:ChangeSGState(IsChargingState and 2 or 1)
    self.IsChargingState = IsChargingState
  end
end

function c_UMG_Alf_Crosshair_V2:ResetCircleScale()
  self.CircleScale = DefCircleScale
  self.WidgetBP.image_CenterPoint_Circle:SetRenderScale(UE.FVector2D(ChangeScale, ChangeScale))
  self.ChargingPos = 0
end

function c_UMG_Alf_Crosshair_V2:ChangeSGState(SGState)
  if 1 == SGState then
    self:SetWidgetLuaBindingValue("image_FrontSight_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Bottom_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_CenterPoint_Circle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Bullet_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("BulletBg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Image_ClipHight_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  elseif 2 == SGState then
    self:SetWidgetLuaBindingValue("image_FrontSight_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Bottom_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_FrontSight_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("image_CenterPoint_Circle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Bullet_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BulletBg_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Image_ClipHight_Visibility", UE.ESlateVisibility.Collapsed)
  elseif 3 == SGState then
    self:SetWidgetLuaBindingValue("image_FrontSight_Top_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("image_FrontSight_Bottom_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("image_FrontSight_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("image_FrontSight_Right_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("image_CenterPoint_Circle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Bullet_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BulletBg_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Image_ClipHight_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if not self.IsShowState then
      self.IsShowState = true
      if 0 == self.WeponIndex then
        self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Out)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_In)
        _SP.Logger.Log(string.format("c_UMG_Alf_Crosshair:ShowCrosshairType SG"))
      else
        self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Out)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_In)
        _SP.Logger.Log(string.format("c_UMG_Alf_Crosshair:ShowCrosshairType FT"))
      end
      _SP.Logger.Log(string.format("c_UMG_Alf_Crosshair:ShowCrosshair IsShowState true"))
    end
  elseif self.IsShowState then
    self.IsShowState = false
    if 0 == self.WeponIndex then
      self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_In)
      if not self.canPlaySGHitAnim then
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_2)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out_2)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out_2)
        self.canPlaySGHitAnim = true
        self.isKilledHit = false
        self.IsChargingState = false
        self.IsShot = false
      end
      self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Out)
      self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_In)
      if not self.canPlayFTHitAnim then
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit)
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit_Kill)
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit_Out)
        self.canPlayFTHitAnim = true
        self.isKilledHit = false
        self.IsChargingState = false
        self.IsShot = false
      end
      self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Out)
      self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
    end
    _SP.Logger.Log(string.format("c_UMG_Alf_Crosshair:ShowCrosshair IsShowState false"))
  end
end

function c_UMG_Alf_Crosshair_V2:SetCrosshairTranslation(TempVal)
  local param1 = TempVal - 50
  if self.ChargingPos then
    param1 = param1 - self.ChargingPos
  end
  local param2 = -1 * param1
  if 0 == self.WeponIndex then
    self.WidgetBP.image_FrontSight_Top:SetRenderTranslation(UE.FVector2D(0, param2))
    self.WidgetBP.image_FrontSight_Bottom:SetRenderTranslation(UE.FVector2D(0, param1))
    self.WidgetBP.image_FrontSight_Left:SetRenderTranslation(UE.FVector2D(param2, 0))
    self.WidgetBP.image_FrontSight_Right:SetRenderTranslation(UE.FVector2D(param1, 0))
  else
  end
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshairShot(CharacterInfo)
  local isShot = CharacterInfo:IsHeroHandingFireHit()
  if self.IsShot ~= isShot then
    self:ResetCircleScale()
    if self.IsChargingState then
      self:ChangeSGState(2)
    end
    self.IsShot = isShot
  end
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshairAimAtEnemy(IsAim)
  self.IsAim = IsAim
  self:SetAimColor()
end

function c_UMG_Alf_Crosshair_V2:SetAimColor()
  local canShowRed = self.IsAim or self.IsHit
  if self.canShowRed == canShowRed then
    return
  end
  self.canShowRed = canShowRed
  local Color = not self.canShowRed and self.WidgetBP.BorderColor[1] or self.WidgetBP.BorderColor[2]
  self.WidgetBP.image_CenterPoint:SetColorAndOpacity(Color)
  self.WidgetBP.image_FrontSight_Top:SetColorAndOpacity(Color)
  self.WidgetBP.image_FrontSight_Bottom:SetColorAndOpacity(Color)
  self.WidgetBP.image_FrontSight_Left:SetColorAndOpacity(Color)
  self.WidgetBP.image_FrontSight_Right:SetColorAndOpacity(Color)
  self.WidgetBP.image_CenterPoint_Circle:SetColorAndOpacity(Color)
  self.WidgetBP.image_Flamethrower_CenterPoint:SetColorAndOpacity(Color)
  self.WidgetBP.image_Flamethrower_Left:SetColorAndOpacity(Color)
  self.WidgetBP.image_Flamethrower_Right:SetColorAndOpacity(Color)
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshairBulletColor(percent)
  if percent * 6 < 2 then
    self.WidgetBP.Bullet:SetFillColorAndOpacity(self.WidgetBP.BorderColor[2])
    self.WidgetBP.BulletBg:SetColorAndOpacity(self.WidgetBP.BulletBgColor[2])
  else
    self.WidgetBP.Bullet:SetFillColorAndOpacity(self.WidgetBP.BorderColor[1])
    self.WidgetBP.BulletBg:SetColorAndOpacity(self.WidgetBP.BulletBgColor[1])
  end
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshairHit(IsShow)
  self.IsHit = IsShow
  self:SetAimColor()
  if 0 == self.WeponIndex then
    if not self.isKilledHit and self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Shotgun_Hit_Kill_Out) then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit SG IsShow true but Kill is Playing")
      return ShowHitImgTime
    end
    if not IsShow and self.canPlaySGHitAnim == false then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit SG IsShow false isKilledHit = %s", self.isKilledHit)
      self.canPlaySGHitAnim = true
      if not self.IsChargingState then
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit)
        if not self.isKilledHit then
          self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out)
          self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit_Out)
        else
          self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out)
          self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out)
          self.isKilledHit = false
        end
      else
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_2)
        if not self.isKilledHit then
          self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out_2)
          self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit_Out_2)
        else
          self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out_2)
          self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out_2)
          self.isKilledHit = false
        end
      end
    elseif IsShow and self.canPlaySGHitAnim then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit SG IsShow true")
      self.canPlaySGHitAnim = false
      if not self.IsChargingState then
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit)
      else
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out_2)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out_2)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Hit_2)
      end
    end
  else
    if not self.isKilledHit and self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Flamethrower_Hit_Kill) then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit FT IsShow true but Kill is Playing")
      return ShowHitImgTime
    end
    if self.isKilledHit then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Hit_Kill)
      self.isKilledHit = false
    end
    if not IsShow and false == self.canPlayFTHitAnim then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit FT IsShow false isKilledHit = %s", self.isKilledHit)
      self.canPlayFTHitAnim = true
      self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Hit_Out)
    elseif IsShow and self.canPlayFTHitAnim then
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairHit FT IsShow true")
      self.canPlayFTHitAnim = false
      self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit_Out)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Hit)
    end
  end
  return ShowHitImgTime
end

function c_UMG_Alf_Crosshair_V2:UpdateWeaponIndex(WeaponIndex)
  self.WeponIndex = WeaponIndex
end

function c_UMG_Alf_Crosshair_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent, BarPercent2 = 0, 0
  if nil ~= UpdateUIInfoParamTab[2] and nil ~= UpdateUIInfoParamTab[3] and 0 ~= UpdateUIInfoParamTab[3] then
    BarPercent = UpdateUIInfoParamTab[2] / UpdateUIInfoParamTab[3]
  else
    return
  end
  if 0 == UpdateUIInfoParamTab[1] then
    self:ShowCrosshairBulletColor(BarPercent)
    self:SetWidgetLuaBindingValue("CrosshairBarVal", BarPercent)
  end
  if self.WeponIndex ~= UpdateUIInfoParamTab[1] then
    self.IsShowState = false
    if 0 == self.WeponIndex then
      self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_In)
      if not self.canPlaySGHitAnim then
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_2)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Kill_Out_2)
        self.WidgetBP:StopAnimation(self.WidgetBP.Shotgun_Hit_Out_2)
        self.canPlaySGHitAnim = true
        self.isKilledHit = false
      end
      self.WidgetBP:PlayAnimation(self.WidgetBP.Shotgun_Out)
      self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_In)
      if not self.canPlayFTHitAnim then
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit)
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit_Kill)
        self.WidgetBP:StopAnimation(self.WidgetBP.Flamethrower_Hit_Out)
        self.canPlayFTHitAnim = true
        self.isKilledHit = false
      end
      self.WidgetBP:PlayAnimation(self.WidgetBP.Flamethrower_Out)
      self:SetWidgetLuaBindingValue("CrosshairFTVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CrosshairSGVisi", UE.ESlateVisibility.Collapsed)
    end
    self.WeponIndex = UpdateUIInfoParamTab[1]
  end
end

function c_UMG_Alf_Crosshair_V2:ShowCrosshairKillEnemy(KillAttackIDList)
  KillAttackIDList = _SP.TypeConversion.toLuaTArray(KillAttackIDList)
  if #KillAttackIDList > 0 then
    for k, v in ipairs(KillAttackIDList) do
      _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairKillEnemy KillAttackID = %s", v)
      if killIDs[self.WeponIndex] then
        for _, killID in pairs(killIDs[self.WeponIndex]) do
          _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairKillEnemy killIDs[%s] = %s", self.WeponIndex, killID)
          if v == killID then
            self.isKilledHit = true
            _SP.Logger.LogFormat("c_UMG_Alf_Crosshair:ShowCrosshairKillEnemy isKilledHit = %s", self.isKilledHit)
            return
          end
        end
      end
    end
  end
end

function c_UMG_Alf_Crosshair_V2:SetShotGunIsFireFail(isFireFail)
  if isFireFail and self.isFireFail ~= isFireFail and not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.ClipHight_Loop) then
    self.WidgetBP:PlayAnimation(self.WidgetBP.ClipHight_Loop)
  end
  self.isFireFail = isFireFail
end

return c_UMG_Alf_Crosshair_V2
