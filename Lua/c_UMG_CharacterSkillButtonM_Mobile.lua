local c_UMG_CharacterSkillButtonM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local UltimateBtnState = {
  Default = 0,
  FullEffect = 1,
  CD = 2
}

function c_UMG_CharacterSkillButtonM:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SkillUltimateBtnSwitVal = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SkillUltBtnCdTime = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SkillBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnAttackVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnWeaponVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnUltimateVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnSprintVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnAimVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnExecutionVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SkillBtnExecCount = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SkillBtnExecOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    SkillBtnCDVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnAttackOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    BtnWeaponOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    BtnUltimateOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    SkillUltLoopVX_Opacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BtnUltimateCDOpac = _SP.CommonDefine.WidgetLuaBindingType.float,
    SkillUltBtnBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    SkillBtnBarVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SkillBtnNiagaraVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.DodgeController = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SubModule_SkillsButton/Controller/lt_SkillButton_DodgeController").New(self.WidgetBP.UMG_SkillsSprintButton, self)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BtnCdDynMat1 = self.WidgetBP.CD_progress_bar:GetDynamicMaterial()
  self.IsShowSlashBtn = false
  self.IsFirstTick = true
  self.CurUltimateBtnStateList = {
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default
  }
  self.SkillUltimateBtnSwitValList = {
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default,
    UltimateBtnState.Default
  }
  self.SkillUltimateBtnNiagaraActive = {
    false,
    false,
    false,
    false
  }
  self.SkillButtonStateInfo = {
    isShowAttack = true,
    isShowStrafe = true,
    isShowUltimate = true,
    isShowExecution = true,
    isShowSprint = true,
    isShowAim = true
  }
  self.preExecutionValueCur = -1
  self.preExecutionValueDelay = 0
  self.AsyncLoadHandles = {}
  self.WidgetBP.MI_BigSkill_Loop:SetRenderOpacity(0)
  self.ExecutionSkillBtn = self.WidgetBP.ExecuteBtn
  self.ExecutionProgBarMat1 = self.ExecutionSkillBtn.ProgressBar:GetDynamicMaterial()
  self.ExecutionProgBarMat2 = self.ExecutionSkillBtn.ProgressBar_Light:GetDynamicMaterial()
  self.ExecutionProgBarSpeedUpMat = self.ExecutionSkillBtn.ProgressBar_SpeedUp:GetDynamicMaterial()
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
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
end

