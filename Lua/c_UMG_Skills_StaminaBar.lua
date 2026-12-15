local c_UMG_Skills_StaminaBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Skills_StaminaBar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_White_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  if self.WidgetBP.StaminaBar then
    self.CanvasSlot_StaminaBar = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.StaminaBar)
  end
  self.WidgetBinding.ProgressBar_White_Percent = 0
  self.WidgetBinding.ProgressBar_Delay_Percent = 0
  self.WidgetBinding.ProgressBar_Fill_Percent = 0
  self.Curve_StaminaBarColor = self.WidgetBP.Curve_StaminaBarColor
  self.EStaminaState = {
    Normal = 1,
    Few = 2,
    Empty = 3
  }
  self.CurStaminaState = self.EStaminaState.Normal
  self.HighlightOffset = 0.025
  self.TimeToDelayChange = self.WidgetBP.TimeToDelayChange or 1
  self.Timer_DelayChange = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_DelayChange:Bind(self, self.OnDelayChange)
  self.TimeToCatchUp = self.WidgetBP.TimeToCatchUp or 0.5
  self.Timer_CatchUp = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CatchUp:Bind(self, self.OnCatchUpEnd)
  self.LowPercent = self.WidgetBP.LowPercent or 0.3
  self.DelayPercent = 0.0
  self.InputHandleList = {}
  self.StaminaBarOffset = self.WidgetBP.StaminaBarOffset or UE.FVector2D(150, 100)
  self:InitSafeZoneSize()
  self.BattleStaminaBarSystem = self:GetSubModuleSystem("Skills_StaminaBar")
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.LerpDuration = self.WidgetBP.LerpDuration or 0.2
  self.TempPos = UE.FVector2D()
  self.bLerpFinished = true
end

function c_UMG_Skills_StaminaBar:OnUnInitialize()
end

function c_UMG_Skills_StaminaBar:OnShow()
  self:StopAnimation("BarDisable_In")
  self:StopAnimation("BarNull_In")
  self:StopAnimation("BarFull_In")
  self:StopAnimation("LowStamina_In")
  self.CurStaminaState = self.EStaminaState.Normal
  self:PlayAnimation("Reset")
  self:RegisterInputEvent()
end

function c_UMG_Skills_StaminaBar:OnHidden()
  self:UnRegisterInputEvent()
end

