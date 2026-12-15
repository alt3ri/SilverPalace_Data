local c_UMG_FocusCrosshair = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_FocusCrosshair:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Vis_FocusProgressBar = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TimeOfProgressToZero = 0.5
  self.Timer_ProgressToZero = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ProgressToZero:Bind(self, self.ProgressToZero)
  if self.WidgetBP.Image_ProgressBar then
    self.Material_ProgressBar = self.WidgetBP.Image_ProgressBar:GetDynamicMaterial()
    self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.Collapsed)
  end
  self.ExposeObserveUIModule = self:GetOtherSubModule("ExposeObserveUI")
  if self.ExposeObserveUIModule then
    self.OnBarrageTurnStartHandle = self.ExposeObserveUIModule.MultiCastDelegate_OnBarrageTurnStart:Register(self, self.OnBarrageTurnStart)
  end
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  self.FocusCrosshairSystem = self:GetSubModuleSystem("FocusCrosshair")
  self.FocusSubModule = self:GetOtherSubModule("FocusSubModule")
  if self.FocusSubModule then
    self.OnExposeMonsterHandle = self.FocusSubModule:RegisterOnExposeNPC(self, self.OnExposeMonster)
    self.FocusStateManager = self.FocusSubModule:GetSubModuleSystem("FocusStateManager")
    if self.FocusStateManager then
      self.OnObserveItemProgressChangedHandle = self.FocusStateManager.OnObserveProgressChanged:Register(self, self.OnObserveItemProgressChanged)
    end
  end
  self.bInObserveItem = false
  self.CurObserveItemID = 0
  self.CurObserveItemProgress = 0
  self.PrevObserveItemProgress = 0
  self.bFinishObserveItem = false
end

function c_UMG_FocusCrosshair:OnUnInitialize()
  if self.ExposeObserveUIModule then
    self.ExposeObserveUIModule.MultiCastDelegate_OnBarrageTurnStart:UnRegister(self.OnBarrageTurnStartHandle)
  end
  if self.OnExposeMonsterHandle then
    self.FocusSubModule:UnRegisterOnExposeNPC(self.OnExposeMonsterHandle)
    self.OnExposeMonsterHandle = nil
  end
  if self.FocusStateManager then
    self.FocusStateManager.OnObserveProgressChanged:UnRegister(self.OnObserveItemProgressChangedHandle)
  end
end

function c_UMG_FocusCrosshair:OnShow()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_FocusCrosshair:OnHidden()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_FocusCrosshair:OnCoreTick(DeltaTime)
  self.Timer_ProgressToZero:TickEvent(DeltaTime)
  self:DeceaseObserveProgressTick()
  if not self.bCoreTick then
    return
  end
  if self.Material_ProgressBar and self.bInObserveNPC then
    self.Material_ProgressBar:SetScalarParameterValue("Percent", self.FocusCrosshairSystem:GetCurProgress())
  end
end

function c_UMG_FocusCrosshair:Open()
  self:ResetAnimation()
  self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.Collapsed)
  self.Material_ProgressBar:SetScalarParameterValue("Percent", 0)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_FocusCrosshair:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_FocusCrosshair:StartObserve()
  self.bInObserveNPC = true
  self.bExposeMonster = false
  if self.FocusCrosshairSystem:IsProgressReachMax() then
    self:OnProgressReachMax()
  else
    self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.SelfHitTestInvisible)
    self.bCoreTick = true
  end
end

function c_UMG_FocusCrosshair:EndObserve()
  self.bInObserveNPC = false
  self.Material_ProgressBar:SetScalarParameterValue("Percent", 0)
  self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.Collapsed)
  if self.FocusCrosshairSystem:IsProgressReachMax() then
    if self.FocusCrosshairSystem:IsObserveMonster() and not self.bExposeMonster then
      self:PlayAnimation("Wolf_Out")
    end
  else
    self:StopAnimation("Focus_In")
    self:StopAnimation("Focus_Loop")
    self:PlayAnimation("Focus_Out")
  end
end

