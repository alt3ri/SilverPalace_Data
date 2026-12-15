local c_UMG_CharacterSkillButtonNew_PC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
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
  "BigSkill_RingLoop_Down_01",
  "BigSkill_LiZi_Loop_01",
  "Glow_01",
  "Particle_23_01",
  "Ring_18_01",
  "Ring_24_01",
  "Ring_07_01"
}

function c_UMG_CharacterSkillButtonNew_PC:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Lock_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateCD_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_UltimateCD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateMark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UltimateCDStateList = {
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default
  }
  self.UltimatePercentStateList = {
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default
  }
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
    isShowAim = true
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
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if self.GameSettingSubModule then
    self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  else
    _SP.Logger.LogError("c_UMG_MainHeadList : GameSettingSubModule is nil")
  end
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  self.IsShowExecutionBtn = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitButtonStaticState()
end

function c_UMG_CharacterSkillButtonNew_PC:InitButtonStaticState()
  self:SetWidgetLuaBindingValue("Overlay_Execution_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Ultimate01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_UltimateCD_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local UltimateMat = self.WidgetBP.Btn_Ultimate.Image_UltimateCD:GetDynamicMaterial()
  if UltimateMat then
    UltimateMat:SetScalarParameterValue("Percent", 0)
  end
  self:SetWidgetLuaBindingLocalizedText("Key_Lock_SPTextBlock_Tips_Text", 1000012185)
  self:SetWidgetLuaBindingLocalizedText("Key_Block_SPTextBlock_Tips_Text", 1000012186)
  self:SetWidgetLuaBindingLocalizedText("Key_Dodge_SPTextBlock_Tips_Text", 1000012187)
end

function c_UMG_CharacterSkillButtonNew_PC:RefreshBindKeyState()
  if self.GameSettingSubModule then
    self:SetWidgetLuaBindingValue("Btn_SKill_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Ultimate_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Key_Lock.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("ForceLock")))
    self.WidgetBP.Key_Block.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("StrafeSkill")))
    self.WidgetBP.Key_Dodge.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("Dodge")))
    self.WidgetBP.Btn_SKill.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
    self.WidgetBP.Btn_Ultimate.UMG_InputPrompt:WBPSetText(self:MatchKeyImg(self.GameSettingSubModule:GetPlayerMappingCurrentKey("UltimateSkill")))
  end
end

function c_UMG_CharacterSkillButtonNew_PC:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterSkillButtonNew_PC:OnShow()
  self:BindInputEvent()
  self:RefreshBindKeyState()
  self:OnRoleChange()
end

function c_UMG_CharacterSkillButtonNew_PC:OnHidden()
  self:UnbindInputEvent()
end

function c_UMG_CharacterSkillButtonNew_PC:OnRoleChange()
  if not self.CharacterOperatorSystem then
    return
  end
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", self.UltimateCDStateList[self.CurRoleIndex] == UltimateBtnState.CD and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if self.UltimatePercentStateList[self.CurRoleIndex] == UltimateBtnState.FullEffect then
  else
  end
  self:SetUltimateBtnColor()
end