function c_UMG_Skills_StaminaBar:RegisterInputEvent()
  if not self.InputSystemModule then
    return
  end
  local InputKeyList = {
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_LeftShift,
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A,
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse1,
    _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB
  }
  for _, InputLogicKey in pairs(InputKeyList) do
    self.InputHandleList[#self.InputHandleList + 1] = self.InputSystemModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, InputLogicKey, UE.ESPInputTriggerType.Pressed, self, self.OnPressKeyOfCostStamina)
  end
end

function c_UMG_Skills_StaminaBar:UnRegisterInputEvent()
  if not self.InputSystemModule then
    return
  end
  for _, InputHandle in pairs(self.InputHandleList) do
    self.InputSystemModule:UnBindLogicKeyEvent(InputHandle)
  end
  self.InputHandleList = {}
end

function c_UMG_Skills_StaminaBar:ResetData()
  self.Timer_DelayChange:Reset()
  self.Timer_CatchUp:Reset()
  self.WidgetBinding.ProgressBar_Delay_Percent = 0
  self.DelayPercent = 0
end

local LocalPos = UE.FVector2D(0, 0)

function c_UMG_Skills_StaminaBar:UpdateStaminaBarPos(ScreenPosition)
  if not self.CanvasSlot_StaminaBar or not self.WidgetBP.CanvasPanel_Screen then
    return
  end
  local Geometry = self.WidgetBP.CanvasPanel_Screen:GetCachedGeometry()
  if not Geometry then
    return
  end
  local LocalSize = UE.USlateBlueprintLibrary.GetLocalSize(Geometry)
  if LocalSize.X <= 0 or LocalSize.Y <= 0 then
    return
  end
  UE.USlateBlueprintLibrary.ScreenToWidgetLocal(_SP.GetWorld(), Geometry, ScreenPosition, LocalPos, false)
  LocalPos.X = LocalPos.X + self.StaminaBarOffset.X
  LocalPos.Y = LocalPos.Y + self.StaminaBarOffset.Y
  if self.TargetPos == nil then
    self.TargetPos = {
      X = LocalPos.X,
      Y = LocalPos.Y
    }
    self.CurrentPos = {
      X = LocalPos.X,
      Y = LocalPos.Y
    }
    self.StartPos = {
      X = LocalPos.X,
      Y = LocalPos.Y
    }
    self.LerpTime = self.LerpDuration
    self.CanvasSlot_StaminaBar:SetPosition(LocalPos)
    self.TempPos.X = LocalPos.X
    self.TempPos.Y = LocalPos.Y
    return
  end
  local dx = LocalPos.X - self.TargetPos.X
  local dy = LocalPos.Y - self.TargetPos.Y
  if dx * dx + dy * dy < self.WidgetBP.MinOffset * self.WidgetBP.MinOffset then
    return
  end
  self.TargetPos.X = LocalPos.X
  self.TargetPos.Y = LocalPos.Y
  self.StartPos.X = self.CurrentPos.X
  self.StartPos.Y = self.CurrentPos.Y
  self.LerpTime = 0
  self.bLerpFinished = false
end

function c_UMG_Skills_StaminaBar:UpdateStaminaState()
  local Progress = self.StaminaInfo.StaminaProgress
  local CurStaminaState = self.EStaminaState.Normal
  if Progress <= 0 then
    CurStaminaState = self.EStaminaState.Empty
  elseif Progress <= self.LowPercent then
    CurStaminaState = self.EStaminaState.Few
  else
    CurStaminaState = self.EStaminaState.Normal
  end
  if CurStaminaState ~= self.CurStaminaState then
    local PrevStaminaState = self.CurStaminaState
    self.CurStaminaState = CurStaminaState
    self:UpdateStaminaStateView(PrevStaminaState)
  end
end

function c_UMG_Skills_StaminaBar:UpdateStaminaStateView(PrevStaminaState)
  if self.CurStaminaState == self.EStaminaState.Normal then
    self:StopAnimation("BarNull_In")
    self:StopAnimation("LowStamina_In")
    self:PlayAnimation("LowStamina_In", 0, 1, 1)
  elseif self.CurStaminaState == self.EStaminaState.Few then
    self:StopAnimation("BarNull_In")
    self:StopAnimation("LowStamina_In")
    self:PlayAnimation("LowStamina_In")
  elseif self.CurStaminaState == self.EStaminaState.Empty then
    self:PlayAnimation("BarNull_In")
  end
end

function c_UMG_Skills_StaminaBar:OnFastCoreTick(DeltaTime)
  self.Timer_DelayChange:TickEvent(DeltaTime)
  self.Timer_CatchUp:TickEvent(DeltaTime)
  self.StaminaInfo = self.BattleStaminaBarSystem:GetStaminaInfo()
  self.WidgetBinding.ProgressBar_Fill_Percent = self.StaminaInfo.StaminaProgress
  if self.StaminaInfo.bConsumeStamina and not self.Timer_CatchUp:IsStart() then
    if not self.Timer_DelayChange:IsStart() then
      local PrevStamina = self.StaminaInfo.PrevStaminaProgress
      self.DelayPercent = PrevStamina
      self.WidgetBinding.ProgressBar_Delay_Percent = PrevStamina
    end
    self.Timer_DelayChange:Reset()
    self.Timer_DelayChange:Start(false, self.TimeToDelayChange)
  end
  if self.Timer_CatchUp:IsStart() then
    local Percent = UE.UKismetMathLibrary.Lerp(self.DelayPercent, self.StaminaInfo.StaminaProgress, self.Timer_CatchUp:GetTimerPercent())
    self.WidgetBinding.ProgressBar_Delay_Percent = Percent
  end
  if self.StaminaInfo.StaminaProgress <= 0 then
    self.WidgetBinding.ProgressBar_White_Percent = 0
  else
    self.WidgetBinding.ProgressBar_White_Percent = self.StaminaInfo.StaminaProgress + self.HighlightOffset
  end
  if self.StaminaInfo.StaminaProgress >= 1 and self.StaminaInfo.PrevStaminaProgress < self.StaminaInfo.StaminaProgress then
    self:PlayAnimation("BarFull_In")
  end
  self:UpdateStaminaState()
  self:UpdateStaminaColor()
  if self.TargetPos ~= nil then
    if self.bLerpFinished == true then
      return
    end
    self.LerpTime = self.LerpTime + DeltaTime
    local alpha = self.LerpTime / self.LerpDuration
    if alpha > 1.0 then
      alpha = 1.0
      self.bLerpFinished = true
    end
    self.CurrentPos.X = self.StartPos.X + (self.TargetPos.X - self.StartPos.X) * alpha
    self.CurrentPos.Y = self.StartPos.Y + (self.TargetPos.Y - self.StartPos.Y) * alpha
    self.TempPos.X = self.CurrentPos.X
    self.TempPos.Y = self.CurrentPos.Y
    self.CanvasSlot_StaminaBar:SetPosition(self.TempPos)
  end
end

function c_UMG_Skills_StaminaBar:OnDelayChange()
  self.Timer_CatchUp:Reset()
  self.Timer_CatchUp:Start(false, self.TimeToCatchUp)
end

function c_UMG_Skills_StaminaBar:OnCatchUpEnd()
  self.WidgetBinding.ProgressBar_Delay_Percent = 0
  self.DelayPercent = 0
end

function c_UMG_Skills_StaminaBar:UpdateStaminaColor()
  if not self.Curve_StaminaBarColor then
    return
  end
  local LinearColorValue = self.Curve_StaminaBarColor:GetLinearColorValue(self.StaminaInfo.StaminaProgress)
  self.WidgetBinding.ProgressBar_Fill_FillColorAndOpacity = LinearColorValue
end

function c_UMG_Skills_StaminaBar:InitSafeZoneSize()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.MinSafeZoneSizeX = ViewportSize.X / 3
  self.MaxSafeZoneSizeX = ViewportSize.X / 3 * 2
  self.MinSafeZoneSizeY = ViewportSize.Y / 3
  self.MaxSafeZoneSizeY = ViewportSize.Y / 3 * 2
end

function c_UMG_Skills_StaminaBar:OnPressKeyOfCostStamina()
  if self.CurStaminaState == self.EStaminaState.Empty then
    self:PlayAnimation("BarDisable_In")
  end
end

return c_UMG_Skills_StaminaBar