function c_UMG_FocusCrosshair:OnProgressReachMax()
  self.bCoreTick = false
  self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.Collapsed)
  self:StopAnimation("Focus_In")
  self:StopAnimation("Focus_Loop")
  if self.FocusCrosshairSystem:IsObserveMonster() then
    self:PlayAnimation("Wolf_Switch")
  else
    self:PlayAnimation("Normal_Switch")
  end
end

function c_UMG_FocusCrosshair:ResetAnimation()
  self:StopAnimation("Wolf_Switch")
  self:StopAnimation("Normal_Switch")
  self:StopAnimation("Focus_In")
  self:StopAnimation("Focus_Out")
  self:PlayAnimation("Reset")
end

function c_UMG_FocusCrosshair:OnBarrageTurnStart()
  self:StopAnimation("Focus_Loop")
  if not self.FocusCrosshairSystem:IsProgressReachMax() then
    self:PlayAnimation("Focus_In")
  end
end

function c_UMG_FocusCrosshair:OnExposeMonster()
  self.bExposeMonster = true
end

function c_UMG_FocusCrosshair:Focus_In_OnAnimationEnd()
  self:PlayAnimation("Focus_Loop", 0, 0)
end

function c_UMG_FocusCrosshair:OnObserveItemProgressChanged(ObserveItemID, Progress)
  if self.CurObserveItemID ~= ObserveItemID then
    self.CurObserveItemID = ObserveItemID
    if self.bInObserveItem and 0 == ObserveItemID then
      self.bInObserveItem = false
      self:StopObserveItem()
    end
    if 0 == self.CurObserveItemID then
      self.bInObserveItem = false
      return
    end
    if 1 == Progress then
      return
    end
    if not self.bInObserveItem then
      self.bInObserveItem = true
      self:StartObserveItem()
    end
  elseif self.CurObserveItemID > 0 and self.bInObserveItem and not self.bFinishObserveItem then
    self.CurObserveItemProgress = Progress
    if self.Material_ProgressBar then
      self.Material_ProgressBar:SetScalarParameterValue("Percent", Progress)
    end
    if 1 == Progress then
      self.bFinishObserveItem = true
      self:PlayAnimation("Full_Switch")
    end
  end
end

function c_UMG_FocusCrosshair:StartObserveItem()
  self.bInObserveItem = true
  self.bFinishObserveItem = false
  if self.Material_ProgressBar then
    self.Material_ProgressBar:SetScalarParameterValue("Percent", 0)
  end
  self:StopAnimation("Full_Switch")
  self:StopAnimation("Wolf_Out")
  self:StopAnimation("Wolf_Switch")
  self:StopAnimation("Normal_Switch")
  self:PlayAnimation("Reset")
  self.Timer_ProgressToZero:Reset()
  self:SetWidgetLuaBindingValue("Vis_FocusProgressBar", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Image_ProgressBar:SetRenderScale(UE.FVector2D(1, 1))
  self.WidgetBP.Image_ProgressBar:SetRenderOpacity(1)
end

function c_UMG_FocusCrosshair:StopObserveItem()
  if 1 == self.CurObserveItemProgress then
    return
  end
  self.PrevObserveItemProgress = self.CurObserveItemProgress
  self.Timer_ProgressToZero:Reset()
  self.Timer_ProgressToZero:Start(false, self.TimeOfProgressToZero)
end

function c_UMG_FocusCrosshair:ProgressToZero()
  if self.Material_ProgressBar then
    self.Material_ProgressBar:SetScalarParameterValue("Percent", 0)
  end
end

function c_UMG_FocusCrosshair:DeceaseObserveProgressTick()
  if self.Timer_ProgressToZero:IsStart() then
    local Progress = UE.UKismetMathLibrary.Lerp(self.PrevObserveItemProgress, 0, self.Timer_ProgressToZero:GetTimerPercent())
    if self.Material_ProgressBar then
      self.Material_ProgressBar:SetScalarParameterValue("Percent", Progress)
    end
  end
end

function c_UMG_FocusCrosshair:IsFloatEqual(a, b)
  if math.abs(a - b) < 0.001 then
    return true
  end
  return false
end

return c_UMG_FocusCrosshair
