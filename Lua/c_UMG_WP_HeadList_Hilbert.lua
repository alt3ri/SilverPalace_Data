local c_UMG_WP_HeadList_Hilbert = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HeadList_Hilbert:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HeadListItem04_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem04_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem03_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem03_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HeadListItem02_Image_HeadIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HeadListItem02_Image_SkillBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailModule then
    self.TeamDataSystem = self.PlayerDetailModule:GetSubModuleSystem("TeamData")
    self.OnCharacterOverrideApplyHandle = self.PlayerDetailModule:RegisterCharacterOverrideApplyDelegate(self, self.OnCharacterOverrideApply)
    if self.TeamDataSystem then
      self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
    end
    self.BindTeamRoleCreatedID = self.PlayerDetailModule:RegisterOnTeamRoleCreated(self, self.OnTeamRoleCreated)
  end
  self.bIsWantedPoster = _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
  if self.bIsWantedPoster then
    self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
    self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  end
  local UIControllerModule = self:GetOtherSubModule("CommonUISubModule")
  if UIControllerModule then
    self.RoleWeaponSystem = UIControllerModule:GetSubModuleSystem("RoleWeapon")
    if self.RoleWeaponSystem then
      self.BindWeaponAdmisChangeID = self.RoleWeaponSystem:RegisterWeaponAdmisChange(self, self.UpdateChangeSkillState)
    end
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  _SP.Logger.Log("c_UMG_WP_HeadList_Hilbert:OnInitialize()")
end

function c_UMG_WP_HeadList_Hilbert:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.PlayerDetailModule then
    if self.BindTeamRoleCreatedID then
      self.PlayerDetailModule:UnRegisterOnTeamRoleCreated(self.BindTeamRoleCreatedID)
      self.BindTeamRoleCreatedID = nil
    end
    if self.OnCharacterOverrideApplyHandle then
      self.PlayerDetailModule:UnRegisterCharacterOverrideApplyDelegate(self.OnCharacterOverrideApplyHandle)
      self.OnCharacterOverrideApplyHandle = nil
    end
  end
  if self.TeamDataSystem and self.OnActiveTeamChangeHandle then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
    self.OnActiveTeamChangeHandle = nil
  end
  if self.RoleWeaponSystem and self.BindWeaponAdmisChangeID then
    self.RoleWeaponSystem:UnRegisterWeaponAdmisChange(self.BindWeaponAdmisChangeID)
    self.BindWeaponAdmisChangeID = nil
  end
  _SP.Logger.Log("c_UMG_WP_HeadList_Hilbert:OnUnInitialize()")
end

function c_UMG_WP_HeadList_Hilbert:OnShow()
  self:RefreshWPTeamList()
  _SP.Logger.Log("c_UMG_WP_HeadList_Hilbert:OnShow()")
end

function c_UMG_WP_HeadList_Hilbert:OnHidden()
  _SP.Logger.Log("c_UMG_WP_HeadList_Hilbert:OnHidden()")
end

function c_UMG_WP_HeadList_Hilbert:OnTeamRoleCreated()
  self:RefreshWPTeamList()
end

function c_UMG_WP_HeadList_Hilbert:OnActiveTeamChange()
  self:RefreshWPTeamList()
end

function c_UMG_WP_HeadList_Hilbert:OnCharacterOverrideApply()
  self:RefreshWPTeamList()
end

function c_UMG_WP_HeadList_Hilbert:UpdateChangeSkillState()
  self:UpdateWPTeamList(false)
end

function c_UMG_WP_HeadList_Hilbert:RefreshWPTeamList()
  self:UpdateWPTeamList(true)
end

