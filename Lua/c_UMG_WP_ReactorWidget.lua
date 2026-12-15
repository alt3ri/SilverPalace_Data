local c_UMG_WP_ReactorWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_ReactorWidget:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Bg_Pc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Ring_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Par_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Activate_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_NoWar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Bg_War_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_NumberSate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_NumberSate_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Img_Flower_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:InitPlatformDiff()
  self:InitProgressConfig()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.ReactorSystem = self.ParentSubModule.SubSystems.WPReactorSystem
  if self.ReactorSystem then
    self.ReactorSystem.OnReactorEnergyFull:Bind(self, self.OnReactorEnergyFull)
    self.ReactorSystem.OnElementChange:Bind(self, self.OnElementChange)
  else
    _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget:OnInitialize ReactorSystem is nil")
  end
  self.RoleWeaponSystem = self.ParentSubModule.SubSystems.RoleWeapon
  if self.RoleWeaponSystem then
    self.BindWeaponAdmisChangeID = self.RoleWeaponSystem:RegisterWeaponAdmisChange(self, self.UpdateAdmissionState)
  else
    _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget : RoleWeaponSystem is nil")
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  else
    _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget : RoleManagerModule is nil")
  end
  self.CharacterInfoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.CurMaxValue = 0
  self.CurSumValue = 0
  self.IsCanUse = false
  self.BeginSumValue = 0
  self.BeginMaxValue = 0
  self.bUseBeginValue = false
  self.GuideModule = self:GetOtherSubModule("Guide")
  if not self.GuideModule then
    _SP.Logger.LogWarn("c_UMG_WP_ReactorWidget : GuideModule is nil")
  else
    self.GuideStartHandle = self.GuideModule:RegisterGuideStartDelegate(self, self.GuideStart)
    self.GuideStopHandle = self.GuideModule:RegisterGuideStopDelegate(self, self.GuideStop)
  end
  self.SkillTimes = -1
  self:SetWidgetLuaBindingValue("WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_ReactorWidget:OnUnInitialize()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
  end
  if self.ReactorSystem then
    self.ReactorSystem.OnReactorEnergyFull:UnBind()
    self.ReactorSystem.OnElementChange:UnBind()
  end
  if self.RoleWeaponSystem and self.BindWeaponAdmisChangeID then
    self.RoleWeaponSystem:UnRegisterWeaponAdmisChange(self.BindWeaponAdmisChangeID)
    self.BindWeaponAdmisChangeID = nil
  end
  self.ReactorBarMat = nil
  if self.GuideStartHandle then
    self.GuideModule:UnRegisterGuideStartDelegate(self.GuideStartHandle)
    self.GuideStartHandle = nil
  end
  if self.GuideStopHandle then
    self.GuideModule:UnRegisterGuideStopDelegate(self.GuideStopHandle)
    self.GuideStopHandle = nil
  end
end

function c_UMG_WP_ReactorWidget:InitPlatformDiff()
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_Pc_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Img_Flower_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_ReactorWidget:OnShow()
  _SP.Logger.Log("c_UMG_WP_ReactorWidget:OnShow, IsFightStatus:" .. tostring(self:IsFightStatus()))
  self:PlayAnimation("Common_In_pc")
  self.SkillTimes = -1
  if self.bUseBeginValue then
    self.CurSumValue = self.BeginSumValue
    self.CurMaxValue = self.BeginMaxValue
  elseif self.ReactorSystem then
    self.CurSumValue, self.CurMaxValue = self.ReactorSystem:OnGetReactorCurSumValue()
  end
  self:SetReactorProgress(self.CurSumValue or 0, self.CurMaxValue or 0)
  self:ResetByFightStatus(self:IsFightStatus())
end

function c_UMG_WP_ReactorWidget:OnHidden()
  _SP.Logger.Log("c_UMG_WP_ReactorWidget:OnHidden")
  local AnimActivate = self.WidgetBP and self.WidgetBP.Anim_Activate
  if AnimActivate then
    self.WidgetBP:PlayAnimation(AnimActivate, AnimActivate:GetEndTime(), 1, 0, 1, false)
  end
  self:PlayAnimation("Common_Out_pc")
  if self.LvUpAnimationName and self.WidgetBP[self.LvUpAnimationName] then
    self.WidgetBP:SetAnimationCurrentTime(self.WidgetBP[self.LvUpAnimationName], 0)
    self.LvUpAnimationName = nil
  end
end

function c_UMG_WP_ReactorWidget:InitProgressConfig()
  self.ProgressConfig = {
    SegmentCount = 1,
    PercentCalculator = self.CalcSingleSegmentPercent,
    SetProgressBarMaterial = self.DoWantedPosterProgressBar,
    IsCanUseSkill = self.IsCanUseSkillWantedPoster,
    PlayLevelUpAnimation = self.PlayWantedPosterLevelUpAnimation
  }
end

function c_UMG_WP_ReactorWidget:GetProgressDisplayConfig()
  return self.ProgressConfig
end

function c_UMG_WP_ReactorWidget:OnReactorEnergyFull()
  local AnimActivate = self.WidgetBP and self.WidgetBP.Anim_Activate
  if AnimActivate then
    self.WidgetBP:PlayAnimation(AnimActivate)
  end
end

function c_UMG_WP_ReactorWidget:OnElementChange(SumValue, MaxValue)
  if not SumValue or MaxValue <= 0 then
    _SP.Logger.LogError("c_UMG_WP_ReactorWidget:OnElementChange invalid value, SumValue or MaxValue invalid")
    return
  end
  if SumValue == self.CurSumValue and MaxValue == self.CurMaxValue then
    return
  end
  self:SetReactorProgress(SumValue, MaxValue)
  self.CurSumValue = SumValue
  self.CurMaxValue = MaxValue
end

function c_UMG_WP_ReactorWidget:CalcMultiSegmentPercent(SumValue, maxValue, Config)
  local SegmentCount = Config.SegmentCount or 3
  local SegmentValue = maxValue / SegmentCount
  if maxValue <= SumValue then
    return 1
  end
  return SumValue % SegmentValue / SegmentValue
end

function c_UMG_WP_ReactorWidget:CalcSingleSegmentPercent(SumValue, maxValue, Config)
  return SumValue / maxValue
end

function c_UMG_WP_ReactorWidget:DoDefalutProgressBar(Level)
  local DefaultLevel = self:IsFightStatus() and Level or 0
  local StyleIndex
  if DefaultLevel >= 3 then
    StyleIndex = 3
  elseif DefaultLevel >= 1 then
    StyleIndex = 2
  else
    StyleIndex = 1
  end
  local IconPaths = self.ParentSubModule.SubModuleConfig.ProgressBarIconPaths
  local Index = math.min(StyleIndex, #IconPaths)
  self.IconLoader:LoadIcon(IconPaths[Index], self, self.OnLoadIconFinish, "Img_ProgressBar", true, true)
end

function c_UMG_WP_ReactorWidget:DoWantedPosterProgressBar(Level)
  local StyleIndex = 3
  local IconPath = self.ParentSubModule.SubModuleConfig.ProgressBarIconPaths[StyleIndex]
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIconFinish, "Img_ProgressBar", true, true)
end

function c_UMG_WP_ReactorWidget:TryUpdateAdmissionState()
  if self.RoleWeaponSystem then
    local CanAdmis, CanAdmisList = self.RoleWeaponSystem:GetCurCanAdmis()
    self:UpdateAdmissionState(CanAdmis, CanAdmisList)
  end
end

function c_UMG_WP_ReactorWidget:UpdateAdmissionState(bCanAdmis, CanAdmisList)
  local Config = self:GetProgressDisplayConfig()
  local IsCanUse = Config.IsCanUseSkill(self, bCanAdmis, CanAdmisList) and self:IsFightStatus()
  if self.IsCanUse == IsCanUse then
    return
  end
  self.IsCanUse = IsCanUse
  local VisValue = IsCanUse and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Img_Activate_Ring_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Img_Activate_Glow_Visibility", VisValue)
  self:SetWidgetLuaBindingValue("Img_Activate_Par_Visibility", VisValue)
end

function c_UMG_WP_ReactorWidget:IsCanUseSkillNormal(bCanAdmis, CanAdmisList)
  local IsCanShow = true
  return bCanAdmis and IsCanShow
end

function c_UMG_WP_ReactorWidget:IsCanUseSkillWantedPoster(bCanAdmis, CanAdmisList)
  return false
end

function c_UMG_WP_ReactorWidget:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS, fromState.EWS)
end

