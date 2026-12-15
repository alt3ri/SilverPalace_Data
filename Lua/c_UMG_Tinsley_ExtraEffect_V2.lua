local c_UMG_Tinsley_ExtraEffect_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DelayControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_DelayController"
local killIDs = {
  2041,
  2042,
  2043
}
local MaxAmmunitionNum = 4
local BaseAmmunitionName = "CrosshairBullet0"

function c_UMG_Tinsley_ExtraEffect_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairBullet04_CP_BulletA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet04_Image_BulletC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet04_Img_BulletB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet03_CP_BulletA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet03_Image_BulletC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet03_Img_BulletB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet02_CP_BulletA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet02_Image_BulletC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet02_Img_BulletB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet01_CP_BulletA_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet01_Image_BulletC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Argos_Crosshair_CanvasPanel_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBullet01_Img_BulletB_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Argos_Crosshair_CanvasPanel_Aim_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Main_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.Super.Super:OnInitialize()
  self.DelayController = _SP.MakeClass(DelayControllerClassPath).New()
  self.bIsShowing = false
  self.DelayTime = self.WidgetBP.CrosshairBullet01.Anim_Release:GetEndTime()
  self.BaseHeight = self.WidgetBP.CrosshairBullet01.BaseHeight
  self.Curve_Disappearing = self.WidgetBP.Curve_Disappearing
  self.WidgetBP:StopAllAnimations()
  self:PlayAnimationLastFrame(self.WidgetBP, "Widget_Out")
  for i = 1, MaxAmmunitionNum do
    self.DelayController:UnRegisterDelay(i)
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:OnUnInitialize()
  if self.DelayController then
    self.DelayController:OnDestruct()
    self.DelayController = nil
  end
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Tinsley_ExtraEffect_V2:OnShow()
end