function c_UMG_WP_HeadList_Hilbert:UpdateWPTeamList(bRefreshHead)
  if not self.bIsWantedPoster then
    return
  end
  local WantedPosterID = self.WantedPosterGameplayModule and self.WantedPosterGameplayModule:GetWantedPosterID() or 0
  local CurrentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, WantedPosterID) or {}
  if 0 == _SP.CountOfTableValue(CurrentTeamList) then
    _SP.Logger.LogError("c_UMG_WP_HeadList_Hilbert:UpdateWPTeamList CurrentTeamList is empty")
    return
  end
  if not CurrentTeamList[1] or 0 == CurrentTeamList[1] then
    _SP.Logger.LogError("c_UMG_WP_HeadList_Hilbert:UpdateWPTeamList CurrentTeamList[1] is empty or 0")
    return
  end
  local RealIndex = 1
  for SlotIndex = 2, 4 do
    local RoleID = CurrentTeamList[SlotIndex]
    if RoleID and 0 ~= RoleID then
      RealIndex = RealIndex + 1
      if bRefreshHead then
        self:UpdateHeadShowByRoleID(RoleID, SlotIndex)
        self:SetWidgetLuaBindingValue(table.concat({
          "Overlay_Head0",
          SlotIndex,
          "_Visibility"
        }), UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self:UpdateSkillTips(RealIndex, SlotIndex)
    elseif bRefreshHead then
      self:SetWidgetLuaBindingValue(table.concat({
        "Overlay_Head0",
        SlotIndex,
        "_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_WP_HeadList_Hilbert:UpdateHeadShowByRoleID(RoleID, SlotIndex)
  local RoleBaseInfo = self.PlayerDetailModule and self.PlayerDetailModule:GetCharacterData(RoleID)
  if not RoleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert:UpdateHeadShowByRoleID RoleBaseInfo is nil , RoleID =", tostring(RoleID))
    return
  end
  local HeadItemWidget = self.WidgetBP["HeadListItem0" .. SlotIndex]
  if HeadItemWidget then
    local HeadPath = RoleBaseInfo:GetTeamHeadIcon()
    self.IconLoader:LoadIcon(HeadPath, self, self.OnLoadMaterialIcon, HeadItemWidget.Image_HeadIcon, "BaseTexture")
  end
end

function c_UMG_WP_HeadList_Hilbert:UpdateSkillTips(RealIndex, SlotIndex)
  local ImageSkillBgName = "HeadListItem0" .. tostring(SlotIndex) .. "_Image_SkillBg_Visibility"
  local HeadOpacityName = "HeadListItem0" .. tostring(SlotIndex) .. "_Image_HeadIcon_RenderOpacity"
  local IsActive = self:CanReleaseAdmission(RealIndex)
  self:SetWidgetLuaBindingValue(ImageSkillBgName, IsActive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue(HeadOpacityName, IsActive and 1 or 0.5)
end

function c_UMG_WP_HeadList_Hilbert:CanReleaseAdmission(RealIndex)
  if not self.RoleWeaponSystem then
    return false
  end
  local CurRoleIndex = self.CharacterOperatorSystem and self.CharacterOperatorSystem:GetCurRoleIndex()
  local bCanAdmis, CanAdmisList = self.RoleWeaponSystem:GetCurCanAdmis()
  local IsMainCharacter = CurRoleIndex == RealIndex
  if _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    if nil == CanAdmisList then
      return false
    end
    return bCanAdmis and CanAdmisList[RealIndex] and not IsMainCharacter
  end
  return false
end

function c_UMG_WP_HeadList_Hilbert:FindMobileHeadBySlotIndex(SlotIndex)
  if 1 == SlotIndex then
    _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert:FindMobileHeadBySlotIndex SlotIndex == 1")
    return
  end
  return self.WidgetBP and self.WidgetBP["HeadBtn0" .. SlotIndex] or nil
end

function c_UMG_WP_HeadList_Hilbert:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget or not Texture then
    _SP.Logger.LogError("c_UMG_WP_HeadList_Hilbert:OnLoadMaterialIcon ImgWidget or Texture is nil")
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  if not ImgWidgetM then
    _SP.Logger.LogWarn("c_UMG_WP_HeadList_Hilbert:OnLoadMaterialIcon ImgWidget:GetDynamicMaterial is nil")
    return
  end
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

return c_UMG_WP_HeadList_Hilbert
