local c_UMG_CharacterSkillButtonNewV2_PC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local UltimateBtnState = {
  Default = 0,
  FullEffect = 1,
  CD = 2
}
local UltimateEffectColorResourceNameList = {
  "MI_Click_01",
  "MI_CDover_01",
  "MI_BigSkill_Glow_01",
  "BigSkill_RingLoop_01",
  "BigSkill_LiZi_Loop_01",
  "BigSkill_Ring_Loop_01",
  "Img_Appear_Line_Left_1_01",
  "Img_Appear_Line_Right_1_01",
  "Img_Appear_Line_Left_01",
  "Img_Appear_Line_Right_01",
  "Glow_01",
  "Particle_23_01",
  "Ring_18_01",
  "Ring_24_01",
  "Ring_07_01"
}
local SkillInputButtonInfoList = {
  {
    LogicKeyName = "LK_Key_Q",
    ButtonName = "Btn_Ultimate"
  },
  {LogicKeyName = "LK_Key_E", ButtonName = "Btn_Skill"}
}
local SkillInputTriggerInfoList = {
  {TriggerTypeName = "Pressed"},
  {TriggerTypeName = "Released", IsRelease = true}
}

function c_UMG_CharacterSkillButtonNewV2_PC:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateCD_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_UltimateCD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateMark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Block_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Lock_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_NormalBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_NormalBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_EasyMode_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UltimateCDState = UltimateBtnState.CD
  self.UltimatePercentState = UltimateBtnState.Default
  self.LastUltimatePercentRoleIndex = nil
  self.LastUltimateValueCur = nil
  self.LastUltimateValueMax = nil
  self.bUltimateReadyAnimationPlaying = false
  self.SkillButtonStateInfo = {
    isShowAttack = true,
    isShowStrafe = true,
    isShowUltimate = true,
    isShowExecution = true,
    isShowSprint = true,
    isShowBlock = true,
    isShowAim = true
  }
  self.curRoleSkillStateInfo = {
    true,
    true,
    true
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButton : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButton : PlayerDetailSystem is nil")
    return
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("c_UMG_CharacterSkillButton : RoleManagerModule is nil")
    return
  end
  self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("c_UMG_CharacterSkillButton : CharacterOperatorSystem is nil")
    return
  end
  self.SkillUISubModule = self:GetOtherSubModule("SkillUI")
  if not self.SkillUISubModule then
    _SP.Logger.LogError("c_UMG_CharacterSkillButton : SkillUI SubModule is nil")
    return
  end
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if self.GameSettingSubModule then
    self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  else
    _SP.Logger.LogError("c_UMG_MainHeadList : GameSettingSubModule is nil")
  end
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  self.IsShowExecutionBtn = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IsInEasyMode = false
  self:InitButtonStaticState()
end

function c_UMG_CharacterSkillButtonNewV2_PC:InitButtonStaticState()
  self:SetWidgetLuaBindingValue("Overlay_Execution_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_UltimateCD_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local UltimateMat = self.WidgetBP.Btn_Ultimate.Image_UltimateCD:GetDynamicMaterial()
  if UltimateMat then
    UltimateMat:SetScalarParameterValue("Percent", 0)
  end
  self:SetWidgetLuaBindingLocalizedText("Key_Lock_SPRichTextBlock_Content_Text", 1000012185)
  self:SetWidgetLuaBindingLocalizedText("Key_Block_SPRichTextBlock_Content_Text", 1000012186)
  self:SetWidgetLuaBindingLocalizedText("Key_Dodge_SPRichTextBlock_Content_Text", 1000012187)
  self:SetWidgetLuaBindingLocalizedText("UMG_EasyMode_SPRichTextBlock_Content_Text", 1010300296)
end

function c_UMG_CharacterSkillButtonNewV2_PC:RefreshBindKeyState()
  if self.GameSettingSubModule then
    self:SetWidgetLuaBindingValue("Btn_Skill_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Key_Lock.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ForceLock")))
    self.WidgetBP.Key_Block.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
    self.WidgetBP.Key_Dodge.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("Dodge")))
    self.WidgetBP.Btn_Skill.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
    self.WidgetBP.Btn_Ultimate.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("UltimateSkill")))
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:OnShow()
  self:BindInputEvent()
  self:RefreshBindKeyState()
  self:OnRoleChange()
  if self.IsInEasyMode or 2 == _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.DifficultySelection) then
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:OnHidden()
  self:UnbindInputEvent()