function c_UMG_CharacterSkillButtonM:SetUltimateBtnColor()
  if not self.CharacterOperatorSystem then
    return
  end
  local roleIndex = self.CharacterOperatorSystem:GetCurRoleID()
  local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(roleIndex)
  if not roleBaseInfo then
    _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonM:SetUltimateBtnColor GetCharacterData is nil, Index = " .. roleIndex)
    self:SetWidgetLuaBindingValue("SkillBtnVisi", UE.ESlateVisibility.Collapsed)
    return
  else
    self:SetWidgetLuaBindingValue("SkillBtnVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local elementType = roleBaseInfo.Element_Type
  self.WidgetBP.MI_Click:SetColorAndOpacity(self.WidgetBP.MI_Click_01[elementType])
  self.WidgetBP.MI_Click_Glow:SetColorAndOpacity(self.WidgetBP.MI_Click_Glow_01[elementType])
  self.WidgetBP.MI_CDover:SetColorAndOpacity(self.WidgetBP.MI_CDover_01[elementType])
  self.WidgetBP.MI_CDover_Wipes:SetColorAndOpacity(self.WidgetBP.MI_CDover_Wipes_01[elementType])
  self.WidgetBP.MI_BigSkill_Loop:SetColorAndOpacity(self.WidgetBP.MI_BigSkill_Loop_01[elementType])
  self.WidgetBP.MI_BigSkill_Loop01:SetColorAndOpacity(self.WidgetBP.MI_BigSkill_Loop01_01[elementType])
  self.WidgetBP.Color_Mask:SetColorAndOpacity(self.WidgetBP.Color_Mask_01[elementType])
  self.WidgetBP.MI_Rainbow:SetColorAndOpacity(self.WidgetBP.MI_Rainbow_01[elementType])
  self.WidgetBP.MI_Click_2:SetColorAndOpacity(self.WidgetBP.MI_Click_2_01[elementType])
  self.WidgetBP.Img_Icon_Line:SetColorAndOpacity(self.WidgetBP.Img_Icon_Line_01[elementType])
  self.WidgetBP.MI_BigSkill_Glow:SetColorAndOpacity(self.WidgetBP.MI_BigSkill_Glow_01[elementType])
  self.WidgetBP.MI_StarGlow:SetColorAndOpacity(self.WidgetBP.MI_StarGlow_01[elementType])
  self.WidgetBP.Img_Par:SetColorAndOpacity(self.WidgetBP.Img_Par_01[elementType])
  self.WidgetBP.Image_Ultimate2:SetColorAndOpacity(self.WidgetBP.Skill_icon_01[elementType])
  self.WidgetBP.ProgressBar_CD:SetFillColorAndOpacity(self.WidgetBP.Color_Mask_01[elementType])
  self.WidgetBP.Bottom_plate:SetColorAndOpacity(self.WidgetBP.MI_Bottom_Plate[elementType])
  self.WidgetBP.Bottom_plate_1:SetColorAndOpacity(self.WidgetBP.MI_Bottom_Plate[elementType])
  local CurIconPaths = self:UpdateSkillIcon()
  local NiagaraPath = self.ParentSubModule.SubModuleConfig.NiagaraPath[elementType]
  if CurIconPaths.Ultimate ~= nil then
    local handle = _SP.LoadManager:AsyncLoadAsset(NiagaraPath, self, self.OnLoadNiagaraSystem, {
      self.WidgetBP,
      "Niagara_Gather"
    }, "CharacterSkillsUI")
    self.AsyncLoadHandles[handle] = handle
  end
end

function c_UMG_CharacterSkillButtonM:UpdateSkillIcon()
  local SkillButtonIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
  if not SkillButtonIconTable then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_CharacterSkillButton:UpdateSkillIcon CharacterInfo is nil"))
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
  CurIconPaths.Attack = btnIconInfo.IconID[1] and table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    btnIconInfo.PathName,
    "/icon_skill_",
    btnIconInfo.PathName,
    "_Attack0",
    tostring(btnIconInfo.IconID[1]),
    ".icon_skill_",
    btnIconInfo.PathName,
    "_Attack0",
    tostring(btnIconInfo.IconID[1])
  })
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
    self.IconLoader:LoadIcon(CurIconPaths.Strafe, self, self.OnLoadStrafeIcon, self.WidgetBP, "Image_Strafe")
  end
  if nil ~= CurIconPaths.Ultimate then
    self.IconLoader:LoadIcon(CurIconPaths.Ultimate, self, self.OnLoadUltimateIcon, self.WidgetBP, "Image_Ultimate")
  end
  if nil ~= CurIconPaths.Attack then
    self.IconLoader:LoadIcon(CurIconPaths.Attack, self, self.OnLoadStrafeIcon, self.WidgetBP, "Image_Attack")
  end
  self:SetSkillButtonBannedState()
  return CurIconPaths
end

function c_UMG_CharacterSkillButtonM:OnLoadStrafeIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName]:SetBrushFromTexture(Texture, false)
end

function c_UMG_CharacterSkillButtonM:OnLoadUltimateIcon(Texture, Widget, WidgetName)
  if not Widget then
    return
  end
  Widget[WidgetName .. 1]:SetBrushFromTexture(Texture, false)
  Widget[WidgetName .. 2]:SetBrushFromTexture(Texture, false)
end

