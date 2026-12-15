local c_UMG_Head_Mobile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Head_Mobile:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_SkillBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SkillBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SkillBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_SkillBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SkillBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_HeadIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_HeadIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_HeadIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_HeadIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_HeadIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HealthBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HealthBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HealthBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HealthBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_BerRed_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_BerRed_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_BerRed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_BerRed_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_BerRed_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_BerRed_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ProgressBar_Health_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Health_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ProgressBar_Health_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    ProgressBar_Health_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Health_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Health_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ProgressBar_Health_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    BigSkill_Activate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BigSkill_Activate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BigSkill_Activate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BigSkill_Activate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Skill_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Skill_Mobile_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Skill_Mobile_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Skill_Mobile_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Hilbert_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Hilbert_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Hilbert_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Hilbert_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_CornerTag_TempChar_Img_Tag_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_CornerTag_TempChar_Img_Tag_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_CornerTag_TempChar_Img_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_TempChar_Img_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CornerTag_TempChar_Img_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_Img_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_CornerTag_TempChar_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_TempChar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CornerTag_TempChar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_CornerTag_TempChar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_HeadItem_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_HeadItem_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_HeadItem_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_HeadItem_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.SlotIndex = -1
  self.RealIndex = -1
  self.RoleID = 0
  self.IsDead = nil
  self.CanUseSkill = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.RoleWeaponSystem = self.ParentSubModule:GetSubModuleSystem("RoleWeapon")
end

function c_UMG_Head_Mobile:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Head_Mobile:OnShow()
end

function c_UMG_Head_Mobile:OnHidden()
end

function c_UMG_Head_Mobile:InitSlotData(SlotIndex)
  self.SlotIndex = SlotIndex
end

function c_UMG_Head_Mobile:ResetRoleID(RoleID, RealIndex, IsBanned)
  self.RealIndex = RealIndex
  self.IsBanned = IsBanned
  if not self:IsValidByRoleID(RoleID, IsBanned) then
    return
  end
  if self.RoleID ~= RoleID then
    self.RoleID = RoleID
    self:UpdateStaicShow()
  end
  self:UpdateDynamicShow()
end

function c_UMG_Head_Mobile:UpdateHealthData(CurHealth, MaxHealth, bForceUpdate)
  if not MaxHealth or MaxHealth <= 0 then
    _SP.Logger.LogWarn("c_UMG_Head_Mobile:UpdateHealthData MaxHealth <= 0")
    return
  end
  if not CurHealth or CurHealth < 0 then
    _SP.Logger.LogWarn("c_UMG_Head_Mobile:UpdateHealthData CurHealth < 0")
    return
  end
  local CurHealthPercent = CurHealth / MaxHealth
  local IsDead = CurHealth < 1
  if bForceUpdate or self.IsDead ~= IsDead then
    self.IsDead = IsDead
    local HeadMaterial = self.WidgetBP.Image_HeadIcon:GetDynamicMaterial()
    if HeadMaterial then
      HeadMaterial:SetScalarParameterValue("Desaturation", IsDead and 1 or 0)
    end
    local bHasUltimate, OutMaxValue, OutCurrentValue = self.CharacterInfo:GetUltimateAmmoDepotByCharacterID(self.RoleID)
    if bHasUltimate then
      self:UpdateBigSkillData(OutCurrentValue, OutMaxValue, bForceUpdate)
    end
    self:UpdateImageChangeShow(_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight)
  end
  local IsDanger = CurHealthPercent <= 0.1 and CurHealthPercent > 0 and not IsDead
  self.WidgetBP.Image_BerRed:SetVisibility(IsDanger and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.ProgressBar_Health:SetFillColorAndOpacity(self.WidgetBP.BarColor[IsDanger and 2 or 1])
  self.WidgetBP.ProgressBar_Health:SetPercent(CurHealthPercent)
end

function c_UMG_Head_Mobile:UpdateBigSkillData(CurValue, MaxValue, bForceUpdate)
  if not MaxValue or MaxValue <= 0 then
    _SP.Logger.LogWarn("c_UMG_Head_Mobile:UpdateBigSkillData MaxValue <= 0")
    return
  end
  if not CurValue or CurValue < 0 then
    _SP.Logger.LogWarn("c_UMG_Head_Mobile:UpdateBigSkillData CurValue < 0")
    return
  end
  local BigSkillPercent = CurValue / MaxValue
  local CanUseSkill = BigSkillPercent >= 1 and not self.IsDead
  if self.CanUseSkill ~= CanUseSkill or bForceUpdate then
    self.CanUseSkill = CanUseSkill
    if CanUseSkill then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Skill_Activate)
    end
    self:UpdateBigSkillVisibility(_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight)
    _SP.Logger.Log("c_UMG_Head_Mobile:UpdateBigSkillData self.SlotIndex = " .. tostring(self.SlotIndex) .. " self.RoleIndex = " .. tostring(self.RealIndex) .. " CurValue = " .. tostring(CurValue) .. " MaxValue = " .. tostring(MaxValue) .. " CanUseSkill = " .. tostring(CanUseSkill))
  end