end

function c_UMG_CharacterSkillButtonNewV2_PC:OnRoleChange()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  if self.CurRoleIndex ~= roleIndex then
    self.CurRoleIndex = roleIndex
    self.UltimatePercentState = UltimateBtnState.Default
  end
  self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", self.UltimateCDState == UltimateBtnState.CD and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetUltimateBtnColor()
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetUltimateBtnColor()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleID()
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(roleIndex)
  if not roleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV2_PC:SetUltimateBtnColor GetCharacterData is nil, Index = " .. roleIndex)
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.Collapsed)
    return
  else
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local elementType = roleBaseInfo.Element_Type
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_UltimateCD_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetUltimateEffectResourceColor(elementType)
  self:UpdateSkillIcon()
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetUltimateEffectResourceColor(ElementType)
  local UltimateButton = self.WidgetBP.Btn_Ultimate
  if not UltimateButton then
    return
  end
  for _, ColorResourceName in ipairs(UltimateEffectColorResourceNameList) do
    local ResourceName = string.gsub(ColorResourceName, "_01$", "")
    local Resource = UltimateButton[ResourceName]
    local ColorResourceList = UltimateButton[ColorResourceName]
    if Resource and ColorResourceList and ColorResourceList[ElementType] then
      Resource:SetColorAndOpacity(ColorResourceList[ElementType])
    end
  end
  local CircleHandle = UltimateButton.Par_Circle_Handle
  if CircleHandle then
    local NiagaraComponent = CircleHandle:GetNiagaraComponent()
    if NiagaraComponent then
      NiagaraComponent:SetIntParameter("ElementType", ElementType - 1)
    end
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon()
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon CharacterInfo is nil"))
    return
  end
  local btnIconInfo
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon GetCurrentWeaponIndex %s %s", hasWeapon, WeaponIndex)
  if hasWeapon then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon GetCurRoleID %s", self.CharacterOperatorSystem:GetCurRoleID())
    local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(self.CharacterOperatorSystem:GetCurRoleID())
    if nil ~= roleBaseInfo then
      _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon character_id %s", roleBaseInfo.character_id)
      for _, iconInfo in ipairs(SkillButtonIconTable) do
        if iconInfo.RoleID == roleBaseInfo.character_id and (nil == iconInfo.WeponID or iconInfo.WeponID == WeaponIndex or 99 == WeaponIndex) then
          btnIconInfo = iconInfo
          if iconInfo.IsBanned then
            self.curRoleSkillStateInfo = {
              0 == iconInfo.IsBanned[1],
              0 == iconInfo.IsBanned[2],
              0 == iconInfo.IsBanned[3]
            }
          else
            self.curRoleSkillStateInfo = {
              true,
              true,
              true
            }
          end
          _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon find iconInfo")
          break
        end
      end
    end
  end
  if nil == btnIconInfo then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon btnIconInfo is nil!!!")
    btnIconInfo = SkillButtonIconTable[1]
    self.curRoleSkillStateInfo = {
      true,
      true,
      true
    }
  end
  local CurIconPaths = {}
  CurIconPaths.Strafe = btnIconInfo.IconID[2] and table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    btnIconInfo.PathName,
    "/icon_Skill_",
    btnIconInfo.PathName,
    "_Strafe0",
    tostring(btnIconInfo.IconID[2]),
    ".icon_Skill_",
    btnIconInfo.PathName,
    "_Strafe0",
    tostring(btnIconInfo.IconID[2])
  })
  CurIconPaths.Ultimate = btnIconInfo.IconID[3] and table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    btnIconInfo.PathName,
    "/icon_Skill_",
    btnIconInfo.PathName,
    "_Ultimate0",
    tostring(btnIconInfo.IconID[3]),
    ".icon_Skill_",
    btnIconInfo.PathName,
    "_Ultimate0",
    tostring(btnIconInfo.IconID[3])
  })
  if nil ~= CurIconPaths.Strafe then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon Strafe try LoadIcon %s", CurIconPaths.Strafe)
    self.IconLoader:LoadIcon(CurIconPaths.Strafe, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Skill, "Image_Icon")
  end
  if nil ~= CurIconPaths.Ultimate then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC:UpdateSkillIcon Ultimate try LoadIcon %s", CurIconPaths.Ultimate)
    self.IconLoader:LoadIcon(CurIconPaths.Ultimate, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Ultimate, "Image_Icon")
  end
  self:SyncUltimateReadyAnimation()
  return CurIconPaths
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetSkillButtonBannedState(CharacterInfo)
  local curSkillSystem = self.SkillUISubModule:GetCurrentSkillSystem()
  local CanCastSkillGroupL = true
  if curSkillSystem then
    CanCastSkillGroupL = curSkillSystem:CheckSkillCanBeUsed()
  end
  if self.CanCastSkillGroupL ~= CanCastSkillGroupL then
    if self.curRoleSkillStateInfo[2] and CanCastSkillGroupL then
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_Disable_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_NormalBg01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_RenderOpacity", 1)
    else
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_NormalBg01_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_RenderOpacity", 0.5)
    end
    self.CanCastSkillGroupL = CanCastSkillGroupL
  end
  if self.curRoleSkillStateInfo[3] then
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_NormalBg01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_RenderOpacity", 1)
  else
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_NormalBg01_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_RenderOpacity", 0.5)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  if UltimateValueCur and UltimateValueMax and UltimateValueMax > 0 then
    local RoleIndex = self.CurRoleIndex
    if self.LastUltimatePercentRoleIndex == RoleIndex and self.LastUltimateValueCur == UltimateValueCur and self.LastUltimateValueMax == UltimateValueMax then
      return
    end
    self.LastUltimatePercentRoleIndex = RoleIndex
    self.LastUltimateValueCur = UltimateValueCur
    self.LastUltimateValueMax = UltimateValueMax
    local CurPercent = UltimateValueCur / UltimateValueMax
    if CurPercent >= 1 then
      if self.UltimatePercentState ~= UltimateBtnState.FullEffect then
        self.UltimatePercentState = UltimateBtnState.FullEffect
      end
    elseif self.UltimatePercentState ~= UltimateBtnState.Default then
      self.UltimatePercentState = UltimateBtnState.Default
    end
    self:SyncUltimateReadyAnimation()
    local UltimateMat = self.WidgetBP.Btn_Ultimate.Image_UltimateCD:GetDynamicMaterial()
    if UltimateMat then
      UltimateMat:SetScalarParameterValue("Percent", CurPercent)
    end
    local PercentParticle = self.WidgetBP.Btn_Ultimate.Par_Circle_Handle:GetNiagaraComponent()
    if nil ~= PercentParticle then
      PercentParticle:SetFloatParameter("percentage", CurPercent)
    end
    local UltimateLineVisibility = CurPercent < 1 and 0 ~= CurPercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self.WidgetBP.Btn_Ultimate.Par_Circle_Handle:SetVisibility(UltimateLineVisibility)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  if UltimateCDCur and UltimateCDMax and UltimateCDTime then
    if UltimateCDCur == UltimateCDMax or 0 == UltimateCDCur then
      if self.UltimateCDState == UltimateBtnState.CD then
        self.UltimateCDState = UltimateBtnState.Default
        self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.Collapsed)
        local CDoverWidget = self.WidgetBP.Btn_Ultimate.Skills_CDover
        if CDoverWidget then
          CDoverWidget:PlayAnimation(CDoverWidget.Skill_CDover)
        end
        self:SyncUltimateReadyAnimation()
      end
    else
      if self.UltimateCDState ~= UltimateBtnState.CD then
        self.UltimateCDState = UltimateBtnState.CD
        self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SyncUltimateReadyAnimation()
      end
      local UltimateCDMat = self.WidgetBP.Btn_Ultimate.Image_CD:GetDynamicMaterial()
      if UltimateCDMat then
        UltimateCDMat:SetScalarParameterValue("Percent", 1 - UltimateCDCur / UltimateCDMax)
      end
      self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Time_Text", UltimateCDTime)
    end
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UpdateExecutionPercent(TimePercent)
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetShowExecutionBtn(IsShow)
end

