local c_UMG_HorseRace_Speed = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Speed:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_speed_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Speed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pro_Green_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    VX_Progress_Handle_Green_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VX_Progress_Handle_Blue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VX_MaxLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_Green_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Switcher_Buff_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Pro_Blue_2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Blue_3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Blue_1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.WidgetBinding.Txt_Speed_Text = "0.0"
  self.WidgetBinding.Pro_Green_Percent = 1
  self.WidgetBinding.Pro_Blue_1_Percent = 0
  self.WidgetBinding.Pro_Blue_2_Percent = 0
  self.WidgetBinding.Pro_Blue_3_Percent = 0
  self.WidgetBinding.VX_Progress_Handle_Green_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.VX_Progress_Handle_Blue_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.VX_MaxLight_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Switcher_Buff_ActiveWidgetIndex = 0
  if self.WidgetBP.VX_Progress_Handle_Green and self.WidgetBP.VX_Progress_Handle_Blue then
    self.HighlightMaterial_Green = self.WidgetBP.VX_Progress_Handle_Green:GetDynamicMaterial()
    self.HighlightMaterial_Blue = self.WidgetBP.VX_Progress_Handle_Blue:GetDynamicMaterial()
  end
  if self.WidgetBP.Img_speed then
    self.SpeedMaterial = self.WidgetBP.Img_speed:GetDynamicMaterial()
  end
  self.StaminaPercent = 1
  self.BoostPercent = 0
  self.CurSpeed = 0
  self.MaxSpeed = self.WidgetBP.MaxSpeed or 1500
  self.BoostRank = 0
  self.bInEmptyStaminaBar = false
  self.bIsDrifting = false
  self.bInSprint = false
  self.bInAccelerateBoard = false
  self.bInDecelerateBoard = false
  self.ESpeedCurveState = self.ParentSubModule.SubModuleConfig.ESpeedCurveState
  self.CurSpeedCurveState = self.ESpeedCurveState.None
  self.CurSpeedCurveArgs = {Wave_IntensityTotal = 0.6}
  self.TimeOfChangeCurve = 0.5
  self.Timer_ChangeCurve = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ChangeCurve:Bind(self, self.ChangeCurveEnd)
  self.CurActiveBuffTypeMap = {}
  self.RaceCharacterManagerModule = self:GetOtherSubModule("RaceCharacterManager")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  self.EBuffType = self.ParentSubModule.SubModuleConfig.EBuffType
  if self.HorseRaceHudSystemModule then
    self.OnBuffChangedHandle = self.HorseRaceHudSystemModule:RegisterOnBuffChanged(self, self.OnBuffChanged)
  end
  self.HorseRaceHudSystem = self:GetSubModuleSystem("HorseRaceHUD")
  self.OnInitDataFinishHandle = self.HorseRaceHudSystem.MultiDelegate_InitDataFinish:Register(self, self.OnInitDataFinish)
end

function c_UMG_HorseRace_Speed:OnUnInitialize()
  if self.OnBuffChangedHandle then
    self.HorseRaceHudSystemModule:UnRegisterOnBuffChanged(self.OnBuffChangedHandle)
    self.OnBuffChangedHandle = nil
  end
  if self.OnInitDataFinishHandle then
    self.HorseRaceHudSystem.MultiDelegate_InitDataFinish:UnRegister(self.OnInitDataFinishHandle)
    self.OnInitDataFinishHandle = nil
  end
end

function c_UMG_HorseRace_Speed:TrySyncDriftVisualState()
  local bOk, bRet = false
  if self.RaceCharacterManagerModule then
    bOk, bRet = pcall(self.RaceCharacterManagerModule.GetCurrentRCIsInDriftMode, self.RaceCharacterManagerModule)
  end
  if not bOk then
    _SP.Logger.LogWithGFrameNumber("[DriftSync] Skip: query failed")
    return
  end
  if true == bRet then
    _SP.Logger.LogWithGFrameNumber("[DriftSync] Skip: still drifting")
    return
  end
  self:StopAnimation("Drift_Max_In")
  self:StopAnimation("Drift_Max_Loop")
  self:StopAnimation("Drift_Release")
  self.WidgetBinding.VX_MaxLight_Visibility = UE.ESlateVisibility.Collapsed
  self:ResetAllBoostBar()
  self.bIsDrifting = false
end

function c_UMG_HorseRace_Speed:OnShow()
  self:BindInput()
  if self.RaceCharacterManagerModule then
    self.Timer_ChangeCurve:Reset()
    self:UpdateSpeedCurveView(true)
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  end
end

