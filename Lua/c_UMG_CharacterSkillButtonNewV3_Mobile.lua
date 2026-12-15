local c_UMG_CharacterSkillButtonNewV3_Mobile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SkillButtonPrompt = require("Module/CommonSubModule/SubModule_SkillsButton/Controller/lt_SkillButton_PromptV3")
local FoolProof_PopType = {
  Hide = -1,
  Block = 0,
  Dodge = 1
}
local OverLayList = {
  [0] = "Overlay_BlockTips",
  [1] = "Overlay_DodgeTips",
  [2] = "Overlay_SkillTips",
  [3] = "Overlay_UltimateTips",
  [4] = "Overlay_AttackTips",
  [5] = "Overlay_LockTips",
  [6] = "Overlay_ExecutionTips"
}
local ButtonList = {
  [0] = "Btn_Block",
  [1] = "Btn_Dodge",
  [2] = "Btn_Skill",
  [3] = "Btn_Ultimate",
  [4] = "Btn_Attack",
  [5] = "Btn_Lock",
  [6] = "Btn_Execution"
}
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
  {LogicKeyName = "LK_Key_E", ButtonName = "Btn_Skill"},
  {
    LogicKeyName = "LK_Key_Mouse2",
    ButtonName = "Btn_Lock"
  },
  {
    LogicKeyName = "LK_Key_Mouse1",
    ButtonName = "Btn_Block"
  },
  {
    LogicKeyName = "LK_Key_Mouse0",
    ButtonName = "Btn_Attack"
  },
  {
    LogicKeyName = "LK_Key_LeftShift",
    ButtonName = "Btn_Dodge"
  },
  {
    LogicKeyName = "LK_Key_F",
    ButtonName = "Btn_Execution"
  }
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
local PromptInputType = SkillButtonPrompt.PromptInputType
local PromptComboAnimNameMap = {
  [PromptInputType.Press] = "Anim_SingleClick",
  [PromptInputType.Hold] = "Anim_Longpress",
  [PromptInputType.Release] = "Anim_Release",
  [PromptInputType.ClickRepeatedly] = "Anim_RapidlyTap"
}
local PromptCarrierConfig = {
  FixedButtonMap = {
    [InputLogicKey.LK_Key_Q] = "Btn_Ultimate",
    [InputLogicKey.LK_Key_E] = "Btn_Skill",
    [InputLogicKey.LK_Key_Mouse1] = "Btn_Block",
    [InputLogicKey.LK_Key_Mouse0] = "Btn_Attack",
    [InputLogicKey.LK_Key_LeftShift] = "Btn_Dodge"
  },
  FixedKeyMap = {},
  DynamicCarrierList = {}
}
local PromptCountdownIgnoreLogicKeyMap = {
  [InputLogicKey.LK_Key_Q] = true
}

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Attack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExecutionBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Attack_Image_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Skill_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VXF_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_VX_Handle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SkillButton_EasyMode_Text_EasyMode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SkillButton_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterSkillButton
  self.UltimateCDState = UltimateBtnState.Default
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
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  self.IsShowExecutionBtn = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IsInEasyMode = false
  self.bUltimateIconDimEnabled = true
  self.bSkillIconDimEnabled = false
  self.TouchEventBindID1 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Ultimate.Button_HeadItem.OnClicked, self, self.OnUltimateTouchStarted)
  self.TouchEventBindID2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Execution.Button_HeadItem.OnClicked, self, self.OnExecutionTouchStarted)
  self:InitButtonStaticState()
  if self.WidgetBP.LockBtn then
    self.OnLockButtonClickedHandle = _SP.DelegateEntry:RegisterCPPDelegate_Vector2D(self.WidgetBP.LockBtn.OnTouchedStart, self, self.OnLockButtonClicked)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnUltimateTouchStarted()
  _SP.Logger.Log("c_UMG_CharacterSkillButtonNewV3_Mobile:OnUltimateTouchStarted")
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  InputSys:SimulateLogicKeyInput(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnExecutionTouchStarted()
  if not self.IsShowExecutionBtn then
    return
  end
  _SP.Logger.Log("c_UMG_CharacterSkillButtonNewV3_Mobile:OnExecutionTouchStarted")
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  InputSys:SimulateLogicKeyInput(_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:InitButtonStaticState()
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Panel_CD_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local UltimateMat = self.WidgetBP.Btn_Ultimate.Img_CD_Progress:GetDynamicMaterial()
  if UltimateMat then
    UltimateMat:SetScalarParameterValue("Percent", 0)
  end
  local SkillButtonSystem = self:GetSubModuleSystem("CharacterSkillButton")
  if not SkillButtonSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:InitButtonStaticState CharacterSkillButton system is nil")
    return
  end
  self.IconLoader:LoadIcon(SkillButtonSystem:GetCommonIconPath("Execution"), self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Execution, "Image_Icon")
  self.IconLoader:LoadIcon(SkillButtonSystem:GetCommonIconPath("Sprint"), self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Dodge, "Image_Icon")
  self.IconLoader:LoadIcon(SkillButtonSystem:GetCommonIconPath("Block"), self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Block, "Image_Icon")
  self:SetWidgetLuaBindingValue("Btn_Execution_Img_CD_Progress_ColorAndOpacity", self.WidgetBP.Btn_Execution.Execution_Color)
  self:SetWidgetLuaBindingValue("Btn_Execution_Image_Ultimate_Color_ColorAndOpacity", self.WidgetBP.Btn_Execution.Execution_Color)
  self:SetWidgetLuaBindingValue("Btn_Execution_Handle_Glow_ColorAndOpacity", self.WidgetBP.Btn_Execution.Execution_Color)
  self:SetWidgetLuaBindingValue("Btn_Execution_Handle_Dot_ColorAndOpacity", self.WidgetBP.Btn_Execution.Execution_Color)
  self:SetWidgetLuaBindingLocalizedText("UMG_SkillButton_EasyMode_Text_EasyMode_Text", 1010300296)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TouchEventBindID1 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchEventBindID1)
  end
  if self.TouchEventBindID2 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TouchEventBindID2)
  end
  if self.OnLockButtonClickedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnLockButtonClickedHandle)
    self.OnLockButtonClickedHandle = nil
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnShow()
  self:ResetResourcePrompt()
  self:BindInputEvent()
  self:OnRoleChange()
  self.TipsWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_FoolProof_Tips")
  self.TipsLua = self.ViewModel:GetWidgetLuaObject("UMG_FoolProof_Tips")
  self:RefreshEasyModeVisible()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnHidden()
  self:UnbindInputEvent()
  self.TipsWidget = nil
  self.TipsLua = nil
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnRoleChange()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetUltimateBtnColor()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleID()
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(roleIndex)
  if not roleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:SetUltimateBtnColor GetCharacterData is nil, Index = " .. roleIndex)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetUltimateEffectResourceColor(ElementType)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon()
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon CharacterInfo is nil"))
    return
  end
  local btnIconInfo
  local hasWeapon, WeaponIndex = CharacterInfo:GetCurrentWeaponIndex()
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon GetCurrentWeaponIndex %s %s", hasWeapon, WeaponIndex)
  if hasWeapon then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon GetCurRoleID %s", self.CharacterOperatorSystem:GetCurRoleID())
    local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(self.CharacterOperatorSystem:GetCurRoleID())
    if nil ~= roleBaseInfo then
      _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon character_id %s", roleBaseInfo.character_id)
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
          _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon find iconInfo")
          break
        end
      end
    end
  end
  if nil == btnIconInfo then
    _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateSkillIcon btnIconInfo is nil!!!")
    btnIconInfo = SkillButtonIconTable[1]
    self.curRoleSkillStateInfo = {
      true,
      true,
      true
    }
  end
  local CurIconPaths = {}
  CurIconPaths.Attack = btnIconInfo.IconID[1] and table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    btnIconInfo.PathName,
    "/icon_Skill_",
    btnIconInfo.PathName,
    "_Attack0",
    tostring(btnIconInfo.IconID[1]),
    ".icon_Skill_",
    btnIconInfo.PathName,
    "_Attack0",
    tostring(btnIconInfo.IconID[1])
  })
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
  if nil ~= CurIconPaths.Attack then
    self.IconLoader:LoadIcon(CurIconPaths.Attack, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Attack, "Image_Icon")
    self.IconLoader:LoadIcon(CurIconPaths.Attack, self, self.OnLoadSkillIcon, self.WidgetBP.Btn_Attack, "Image_Icon_Disable")
  end
  self:SyncUltimateReadyAnimation()
  return CurIconPaths
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetSkillButtonBannedState(CharacterInfo)
  if self.curRoleSkillStateInfo[1] then
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_Icon_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_Icon_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_Icon_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_Icon_Visibility", UE.ESlateVisibility.Collapsed)
  end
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateExecutionPercent(TimePercent)
  if not self.WidgetBP.Btn_Execution then
    return
  end
  local ExecutionPanel = self.WidgetBP.Btn_Execution.Panel_CD_PC
  if not ExecutionPanel then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Execution_Panel_CD_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local ExecutionProgress = self.WidgetBP.Btn_Execution.Img_CD_Progress
  if not ExecutionProgress then
    return
  end
  self.ExcutionProgressMat = self.ExcutionProgressMat or ExecutionProgress:GetDynamicMaterial()
  if not self.ExcutionProgressMat then
    return
  end
  self.ExcutionProgressMat:SetScalarParameterValue("Percent", TimePercent)
  self.WidgetBP.Btn_Execution.VX_Handle:SetRenderTransformAngle(TimePercent * 360)
  local UltimateLineVisibility = TimePercent < 1 and 0 ~= TimePercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Btn_Execution_VX_Handle_Visibility", UltimateLineVisibility)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetShowExecutionBtn(IsShow)
  if self.IsShowExecutionBtn == nil then
    return
  end
  if self.IsShowExecutionBtn ~= IsShow then
    if IsShow then
      self.WidgetBP:StopAnimation(self.WidgetBP.Execution_Out)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Execution_In)
      self.WidgetBP.Btn_Execution:StopAnimation(self.WidgetBP.Btn_Execution.Execution_Out)
      self.WidgetBP.Btn_Execution:PlayAnimation(self.WidgetBP.Btn_Execution.Execution_In)
    else
      self.WidgetBP:StopAnimation(self.WidgetBP.Execution_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Execution_Out)
      self.WidgetBP.Btn_Execution:StopAnimation(self.WidgetBP.Btn_Execution.Execution_In)
      self.WidgetBP.Btn_Execution:PlayAnimation(self.WidgetBP.Btn_Execution.Execution_Out)
    end
    self.IsShowExecutionBtn = IsShow
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:ShowSkillButtonByState(SkillButtonStateInfo)
  SkillButtonStateInfo = SkillButtonStateInfo or {}
  _SP.Logger.LogFormat("c_UMG_CharacterSkillButtonNewV3_Mobile: ShowSkillButtonByState SkillButtonStateInfo isShowAttack %s, isShowStrafe %s, isShowUltimate %s, isShowSprint %s, isShowAim %s, isShowExecution %s", SkillButtonStateInfo.isShowAttack, SkillButtonStateInfo.isShowStrafe, SkillButtonStateInfo.isShowUltimate, SkillButtonStateInfo.isShowSprint, SkillButtonStateInfo.isShowAim, SkillButtonStateInfo.isShowExecution)
  self.SkillButtonStateInfo.isShowAttack = 0 ~= SkillButtonStateInfo.isShowAttack
  self.SkillButtonStateInfo.isShowStrafe = 0 ~= SkillButtonStateInfo.isShowStrafe
  self.SkillButtonStateInfo.isShowUltimate = 0 ~= SkillButtonStateInfo.isShowUltimate
  self.SkillButtonStateInfo.isShowSprint = 0 ~= SkillButtonStateInfo.isShowSprint
  self.SkillButtonStateInfo.isShowBlock = 0 ~= SkillButtonStateInfo.isShowBlock
  self.SkillButtonStateInfo.isShowAim = 0 ~= SkillButtonStateInfo.isShowAim
  self.SkillButtonStateInfo.isShowExecution = 0 ~= SkillButtonStateInfo.isShowExecution
  self:SetSkillButtonShowState()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetSkillButtonShowState()
  if self.SkillButtonStateInfo.isShowAttack then
    self:SetWidgetLuaBindingValue("Overlay_Attack_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Attack_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowStrafe then
    self:SetWidgetLuaBindingValue("Overlay_Skill_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Skill_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowUltimate then
    self:SetWidgetLuaBindingValue("Overlay_Ultimate_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Ultimate_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowExecution then
    self:SetWidgetLuaBindingValue("Overlay_Execution_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Execution_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowSprint then
    self:SetWidgetLuaBindingValue("Overlay_Dodge_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Dodge_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowBlock then
    self:SetWidgetLuaBindingValue("Overlay_Block_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Block_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.SkillButtonStateInfo.isShowAim then
    self:SetWidgetLuaBindingValue("Overlay_Lock_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Overlay_Lock_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateResourcePrompt(PromptResultList)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateResourcePromptTick(DeltaTime)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ResetResourcePrompt()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ApplyResourcePrompt()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ApplyPromptCarrier(CarrierName, PromptItem)
  local CarrierWidget = SkillButtonPrompt.GetCarrierWidget(self, CarrierName)
  if not CarrierWidget then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:ApplyPromptCarrier carrier widget is nil : %s", tostring(CarrierName))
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ReleasePromptCarrier(CarrierName)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ApplyCarrierPlatformVisual(CarrierName, PromptItem, CarrierWidget, AppliedInfo)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:ReleaseCarrierPlatformVisual(CarrierName, CarrierWidget, AppliedInfo)
  if nil == CarrierWidget then
    return
  end
  self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:ApplyPromptKeyTakeover(AssignList)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:RefreshPromptKeyVisible()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:RegisterPromptSpecialHandler(LogicKey, Handler)
  self.PromptSpecialHandlerMap = self.PromptSpecialHandlerMap or {}
  self.PromptSpecialHandlerMap[LogicKey] = Handler
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:GetPromptSpecialHandler(LogicKey)
  if self.PromptSpecialHandlerMap == nil then
    return nil
  end
  return self.PromptSpecialHandlerMap[LogicKey]
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetPromptCountdownPercent(CarrierName, CarrierWidget, Percent)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ResetPromptCarrierVisual(CarrierName, CarrierWidget, PromptItem)
  self:SetWidgetLuaBindingValue(CarrierName .. "_Skills_Combo_Visibility", UE.ESlateVisibility.Collapsed)
  if PromptCountdownIgnoreLogicKeyMap[PromptItem.LogicKey] ~= true then
    self:SetPromptCountdownPercent(CarrierName, CarrierWidget, 0)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:ComboInCallback(Widget, AnimName)
  Widget:PlayAnimation(Widget[AnimName], 0, 0)
  if AnimName == PromptComboAnimNameMap[PromptInputType.Hold] then
    Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:PlayInputTypeVisual(PromptItem, PromptWidget, bCountdownTick)
  if nil == PromptWidget then
    return
  end
  if true ~= bCountdownTick then
    local IsNoneFX = PromptItem.IsNoneFX
    local InputType = PromptItem.InputType
    local CarrierName = PromptItem.CarrierName
    local ComboWidget = PromptWidget.Skills_Combo
    if nil == ComboWidget then
      _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:PlayInputTypeVisual Skills_Combo is nil, LogicKey : %s", tostring(PromptItem.LogicKeyName))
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
        _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:PlayInputTypeVisual unknown InputType : %s, LogicKey : %s", tostring(InputType), tostring(PromptItem.LogicKeyName))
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnPromptVisualUpdate(PromptItem, PromptWidget, bCountdownTick)
  self:PlayInputTypeVisual(PromptItem, PromptWidget, bCountdownTick)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:UpdateCastSkillState(SkillGroupID)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:BindInputEvent()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:UnbindInputEvent()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ShowKeyClickAnimation(ButtonName)
  if not ButtonName then
    return
  end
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:ShowKeyReleaseAnimation(ButtonName)
  if not ButtonName then
    return
  end
  local ButtonWidget = self.WidgetBP[ButtonName]
  if not ButtonWidget then
    return
  end
  self:SetWidgetLuaBindingValue(ButtonName .. "_Panel_Release_Visibility", UE.ESlateVisibility.Collapsed)
  self:StopButtonAnimation(ButtonWidget, "Release_Loop")
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:CanExecuteUltimateSkill()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetUltimateIconDimEnabled(bDimEnabled)
  local bEnabled = false ~= bDimEnabled
  if self.bUltimateIconDimEnabled == bEnabled then
    return
  end
  self.bUltimateIconDimEnabled = bEnabled
  self:RefreshUltimateIconOpacity()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:RefreshUltimateIconOpacity()
  local bEnergyNotFull = self.UltimatePercentState ~= nil and self.UltimatePercentState ~= UltimateBtnState.FullEffect
  local bDim = self.bUltimateIconDimEnabled == true and (self.UltimateCDState == UltimateBtnState.CD or bEnergyNotFull)
  local Opacity = bDim and IconOpacity.Disabled or IconOpacity.Enabled
  self:SetWidgetLuaBindingValue("Btn_Ultimate_Image_Icon_RenderOpacity", Opacity)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetSkillIconDimEnabled(bDimEnabled)
  local bEnabled = true == bDimEnabled
  if self.bSkillIconDimEnabled == bEnabled then
    return
  end
  self.bSkillIconDimEnabled = bEnabled
  self:RefreshSkillIconOpacity()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:RefreshSkillIconOpacity()
  local Opacity = self.bSkillIconDimEnabled == true and IconOpacity.Disabled or IconOpacity.Enabled
  self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_RenderOpacity", Opacity)
  self:SetWidgetLuaBindingValue("Btn_Skill_Image_Icon_Disable_RenderOpacity", Opacity)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SyncUltimateReadyAnimation()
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:PlayButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:StopButtonAnimation(ButtonWidget, AnimationName, AnimationParams)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnShowFoolAnimation(InType)
  for k, v in pairs(OverLayList) do
    if self.WidgetBP[v] and self.WidgetBP[v]:HasAnyChildren() then
      self.WidgetBP[v]:ClearChildren()
    end
  end
  for k, v in pairs(ButtonList) do
    if self.WidgetBP[v] and self.WidgetBP[v].FoolTips and self.WidgetBP[v].HideFoolTips then
      self.WidgetBP[v]:StopAnimation(self.WidgetBP[v].FoolTips)
      self.WidgetBP[v]:PlayAnimation(self.WidgetBP[v].HideFoolTips)
    end
  end
  if self.TipsWidget then
    self.TipsWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if InType == FoolProof_PopType.Hide then
    _SP.Logger.Log("c_UMG_CharacterSkillButtonNewV3_Mobile:OnShowFoolAnimation() Hide FoolProof")
    return
  end
  if not InType then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:OnShowFoolAnimation() InType is nil")
    return
  end
  local OverlayName = OverLayList[InType]
  local ButtonName = ButtonList[InType]
  if not OverlayName or not ButtonName then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:OnShowFoolAnimation() OverlayName or ButtonName is nil", InType)
    return
  end
  if self.TipsWidget and self.WidgetBP[ButtonName] and self.WidgetBP[ButtonName].FoolTips and self.WidgetBP[ButtonName].HideFoolTips then
    self.WidgetBP[OverlayName]:AddChild(self.TipsWidget)
    self.TipsWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP[ButtonName]:StopAnimation(self.WidgetBP[ButtonName].HideFoolTips)
    self.WidgetBP[ButtonName]:PlayAnimation(self.WidgetBP[ButtonName].FoolTips)
  end
  local SkillButtonSystem = self:GetSubModuleSystem("CharacterSkillButton")
  local TipsText = SkillButtonSystem and SkillButtonSystem:GetFoolProofTipsText(InType)
  if not TipsText then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile:OnShowFoolAnimation() TipsText is nil", InType)
    return
  end
  if self.TipsLua then
    self.TipsLua.WidgetBinding.Text_Tips_Text = _SP.MultiLanguageManager:GetLanguageTransData(TipsText)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:AddBarWidget(Widget)
  self.WidgetBP.Btn_Ultimate.Overlay_UltimateCustom:AddChild(Widget)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnLoadSkillIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName]:SetBrushFromTexture(Texture, false)
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:RefreshEasyModeVisible()
  local bEasyMode = self.IsInEasyMode or 2 == _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.DifficultySelection)
  if bEasyMode and self.UISystem:IsAdaptiveSystemEnable() then
    local bOffensiveAssist = 1 == _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.OffensiveAssist)
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_EasyMode_Visibility", bOffensiveAssist and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_SkillButton_EasyMode_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Btn_Attack.EasyMode_In then
      self.WidgetBP.Btn_Attack:PlayAnimation(self.WidgetBP.Btn_Attack.EasyMode_In)
    end
  else
    self:SetWidgetLuaBindingValue("Btn_Attack_Image_EasyMode_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_SkillButton_EasyMode_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:SetEasyModeIconVisible(bVisibility)
  self.IsInEasyMode = bVisibility
  self:RefreshEasyModeVisible()
end

function c_UMG_CharacterSkillButtonNewV3_Mobile:PlayAnimationWithCallback(curWidget, AnimName, CallbackFunc, CallbackParams)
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

function c_UMG_CharacterSkillButtonNewV3_Mobile:OnLockButtonClicked()
  local MobileOperationModule = self:GetOtherSubModule("MobileOperation")
  if MobileOperationModule then
    MobileOperationModule:TrackDataReport_MobileControl_TargetChange()
  end
end

return c_UMG_CharacterSkillButtonNewV3_Mobile