function c_UMG_CharacterSkillButtonNew_PC:SetUltimateBtnColor()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleID()
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(roleIndex)
  if not roleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNew_PC:SetUltimateBtnColor GetCharacterData is nil, Index = " .. roleIndex)
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.Collapsed)
    return
  else
    self:SetWidgetLuaBindingValue("Root", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local elementType = roleBaseInfo.Element_Type
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_UltimateCD_ColorAndOpacity", self.WidgetBP.Btn_Ultimate.IconColor[elementType])
  self:SetUltimateEffectResourceColor(elementType)
  self:UpdateSkillIcon()
end

function c_UMG_CharacterSkillButtonNew_PC:SetUltimateEffectResourceColor(ElementType)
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

function c_UMG_CharacterSkillButtonNew_PC:UpdateSkillIcon()
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_CharacterSkillButtonNew_PC:UpdateSkillIcon CharacterInfo is nil"))
    return
  end
  local btnIconInfo
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  if hasWeapon and 99 ~= WeaponIndex then
    local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(self.CharacterOperatorSystem:GetCurRoleID())
    if nil ~= roleBaseInfo then
      for _, iconInfo in ipairs(SkillButtonIconTable) do
        if iconInfo.RoleID == roleBaseInfo.character_id and (nil == iconInfo.WeponID or iconInfo.WeponID == WeaponIndex) then
          btnIconInfo = iconInfo
          if iconInfo.IsBanned then
            self.curRoleSkillStateInfo = {
              0 == iconInfo.IsBanned[1],
              0 == iconInfo.IsBanned[2],
              0 == iconInfo.IsBanned[3]
            }
            break
          end
          self.curRoleSkillStateInfo = {
            true,
            true,
            true
          }
          break
        end
      end
    end
  end
  if nil == btnIconInfo then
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
    "/icon_skill_",
    btnIconInfo.PathName,
    "_Strafe0",
    tostring(btnIconInfo.IconID[2]),
    ".icon_skill_",
    btnIconInfo.PathName,
    "_Strafe0",
    tostring(btnIconInfo.IconID[2])
  })
  CurIconPaths.Ultimate = btnIconInfo.IconID[3] and table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    btnIconInfo.PathName,
    "/icon_skill_",
    btnIconInfo.PathName,
    "_Ultimate0",
    tostring(btnIconInfo.IconID[3]),
    ".icon_skill_",
    btnIconInfo.PathName,
    "_Ultimate0",
    tostring(btnIconInfo.IconID[3])
  })
  if nil ~= CurIconPaths.Strafe then
    self.IconLoader:LoadIcon(CurIconPaths.Strafe, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_SKill, "Image_Icon")
  end
  if nil ~= CurIconPaths.Ultimate then
    self.IconLoader:LoadIcon(CurIconPaths.Ultimate, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Ultimate, "Image_Icon")
  end
  self:SetSkillButtonBannedState()
  return CurIconPaths
end

function c_UMG_CharacterSkillButtonNew_PC:SetSkillButtonBannedState()
  if self.curRoleSkillStateInfo[2] then
    self:SetWidgetLuaBindingValue("Btn_SKill_Image_Disable_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_SKill_Image_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.curRoleSkillStateInfo[3] then
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Disable_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:SyncUltimateReadyAnimation()
end

function c_UMG_CharacterSkillButtonNew_PC:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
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
      if self.UltimatePercentStateList[RoleIndex] ~= UltimateBtnState.FullEffect then
        self.UltimatePercentStateList[RoleIndex] = UltimateBtnState.FullEffect
      end
    elseif self.UltimatePercentStateList[RoleIndex] ~= UltimateBtnState.Default then
      self.UltimatePercentStateList[RoleIndex] = UltimateBtnState.Default
    end
    self:SyncUltimateReadyAnimation()
    local UltimateMat = self.WidgetBP.Btn_Ultimate.Image_UltimateCD:GetDynamicMaterial()
    if UltimateMat then
      UltimateMat:SetScalarParameterValue("Percent", CurPercent)
    end
  end
end

function c_UMG_CharacterSkillButtonNew_PC:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  if UltimateCDCur and UltimateCDMax and UltimateCDTime then
    if UltimateCDCur == UltimateCDMax or 0 == UltimateCDCur then
      if self.UltimateCDStateList[self.CurRoleIndex] == UltimateBtnState.CD then
        self.UltimateCDStateList[self.CurRoleIndex] = UltimateBtnState.Default
        self:SetWidgetLuaBindingValue("Btn_Ultimate_CD_Visibility", UE.ESlateVisibility.Collapsed)
        self:PlayButtonAnimation(self.WidgetBP.Btn_Ultimate.Skills_CDover, "Skill_CDover")
        self:SyncUltimateReadyAnimation()
      end
    else
      if self.UltimateCDStateList[self.CurRoleIndex] ~= UltimateBtnState.CD then
        self.UltimateCDStateList[self.CurRoleIndex] = UltimateBtnState.CD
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

function c_UMG_CharacterSkillButtonNew_PC:UpdateExecutionPercent(ExecutionCD)
end

function c_UMG_CharacterSkillButtonNew_PC:SetShowExecutionBtn(IsShow)
end

function c_UMG_CharacterSkillButtonNew_PC:ShowSkillButtonByState(SkillButtonStateInfo)
  SkillButtonStateInfo = SkillButtonStateInfo or {}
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

function c_UMG_CharacterSkillButtonNew_PC:SetSkillButtonShowState()
  if self.SkillButtonStateInfo.isShowStrafe then
    self:SetWidgetLuaBindingValue("Btn_SKill_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_SKill_Visibility", UE.ESlateVisibility.Collapsed)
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

function c_UMG_CharacterSkillButtonNew_PC:UpdateCastSkillState(SkillGroupID)
  if "A" == SkillGroupID then
  elseif "B" == SkillGroupID then
  elseif "D" == SkillGroupID then
  elseif "E" == SkillGroupID then
  elseif "H" == SkillGroupID then
  elseif "G" == SkillGroupID then
  end
end

function c_UMG_CharacterSkillButtonNew_PC:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if not self.LK_Key_Q_Handle then
      self.LK_Key_Q_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q, UE.ESPInputTriggerType.Pressed, self, function(Controller)
        Controller:ShowKeyClickAnimation("Btn_Ultimate")
      end)
    end
    if not self.LK_Key_E_Handle then
      self.LK_Key_E_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, function(Controller)
        Controller:ShowKeyClickAnimation("Btn_SKill")
      end)
    end
  end