function c_UMG_WP_ReactorWidget:ShowByWorldState(CurWorldState, OldWorldState)
  if OldWorldState == UE.EWorldState.EWS_Fight then
    _SP.Logger.Log("c_UMG_WP_ReactorWidget:ShowByWorldState OldWorldState == UE.EWorldState.EWS_Fight")
    self:ResetByFightStatus(false)
  elseif CurWorldState == UE.EWorldState.EWS_Fight then
    _SP.Logger.Log("c_UMG_WP_ReactorWidget:ShowByWorldState CurWorldState == UE.EWorldState.EWS_Fight")
    self:ResetByFightStatus(true)
    self:SetReactorProgress(self.CurSumValue or 0, self.CurMaxValue or 0)
  end
end

function c_UMG_WP_ReactorWidget:ResetByFightStatus(IsFightStatus)
  self:UpdateFightAnimation(IsFightStatus)
  self:UpdateFightStatusContext(IsFightStatus)
end

function c_UMG_WP_ReactorWidget:UpdateFightAnimation(bInFight)
  local animationName = bInFight and "Battle_In" or "Battle_Out"
  self.WidgetBP:StopAnimation(self.WidgetBP.Battle_In)
  self.WidgetBP:StopAnimation(self.WidgetBP.Battle_Out)
  self.WidgetBP:PlayAnimation(self.WidgetBP[animationName])