function c_UMG_HorseRace_Speed:OnHidden()
  self:UnBindInput()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_HorseRace_Speed:OnFastCoreTick(DeltaTime)
  self:UpdateData()
  self:UpdateView()
  self:UpdateCurveColor()
  self:CheckSpeedCurveState(DeltaTime)
end

function c_UMG_HorseRace_Speed:OnInitDataFinish()
  self:TrySyncDriftVisualState()
  self:UpdateData()
  self:UpdateView()
  self:UpdateCurveColor()
  if self.bInAccelerateBoard then
    self.CurSpeedCurveState = self.ESpeedCurveState.AccelerateBoard
  elseif self.bInDecelerateBoard then
    self.CurSpeedCurveState = self.ESpeedCurveState.DecelerateBoard
  elseif self.bInSprint then
    self.CurSpeedCurveState = self.ESpeedCurveState.Sprint
  else
    self.CurSpeedCurveState = self.ESpeedCurveState.None
  end
  if self.WidgetBP.Speed_Color_Change then
    self:PlayAnimation("Speed_Color_Change", self.WidgetBP.Speed_Color_Change:GetEndTime())
  end
  self:UpdateSpeedCurveView(true)
end

function c_UMG_HorseRace_Speed:UpdateData()
  self.CurSpeed = self.RaceCharacterManagerModule:GetCurrentRCLinearSpeed()
  local CurStamina, MaxStamina = self.RaceCharacterManagerModule:GetCurrentRCStaminaInfo()
  local bIsDrifting = self.RaceCharacterManagerModule:GetCurrentRCIsInDriftMode()
  local BoostRank, CurrentBoostEnergy, NextLevelBoostEnergy = self.RaceCharacterManagerModule:GetCurrentRCBoostInfo()
  local bInSprint = self.RaceCharacterManagerModule:GetCurrentRCIsInSprintMode()
  if self.bInSprint ~= bInSprint then
    self.bInSprint = bInSprint
    self.ParentSubModule.OnHorseRaceSprintChanged:Broadcast(bInSprint)
  end
  local StaminaPercent = CurStamina / MaxStamina
  local BoostPercent = 0
  if 0 == NextLevelBoostEnergy then
    BoostPercent = 1
  else
    BoostPercent = CurrentBoostEnergy / NextLevelBoostEnergy
  end
  if bIsDrifting ~= self.bIsDrifting then
    self.bIsDrifting = bIsDrifting
    self:OnRideDriftChanged()
    if self.ParentSubModule.OnHorseRaceDriftChanged then
      self.ParentSubModule.OnHorseRaceDriftChanged:Broadcast(bIsDrifting)
    end
  end
  if StaminaPercent ~= self.StaminaPercent then
    self:OnStaminaChanged(self.StaminaPercent, StaminaPercent)
    self.StaminaPercent = StaminaPercent
    self.WidgetBinding.VX_Progress_Handle_Green_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.VX_Progress_Handle_Green_Visibility = UE.ESlateVisibility.Collapsed
  end
  if BoostPercent ~= self.BoostPercent then
    self.BoostPercent = BoostPercent
    self.WidgetBinding.VX_Progress_Handle_Blue_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.VX_Progress_Handle_Blue_Visibility = UE.ESlateVisibility.Collapsed
  end
  if BoostRank ~= self.BoostRank then
    self:OnBoostRankChanged(self.BoostRank, BoostRank)
    self.BoostRank = BoostRank
  end
end

function c_UMG_HorseRace_Speed:UpdateView()
  self.WidgetBinding.Txt_Speed_Text = string.format("%.1f", self.CurSpeed / 100)
  self.WidgetBinding.Pro_Green_Percent = self.StaminaPercent
  if self.bIsDrifting then
    self:UpdateCurBoostRankBar()
  else
    self.WidgetBinding.VX_Progress_Handle_Blue_Visibility = UE.ESlateVisibility.Collapsed
  end
  if self.WidgetBinding.VX_Progress_Handle_Green_Visibility == UE.ESlateVisibility.SelfHitTestInvisible and self.HighlightMaterial_Green then
    self.HighlightMaterial_Green:SetScalarParameterValue("Percent", self.StaminaPercent)
  end
  if self.WidgetBinding.VX_Progress_Handle_Blue_Visibility == UE.ESlateVisibility.SelfHitTestInvisible and self.HighlightMaterial_Blue then
    self.HighlightMaterial_Blue:SetScalarParameterValue("Percent", self.BoostPercent)
  end
end

