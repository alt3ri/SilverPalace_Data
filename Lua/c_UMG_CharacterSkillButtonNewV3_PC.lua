local c_UMG_CharacterSkillButtonNewV3_PC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SkillButtonPrompt = require("Module/CommonSubModule/SubModule_SkillsButton/Controller/lt_SkillButton_PromptV3")
local UltimateBtnState = {
  Default = 0,
  FullEffect = 1,
  CD = 2
}
local IconOpacity = {Enabled = 1, Disabled = 0.2}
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
local SkillInputStateList = {
  _SP.DataManager.DataEnumTypeConfig.InputState.Fighting,
  _SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuideInFight
}
local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
local PromptCarrierKind = SkillButtonPrompt.CarrierKind
local PromptInputType = SkillButtonPrompt.PromptInputType
local PromptComboAnimNameMap = {
  [PromptInputType.Press] = "Anim_SingleClick",
  [PromptInputType.Hold] = "Anim_Longpress",
  [PromptInputType.Release] = "Anim_Release",
  [PromptInputType.ClickRepeatedly] = "Anim_RapidlyTap"
}
local PromptKeyActionMap = {
  [InputLogicKey.LK_Key_Q] = "UltimateSkill",
  [InputLogicKey.LK_Key_E] = "SelfSkill",
  [InputLogicKey.LK_Key_LeftShift] = "Dodge",
  [InputLogicKey.LK_Key_Mouse0] = "Attack",
  [InputLogicKey.LK_Key_Mouse1] = "StrafeSkill"
}
local PromptCarrierConfig = {
  FixedButtonMap = {
    [InputLogicKey.LK_Key_Q] = "Btn_Ultimate",
    [InputLogicKey.LK_Key_E] = "Btn_Skill"
  },
  FixedKeyMap = {
    [InputLogicKey.LK_Key_LeftShift] = "Key_Dodge",
    [InputLogicKey.LK_Key_Mouse1] = "Key_Block"
  },
  DynamicCarrierList = {
    "Btn_Bentham",
    "Btn_Bentham_Attack"
  }
}
local PromptCountdownIgnoreLogicKeyMap = {
  [InputLogicKey.LK_Key_Q] = true
}

function c_UMG_CharacterSkillButtonNewV3_PC:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Block_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Lock_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_EasyMode_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Skill_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VXF_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Support_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Lock_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VX_Handle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterSkillButton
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
  self.bUltimateIconDimEnabled = true
  self.bSkillIconDimEnabled = false
  self:InitButtonStaticState()
end

function c_UMG_CharacterSkillButtonNewV3_PC:InitButtonStaticState()
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Panel_CD_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local UltimateMat = self.WidgetBP.Btn_Ultimate.Img_CD_Progress:GetDynamicMaterial()
  if UltimateMat then
    UltimateMat:SetScalarParameterValue("Percent", 0)
  end
  self:SetWidgetLuaBindingLocalizedText("Key_Lock_SPRichTextBlock_Content_Text", 1000012185)
  self:SetWidgetLuaBindingLocalizedText("Key_Block_SPRichTextBlock_Content_Text", 1000012186)
  self:SetWidgetLuaBindingLocalizedText("Key_Dodge_SPRichTextBlock_Content_Text", 1000012187)
  self:SetWidgetLuaBindingLocalizedText("UMG_EasyMode_SPRichTextBlock_Content_Text", 1010300296)
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshBindKeyState()
  if self.GameSettingSubModule then
    self:SetWidgetLuaBindingValue("Btn_Skill_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Key_Lock.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ForceLock")))
    self.WidgetBP.Key_Block.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
    self.WidgetBP.Key_Dodge.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("Dodge")))
    self.WidgetBP.Btn_Skill.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
    self.WidgetBP.Btn_Ultimate.UMG_InputPrompt:NativeSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("UltimateSkill")))
    self:RefreshPromptKeyText()
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:OnShow()
  self:ResetResourcePrompt()
  self:BindInputEvent()
  self:RefreshBindKeyState()
  self:OnRoleChange()
  self:RefreshEasyModeVisible()