function c_UMG_Tinsley_ExtraEffect_V2:OnHidden()
  if self.bIsShowing then
    self.bIsShowing = false
    self.WidgetBP:StopAllAnimations()
    self:PlayAnimationLastFrame(self.WidgetBP, "Widget_Out")
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:SetShowExtraEffect(IsShow, WeaponInfo, CharacterInfo)
  if self.bIsShowing == IsShow then
    return
  end
  self.bIsShowing = IsShow
  CharacterInfo:SetWeaponCrosshairOpenState(IsShow)
  if self.bIsShowing then
    self.IsCharging = false
    CharacterInfo:IsCurrentWeaponHitEnemy_CPP()
    self:StopAnimation("Widget_Out")
    self.WidgetBP:PlayAnimation(self.WidgetBP.Widget_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Formula_Loop, 0, 0, 0, 1, true)
    self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair.Crosshair_In)
    self:RefreshAmmunitionTypes(WeaponInfo)
  else
    self:PlayAnimation_ReceiveEndByTimer("Widget_Out", 0, 1, 0, 1, false, "SetWidgetHide")
  end
  self:UpdateWeaponInfo(WeaponInfo)
  self.OldAmmunitionList = self.AmmunitionList
  self:UpdateAmmunitionShow()
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateEnergyInfoByTick(WeaponInfo, CharacterInfo, deltaTime)
  if not self.bIsShowing then
    return
  end
  self:UpdateWeaponHeight(deltaTime)
  self:UpdateCurrentWeaponAimAtEnemy(CharacterInfo)
  self:UpdateCrosshairStart(CharacterInfo)
  self:UpdatePlayChargedAnim(CharacterInfo)
  if self:UpdateWeaponInfo(WeaponInfo) then
    self:UpdateAmmunitionShow()
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:SetWidgetHide()
  self.bIsShowing = false
  self.WidgetBP:StopAllAnimations()
  self:PlayAnimationLastFrame(self.WidgetBP, "Widget_Out")
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateCrosshairStart(CharacterInfo)
  local bHas, KillAttackIDList = CharacterInfo:GetCurrentCharacterKillAttackIDList()
  local IsHit = CharacterInfo:IsCurrentWeaponHitEnemy_CPP()
  local IsKill = bHas and self:CheckKillAttack(KillAttackIDList) or false
  if IsKill then
    local AnimName = "Anim_NormalKill"
    if self.OldAmmunitionList[1] == UE.ESPTinsleyAmmoType.ChargedShot then
      AnimName = "Anim_ChargeAttackKill"
    end
    self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair[AnimName])
  elseif IsHit then
    local AnimName = "Anim_NormalHit"
    if self.OldAmmunitionList[1] == UE.ESPTinsleyAmmoType.ChargedShot then
      AnimName = "Anim_ChargeAttackHit"
    end
    self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair[AnimName])
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateAmmunitionShow()
  local OldLen = #self.OldAmmunitionList
  local NewLen = #self.AmmunitionList
  local IsInit = OldLen == NewLen
  local first = true
  for i = 1, MaxAmmunitionNum do
    if i + OldLen > MaxAmmunitionNum then
      self:SetWidgetLuaBindingValue("CrosshairBullet0" .. i .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if i + NewLen > MaxAmmunitionNum then
        if first then
          first = false
          local AnimName = IsInit and "Anim_First" or "Anim_Bullet_Select"
          self.WidgetBP[BaseAmmunitionName .. i]:PlayAnimation(self.WidgetBP[BaseAmmunitionName .. i][AnimName])
        elseif IsInit then
          self.WidgetBP[BaseAmmunitionName .. i]:PlayAnimation(self.WidgetBP[BaseAmmunitionName .. i].Anim_Second)
        end
      else
        local AnimName = "Anim_Release"
        if self.AmmunitionList[1] == UE.ESPTinsleyAmmoType.ChargedShot then
          AnimName = "Anim_Release_2"
        end
        self:PlayAnimationByTimer(self.WidgetBP[BaseAmmunitionName .. i], AnimName, "PlayAnim_ReleaseEnd", i)
        self:StartDelay(i)
      end
    else
      self:SetWidgetLuaBindingValue("CrosshairBullet0" .. i .. "_Visibility", UE.ESlateVisibility.Collapsed)
    end
    local Widget = self.WidgetBP[BaseAmmunitionName .. i]
    Widget.SizeBox:SetHeightOverride(self.BaseHeight)
  end
  if OldLen > NewLen then
    if self.OldAmmunitionList[1] == UE.ESPTinsleyAmmoType.ChargedShot then
      self.WidgetBP:PlayAnimation(self.WidgetBP.NormalToChargeAttack)
    end
    if self.OldAmmunitionList[1] == UE.ESPTinsleyAmmoType.TripleShot then
      self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair.Anim_ThreeShot)
    else
      self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair.Anim_Shot)
    end
  end
  self.OldAmmunitionList = self.AmmunitionList
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateCurrentWeaponAimAtEnemy(CharacterInfo)
  local IsAiming = CharacterInfo:IsCurrentWeaponAimAtEnemy_CPP()
  if self.IsAiming == IsAiming then
    return
  end
  self.IsAiming = IsAiming
  self:SetWidgetLuaBindingValue("UMG_Argos_Crosshair_CanvasPanel_Aim_Visibility", self.IsAiming and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Argos_Crosshair_CanvasPanel_Normal_Visibility", self.IsAiming and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdatePlayChargedAnim(CharacterInfo)
  if self.AmmunitionList[1] ~= UE.ESPTinsleyAmmoType.ChargedShot then
    return
  end
  local IsCharging, Duration = CharacterInfo:GetTinsleyChargeUIInfo_CPP()
  Duration = Duration or 0
  if self.IsCharging == IsCharging then
    return
  end
  self.IsCharging = IsCharging
  if self.IsCharging then
    local AnimLength = self.WidgetBP.UMG_Argos_Crosshair.NormalToChargeAttack:GetEndTime()
    local Rate = (0 == Duration or 0 == AnimLength) and 1 or AnimLength / Duration
    self.WidgetBP.UMG_Argos_Crosshair:PlayAnimation(self.WidgetBP.UMG_Argos_Crosshair.NormalToChargeAttack, 0, 1, 0, Rate, false)
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:PlayAnim_ReleaseEnd(Index)
  self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Tinsley_ExtraEffect_V2:StartDelay(Index)
  local DelayData = {
    CurValue = 1,
    TargetValue = 0,
    DelayValue = self.DelayTime,
    DelayMode = self.DelayController.DelayMode.Scheduled,
    ForcedReset = true
  }
  self.DelayController:RegisterDelay(Index, DelayData)
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateWeaponHeight(dt)
  local UpdateData = self.DelayController:OnUpdate(dt or 0)
  for Key, Data in pairs(UpdateData) do
    local Widget = self.WidgetBP[BaseAmmunitionName .. Key]
    local Value = self.Curve_Disappearing:GetFloatValue(Data.Value)
    Widget.SizeBox:SetHeightOverride(Value * self.BaseHeight)
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:RefreshAmmunitionTypes(WeaponInfo)
  local count = 0
  for i = 1, MaxAmmunitionNum do
    local ammoType = WeaponInfo and WeaponInfo[i]
    if ammoType and ammoType ~= UE.ESPTinsleyAmmoType.None then
      count = count + 1
    end
  end
  local uiIndex = MaxAmmunitionNum - count
  for i = 1, MaxAmmunitionNum do
    local ammoType = WeaponInfo and WeaponInfo[i]
    if ammoType and ammoType ~= UE.ESPTinsleyAmmoType.None then
      uiIndex = uiIndex + 1
      self:SetAmmunitionType(uiIndex, ammoType)
    end
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:SetAmmunitionType(Index, InType)
  if InType == UE.ESPTinsleyAmmoType.ChargedShot then
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Img_BulletB_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Image_BulletC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_CP_BulletA_Visibility", UE.ESlateVisibility.Collapsed)
  elseif InType == UE.ESPTinsleyAmmoType.SingleShot then
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Img_BulletB_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Image_BulletC_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_CP_BulletA_Visibility", UE.ESlateVisibility.Collapsed)
  elseif InType == UE.ESPTinsleyAmmoType.TripleShot then
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Img_BulletB_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_Image_BulletC_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CrosshairBullet0" .. Index .. "_CP_BulletA_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Tinsley_ExtraEffect_V2:CheckKillAttack(KillAttackIDList)
  KillAttackIDList = _SP.TypeConversion.toLuaTArray(KillAttackIDList)
  if #KillAttackIDList > 0 then
    for k, v in ipairs(KillAttackIDList) do
      for _, killID in pairs(killIDs) do
        if v == killID then
          return true
        end
      end
    end
  end
  return false
end

function c_UMG_Tinsley_ExtraEffect_V2:UpdateWeaponInfo(WeaponInfo)
  local AmmunitionList = {}
  for k, v in pairs(WeaponInfo) do
    if v ~= UE.ESPTinsleyAmmoType.None then
      table.insert(AmmunitionList, v)
    end
  end
  if self.ArrayEqualSafe(self.AmmunitionList, AmmunitionList) then
    return false
  end
  self.OldAmmunitionList = self.AmmunitionList
  self.AmmunitionList = AmmunitionList
  return true
end

function c_UMG_Tinsley_ExtraEffect_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Tinsley_StatusBar_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

function c_UMG_Tinsley_ExtraEffect_V2:PlayAnimationByTimer(WidgetBP, AnimName, EventName, ...)
  local args = {
    WidgetBP = WidgetBP,
    AnimationName = AnimName or "",
    EventName = EventName or "",
    EventVarArgs = table.pack(...),
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false,
      PlaybackSpeed = 1
    }
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
end

function c_UMG_Tinsley_ExtraEffect_V2.ArrayEqualSafe(a, b)
  if a == b then
    return true
  end
  if type(a) ~= "table" or type(b) ~= "table" then
    return false
  end
  local count = 0
  for k, v in pairs(a) do
    if b[k] ~= v then
      return false
    end
    count = count + 1
  end
  for _ in pairs(b) do
    count = count - 1
  end
  return 0 == count
end

return c_UMG_Tinsley_ExtraEffect_V2
