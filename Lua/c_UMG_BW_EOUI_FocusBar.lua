local c_UMG_BW_EOUI_FocusBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_EOUI_FocusBar:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Vis_ProgressChange = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Warning = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Vis_ProgressChange = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Vis_Warning = UE.ESlateVisibility.Visible
  self.TimeOfWarning = self.WidgetBP.TimeOfWarning or 1
  self.Timer_Warning = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Warning:Bind(self, self.OnWarningEnd)
  self.FocusSubModule = self:GetOtherSubModule("FocusSubModule")
  if self.FocusSubModule then
    self.FocusStateManager = self.FocusSubModule:GetSubModuleSystem("FocusStateManager")
    if self.FocusStateManager then
      self.FocusStateManager.Delegate_OnAbsorbedValueAdd:Bind(self, self.OnAbsorbedValueAdd)
      self.FocusStateManager.Delegate_OnAbsorbedValueMinus:Bind(self, self.OnAbsorbedValueMinus)
    end
  end
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule ~= nil then
    self.ObserveStartHandle = self.ExposeModule.OnObserveBarShow_Event:Register(self, self.OnObserveBarShow)
    self.ObserveEndHandle = self.ExposeModule.OnObserveBarHide_Event:Register(self, self.OnObserveBarHide)
  end
  self.OverlaySlot_LeftProgressVFX = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.WidgetBP.NS_UIFX_Left)
  self.OverlaySlot_RightProgressVFX = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.WidgetBP.NS_UIFX_Right)
  self.SizeX_ProgressBar = 268
  if self.WidgetBP.SizeBox_LeftProgress then
    self.SizeX_ProgressBar = self.WidgetBP.SizeBox_LeftProgress.WidthOverride
  end
  self.progress = 0
end

function c_UMG_BW_EOUI_FocusBar:OnUnInitialize()
  if self.FocusStateManager then
    self.FocusStateManager.Delegate_OnAbsorbedValueAdd:UnBind()
    self.FocusStateManager.Delegate_OnAbsorbedValueMinus:UnBind()
  end
  if self.ExposeModule then
    self.ExposeModule.OnObserveBarShow_Event:UnRegister(self.ObserveStartHandle)
    self.ExposeModule.OnObserveBarHide_Event:UnRegister(self.ObserveEndHandle)
  end
end

function c_UMG_BW_EOUI_FocusBar:OnShow()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_BW_EOUI_FocusBar:OnHidden()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  if self.WidgetBP.NS_UIFX_Right then
    self.WidgetBP.NS_UIFX_Right:DeactivateSystem(false)
  end
  if self.WidgetBP.NS_UIFX_Left then
    self.WidgetBP.NS_UIFX_Left:DeactivateSystem(false)
  end
end

function c_UMG_BW_EOUI_FocusBar:OnCoreTick(DeltaTime)
end

function c_UMG_BW_EOUI_FocusBar:OnObserveBarShow()
  if self.WidgetBP.FocusBar_top then
    self.WidgetBP.FocusBar_top:SetRenderScale(UE.FVector2D(0.7, 0.7))
  end
  self.Timer_Warning:Reset()
  self:SetWidgetLuaBindingValue("Vis_Warning", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Vis_ProgressChange", UE.ESlateVisibility.Collapsed)
  self:UpdateProgress(1)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_EOUI_FocusBar:OnObserveBarHide()
  self:StopAnimation("Expose_start")
  if 1 == self.progress then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_BW_EOUI_FocusBar:StartObserve()
  if self.WidgetBP.Expose_Cancel then
    self:PlayAnimation("Expose_start")
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Expose_Cancel)
  end
end

function c_UMG_BW_EOUI_FocusBar:EndObserve()
  if self.WidgetBP.Expose_Cancel then
    self:PlayAnimation("Expose_Cancel")
  end
end

function c_UMG_BW_EOUI_FocusBar:SetWidgetElementLineMaterial(progress)
  self.WidgetBP.progress_bar_Left:GetDynamicMaterial():SetScalarParameterValue("Percent", progress)
  self.WidgetBP.Edge_glow_Left:GetDynamicMaterial():SetScalarParameterValue("Percent", progress)
  self.WidgetBP.progress_bar_Right:GetDynamicMaterial():SetScalarParameterValue("Percent", progress)
  self.WidgetBP.Edge_glow_Right:GetDynamicMaterial():SetScalarParameterValue("Percent", progress)
end

function c_UMG_BW_EOUI_FocusBar:OnAbsorbedValueAdd(progress)
  self:SetWidgetLuaBindingValue("Vis_ProgressChange", UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateProgress(progress)
  if 1 == self.progress then
    self.ViewModel:CloseWidget(self.WidgetName)
    self:SetWidgetLuaBindingValue("Vis_ProgressChange", UE.ESlateVisibility.Collapsed)
  end
  self:OnWarningEnd()
end

function c_UMG_BW_EOUI_FocusBar:OnAbsorbedValueMinus(progress, FocusState)
  self:SetWidgetLuaBindingValue("Vis_ProgressChange", UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateProgress(progress)
end

function c_UMG_BW_EOUI_FocusBar:UpdateProgress(progress)
  self.progress = progress
  self:SetWidgetLuaBindingValue("ProgressPercent", self.progress)
  self:SetWidgetElementLineMaterial(progress)
  if 0 == self.progress then
    self:StopAnimation("warning_End")
    self:PlayAnimation("warning_appear")
    self:SetWidgetLuaBindingValue("Vis_Warning", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.OverlaySlot_LeftProgressVFX and self.OverlaySlot_RightProgressVFX then
    local MarginLeft = UE.FMargin()
    local MarginRight = UE.FMargin()
    local Offset = self.SizeX_ProgressBar * (1 - progress)
    MarginLeft.Left = Offset
    MarginRight.Right = Offset
    self.OverlaySlot_LeftProgressVFX:SetPadding(MarginLeft)
    self.OverlaySlot_RightProgressVFX:SetPadding(MarginRight)
  end
end

function c_UMG_BW_EOUI_FocusBar:OnExposeMonster()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_EOUI_FocusBar:OnWarningEnd()
  self:StopAnimation("warning_appear")
  self:PlayAnimation("warning_End")
  self:SetWidgetLuaBindingValue("Vis_Warning", UE.ESlateVisibility.Collapsed)
end

return c_UMG_BW_EOUI_FocusBar