end

function c_UMG_CharacterSkillButtonNewV3_PC:OnHidden()
  self:UnbindInputEvent()
end

function c_UMG_CharacterSkillButtonNewV3_PC:OnRoleChange()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  if self.CurRoleIndex ~= roleIndex then
    self.CurRoleIndex = roleIndex
    self.UltimatePercentState = UltimateBtnState.Default
  end
  if self.UltimateCDState == UltimateBtnState.CD then
    self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:RefreshUltimateIconOpacity()
  self:SetUltimateBtnColor()
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetUltimateBtnColor()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleID()
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(roleIndex)
  if not roleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC:SetUltimateBtnColor GetCharacterData is nil, Index = " .. roleIndex)
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.Collapsed)
    return
  else
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local elementType = roleBaseInfo.Element_Type
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Img_CD_Progress_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Handle_Glow_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Handle_Dot_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetUltimateEffectResourceColor(elementType)
  self:UpdateSkillIcon()
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetUltimateEffectResourceColor(ElementType)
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
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon()
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon CharacterInfo is nil"))
    return
  end
  local btnIconInfo
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon GetCurrentWeaponIndex %s %s", hasWeapon, WeaponIndex)
  if hasWeapon then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon GetCurRoleID %s", self.CharacterOperatorSystem:GetCurRoleID())
    local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(self.CharacterOperatorSystem:GetCurRoleID())
    if nil ~= roleBaseInfo then
      _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon character_id %s", roleBaseInfo.character_id)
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
          _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon find iconInfo")
          break
        end
      end
    end
  end
  if nil == btnIconInfo then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC:UpdateSkillIcon btnIconInfo is nil!!!")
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
    self.IconLoader:LoadIcon(CurIconPaths.Strafe, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Skill, "Image_Icon")
    self.IconLoader:LoadIcon(CurIconPaths.Strafe, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Skill, "Image_Icon_Disable")
  end
  if nil ~= CurIconPaths.Ultimate then
    self.IconLoader:LoadIcon(CurIconPaths.Ultimate, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Ultimate, "Image_Icon")
    self.IconLoader:LoadIcon(CurIconPaths.Ultimate, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Ultimate, "Image_Icon_Disable")
  end
  self:SyncUltimateReadyAnimation()
  return CurIconPaths
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetSkillButtonBannedState(CharacterInfo)
  if self.curRoleSkillStateInfo[2] == true then
    self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.curRoleSkillStateInfo[3] then
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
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
    self:RefreshUltimateIconOpacity()
    local UltimateMat = self.WidgetBP.Btn_Ultimate.Img_CD_Progress:GetDynamicMaterial()
    if UltimateMat then
      UltimateMat:SetScalarParameterValue("Percent", CurPercent)
    end
    self.WidgetBP.Btn_Ultimate.VX_Handle:SetRenderTransformAngle(CurPercent * 360)
    local UltimateLineVisibility = CurPercent < 1 and 0 ~= CurPercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self:SetWidgetLuaBindingValue("Btn_Ultimate_VX_Handle_Visibility", UltimateLineVisibility)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  if UltimateCDCur and UltimateCDMax and UltimateCDTime then
    if UltimateCDCur == UltimateCDMax or 0 == UltimateCDCur then
      if self.UltimateCDState == UltimateBtnState.CD then
        self.UltimateCDState = UltimateBtnState.Default
        self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.Collapsed)
        self:RefreshUltimateIconOpacity()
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
        self:RefreshUltimateIconOpacity()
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

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateExecutionPercent(TimePercent)
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetShowExecutionBtn(IsShow)
end

