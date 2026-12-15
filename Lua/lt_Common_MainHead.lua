local lt_Common_MainHead = {}

function lt_Common_MainHead:OnConstruct(UseController, WidgetBP, Index)
  if not UseController or not WidgetBP then
    _SP.Logger.LogError("lt_Common_MainHead:OnConstruct UseController or WidgetBP is nil")
    return
  end
  self.UseController = UseController
  self.WidgetBP = WidgetBP
  self.SlotIndex = Index
  self.RoleIndex = -1
  self.IsDead = false
  self.CanUseSkill = false
  self:UpdateUltimateVisbility(_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight)
  self.PlayerDetailModule = self.UseController:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailModule then
    _SP.Logger.LogWarn("lt_Common_MainHead:OnConstruct self.PlayerDetailModule is nil")
    return
  end
  self.GameSettingSubModule = self.UseController:GetOtherSubModule("GameSettingSubModule")
  if not self.GameSettingSubModule then
    _SP.Logger.LogWarn("lt_Common_MainHead:OnConstruct self.GameSettingSubModule is nil")
    return
  end
  local RoleManagerModule = self.UseController:GetOtherSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogWarn("lt_Common_MainHead : RoleManagerModule is nil")
    return
  end
  self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogWarn("lt_Common_MainHead:OnConstruct self.CharacterOperatorSystem is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(UseController.WidgetName)
  self:OnInitializeContext()
end

function lt_Common_MainHead:OnInitializeContext()
  local ButtonVisibility = UE.ESlateVisibility.Collapsed
  local SelelctVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.CanvasPanel_Light:SetVisibility(SelelctVisibility)
  self.WidgetBP.Button_HeadItem:SetVisibility(ButtonVisibility)
  self:SetEmptyRenderOpacity(_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight)
  self.WidgetBP.CanvasPanel_Light:SetRenderTransformAngle((1 - self.SlotIndex) * 90 % 360)
end

function lt_Common_MainHead:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.UseController = nil
  self.WidgetBP = nil
  self.RoleBaseInfo = nil
  self.RoleIndex = nil
  self.SlotIndex = nil
  self.CharacterOperatorSystem = nil
  self.PlayerDetailModule = nil
  self.GameSettingSubModule = nil
  _SP.Logger.Log("lt_Common_MainHead:OnDestroy")
end

function lt_Common_MainHead:SetEmptyState()
  self.WidgetBP.WidgetSwitcher_Head:SetActiveWidgetIndex(1)
  self.WidgetBP.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function lt_Common_MainHead:UpdateHeadIcon()
  if self.RoleBaseInfo == nil then
    return
  end
  local head_icon_path = self.RoleBaseInfo:GetTeamHeadIcon()
  self.IconLoader:LoadIcon(head_icon_path, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_Select_HeadIcon, "BaseTexture")
  self.IconLoader:LoadIcon(head_icon_path, self, self.OnLoadMaterialIcon, self.WidgetBP.Image_HeadIcon, "BaseTexture")
end

function lt_Common_MainHead:UpdateStaticContext()
  if not self.RoleBaseInfo then
    _SP.Logger.LogError("lt_Common_MainHead:UpdateStaticContext self.RoleBaseInfo is nil")
    return
  end
  self.WidgetBP.Image_HeadIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Image_Select_HeadIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateHeadIcon()
  self.WidgetBP.TextBlock_CD:SetText("")
  local CDWidgetM = self.WidgetBP.Image_CD:GetDynamicMaterial()
  if CDWidgetM then
    CDWidgetM:SetScalarParameterValue("Percent", 0)
  end
  self:UpdateKeySetting()
end

function lt_Common_MainHead:UpdateDynamicContext()
  if not self.RoleBaseInfo then
    _SP.Logger.LogError("lt_Common_MainHead:UpdateDynamicContext self.RoleBaseInfo is nil")
    return
  end
  local TempIconPath = self.PlayerDetailModule:GetCharacterCornerTagIconPath(self.RoleID)
  if TempIconPath then
    self.IconLoader:LoadIcon(TempIconPath, self, self.OnLoadIconFinish, self.WidgetBP.UMG_CornerTag_TempChar, "Img_Tag")
    self.WidgetBP.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_CornerTag_TempChar:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(self.RoleIndex - 1)
  if bHas then
    self:UpdateHealth(curHealth, maxHealth, nil, true)
  end
  local bHasUltimate, OutMaxValue, OutCurrentValue = CharacterInfo:GetUltimateAmmoDepotByCharacterID(self.RoleID)
  if bHasUltimate then
    self:UpdateUltimateCD(OutCurrentValue, OutMaxValue, true)
  end
end

function lt_Common_MainHead:MoveCornerTagToSlot()
end

function lt_Common_MainHead:HeadItemClickEvent()
  if self.UseController then
    self.UseController:OnClickedHeadItem(self.SlotIndex)
  else
    _SP.Logger.LogFormat("lt_Common_MainHead:HeadItemClickEvent self.UseController or self.UseController.OnHeadItemClicked is nil")
  end
end

function lt_Common_MainHead:UpdateDeathState(IsDead)
  local HeadMaterial = self.WidgetBP.Image_HeadIcon:GetDynamicMaterial()
  if HeadMaterial then
    HeadMaterial:SetScalarParameterValue("Desaturation", IsDead and 1 or 0)
  end
  self:SetVisibilityByBool(self.WidgetBP.TextBlock_CD, not IsDead)
  self:SetVisibilityByBool(self.WidgetBP.Image_CD, not IsDead)
  _SP.Logger.Log("lt_Common_MainHead:UpdateDeathState CanUseSkill = " .. tostring(self.CanUseSkill) .. " SlotIndex = " .. tostring(self.SlotIndex) .. " RoleIndex = " .. tostring(self.RoleIndex) .. " RoleID = " .. tostring(self.RoleID) .. " IsDead = " .. tostring(IsDead))
  self:UpdateUltimateVisbility(_SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight)
  self:SetVisibilityByBool(self.WidgetBP.UMG_InputPrompt, not IsDead)
  self:UpdateOverlayChangeShow()
end

function lt_Common_MainHead:UpdateHealthBar(HpPercent)
  if HpPercent > 0 and HpPercent < 0.05 then
    HpPercent = 0.05
  end
  self.WidgetBP.ProgressBar_Health:SetPercent(HpPercent)
  self.WidgetBP.ProgressBar_HealthRed:SetPercent(HpPercent)
  self.WidgetBP.ProgressBar_Health_Select:SetPercent(HpPercent)
end

function lt_Common_MainHead:UpdateDangerState(IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_BerRed_Loop, IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_Bg_Red_Loop, IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.ProgressBar_HealthRed, IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_Bg_Red, IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.ProgressBar_Health, not IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_Bg, not IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_BerRed_Loop_Select, IsDanger)
  local ColorIndex = IsDanger and 2 or 1
  if self.WidgetBP.BarColor and self.WidgetBP.BarColor[ColorIndex] then
    self.WidgetBP.ProgressBar_Health_Select:SetFillColorAndOpacity(self.WidgetBP.BarColor[ColorIndex])
  end
end

function lt_Common_MainHead:SetRoleID(RoleID, RoleIndex, IsBanned)
  local OldRoleID = self.RoleID
  self.RoleID = RoleID
  self.RoleIndex = RoleIndex
  self.IsBanned = IsBanned
  if not self:IsValidByRoleID(RoleID) then
    return
  end
  if OldRoleID ~= RoleID then
    self:UpdateStaticContext()
  end
  self:UpdateDynamicContext()
end

function lt_Common_MainHead:HideInputKey()
  if self.WidgetBP.Overlay_InputPrompt then
    self.WidgetBP.Overlay_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_Common_MainHead:ShowInputKey()
  if self.WidgetBP.Overlay_InputPrompt then
    self.WidgetBP.Overlay_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function lt_Common_MainHead:SetSelectedIndex(SlotIndex)
  if not self:IsValidByRoleID(self.RoleID) then
    return
  end
  self.WidgetBP.CP_HealthBar_Select:SetVisibility(SlotIndex == self.SlotIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.WidgetSwitcher_Head:SetActiveWidgetIndex(SlotIndex == self.SlotIndex and 2 or 0)
end

function lt_Common_MainHead:UpdateKeySetting()
  if self.GameSettingSubModule then
    self.WidgetBP.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ChangeRole" .. self.SlotIndex)))
  else
    self.WidgetBP.UMG_InputPrompt:NativeSetText("")
  end
end

function lt_Common_MainHead:UpdateOverlayChangeShow()
  local CanAdmis = self.UseController.CanAdmis
  self:SetVisibilityByBool(self.WidgetBP.Overlay_Change, not self.IsDead and CanAdmis)
end

function lt_Common_MainHead:UpdateImageChangeShow(IsShow)
  self:SetVisibilityByBool(self.WidgetBP.Image_Change, IsShow)
end

function lt_Common_MainHead:UpdateHealth(HP, MAXHP, LastHP, IsUpdate)
  if MAXHP <= 0 then
    return
  end
  local HpPercent = HP / MAXHP
  local IsDead = HP < 1
  if self.IsDead ~= IsDead or IsUpdate then
    self.IsDead = IsDead
    self:UpdateDeathState(IsDead)
  end
  local IsDanger = HpPercent <= 0.1 and HpPercent > 0
  self:UpdateDangerState(IsDanger)
  self:UpdateHealthBar(HpPercent)
  self:SetVisibilityByBool(self.WidgetBP.Image_BerRed, IsDead or IsDanger)
  self:SetVisibilityByBool(self.WidgetBP.Image_BerRed_Select, IsDead or IsDanger)
end

function lt_Common_MainHead:UpdateUltimateCD(curCD, maxCD)
  if 0 ~= maxCD then
    local percent = curCD / maxCD
    local CanUseSkill = percent >= 1
    if self.CanUseSkill == CanUseSkill then
      return
    end
    _SP.Logger.Log("lt_Common_MainHead:UpdateUltimateCD self.SlotIndex = " .. self.SlotIndex .. " self.RoleIndex = " .. self.RoleIndex .. " curCD = " .. curCD .. " maxCD = " .. maxCD)
    local IsFight = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight
    if CanUseSkill and IsFight and not self:IsWantedPoster() then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Skill_Activate)
    end
    self.CanUseSkill = CanUseSkill
    self:UpdateUltimateVisbility(IsFight)
  end
end

function lt_Common_MainHead:UpdateUltimateVisbility(IsFight)
  local IsShow = self.CanUseSkill and not self.IsDead and IsFight and not self:IsWantedPoster()
  self:SetVisibilityByBool(self.WidgetBP.Panel_BigSkill_Activate, IsShow)
end

function lt_Common_MainHead:UpdateChangeRoleCD(time, maxTime)
  if not self.CharacterOperatorSystem then
    return
  end
  local bShowCD = time > 0 and self.RoleIndex ~= self.CharacterOperatorSystem:GetCurRoleIndex()
  self:SetVisibilityByBool(self.WidgetBP.Image_CD, bShowCD)
  self:SetVisibilityByBool(self.WidgetBP.TextBlock_CD, bShowCD)
  local CDWidgetM = self.WidgetBP.Image_CD:GetDynamicMaterial()
  if CDWidgetM then
    CDWidgetM:SetScalarParameterValue("Percent", bShowCD and time / maxTime or 0)
    local NewTime = bShowCD and tonumber(string.format("%.1f", time)) or ""
    self.WidgetBP.TextBlock_CD:SetText(NewTime)
  end
end

function lt_Common_MainHead:SetEmptyRenderOpacity(IsFight)
  self.WidgetBP.Image_Empty:SetRenderOpacity(IsFight and 0.6 or 0.3)
end

function lt_Common_MainHead:OnLoadIconFinish(IconTexture, Widget, ImageName)
  if not IconTexture then
    _SP.Logger.LogFormat("lt_Common_MainHead:OnLoadIconFinish IconTexture is nil")
    return
  end
  if Widget and Widget[ImageName] then
    Widget[ImageName]:SetBrushFromTexture(IconTexture)
  else
    _SP.Logger.LogFormat("lt_Common_MainHead:OnLoadIconFinish Widget or Widget[%s] is nil", ImageName)
  end
end

function lt_Common_MainHead:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget or not Texture then
    _SP.Logger.LogError("lt_Common_MainHead:OnLoadMaterialIcon ImgWidget or Texture is nil")
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
  self.WidgetBP.Image_HeadIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Image_Select_HeadIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function lt_Common_MainHead:MatchKeyImg(keyName)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

function lt_Common_MainHead:ConcatUltimateIconPath(characterID)
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Ultimate01.icon_Skill_Munin_Ultimate01"
  end
  for k, v in pairs(SkillButtonIconTable) do
    if v.RoleID == characterID and 1 == v.IconID[3] then
      return table.concat({
        "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
        v.PathName,
        "/icon_Skill_",
        v.PathName,
        "_Ultimate0",
        tostring(v.IconID[3]),
        ".icon_Skill_",
        v.PathName,
        "_Ultimate0",
        tostring(v.IconID[3])
      })
    end
  end
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:ConcatUltimateIconPath failed, pls check C_SkillButtonIconTable RoleID = %s", tostring(characterID))
  return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Ultimate01.icon_Skill_Munin_Ultimate01"
end

function lt_Common_MainHead:IsValidByRoleID(RoleID)
  if nil == RoleID or self.IsBanned then
    self:SetEmptyState()
    return false
  end
  self.RoleBaseInfo = self.PlayerDetailModule and self.PlayerDetailModule:GetCharacterData(RoleID)
  if not self.RoleBaseInfo then
    self:SetEmptyState()
    return false
  end
  return true
end

function lt_Common_MainHead:SetVisibilityByBool(Widget, bShow)
  Widget:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function lt_Common_MainHead:IsWantedPoster()
  return _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
end

return lt_Common_MainHead