function c_UMG_HorseRace_Speed:OnStaminaChanged(PrevStaminaPercent, CurStaminaPercent)
  if PrevStaminaPercent < CurStaminaPercent then
    if self.bInEmptyStaminaBar and CurStaminaPercent > 0 then
      self.bInEmptyStaminaBar = false
      self:StopAnimation("BarNull_In")
      self:PlayAnimation("BarNull_In", 0, 1, 1)
    end
    if 1 == CurStaminaPercent then
      self:StopAnimation("BarNull_In")
      self:PlayAnimation("BarFull_In")
    end
  elseif CurStaminaPercent < PrevStaminaPercent and CurStaminaPercent <= 0 and not self.bInEmptyStaminaBar then
    self.bInEmptyStaminaBar = true
    self:StopAnimation("BarFull_In")
    self:StopAnimation("BarNull_In")
    self:PlayAnimation("BarNull_In")
  end
end

function c_UMG_HorseRace_Speed:BindInput()
  self.InputModule = self:GetOtherSubModule("InputSystem")
  if self.InputModule then
    self.InputModule:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self, self.OnPressSprint)
  end
end

function c_UMG_HorseRace_Speed:UnBindInput()
  if self.InputModule then
    self.InputModule:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.SpeedUp, true, self)
  end
end

function c_UMG_HorseRace_Speed:OnPressSprint()
  if not self.bIsShow then
    return
  end
  if self.bInEmptyStamina then
    self:PlayAnimation("BarDisable_In")
  end
end

function c_UMG_HorseRace_Speed:OnBoostRankChanged(PrevBoostRank, CurBoostRank)
  if PrevBoostRank < CurBoostRank then
    self:PlayAnimation("Drift_Max_In")
    local Rank = PrevBoostRank + 1
    if Rank >= 1 and Rank <= 3 then
      self.WidgetBinding["Pro_Blue_" .. tostring(Rank) .. "_Percent"] = 1
    end
  end
end

function c_UMG_HorseRace_Speed:OnRideDriftChanged()
  if not self.bIsDrifting then
    self:StopAnimation("Drift_Max_In")
    self:StopAnimation("Drift_Max_Loop")
    self.WidgetBinding.VX_MaxLight_Visibility = UE.ESlateVisibility.Collapsed
    if self.BoostRank > 0 then
      self:PlayAnimation("Drift_Release")
    else
      self:Drift_Release_OnAnimationEnd()
    end
  else
    self:StopAnimation("Drift_Release")
  end
end

function c_UMG_HorseRace_Speed:Drift_Max_In_OnAnimationEnd()
  if 3 ~= self.BoostRank then
    return
  end
  self.WidgetBinding.VX_MaxLight_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:PlayAnimation("Drift_Max_Loop")
end

function c_UMG_HorseRace_Speed:Drift_Release_OnAnimationEnd()
  self:ResetAllBoostBar()
end

function c_UMG_HorseRace_Speed:UpdateCurBoostRankBar()
  local CurRank = self.BoostRank + 1
  if CurRank >= 1 and CurRank <= 3 then
    self.WidgetBinding["Pro_Blue_" .. tostring(CurRank) .. "_Percent"] = self.BoostPercent
  end
end

function c_UMG_HorseRace_Speed:ResetAllBoostBar()
  self.WidgetBinding.Pro_Blue_1_Percent = 0
  self.WidgetBinding.Pro_Blue_2_Percent = 0
  self.WidgetBinding.Pro_Blue_3_Percent = 0
end

function c_UMG_HorseRace_Speed:OnBuffChanged(BuffID, BuffTypeID, bIsApply)
  local BuffType = self:ConvertBuffIDToBuffType(BuffID)
  if not BuffType then
    _SP.Logger.Log("c_UMG_HorseRace_Speed:OnBuffChanged not found BuffType,BuffID is", BuffID)
    return
  end
  _SP.Logger.LogFormat("c_UMG_HorseRace_Speed:OnBuffChanged BuffType:%d", BuffType)
  if bIsApply then
    self.CurActiveBuffTypeMap[BuffType] = 1
    self:CheckPlayBuffAnimation(BuffType, true)
  else
    if not self.CurActiveBuffTypeMap[BuffType] then
      return
    end
    self.CurActiveBuffTypeMap[BuffType] = nil
    self:CheckPlayBuffAnimation(BuffType, false)
  end
end

function c_UMG_HorseRace_Speed:ConvertBuffIDToBuffType(BuffID)
  return self.ParentSubModule.SubModuleConfig.BuffIDToBuffTypeMap[BuffID]
end

