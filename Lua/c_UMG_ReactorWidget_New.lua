local c_UMG_ReactorWidget_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ReactorWidget_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Pc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Ring_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Par_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Act_BeanGlow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ProgressBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_NoWar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_War_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:InitPlatformDiff()
  self.MinShowValue = 0.1
  self.MaxShowValue = 0.97
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CharacterInfoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.ReactorSystem = self.ParentSubModule.SubSystems.ReactorSystem
  self.RoleWeaponSystem = self.ParentSubModule.SubSystems.RoleWeapon
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  end
  self.GuideModule = self:GetOtherSubModule("Guide")
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.ReactorSystem then
    self.ReactorSystem:RegisterOnReactorValueChange(self, self.OnReactorValueChange)
  end
  if self.RoleWeaponSystem then
    self.BindWeaponAdmisChangeID = self.RoleWeaponSystem:RegisterWeaponAdmisChange(self, self.UpdateAdmissionState)
  end
  if self.GuideModule then
    self.GuideStartHandle = self.GuideModule:RegisterGuideStartDelegate(self, self.GuideStart)
    self.GuideStopHandle = self.GuideModule:RegisterGuideStopDelegate(self, self.GuideStop)
  end
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  if self.PlayerDetailModule then
    self.BindTeamRoleCreatedID = self.PlayerDetailModule:RegisterOnTeamRoleCreated(self, self.OnTeamRoleCreated)
    self.TeamDataSystem = self.PlayerDetailModule:GetSubModuleSystem("TeamData")
    if self.TeamDataSystem then
      self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
    end
    self.OnCharacterOverrideApplyHandle = self.PlayerDetailModule:RegisterCharacterOverrideApplyDelegate(self, self.OnCharacterOverrideApply)
  end
  self.CurMaxValue = 0
  self.CurSumValue = 0
  self.IsCanUse = nil
  self.CurrentRoleIndex = self.CharacterOperatorSystem and self.CharacterOperatorSystem:GetCurRoleIndex()
  self:CreateRoleIndexToCharacter()
  self.IconPaths = self.ParentSubModule.SubModuleConfig.ProgressBarIconPaths
  self:SetWidgetLuaBindingValue("Image_Mobile_Visibility", UE.ESlateVisibility.Collapsed)
  _SP.Logger.Log("s_UIController_ReactorSystem_New: c_UMG_ReactorWidget_New:OnInitialize")
end

function c_UMG_ReactorWidget_New:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
  end
  if self.ReactorSystem then
    self.ReactorSystem:UnRegisterOnReactorValueChange()
  end
  if self.RoleWeaponSystem and self.BindWeaponAdmisChangeID then
    self.RoleWeaponSystem:UnRegisterWeaponAdmisChange(self.BindWeaponAdmisChangeID)
    self.BindWeaponAdmisChangeID = nil
  end
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.OnCharacterOverrideApplyHandle then
    self.PlayerDetailModule:UnRegisterCharacterOverrideApplyDelegate(self.OnCharacterOverrideApplyHandle)
    self.OnCharacterOverrideApplyHandle = nil
  end
  if self.PlayerDetailModule then
    self.PlayerDetailModule:UnRegisterOnTeamRoleCreated(self.BindTeamRoleCreatedID)
    self.BindTeamRoleCreatedID = nil
  end
  if self.GuideStartHandle then
    self.GuideModule:UnRegisterGuideStartDelegate(self.GuideStartHandle)
    self.GuideStartHandle = nil
  end
  if self.GuideStopHandle then
    self.GuideModule:UnRegisterGuideStopDelegate(self.GuideStopHandle)
    self.GuideStopHandle = nil
  end
end

function c_UMG_ReactorWidget_New:InitPlatformDiff()
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_Pc_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ReactorWidget_New:OnShow()
  _SP.Logger.Log("c_UMG_ReactorWidget_New:OnShow, IsFightStatus:" .. tostring(self:IsFightStatus()))
  self:PlayAnimation("Common_In_pc")
  local CurSumValue, CurMaxValue = self.ReactorSystem:OnGetReactorCurSumValue()
  self:SetReactorProgress(CurSumValue or 0, CurMaxValue or 0)
  self:SetProgressBarDynamicMaterial(self:IsValueMax(CurSumValue, CurMaxValue))
  self:ResetByFightStatus(self:IsFightStatus())
end

function c_UMG_ReactorWidget_New:OnHidden()
  _SP.Logger.Log("c_UMG_ReactorWidget_New:OnHidden")
  self:PlayAnimation("Common_Out_pc")