function c_UMG_CharacterSkillButtonM:OnLoadNiagaraSystem(DelegateID, NiagaraSystem, NiagaraWidget, NiagaraWidgetName, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_CharacterSkillButtonM:OnLoadNiagaraSystem load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if nil == NiagaraSystem then
    _SP.Logger.LogError("c_UMG_CharacterSkillButtonM:OnLoadNiagaraSystem NiagaraSystem is nil, DelegateID=%s", tostring(DelegateID))
    return
  end
  if nil == NiagaraWidget or not NiagaraWidget:IsValid() then
    return
  end
  local ShowNiagara = NiagaraWidget[NiagaraWidgetName]
  ShowNiagara:UpdateNiagaraSystemReference(NiagaraSystem)
  if not self.SkillUltimateBtnNiagaraActive[self.CurRoleIndex] then
    self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterSkillButtonM:OnUnInitialize()
  if self.DodgeController then
    self.DodgeController:OnDestruct()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.BtnCdDynMat1 = nil
  self.PlayerDetailSystem = nil
  self.CharacterOperatorSystem = nil
  self.ExecutionProgBarMat1 = nil
  self.ExecutionProgBarMat2 = nil
  self.ExecutionProgBarSpeedUpMat = nil
end

function c_UMG_CharacterSkillButtonM:OnShow()
  self:BindInputEvent()
  if self.DodgeController then
    self.DodgeController:OnShow()
  end
  if self.WidgetBP.Niagara_Gather then
    self.WidgetBP.Niagara_Gather:DeactivateSystem()
    self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.Collapsed)
  end
  self:OnRoleChange()
end

function c_UMG_CharacterSkillButtonM:OnHidden()
  self.IsFirstTick = true
  if self.DodgeController then
    self.DodgeController:OnHidden()
  end
  if self.WidgetBP.Niagara_Gather then
    self.WidgetBP.Niagara_Gather:DeactivateSystem()
    self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.Collapsed)
  end
  self.preExecutionValueCur = -1
  self.preExecutionValueDelay = 0
  for _, handle in pairs(self.AsyncLoadHandles) do
    _SP.LoadManager:ReleaseLoadHandle(handle)
  end
  self.AsyncLoadHandles = {}
  self:UnbindInputEvent()
end

function c_UMG_CharacterSkillButtonM:OnRoleChange()
  if not self.CharacterOperatorSystem then
    return
  end
  self.IsFirstTick = true
  self.CurRoleIndex = self.CharacterOperatorSystem:GetCurRoleIndex()
  self:SetWidgetLuaBindingValue("SkillBtnCDVisi", self.CurUltimateBtnStateList[self.CurRoleIndex] == UltimateBtnState.CD and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SkillBtnBarVisi", self.SkillUltimateBtnSwitValList[self.CurRoleIndex] ~= UltimateBtnState.FullEffect and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SkillUltimateBtnSwitVal", self.SkillUltimateBtnSwitValList[self.CurRoleIndex] == UltimateBtnState.FullEffect and 1 or 0)
  self:SetWidgetLuaBindingValue("SkillUltLoopVX_Opacity", self.SkillUltimateBtnSwitValList[self.CurRoleIndex] == UltimateBtnState.FullEffect and 1 or 0)
  self:SetUltimateBtnColor()
end