function c_UMG_CharacterSkillButtonNewV2_PC:ShowSkillButtonByState(SkillButtonStateInfo)
  SkillButtonStateInfo = SkillButtonStateInfo or {}
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV2_PC: ShowSkillButtonByState SkillButtonStateInfo isShowAttack %s, isShowStrafe %s, isShowUltimate %s, isShowSprint %s, isShowAim %s, isShowExecution %s", SkillButtonStateInfo.isShowAttack, SkillButtonStateInfo.isShowStrafe, SkillButtonStateInfo.isShowUltimate, SkillButtonStateInfo.isShowSprint, SkillButtonStateInfo.isShowAim, SkillButtonStateInfo.isShowExecution)
  if SkillButtonStateInfo.isShowStrafe and 0 == SkillButtonStateInfo.isShowStrafe then
    self.SkillButtonStateInfo.isShowStrafe = false
  else
    self.SkillButtonStateInfo.isShowStrafe = true
  end
  if SkillButtonStateInfo.isShowUltimate and 0 == SkillButtonStateInfo.isShowUltimate then
    self.SkillButtonStateInfo.isShowUltimate = false
  else
    self.SkillButtonStateInfo.isShowUltimate = true
  end
  if SkillButtonStateInfo.isShowSprint and 0 == SkillButtonStateInfo.isShowSprint then
    self.SkillButtonStateInfo.isShowSprint = false
  else
    self.SkillButtonStateInfo.isShowSprint = true
  end
  if SkillButtonStateInfo.isShowBlock and 0 == SkillButtonStateInfo.isShowBlock then
    self.SkillButtonStateInfo.isShowBlock = false
  else
    self.SkillButtonStateInfo.isShowBlock = true
  end
  if SkillButtonStateInfo.isShowAim and 0 == SkillButtonStateInfo.isShowAim then
    self.SkillButtonStateInfo.isShowAim = false
  else
    self.SkillButtonStateInfo.isShowAim = true
  end
  self:SetSkillButtonShowState()
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetSkillButtonShowState()
  if self.SkillButtonStateInfo.isShowStrafe then
    self:SetWidgetLuaBindingValue("Btn_Skill_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Skill_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowUltimate then
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowSprint then
    self:SetWidgetLuaBindingValue("Key_Dodge_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Key_Dodge_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowBlock then
    self:SetWidgetLuaBindingValue("Key_Block_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Key_Block_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowAim then
    self:SetWidgetLuaBindingValue("Key_Lock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Key_Lock_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UpdateCastSkillState(SkillGroupID)
  if "A" == SkillGroupID then
  elseif "B" == SkillGroupID then
  elseif "D" == SkillGroupID then
  elseif "E" == SkillGroupID then
  elseif "H" == SkillGroupID then
  elseif "G" == SkillGroupID then
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  local InputState = _SP.DataManager.DataEnumTypeConfig.InputState.Fighting
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local InputTriggerType = UE.ESPInputTriggerType
  self.SkillInputBindHandleList = self.SkillInputBindHandleList or {}
  for _, ButtonInfo in ipairs(SkillInputButtonInfoList) do
    for _, TriggerInfo in ipairs(SkillInputTriggerInfoList) do
      local BindHandleKey = ButtonInfo.LogicKeyName .. TriggerInfo.TriggerTypeName
      if not self.SkillInputBindHandleList[BindHandleKey] then
        local ButtonName = ButtonInfo.ButtonName
        local IsRelease = TriggerInfo.IsRelease
        local BindHandle = InputSys:BindLogicKeyClickEvent(InputState, InputLogicKey[ButtonInfo.LogicKeyName], InputTriggerType[TriggerInfo.TriggerTypeName], self, function(Controller)
          if IsRelease then
            Controller:ShowKeyReleaseAnimation(ButtonName)
          else
            Controller:ShowKeyClickAnimation(ButtonName)
          end
        end)
        if BindHandle then
          self.SkillInputBindHandleList[BindHandleKey] = BindHandle
        end
      end
    end
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  if not self.SkillInputBindHandleList then
    return
  end
  for _, BindHandle in pairs(self.SkillInputBindHandleList) do
    InputSys:UnBindLogicKeyEvent(BindHandle)
  end
  self.SkillInputBindHandleList = nil
end

function c_UMG_CharacterSkillButtonNewV2_PC:ShowKeyClickAnimation(ButtonName)
  local ButtonWidget = self.WidgetBP[ButtonName]
  if not ButtonWidget then
    return
  end
  if "Btn_Ultimate" == ButtonName and not self:CanExecuteUltimateSkill() then
    self:PlayButtonAnimation(ButtonWidget, "Unusable_In")
    return
  end
  if "Btn_Skill" == ButtonName and (not self.curRoleSkillStateInfo or self.curRoleSkillStateInfo[2] ~= false) then
    local curSkillSystem = self.SkillUISubModule:GetCurrentSkillSystem()
    if curSkillSystem and not curSkillSystem:CheckSkillCanBeUsed(true) then
      self:PlayButtonAnimation(ButtonWidget, "Unusable_In")
      return
    end
  end
  local WidgetBP = ButtonWidget.Skills_Click
  if not WidgetBP then
    return
  end
  self:StopButtonAnimation(WidgetBP, "Unusable_In")
  self:PlayButtonAnimation(WidgetBP, "Skill_Click")
  local AnimationParams = {NumLoopsToPlay = 0, RestoreState = true}
  ButtonWidget.Panel_LongPress:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayButtonAnimation(ButtonWidget, "Longpress", AnimationParams)
end

function c_UMG_CharacterSkillButtonNewV2_PC:ShowKeyReleaseAnimation(ButtonName)
  local ButtonWidget = self.WidgetBP[ButtonName]
  if not ButtonWidget then
    return
  end
  ButtonWidget.Panel_LongPress:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:StopButtonAnimation(ButtonWidget, "Longpress")
end

function c_UMG_CharacterSkillButtonNewV2_PC:CanExecuteUltimateSkill()
  if self.curRoleSkillStateInfo and self.curRoleSkillStateInfo[3] == false then
    return false
  end
  if not self.UltimateCDState then
    return false
  end
  if self.UltimateCDState == UltimateBtnState.CD then
    return false
  end
  return self.UltimatePercentState == UltimateBtnState.FullEffect
end

function c_UMG_CharacterSkillButtonNewV2_PC:SyncUltimateReadyAnimation()
  local bCanExecuteUltimate = self:CanExecuteUltimateSkill()
  if bCanExecuteUltimate then
    if not self.bUltimateReadyAnimationPlaying then
      self.bUltimateReadyAnimationPlaying = true
      self.WidgetBP.Btn_Ultimate.Panel_VX:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Btn_Ultimate.VXF_Loop:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Btn_Ultimate.Image_Ultimate_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Btn_Ultimate:PlayAnimation(self.WidgetBP.Btn_Ultimate.BigSkill_Alright)
    end
  elseif self.bUltimateReadyAnimationPlaying then
    self.bUltimateReadyAnimationPlaying = false
    self.WidgetBP.Btn_Ultimate:StopAnimation(self.WidgetBP.Btn_Ultimate.BigSkill_Alright)
    self.WidgetBP.Btn_Ultimate.Panel_VX:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Ultimate.VXF_Loop:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Ultimate.Image_Ultimate_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:PlayButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
  if not ButtonWidget then
    return
  end
  local Args = {
    WidgetBP = ButtonWidget,
    AnimationName = AnimationName,
    AnimationParams = AnimationParams
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_CharacterSkillButtonNewV2_PC:StopButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
  if not ButtonWidget then
    return
  end
  local Args = {
    WidgetBP = ButtonWidget,
    AnimationName = AnimationName,
    AnimationParams = AnimationParams
  }
  self:StopUserWidgetAnimation(Args)
end

function c_UMG_CharacterSkillButtonNewV2_PC:ShowLockPressed()
end

function c_UMG_CharacterSkillButtonNewV2_PC:MatchKeyImg(keyName, needPress)
  local parts = {}
  if "None" == keyName then
    parts[1] = ""
  elseif needPress then
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "_Press"
    parts[4] = "\"/>"
  else
    parts[1] = "<img id=\""
    parts[2] = keyName
    parts[3] = "\"/>"
  end
  return table.concat(parts)
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetVMValueHere(VM_Key, VM_Val)
  if self.ViewModel[VM_Key] ~= VM_Val then
    self:SetWidgetLuaBindingValue(VM_Key, VM_Val)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:OnLoadSkillIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName]:SetBrushFromTexture(Texture, false)
end

function c_UMG_CharacterSkillButtonNewV2_PC:SetEasyModeIconVisible(bVisibility)
  if bVisibility then
    self.IsInEasyMode = true
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.IsInEasyMode = false
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV2_PC:AddBarWidget(Widget)
  self.WidgetBP.Btn_Ultimate.Overlay_UltimateCustom:AddChild(Widget)
end

return c_UMG_CharacterSkillButtonNewV2_PC