end

function c_UMG_ReactorWidget_New:CreateRoleIndexToCharacter()
  self.RoleIndexToChatacterInfo = {}
  local CurrentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentTeamList() or {}
  local RealIndex = 0
  for SlotIndex = 1, 4 do
    local RoleID = CurrentTeamList[SlotIndex]
    if RoleID and 0 ~= RoleID then
      RealIndex = RealIndex + 1
      self.RoleIndexToChatacterInfo[RealIndex] = {RoleID = RoleID, SlotIndex = SlotIndex}
    end
  end
  self.ReactorSystem:UpdateTeamReactorValue()
end

function c_UMG_ReactorWidget_New:OnActiveTeamChange()
  _SP.Logger.Log("s_UIController_ReactorSystem_New: c_UMG_ReactorWidget_New:OnActiveTeamChange")
  self:CreateRoleIndexToCharacter()
end

function c_UMG_ReactorWidget_New:OnTeamRoleCreated()
  _SP.Logger.Log("s_UIController_ReactorSystem_New: c_UMG_ReactorWidget_New:OnTeamRoleCreated")
  self:CreateRoleIndexToCharacter()
end

function c_UMG_ReactorWidget_New:OnCharacterOverrideApply()
  _SP.Logger.Log("s_UIController_ReactorSystem_New: c_UMG_ReactorWidget_New:OnCharacterOverrideApply")
  self:CreateRoleIndexToCharacter()
end

function c_UMG_ReactorWidget_New:OnReactorValueChange(SumValue, MaxValue, RoleIndex, ChangeType)
  if MaxValue <= 0 then
    _SP.Logger.LogError("c_UMG_ReactorWidget_New:OnReactorValueChange ReactorMaxValue <= 0")
    return
  end
  self:SetReactorProgress(SumValue, MaxValue)
  local EReactorChangeType = self.ParentSubModule.SubModuleConfig.EReactorChangeType
  if ChangeType == EReactorChangeType.RoleChanged then
    self.WidgetBP:PlayAnimation("Anim_Refresh")
    self:SetProgressBarDynamicMaterial(self:IsValueMax(SumValue, MaxValue))
  elseif ChangeType == EReactorChangeType.RoleChangedDepleted then
    if self:IsFightStatus() then
      self.WidgetBP:StopAnimation("Anim_Activate")
      self.WidgetBP:PlayAnimation("Anim_Deplete")
    end
    self:SetProgressBarDynamicMaterial(false)
  elseif ChangeType == EReactorChangeType.Activated then
    self.WidgetBP:StopAnimation("Anim_Deplete")
    self.WidgetBP:PlayAnimation(self:IsFightStatus() and "Anim_Activate" or "Activate_BigWorld")
    self:SetProgressBarDynamicMaterial(true)
  elseif ChangeType == EReactorChangeType.Depleted then
    self.WidgetBP:StopAnimation("Anim_Activate")
    self.WidgetBP:PlayAnimation("Anim_Deplete")
    self:SetProgressBarDynamicMaterial(false)
  end
  self:TryUpdateAdmissionState()
end

function c_UMG_ReactorWidget_New:IsValueMax(Value, MaxValue)
  return math.abs(Value - MaxValue) <= 1.0E-4
end

function c_UMG_ReactorWidget_New:TryUpdateAdmissionState()
  if self.RoleWeaponSystem then
    local CanAdmis, CanAdmisList = self.RoleWeaponSystem:GetCurCanAdmis()
    self:UpdateAdmissionState(CanAdmis, CanAdmisList)
  end
end

function c_UMG_ReactorWidget_New:UpdateAdmissionState(bCanAdmis, CanAdmisList)
  local IsCanUse = self:IsCanUseSkillNormal(bCanAdmis, CanAdmisList) and self:IsFightStatus()
  if self.IsCanUse == IsCanUse then
    return
  end
  self.IsCanUse = IsCanUse
  local VisValue = IsCanUse and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Img_Activate_Ring_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Img_Activate_Glow_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Img_Activate_Par_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Img_Act_BeanGlow_Visibility", VisValue)
end

function c_UMG_ReactorWidget_New:IsCanUseSkillNormal(bCanAdmis, CanAdmisList)
  local IsCanShow = true
  return bCanAdmis and IsCanShow
end

function c_UMG_ReactorWidget_New:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS, fromState.EWS)
end