function c_UMG_CharacterSkillButtonNewV3_PC:ShowSkillButtonByState(SkillButtonStateInfo)
  SkillButtonStateInfo = SkillButtonStateInfo or {}
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_PC: ShowSkillButtonByState SkillButtonStateInfo isShowAttack %s, isShowStrafe %s, isShowUltimate %s, isShowSprint %s, isShowAim %s, isShowExecution %s", SkillButtonStateInfo.isShowAttack, SkillButtonStateInfo.isShowStrafe, SkillButtonStateInfo.isShowUltimate, SkillButtonStateInfo.isShowSprint, SkillButtonStateInfo.isShowAim, SkillButtonStateInfo.isShowExecution)
  self.SkillButtonStateInfo.isShowStrafe = 0 ~= SkillButtonStateInfo.isShowStrafe
  self.SkillButtonStateInfo.isShowUltimate = 0 ~= SkillButtonStateInfo.isShowUltimate
  self.SkillButtonStateInfo.isShowSprint = 0 ~= SkillButtonStateInfo.isShowSprint
  self.SkillButtonStateInfo.isShowBlock = 0 ~= SkillButtonStateInfo.isShowBlock
  self.SkillButtonStateInfo.isShowAim = 0 ~= SkillButtonStateInfo.isShowAim
  self:SetSkillButtonShowState()
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetSkillButtonShowState()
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
  self:RefreshPromptKeyVisible()
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateResourcePrompt(PromptResultList)
  local bHasData = type(PromptResultList) == "table" and #PromptResultList > 0
  local ActiveAssignList = self.PromptAssignList
  if not bHasData and (nil == ActiveAssignList or 0 == #ActiveAssignList.PromptList) then
    return
  end
  local AssignList = SkillButtonPrompt.BuildAssignList(PromptResultList, PromptCarrierConfig)
  self.PromptAssignList = AssignList
  local Signature = SkillButtonPrompt.BuildSignature(AssignList)
  if self.PromptSignature == Signature then
    return
  end
  self.PromptSignature = Signature
  self:ApplyResourcePrompt()
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateResourcePromptTick(DeltaTime)
  local AssignList = self.PromptAssignList
  if nil == AssignList or 0 == #AssignList.PromptList then
    return
  end
  for i = 1, #AssignList.PromptList do
    local PromptItem = AssignList.PromptList[i]
    if nil ~= PromptItem.CarrierName and PromptItem.IsPromptActive ~= false and nil ~= PromptItem.CountdownMs and PromptItem.CountdownMs > 0 then
      self:OnPromptVisualUpdate(PromptItem, SkillButtonPrompt.GetCarrierWidget(self, PromptItem.CarrierName), true)
    end
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:ResetResourcePrompt()
  for CarrierName in pairs(self.PromptAppliedCarrierMap or {}) do
    self:ReleasePromptCarrier(CarrierName)
  end
  self.PromptAssignList = nil
  self.PromptSignature = nil
  self.PromptActiveCarrierMap = {}
  self.PromptAppliedCarrierMap = {}
  self.PromptTakenKeyWidgetMap = {}
  self:RefreshPromptKeyVisible()
end

function c_UMG_CharacterSkillButtonNewV3_PC:ApplyResourcePrompt()
  local AssignList = self.PromptAssignList
  local LastCarrierMap = self.PromptActiveCarrierMap or {}
  local CurCarrierMap = {}
  for CarrierName in pairs(AssignList.CarrierMap) do
    CurCarrierMap[CarrierName] = true
  end
  self.PromptActiveCarrierMap = CurCarrierMap
  for CarrierName in pairs(LastCarrierMap) do
    if true ~= CurCarrierMap[CarrierName] then
      self:ReleasePromptCarrier(CarrierName)
    end
  end
  for CarrierName, PromptItem in pairs(AssignList.CarrierMap) do
    self:ApplyPromptCarrier(CarrierName, PromptItem)
  end
  self:ApplyPromptKeyTakeover(AssignList)
  self:RefreshPromptKeyVisible()
  for i = 1, #AssignList.PromptList do
    local PromptItem = AssignList.PromptList[i]
    if PromptItem.CarrierName == nil then
      self:OnPromptVisualUpdate(PromptItem, nil)
    end
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:ApplyPromptCarrier(CarrierName, PromptItem)
  local CarrierWidget = SkillButtonPrompt.GetCarrierWidget(self, CarrierName)
  if not CarrierWidget then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC:ApplyPromptCarrier carrier widget is nil : %s", tostring(CarrierName))
    return
  end
  local LastAppliedInfo = self.PromptAppliedCarrierMap and self.PromptAppliedCarrierMap[CarrierName]
  if nil ~= LastAppliedInfo and not SkillButtonPrompt.WillApplyTemporaryIcon(PromptItem) then
    SkillButtonPrompt.ReleaseTemporaryIcon(self, CarrierWidget, LastAppliedInfo)
  end
  local AppliedInfo = {
    Kind = PromptItem.CarrierKind,
    LogicKey = PromptItem.LogicKey,
    bTempIconApplied = false
  }
  self.PromptAppliedCarrierMap = self.PromptAppliedCarrierMap or {}
  self.PromptAppliedCarrierMap[CarrierName] = AppliedInfo
  if false == PromptItem.IsPromptActive then
    self:ResetPromptCarrierVisual(CarrierName, CarrierWidget, PromptItem)
    return
  end
  SkillButtonPrompt.ApplyTemporaryIcon(self, CarrierWidget, PromptItem, AppliedInfo)
  self:ApplyCarrierPlatformVisual(CarrierName, PromptItem, CarrierWidget, AppliedInfo)
  if SkillButtonPrompt.ApplySpecialHandler(self, PromptItem, CarrierWidget) then
    return
  end
  self:OnPromptVisualUpdate(PromptItem, CarrierWidget)
end

function c_UMG_CharacterSkillButtonNewV3_PC:ReleasePromptCarrier(CarrierName)
  local CarrierWidget = SkillButtonPrompt.GetCarrierWidget(self, CarrierName)
  local AppliedInfo = self.PromptAppliedCarrierMap and self.PromptAppliedCarrierMap[CarrierName]
  if self.PromptAppliedCarrierMap ~= nil then
    self.PromptAppliedCarrierMap[CarrierName] = nil
  end
  if nil == AppliedInfo then
    return
  end
  SkillButtonPrompt.ReleaseTemporaryIcon(self, CarrierWidget, AppliedInfo)
  if PromptCountdownIgnoreLogicKeyMap[AppliedInfo.LogicKey] ~= true then
    self:SetPromptCountdownPercent(CarrierName, CarrierWidget, 0)
  end
  self:ReleaseCarrierPlatformVisual(CarrierName, CarrierWidget, AppliedInfo)
end

function c_UMG_CharacterSkillButtonNewV3_PC:ApplyCarrierPlatformVisual(CarrierName, PromptItem, CarrierWidget, AppliedInfo)
  if PromptItem.CarrierKind == PromptCarrierKind.Dynamic then
    self:SetWidgetLuaBindingValue(CarrierName .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local InputPromptWidget = CarrierWidget.UMG_InputPrompt
  if nil ~= InputPromptWidget then
    InputPromptWidget:NativeSetText(self:GetPromptKeyImg(PromptItem.LogicKey))
    self:SetWidgetLuaBindingValue(CarrierName .. "_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:ReleaseCarrierPlatformVisual(CarrierName, CarrierWidget, AppliedInfo)
  if nil == CarrierWidget then
    return
  end
  self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.Collapsed)
  if AppliedInfo.Kind == PromptCarrierKind.Dynamic then
    self:SetWidgetLuaBindingValue(CarrierName .. "_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:ApplyPromptKeyTakeover(AssignList)
  self.PromptTakenKeyWidgetMap = {}
  for i = 1, #AssignList.TakenKeyWidgetList do
    self.PromptTakenKeyWidgetMap[AssignList.TakenKeyWidgetList[i]] = true
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshPromptKeyVisible()
  local StateInfo = self.SkillButtonStateInfo
  if nil == StateInfo then
    return
  end
  self:SetKeyPromptVisible("Key_Dodge", StateInfo.isShowSprint)
  self:SetKeyPromptVisible("Key_Block", StateInfo.isShowBlock)
  self:SetKeyPromptVisible("Key_Lock", StateInfo.isShowAim)
end

function c_UMG_CharacterSkillButtonNewV3_PC:RegisterPromptSpecialHandler(LogicKey, Handler)
  self.PromptSpecialHandlerMap = self.PromptSpecialHandlerMap or {}
  self.PromptSpecialHandlerMap[LogicKey] = Handler
end

function c_UMG_CharacterSkillButtonNewV3_PC:GetPromptSpecialHandler(LogicKey)
  if self.PromptSpecialHandlerMap == nil then
    return nil
  end
  return self.PromptSpecialHandlerMap[LogicKey]
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetPromptCountdownPercent(CarrierName, CarrierWidget, Percent)
  local CDProgress = CarrierWidget.Img_CD_Progress
  if nil == CDProgress then
    return
  end
  self.PromptCDMaterialMap = self.PromptCDMaterialMap or {}
  local CDMaterial = self.PromptCDMaterialMap[CarrierName]
  if nil == CDMaterial then
    CDMaterial = CDProgress:GetDynamicMaterial()
    self.PromptCDMaterialMap[CarrierName] = CDMaterial
  end
  if nil == CDMaterial then
    return
  end
  if Percent > 0 then
    self:SetWidgetLuaBindingValue(CarrierName .. "_Panel_CD_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue(CarrierName .. "_Panel_CD_PC_Visibility", UE.ESlateVisibility.Collapsed)
  end
  CDMaterial:SetScalarParameterValue("Percent", Percent)
end

function c_UMG_CharacterSkillButtonNewV3_PC:ResetPromptCarrierVisual(CarrierName, CarrierWidget, PromptItem)
  self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.Collapsed)
  if PromptCountdownIgnoreLogicKeyMap[PromptItem.LogicKey] ~= true then
    self:SetPromptCountdownPercent(CarrierName, CarrierWidget, 0)
  end
  if PromptItem.CarrierKind == PromptCarrierKind.Dynamic then
    self:SetWidgetLuaBindingValue(CarrierName .. "_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:ComboInCallback(Widget, AnimName)
  Widget:PlayAnimation(Widget[AnimName], 0, 0)
  if AnimName == PromptComboAnimNameMap[PromptInputType.Hold] then
    Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:PlayInputTypeVisual(PromptItem, PromptWidget, bCountdownTick)
  if nil == PromptWidget then
    return
  end
  if true ~= bCountdownTick then
    local IsNoneFX = PromptItem.IsNoneFX
    local InputType = PromptItem.InputType
    local CarrierName = PromptItem.CarrierName
    local ComboWidget = PromptWidget.Skills_Combo
    if nil == ComboWidget then
      _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC:PlayInputTypeVisual Skills_Combo is nil, LogicKey : %s", tostring(PromptItem.LogicKeyName))
      return
    end
    local ComboAnimName = PromptComboAnimNameMap[InputType]
    if IsNoneFX then
      self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.Collapsed)
      ComboWidget:StopAllAnimations()
    elseif nil ~= ComboAnimName then
      self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      ComboWidget:StopAllAnimations()
      self:PlayAnimationWithCallback(ComboWidget, "Combo_In", self.ComboInCallback, {ComboWidget, ComboAnimName})
    else
      self.PromptWarnedInputTypeMap = self.PromptWarnedInputTypeMap or {}
      if true ~= self.PromptWarnedInputTypeMap[InputType] then
        self.PromptWarnedInputTypeMap[InputType] = true
        _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC:PlayInputTypeVisual unknown InputType : %s, LogicKey : %s", tostring(InputType), tostring(PromptItem.LogicKeyName))
      end
    end
  end
  if true == PromptCountdownIgnoreLogicKeyMap[PromptItem.LogicKey] then
    return
  end
  if PromptItem.IsPromptActive == false or nil == PromptItem.CountdownMs or PromptItem.CountdownMs <= 0 then
    self:SetPromptCountdownPercent(PromptItem.CarrierName, PromptWidget, 0)
    return
  end
  self:SetPromptCountdownPercent(PromptItem.CarrierName, PromptWidget, PromptItem.CountdownPercent)
end

function c_UMG_CharacterSkillButtonNewV3_PC:OnPromptVisualUpdate(PromptItem, PromptWidget, bCountdownTick)
  self:PlayInputTypeVisual(PromptItem, PromptWidget, bCountdownTick)
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetKeyPromptVisible(KeyWidgetName, bBaseVisible)
  local bVisible = true == bBaseVisible and not self:IsPromptKeyTaken(KeyWidgetName)
  self:SetWidgetLuaBindingValue(KeyWidgetName .. "_Visibility", bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterSkillButtonNewV3_PC:IsPromptKeyTaken(KeyWidgetName)
  return self.PromptTakenKeyWidgetMap ~= nil and self.PromptTakenKeyWidgetMap[KeyWidgetName] == true
end

function c_UMG_CharacterSkillButtonNewV3_PC:GetPromptKeyImg(LogicKey)
  local ActionName = PromptKeyActionMap[LogicKey]
  if nil == ActionName or nil == self.GameSettingSubModule then
    return ""
  end
  return self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey(ActionName))
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshPromptKeyText()
  for CarrierName, AppliedInfo in pairs(self.PromptAppliedCarrierMap or {}) do
    local CarrierWidget = SkillButtonPrompt.GetCarrierWidget(self, CarrierName)
    local InputPromptWidget = nil ~= CarrierWidget and CarrierWidget.UMG_InputPrompt or nil
    if nil ~= InputPromptWidget then
      InputPromptWidget:NativeSetText(self:GetPromptKeyImg(AppliedInfo.LogicKey))
    end
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:UpdateCastSkillState(SkillGroupID)
end

function c_UMG_CharacterSkillButtonNewV3_PC:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local InputTriggerType = UE.ESPInputTriggerType
  self.SkillInputBindHandleList = self.SkillInputBindHandleList or {}
  for _, InputState in ipairs(SkillInputStateList) do
    for _, ButtonInfo in ipairs(SkillInputButtonInfoList) do
      for _, TriggerInfo in ipairs(SkillInputTriggerInfoList) do
        local BindHandleKey = tostring(InputState) .. "_" .. ButtonInfo.LogicKeyName .. TriggerInfo.TriggerTypeName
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
          if BindHandle and BindHandle > 0 then
            self.SkillInputBindHandleList[BindHandleKey] = BindHandle
          end
        end
      end
    end
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:UnbindInputEvent()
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

function c_UMG_CharacterSkillButtonNewV3_PC:ShowKeyClickAnimation(ButtonName)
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
  self:SetWidgetLuaBindingValue(ButtonName .. "_Panel_Release_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayButtonAnimation(ButtonWidget, "Release_Loop", AnimationParams)
end

function c_UMG_CharacterSkillButtonNewV3_PC:ShowKeyReleaseAnimation(ButtonName)
  local ButtonWidget = self.WidgetBP[ButtonName]
  if not ButtonWidget then
    return
  end
  self:SetWidgetLuaBindingValue(ButtonName .. "_Panel_Release_Visibility", UE.ESlateVisibility.Collapsed)
  self:StopButtonAnimation(ButtonWidget, "Release_Loop")
end

function c_UMG_CharacterSkillButtonNewV3_PC:CanExecuteUltimateSkill()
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

function c_UMG_CharacterSkillButtonNewV3_PC:SetUltimateIconDimEnabled(bDimEnabled)
  local bEnabled = false ~= bDimEnabled
  if self.bUltimateIconDimEnabled == bEnabled then
    return
  end
  self.bUltimateIconDimEnabled = bEnabled
  self:RefreshUltimateIconOpacity()
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshUltimateIconOpacity()
  local bEnergyNotFull = self.UltimatePercentState ~= nil and self.UltimatePercentState ~= UltimateBtnState.FullEffect
  local bDim = self.bUltimateIconDimEnabled == true and (self.UltimateCDState == UltimateBtnState.CD or bEnergyNotFull)
  local Opacity = bDim and IconOpacity.Disabled or IconOpacity.Enabled
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_RenderOpacity", Opacity)
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetSkillIconDimEnabled(bDimEnabled)
  local bEnabled = true == bDimEnabled
  if self.bSkillIconDimEnabled == bEnabled then
    return
  end
  self.bSkillIconDimEnabled = bEnabled
  self:RefreshSkillIconOpacity()
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshSkillIconOpacity()
  local Opacity = self.bSkillIconDimEnabled == true and IconOpacity.Disabled or IconOpacity.Enabled
  self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_RenderOpacity", Opacity)
  self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Disable_RenderOpacity", Opacity)
end

function c_UMG_CharacterSkillButtonNewV3_PC:SyncUltimateReadyAnimation()
  local bCanExecuteUltimate = self:CanExecuteUltimateSkill()
  if bCanExecuteUltimate then
    if not self.bUltimateReadyAnimationPlaying then
      self.bUltimateReadyAnimationPlaying = true
      self:SetWidgetLuaBindingValue("Btn_Ultimate_Panel_VX_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("Btn_Ultimate_VXF_Loop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate_Color_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Btn_Ultimate:PlayAnimation(self.WidgetBP.Btn_Ultimate.BigSkill_Alright)
    end
  elseif self.bUltimateReadyAnimationPlaying then
    self.bUltimateReadyAnimationPlaying = false
    self.WidgetBP.Btn_Ultimate:StopAnimation(self.WidgetBP.Btn_Ultimate.BigSkill_Alright)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Panel_VX_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_VXF_Loop_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate_Color_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:PlayButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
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

function c_UMG_CharacterSkillButtonNewV3_PC:StopButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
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

function c_UMG_CharacterSkillButtonNewV3_PC:AddBarWidget(Widget)
  self.WidgetBP.Btn_Ultimate.Overlay_UltimateCustom:AddChild(Widget)
end

function c_UMG_CharacterSkillButtonNewV3_PC:MatchKeyImg(keyName, needPress)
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

function c_UMG_CharacterSkillButtonNewV3_PC:OnLoadSkillIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName]:SetBrushFromTexture(Texture, false)
end

function c_UMG_CharacterSkillButtonNewV3_PC:RefreshEasyModeVisible()
  local bEasyMode = self.IsInEasyMode or 2 == _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.DifficultySelection)
  if bEasyMode and self.UISystem:IsAdaptiveSystemEnable() then
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_EasyMode_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_PC:SetEasyModeIconVisible(bVisibility)
  self.IsInEasyMode = bVisibility
  self:RefreshEasyModeVisible()
end

function c_UMG_CharacterSkillButtonNewV3_PC:PlayAnimationWithCallback(curWidget, AnimName, CallbackFunc, CallbackParams)
  local Args = {
    WidgetBP = curWidget,
    AnimationName = AnimName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = true
    },
    LuaObject = self,
    Callback = CallbackFunc,
    CallbackParams = CallbackParams
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

return c_UMG_CharacterSkillButtonNewV3_PC