end

function c_UMG_CharacterSkillButtonNew_PC:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys then
    if self.LK_Key_Q_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_Q_Handle)
      self.LK_Key_Q_Handle = nil
    end
    if self.LK_Key_E_Handle then
      InputSys:UnBindLogicKeyEvent(self.LK_Key_E_Handle)
      self.LK_Key_E_Handle = nil
    end
  end
end

function c_UMG_CharacterSkillButtonNew_PC:ShowKeyClickAnimation(ButtonName)
  local ButtonWidget = self.WidgetBP[ButtonName]
  if not ButtonWidget then
    return
  end
  if "Btn_Ultimate" == ButtonName and not self:CanExecuteUltimateSkill() then
    self:PlayButtonAnimation(ButtonWidget, "Unusable_In")
  end
  local WidgetBP = ButtonWidget.Skills_Click
  if not WidgetBP then
    return
  end
  self:PlayButtonAnimation(WidgetBP, "Skill_Click")
end

function c_UMG_CharacterSkillButtonNew_PC:CanExecuteUltimateSkill()
  if self.curRoleSkillStateInfo and self.curRoleSkillStateInfo[3] == false then
    return false
  end
  if self.UltimateCDStateList[self.CurRoleIndex] == UltimateBtnState.CD then
    return false
  end
  return self.UltimatePercentStateList[self.CurRoleIndex] == UltimateBtnState.FullEffect
end

function c_UMG_CharacterSkillButtonNew_PC:SyncUltimateReadyAnimation()
  local bCanExecuteUltimate = self:CanExecuteUltimateSkill()
  if bCanExecuteUltimate then
    if not self.bUltimateReadyAnimationPlaying then
      self.bUltimateReadyAnimationPlaying = true
      self.WidgetBP.Btn_Ultimate.Panel_VX:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self:PlayButtonAnimation(self.WidgetBP.Btn_Ultimate, "BigSkill_Alright")
    end
  elseif self.bUltimateReadyAnimationPlaying then
    self.bUltimateReadyAnimationPlaying = false
    self:StopUserWidgetAnimation(self.WidgetBP.Btn_Ultimate, "BigSkill_Alright")
    self.WidgetBP.Btn_Ultimate.Panel_VX:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNew_PC:PlayButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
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

function c_UMG_CharacterSkillButtonNew_PC:ShowLockPressed()
end

function c_UMG_CharacterSkillButtonNew_PC:MatchKeyImg(keyName)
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

function c_UMG_CharacterSkillButtonNew_PC:SetVMValueHere(VM_Key, VM_Val)
  if self.ViewModel[VM_Key] ~= VM_Val then
    self:SetWidgetLuaBindingValue(VM_Key, VM_Val)
  end
end

function c_UMG_CharacterSkillButtonNew_PC:OnLoadSkillIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName]:SetBrushFromTexture(Texture, false)
end

return c_UMG_CharacterSkillButtonNew_PC