function c_UMG_HorseRace_Speed:CheckPlayBuffAnimation(BuffType, bIsApply)
  _SP.Logger.LogFormat("c_UMG_HorseRace_Speed:CheckPlayBuffAnimation BuffType:%d,bIsApply:%s", BuffType, tostring(bIsApply))
  if bIsApply then
    if BuffType == self.EBuffType.StaminaRecover then
      self:StopAnimation("Bar_Increase_Reset")
      self:PlayAnimation("Bar_Increase_Loop", 0, 0)
    elseif BuffType == self.EBuffType.AccelerateBoard then
      self.WidgetBinding.Switcher_Buff_ActiveWidgetIndex = 1
      self:StopAnimation("Speed_Change_Out")
      self:PlayAnimation("Speed_Change_In")
      self.bInAccelerateBoard = true
      self.bInDecelerateBoard = false
    elseif BuffType == self.EBuffType.DecelerateBoard then
      self.WidgetBinding.Switcher_Buff_ActiveWidgetIndex = 2
      self:StopAnimation("Speed_Change_Out")
      self:PlayAnimation("Speed_Change_In")
      self.bInDecelerateBoard = true
      self.bInAccelerateBoard = false
    end
  elseif BuffType == self.EBuffType.StaminaRecover then
    self:StopAnimation("Bar_Increase_Loop")
    self:PlayAnimation("Bar_Increase_Reset")
  elseif BuffType == self.EBuffType.AccelerateBoard then
    self:StopAnimation("Speed_Change_In")
    self:PlayAnimation("Speed_Change_Out")
    self.bInAccelerateBoard = false
  elseif BuffType == self.EBuffType.DecelerateBoard then
    self:StopAnimation("Speed_Change_In")
    self:PlayAnimation("Speed_Change_Out")
    self.bInDecelerateBoard = false
  end
end

function c_UMG_HorseRace_Speed:Speed_Change_Out_OnAnimationEnd()
  self.WidgetBinding.Switcher_Buff_ActiveWidgetIndex = 0
end

function c_UMG_HorseRace_Speed:UpdateCurveColor()
end

function c_UMG_HorseRace_Speed:CheckSpeedCurveState(DeltaTime)
  local CurSpeedCurveState = self.ESpeedCurveState.None
  if self.bInAccelerateBoard then
    CurSpeedCurveState = self.ESpeedCurveState.AccelerateBoard
  elseif self.bInDecelerateBoard then
    CurSpeedCurveState = self.ESpeedCurveState.DecelerateBoard
  elseif self.bInSprint then
    CurSpeedCurveState = self.ESpeedCurveState.Sprint
  else
    CurSpeedCurveState = self.ESpeedCurveState.None
  end
  if self.CurSpeedCurveState ~= CurSpeedCurveState then
    if CurSpeedCurveState == self.ESpeedCurveState.DecelerateBoard then
      self:StopAnimation("Speed_Color_Change")
      self:PlayAnimation("Speed_Color_Change", 0, 1, 1)
    elseif self.CurSpeedCurveState == self.ESpeedCurveState.DecelerateBoard then
      self:StopAnimation("Speed_Color_Change")
      self:PlayAnimation("Speed_Color_Change")
    end
    self.CurSpeedCurveState = CurSpeedCurveState
    _SP.Logger.Log("c_UMG_HorseRace_Speed:CheckSpeedCurveState CurSpeedCurveState", CurSpeedCurveState)
    self.Timer_ChangeCurve:Reset()
    self.Timer_ChangeCurve:Start(false, self.TimeOfChangeCurve)
  end
  if DeltaTime then
    self.Timer_ChangeCurve:TickEvent(DeltaTime)
  end
  if self.Timer_ChangeCurve:IsStart() then
    self:UpdateSpeedCurveView()
  end
end

function c_UMG_HorseRace_Speed:UpdateSpeedCurveView(bForce)
  local TargetTextureParams = self.ParentSubModule.SubModuleConfig.SpeedCurveStateTextureParamsMap[self.CurSpeedCurveState]
  if not TargetTextureParams then
    return
  end
  local TimerPercent = self.Timer_ChangeCurve:GetTimerPercent()
  if bForce then
    TimerPercent = 1
  end
  if self.SpeedMaterial then
    local Wave_IntensityTotal = UE.UKismetMathLibrary.Lerp(self.CurSpeedCurveArgs.Wave_IntensityTotal, TargetTextureParams.Wave_IntensityTotal, TimerPercent)
    self.SpeedMaterial:SetScalarParameterValue("Wave_IntensityTotal", Wave_IntensityTotal)
  end
end

function c_UMG_HorseRace_Speed:ChangeCurveEnd()
  self:UpdateSpeedCurveView(true)
  local TargetTextureParams = self.ParentSubModule.SubModuleConfig.SpeedCurveStateTextureParamsMap[self.CurSpeedCurveState]
  if TargetTextureParams then
    self.CurSpeedCurveArgs = _SP.DeepCopyTable(TargetTextureParams, {})
  end
end

return c_UMG_HorseRace_Speed