end

function c_UMG_WP_ReactorWidget:UpdateFightStatusContext(IsFightStatus)
  self:TryUpdateAdmissionState()
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_War_Visibility", IsFightStatus and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CanvasPanel_Bg_NoWar_Visibility", IsFightStatus and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_ReactorWidget:SetReactorProgress(SumValue, MaxValue)
  SumValue = SumValue or 0
  MaxValue = MaxValue or 0
  local fillPercent = 0
  local Config = self:GetProgressDisplayConfig()
  if MaxValue > 0 then
    fillPercent = Config.PercentCalculator(self, SumValue, MaxValue, Config)
  end
  local ReactorBarMat = self:GetProgressBarDynamicMaterial()
  if ReactorBarMat then
    ReactorBarMat:SetScalarParameterValue("LiquidHeight", fillPercent)
    ReactorBarMat:SetScalarParameterValue("LiquidAnimateControl", 0)
  end
  if not self:IsFightStatus() then
    self:SetWidgetLuaBindingValue("WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local CurSkillTimes = -1
  if SumValue >= MaxValue - 0.01 then
    CurSkillTimes = 1
  elseif SumValue * 2 >= MaxValue - 0.01 then
    CurSkillTimes = 0
  end
  if CurSkillTimes ~= self.SkillTimes then
    if CurSkillTimes < 0 then
      self:SetWidgetLuaBindingValue("WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("WidgetSwitcher_NumberSate_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("WidgetSwitcher_NumberSate_ActiveWidgetIndex", CurSkillTimes)
    end
    self.SkillTimes = CurSkillTimes
  end
end

function c_UMG_WP_ReactorWidget:IsFightStatus()
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  return CurrentWorldState == UE.EWorldState.EWS_Fight
end

function c_UMG_WP_ReactorWidget:OnLoadIconFinish(TargetTexture, WidgetName, IsDynMat, IsProgressBar)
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

function c_UMG_WP_ReactorWidget:GetProgressBarDynamicMaterial()
  if not self.ReactorBarMat then
    self.ReactorBarMat = self.WidgetBP.Img_ProgressBar:GetDynamicMaterial()
  end
  return self.ReactorBarMat
end

function c_UMG_WP_ReactorWidget:CountActiveRoleNum()
  if not self.CharacterInfoSystem then
    return 0
  end
  local ActiveRoleNum = 0
  for i = 1, 4 do
    local bHas, curHealth, _ = self.CharacterInfoSystem:GetCharacterHealthInfo(i - 1)
    if bHas and curHealth and curHealth >= 1 then
      ActiveRoleNum = ActiveRoleNum + 1
    end
  end
  return ActiveRoleNum
end

function c_UMG_WP_ReactorWidget:GuideStart()
  if self.WidgetBP.SPCameraMoveRetainerBox then
    self.WidgetBP.SPCameraMoveRetainerBox:SetRetainerEffectEnabled(false)
  end
end

function c_UMG_WP_ReactorWidget:GuideStop()
  if self.WidgetBP.SPCameraMoveRetainerBox then
    self.WidgetBP.SPCameraMoveRetainerBox:SetRetainerEffectEnabled(true)
  end
end

function c_UMG_WP_ReactorWidget:SetUseBeginValue(bUseBeginValue)
  self.bUseBeginValue = bUseBeginValue
  if not bUseBeginValue then
    self.BeginSumValue = self.CurSumValue
    self.BeginMaxValue = self.CurMaxValue
  end
end

return c_UMG_WP_ReactorWidget
