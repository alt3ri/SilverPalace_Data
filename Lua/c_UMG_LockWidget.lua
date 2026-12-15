local c_UMG_LockWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LockWidget:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_HardLock01_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SoftLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_HardLockUp_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_HardLockdown_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SoftLock01_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HardLock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.StunStateColor = _SP.BaseType.FLinearColor:new(0.745404, 0.045186, 0.045186, 1)
  self.NormalStateColor = _SP.BaseType.FLinearColor:new(1, 1, 1, 1)
  self.LastPositionX = 0
  self.LastPositionY = 0
  self.bIsInHardLockState = false
  self.bShowCanExecuteColor = false
end

function c_UMG_LockWidget:OnUnInitialize()
end

function c_UMG_LockWidget:OnShow()
  self.bIsInHardLockState = false
  self:PlayAnimation("SoftLock_In", 0, 1, 0, 1)
end

function c_UMG_LockWidget:OnHidden()
end

function c_UMG_LockWidget:SetLockTypeVisible(bHardLock, bVisible)
  local Visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  if bHardLock then
    self:SetWidgetLuaBindingValue("HardLock_Visibility", Visibility)
  else
    self:SetWidgetLuaBindingValue("SoftLock_Visibility", Visibility)
  end
end

function c_UMG_LockWidget:ChangeLockType(bHardLock)
  if self.bIsInHardLockState == bHardLock then
    return
  end
  if bHardLock then
    self:StopAnimation("SoftLock_Loop")
    self:StopAnimation("SoftLock_In")
    self:PlayAnimation("SoftToHard", 0, 1, 0, 1)
  else
    self:StopAnimation("HardLock_In")
    self:StopAnimation("HardLock_Loop")
    self:PlayAnimation("HardToSoft", 0, 1, 0, 1)
  end
  self.bIsInHardLockState = bHardLock
end

function c_UMG_LockWidget:UpdateLockStunStateColor(bCanExecute)
  if self.bShowCanExecuteColor == bCanExecute then
    return
  end
  self.bShowCanExecuteColor = bCanExecute
  local color = bCanExecute and self.StunStateColor or self.NormalStateColor
  self:SetWidgetLuaBindingValue("Image_HardLock01_ColorAndOpacity", color)
  self:SetWidgetLuaBindingValue("Image_HardLockUp_ColorAndOpacity", color)
  self:SetWidgetLuaBindingValue("Image_HardLockdown_ColorAndOpacity", color)
  self:SetWidgetLuaBindingValue("Image_SoftLock01_ColorAndOpacity", color)
end

function c_UMG_LockWidget:SoftLock_In_OnAnimationEnd()
  self:PlaySoftLockLoopAnimation()
end

function c_UMG_LockWidget:HardLock_In_OnAnimationEnd()
  self:PlayHardLockLoopAnimation()
end

function c_UMG_LockWidget:SoftToHard_OnAnimationEnd()
  self:PlayHardLockLoopAnimation()
end

function c_UMG_LockWidget:HardToSoft_OnAnimationEnd()
  self:PlaySoftLockLoopAnimation()
end

function c_UMG_LockWidget:PlaySoftLockLoopAnimation()
  self:StopAnimation("HardLock_Loop")
  self:PlayAnimation("SoftLock_Loop", 0, 0, 0, 1)
end

function c_UMG_LockWidget:PlayHardLockLoopAnimation()
  self:StopAnimation("SoftLock_Loop")
  self:PlayAnimation("HardLock_Loop", 0, 0, 0, 1)
end

function c_UMG_LockWidget:PlayLockOutAnimation()
  if self.bIsInHardLockState then
    self:StopAnimation("HardLock_Loop")
    self:StopAnimation("HardLock_In")
    self:PlayAnimation("HardLock_Out", 0, 1, 0, 1)
  else
    self:StopAnimation("SoftLock_Loop")
    self:StopAnimation("SoftLock_In")
    self:PlayAnimation("SoftLock_Out", 0, 1, 0, 1)
  end
end

function c_UMG_LockWidget:PlayLockInAnimation()
  if self.bIsInHardLockState then
    self:StopAnimation("HardLock_Out")
    self:PlayAnimation("HardLock_In", 0, 1, 0, 1)
  else
    self:StopAnimation("SoftLock_Out")
    self:PlayAnimation("SoftLock_In", 0, 1, 0, 1)
  end
end

function c_UMG_LockWidget:AddWidgetToPanel(Widget, PositionX, PositionY)
  local CanvasPanelSlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.AddWidgetPanel, self.WidgetBP, self.ControllerID, Widget)
  if nil ~= CanvasPanelSlot then
    local Anchor = UE.FAnchors()
    Anchor.Minimum = UE.FVector2D(0.5, 0.5)
    Anchor.Maximum = UE.FVector2D(0.5, 0.5)
    CanvasPanelSlot:SetAnchors(Anchor)
    CanvasPanelSlot:SetPosition(UE.FVector2D(PositionX, PositionY))
  end
end

return c_UMG_LockWidget