function c_UMG_CharacterSkillButtonM:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  if UltimateValueCur and UltimateValueMax and UltimateValueMax > 0 then
    local CurPercent = UltimateValueCur / UltimateValueMax
    if CurPercent >= 1 then
      if self.CurUltimateBtnStateList[self.CurRoleIndex] == UltimateBtnState.Default then
        if self.SkillUltimateBtnSwitValList[self.CurRoleIndex] ~= UltimateBtnState.FullEffect then
          self:UltimateChangeToFull()
          self.WidgetBP.Niagara_Gather:ActivateSystem(true)
          self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.SelfHitTestInvisible)
          self.SkillUltimateBtnNiagaraActive[self.CurRoleIndex] = true
        end
      elseif self.CurUltimateBtnStateList[self.CurRoleIndex] == UltimateBtnState.CD and self.SkillUltimateBtnSwitValList[self.CurRoleIndex] ~= UltimateBtnState.Default then
        self.SkillUltimateBtnSwitValList[self.CurRoleIndex] = UltimateBtnState.Default
        self:SetWidgetLuaBindingValue("SkillUltimateBtnSwitVal", self.SkillUltimateBtnSwitValList[self.CurRoleIndex])
        self.WidgetBP.Niagara_Gather:DeactivateSystem()
        self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.Collapsed)
        self.SkillUltimateBtnNiagaraActive[self.CurRoleIndex] = false
      end
    elseif self.SkillUltimateBtnSwitValList[self.CurRoleIndex] ~= UltimateBtnState.Default then
      self.SkillUltimateBtnSwitValList[self.CurRoleIndex] = UltimateBtnState.Default
      self:SetWidgetLuaBindingValue("SkillUltimateBtnSwitVal", self.SkillUltimateBtnSwitValList[self.CurRoleIndex])
      self.WidgetBP.Niagara_Gather:DeactivateSystem()
      self:SetWidgetLuaBindingValue("SkillBtnNiagaraVisi", UE.ESlateVisibility.Collapsed)
      self.SkillUltimateBtnNiagaraActive[self.CurRoleIndex] = false
      self:SetWidgetLuaBindingValue("SkillBtnBarVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:SetWidgetLuaBindingValue("SkillUltBtnBarVal", CurPercent)
  end
end

function c_UMG_CharacterSkillButtonM:UltimateChangeToFull()
  self.CurUltimateBtnStateList[self.CurRoleIndex] = UltimateBtnState.FullEffect
  self.SkillUltimateBtnSwitValList[self.CurRoleIndex] = UltimateBtnState.FullEffect
  self:SetWidgetLuaBindingValue("SkillUltimateBtnSwitVal", UltimateBtnState.FullEffect)
  local AnimTime = 0
  if self.IsFirstTick then
    AnimTime = self.WidgetBP.Ultimate_available_prompt:GetEndTime() - 0.01
  else
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Ultimate_available_prompt, AnimTime)
  self:SetWidgetLuaBindingValue("SkillBtnBarVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterSkillButtonM:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  if UltimateCDCur and UltimateCDMax and UltimateCDTime then
    if UltimateCDCur == UltimateCDMax or 0 == UltimateCDCur then
      if self.CurUltimateBtnStateList[self.CurRoleIndex] == UltimateBtnState.CD then
        self:SetWidgetLuaBindingValue("SkillBtnCDVisi", UE.ESlateVisibility.Collapsed)
        self.CurUltimateBtnStateList[self.CurRoleIndex] = UltimateBtnState.Default
        if 1 ~= self.ViewModel.SkillUltBtnBarVal and not self.IsFirstTick then
          self.WidgetBP:PlayAnimation(self.WidgetBP.Ultimate_CDover_prompt)
        end
      end
    else
      if self.CurUltimateBtnStateList[self.CurRoleIndex] ~= UltimateBtnState.CD then
        self.CurUltimateBtnStateList[self.CurRoleIndex] = UltimateBtnState.CD
        self:SetWidgetLuaBindingValue("SkillBtnCDVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      end
      if self.BtnCdDynMat1 then
        self.BtnCdDynMat1:SetScalarParameterValue("Percent", UltimateCDCur / UltimateCDMax)
      end
      self:SetWidgetLuaBindingValue("SkillUltBtnCdTime", UltimateCDTime)
    end
  end
  if self.IsFirstTick then
    self.IsFirstTick = false
  end
end

function c_UMG_CharacterSkillButtonM:UpdateExecutionPercent(ExecutionCD)
  self.preExecutionValueDelay = ExecutionCD > self.preExecutionValueDelay + 1 and self.preExecutionValueDelay + 1 or ExecutionCD
  self.preExecutionValueDelay = 100 == ExecutionCD and ExecutionCD or self.preExecutionValueDelay
  if self.ExecutionProgBarMat1 then
    self.ExecutionProgBarMat1:SetScalarParameterValue("Percent", self.preExecutionValueDelay / 100)
  end
  if self.ExecutionProgBarMat2 then
    self.ExecutionProgBarMat2:SetScalarParameterValue("Percent", self.preExecutionValueDelay / 100)
  end
  if ExecutionCD == self.preExecutionValueCur then
    return
  end
  if ExecutionCD < 100 then
    self:SetWidgetLuaBindingValue("SkillBtnExecCount", 0)
  else
    self:SetWidgetLuaBindingValue("SkillBtnExecCount", 1)
  end
  if self.ExecutionProgBarSpeedUpMat then
    self.ExecutionProgBarSpeedUpMat:SetScalarParameterValue("Percent", ExecutionCD / 100)
  end
  self.preExecutionValueCur = ExecutionCD
end

function c_UMG_CharacterSkillButtonM:SetShowExecutionBtn(IsShow)
  if self.IsShowSlashBtn == nil then
    return
  end
  if self.IsShowSlashBtn ~= IsShow then
    if IsShow then
      self:SetWidgetLuaBindingValue("SkillBtnExecOpac", 1)
      self.WidgetBP.ExecuteBtn:StopAllAnimations()
      self.WidgetBP.ExecuteBtn:PlayAnimation(self.WidgetBP.ExecuteBtn.Execute)
    else
      self:SetWidgetLuaBindingValue("SkillBtnExecOpac", 0.4)
      self.WidgetBP.ExecuteBtn:PlayAnimation(self.WidgetBP.ExecuteBtn.Normal)
    end
    self.IsShowSlashBtn = IsShow
  end
end

function c_UMG_CharacterSkillButtonM:ShowSkillButtonByState(SkillButtonStateInfo)
  SkillButtonStateInfo = SkillButtonStateInfo or {}
  if SkillButtonStateInfo.isShowAttack and 0 == SkillButtonStateInfo.isShowAttack then
    self.SkillButtonStateInfo.isShowAttack = false
  else
    self.SkillButtonStateInfo.isShowAttack = true
  end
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
  if SkillButtonStateInfo.isShowAim and 0 == SkillButtonStateInfo.isShowAim then
    self.SkillButtonStateInfo.isShowAim = false
  else
    self.SkillButtonStateInfo.isShowAim = true
  end
  if SkillButtonStateInfo.isShowExecution and 0 == SkillButtonStateInfo.isShowExecution then
    self.SkillButtonStateInfo.isShowExecution = false
  else
    self.SkillButtonStateInfo.isShowExecution = true
  end
  self:SetSkillButtonShowState()
end

function c_UMG_CharacterSkillButtonM:SetSkillButtonBannedState()
  if self.curRoleSkillStateInfo[1] then
    self:SetWidgetLuaBindingValue("BtnAttackOpac", 1)
  else
    self:SetWidgetLuaBindingValue("BtnAttackOpac", 0.4)
  end
  if self.curRoleSkillStateInfo[2] then
    self:SetWidgetLuaBindingValue("BtnWeaponOpac", 1)
  else
    self:SetWidgetLuaBindingValue("BtnWeaponOpac", 0.4)
  end
  if self.curRoleSkillStateInfo[3] then
    self:SetWidgetLuaBindingValue("BtnUltimateOpac", 1)
    self:SetWidgetLuaBindingValue("BtnUltimateCDOpac", 1)
  else
    self:SetWidgetLuaBindingValue("BtnUltimateOpac", 0.4)
    self:SetWidgetLuaBindingValue("BtnUltimateCDOpac", 0)
  end
end

function c_UMG_CharacterSkillButtonM:SetSkillButtonShowState()
  if self.SkillButtonStateInfo.isShowAttack then
    self:SetWidgetLuaBindingValue("BtnAttackVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnAttackVisi", UE.ESlateVisibility.Hidden)
  end
  if self.SkillButtonStateInfo.isShowStrafe then
    self:SetWidgetLuaBindingValue("BtnWeaponVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnWeaponVisi", UE.ESlateVisibility.Hidden)
  end
  if self.SkillButtonStateInfo.isShowUltimate then
    self:SetWidgetLuaBindingValue("BtnUltimateVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnUltimateVisi", UE.ESlateVisibility.Hidden)
  end
  if self.SkillButtonStateInfo.isShowExecution then
    self:SetWidgetLuaBindingValue("BtnExecutionVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnExecutionVisi", UE.ESlateVisibility.Hidden)
  end
  if self.SkillButtonStateInfo.isShowSprint then
    self:SetWidgetLuaBindingValue("BtnSprintVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnSprintVisi", UE.ESlateVisibility.Hidden)
  end
  if self.SkillButtonStateInfo.isShowAim then
    self:SetWidgetLuaBindingValue("BtnAimVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("BtnAimVisi", UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_CharacterSkillButtonM:CheckCanShowExecution()
  if self.SkillButtonStateInfo.isShowExecution then
    return true
  else
    return false
  end
end

function c_UMG_CharacterSkillButtonM:UpdateCastSkillState(SkillGroupID)
  if "A" == SkillGroupID then
    self.WidgetBP.UMG_Skills_Click_Attack:PlayAnimation(self.WidgetBP.UMG_Skills_Click_Attack.Skill_Click)
  elseif "B" == SkillGroupID then
    self.WidgetBP.UMG_SkillsSprintButton.UMG_Skills_Click:PlayAnimation(self.WidgetBP.UMG_SkillsSprintButton.UMG_Skills_Click.Skill_Click)
  elseif "D" == SkillGroupID then
    self:PlayAnimation("Ultimate_available_release")
  elseif "E" == SkillGroupID then
    self.WidgetBP.ExecuteBtn.UMG_Skills_Click:PlayAnimation(self.WidgetBP.ExecuteBtn.UMG_Skills_Click.Skill_Click)
    self.WidgetBP.ExecuteBtn:StopAllAnimations()
    self.WidgetBP.ExecuteBtn:PlayAnimation(self.WidgetBP.ExecuteBtn.Out)
  elseif "H" == SkillGroupID then
    self.WidgetBP.UMG_Skills_Click_Weapon:PlayAnimation(self.WidgetBP.UMG_Skills_Click_Weapon.Skill_Click)
  elseif "G" == SkillGroupID then
    self.WidgetBP.UMG_SkillsSprintButton:PlayAnimation(self.WidgetBP.UMG_SkillsSprintButton.Btn_Resolve)
  end
end

function c_UMG_CharacterSkillButtonM:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_Mouse2_Handle then
    self.LK_Key_Mouse2_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse2, UE.ESPInputTriggerType.Pressed, self, self.ShowLockPressed)
  end
end

function c_UMG_CharacterSkillButtonM:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_Mouse2_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_Mouse2_Handle)
    self.LK_Key_Mouse2_Handle = nil
  end
end

function c_UMG_CharacterSkillButtonM:ShowLockPressed()
  self.WidgetBP.UMG_Locking_Click:PlayAnimation(self.WidgetBP.UMG_Locking_Click.Skill_Click)
end

function c_UMG_CharacterSkillButtonM:SetVMValueHere(VM_Key, VM_Val)
  if self.ViewModel[VM_Key] ~= VM_Val then
    self:SetWidgetLuaBindingValue(VM_Key, VM_Val)
  end
end

return c_UMG_CharacterSkillButtonM