function c_UMG_ReactorWidget_New:ShowByWorldState(CurWorldState, OldWorldState)
  if OldWorldState == UE.EWorldState.EWS_Fight then
    _SP.Logger.Log("c_UMG_ReactorWidget_New:ShowByWorldState OldWorldState == UE.EWorldState.EWS_Fight")
    self:ResetByFightStatus(false)
  elseif CurWorldState == UE.EWorldState.EWS_Fight then
    _SP.Logger.Log("c_UMG_ReactorWidget_New:ShowByWorldState CurWorldState == UE.EWorldState.EWS_Fight")
    self:ResetByFightStatus(true)
  end
end

function c_UMG_ReactorWidget_New:ResetByFightStatus(IsFightStatus)
  self:UpdateFightAnimation(IsFightStatus)
  self:UpdateFightStatusContext(IsFightStatus)
end

function c_UMG_ReactorWidget_New:UpdateFightAnimation(bInFight)
  local animationName = bInFight and "Battle_In" or "Battle_Out"
  self.WidgetBP:StopAnimation(self.WidgetBP.Battle_In)
  self.WidgetBP:StopAnimation(self.WidgetBP.Battle_Out)
  self.WidgetBP:PlayAnimation(self.WidgetBP[animationName])
end

function c_UMG_ReactorWidget_New:UpdateFightStatusContext(IsFightStatus)
  self:TryUpdateAdmissionState()
  self:ShowProgress()
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_War_Visibility", IsFightStatus and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_NoWar_Visibility", IsFightStatus and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ReactorWidget_New:ShowProgress()
  local CurSumValue = self.ReactorSystem:OnGetReactorCurSumValue()
  local IsShowProgress = CurSumValue and CurSumValue > 0 or self:IsFightStatus()
  self:SetWidgetLuaBindingValue("Panel_ProgressBar_Visibility", IsShowProgress and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_ReactorWidget_New:SetReactorProgress(SumValue, MaxValue)
  local fillPercent = 0
  if SumValue and MaxValue and MaxValue > 0 then
    fillPercent = math.max(0, math.min(SumValue / MaxValue, 1))
  end
  local ReactorBarMat = self:GetProgressBarDynamicMaterial()
  if ReactorBarMat then
    ReactorBarMat:SetScalarParameterValue("LiquidHeight", self.MinShowValue + (self.MaxShowValue - self.MinShowValue) * fillPercent)
    ReactorBarMat:SetScalarParameterValue("LiquidAnimateControl", 0)
  end
  self.CurSumValue = SumValue
  self.CurMaxValue = MaxValue
  self:ShowProgress()
end

function c_UMG_ReactorWidget_New:SetProgressBarDynamicMaterial(IsMax)
  local Index = IsMax and 3 or 1
  if self.IconPaths[Index] then
    self.IconLoader:LoadIcon(self.IconPaths[Index], self, self.OnLoadIconFinish, "Img_ProgressBar", true, true)
  end
end

function c_UMG_ReactorWidget_New:IsFightStatus()
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  return CurrentWorldState == UE.EWorldState.EWS_Fight
end

function c_UMG_ReactorWidget_New:OnLoadIconFinish(TargetTexture, WidgetName, IsDynMat, IsProgressBar)
  if not TargetTexture then
    return
  end
  if self.WidgetBP and WidgetName and self.WidgetBP[WidgetName] then
    if not IsDynMat then
      self.WidgetBP[WidgetName]:SetBrushFromTexture(TargetTexture)
    else
      self.WidgetBP[WidgetName]:SetBrushFromMaterial(TargetTexture)
      if IsProgressBar and "Img_ProgressBar" == WidgetName then
        self.ReactorBarMat = nil
        self:SetReactorProgress(self.CurSumValue, self.CurMaxValue)
      end
    end
  end
end

function c_UMG_ReactorWidget_New:GetProgressBarDynamicMaterial()
  if not self.ReactorBarMat then
    self.ReactorBarMat = self.WidgetBP.Img_ProgressBar:GetDynamicMaterial()
  end
  return self.ReactorBarMat
end

function c_UMG_ReactorWidget_New:GuideStart()
  if self.WidgetBP.SPCameraMoveRetainerBox then
    self.WidgetBP.SPCameraMoveRetainerBox:SetRetainerEffectEnabled(false)
  end
end

function c_UMG_ReactorWidget_New:GuideStop()
  if self.WidgetBP.SPCameraMoveRetainerBox then
    self.WidgetBP.SPCameraMoveRetainerBox:SetRetainerEffectEnabled(true)
  end
end

return c_UMG_ReactorWidget_New