end

function c_UMG_Head_Mobile:UpdateImageChangeShow(IsFight)
  local IsShow = self:CanReleaseAdmission() and IsFight and not self.IsDead
  self.WidgetBP.Overlay_Change:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Head_Mobile:UpdateBigSkillVisibility(IsFight)
  local IsShow = self.CanUseSkill and IsFight and not self:IsWantedPoster()
  self.WidgetBP.Image_SkillBg:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.BigSkill_Activate:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Head_Mobile:UpdateSwitchCoolDown(CurTime, MaxTime)
  if not self.CharacterOperatorSystem then
    return
  end
  if not (CurTime and MaxTime) or CurTime < 0 or MaxTime <= 0 then
    return
  end
  local bShowCD = CurTime > 0 and self.RealIndex ~= self.CharacterOperatorSystem:GetCurRoleIndex()
  local CDPercent = bShowCD and CurTime / MaxTime or 0
  local NewTimeStr = bShowCD and tonumber(string.format("%.1f", CurTime)) or ""
end

function c_UMG_Head_Mobile:UpdateStaicShow()
  self.WidgetBP.Image_HeadIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  local head_icon_path = self.RoleBaseInfo:GetTeamHeadIcon()
  self.IconLoader:LoadIcon(head_icon_path, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_HeadIcon, "BaseTexture")
end

function c_UMG_Head_Mobile:UpdateDynamicShow()
  if not self.RoleBaseInfo then
    _SP.Logger.LogError("c_UMG_Head_Mobile:UpdateDynamicShow self.RoleBaseInfo is nil")
    return
  end
  if not self.CharacterInfo then
    _SP.Logger.LogError("c_UMG_Head_Mobile:UpdateDynamicShow self.CharacterInfo is nil")
    return
  end
  local TempIconPath = self.PlayerDetailModule:GetCharacterCornerTagIconPath(self.RoleID)
  if TempIconPath then
    self.IconLoader:LoadIcon(TempIconPath, self, self.OnLoadIconFinish, self.WidgetBP.UMG_CornerTag_TempChar, "Img_Tag")
    self.WidgetBP.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local bHas, CurHealth, MaxHealth = self.CharacterInfo:GetCharacterHealthInfo(self.RealIndex - 1)
  if bHas then
    self:UpdateHealthData(CurHealth, MaxHealth, true)
  end
end

function c_UMG_Head_Mobile:IsValidByRoleID(RoleID, IsBanned)
  if nil == RoleID or 0 == RoleID then
    return false
  end
  self.RoleBaseInfo = self.PlayerDetailModule and self.PlayerDetailModule:GetCharacterData(RoleID)
  if not self.RoleBaseInfo then
    _SP.Logger.LogFormat("c_UMG_Head_Mobile:IsValidByRoleID PlayerDetailModule:GetCharacterData nil roleID = %s", RoleID)
    return false
  end
  if IsBanned then
    _SP.Logger.LogFormat("c_UMG_Head_Mobile:IsValidByRoleID IsBanned roleID = %s", RoleID)
    return false
  end
  return true
end

function c_UMG_Head_Mobile:OnLoadIconFinish(IconTexture, Widget, ImageName)
  if not IconTexture then
    _SP.Logger.LogFormat("c_UMG_Head_Mobile:OnLoadIconFinish IconTexture is nil")
    return
  end
  if Widget and Widget[ImageName] then
    Widget[ImageName]:SetBrushFromTexture(IconTexture)
  else
    _SP.Logger.LogFormat("c_UMG_Head_Mobile:OnLoadIconFinish Widget or Widget[%s] is nil", ImageName)
  end
end

function c_UMG_Head_Mobile:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget or not Texture then
    _SP.Logger.LogError("c_UMG_Head_Mobile:OnLoadMaterialIcon ImgWidget or Texture is nil")
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  if not ImgWidgetM then
    _SP.Logger.LogWarn("c_UMG_Head_Mobile:OnLoadMaterialIcon ImgWidget:GetDynamicMaterial is nil")
    return
  end
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
  self.WidgetBP.Image_HeadIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Head_Mobile:IsWantedPoster()
  return _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
end

function c_UMG_Head_Mobile:CanReleaseAdmission()
  if -1 == self.RealIndex then
    return false
  end
  if not self.RoleWeaponSystem then
    return false
  end
  local CurRoleIndex = self.CharacterOperatorSystem and self.CharacterOperatorSystem:GetCurRoleIndex()
  local bCanAdmis, CanAdmisList = self.RoleWeaponSystem:GetCurCanAdmis()
  local IsMainCharacter = CurRoleIndex == self.RealIndex
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    if nil == CanAdmisList then
      return false
    end
    return bCanAdmis and CanAdmisList[self.RealIndex] and not IsMainCharacter
  else
    return bCanAdmis and not IsMainCharacter
  end
end

return c_UMG_Head_Mobile
