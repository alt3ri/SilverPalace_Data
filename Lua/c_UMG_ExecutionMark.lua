local c_UMG_ExecutionMark = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ExecutionMark:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_ButtonF_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bUseLockPosition = false
  self.MonsterUniqueId = nil
  self.OnCommonInAnimationEndRegisterId = nil
  self.OnCommonOutAnimationEndRegisterId = nil
  self:RegisterCommonStateAnimationEnd()
end

function c_UMG_ExecutionMark:OnUnInitialize()
  self:UnregisterCommonStateAnimationEnd()
end

function c_UMG_ExecutionMark:OnShow()
  self:SetWidgetLuaBindingValue("Image_ButtonF_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_ExecutionMark:OnHidden()
  if self.bUseLockPosition then
    self:SetUseLockPosition(false)
  end
end

function c_UMG_ExecutionMark:UpdateCanvasPanelSlotPosition(PositionX, PositionY)
  if not PositionX or not PositionY then
    return false
  end
  if PositionX <= 0 or PositionY <= 0 then
    return false
  end
  local ExecutionCanvasPanelSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Execution)
  if ExecutionCanvasPanelSlot then
    ExecutionCanvasPanelSlot:SetPosition(UE.FVector2D(PositionX, PositionY))
    return true
  end
end

function c_UMG_ExecutionMark:UpdateExecutionVisibility(bVisible)
  local visibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Execution_Visibility", visibility)
end

function c_UMG_ExecutionMark:PlayExecutionAnimation()
  self:StopCurrentStateAnimation()
  self:PlayAnimation("Execute_PC", 0, 1, 0, 1)
end

function c_UMG_ExecutionMark:SetMonsterUniqueId(MonsterUniqueId)
  if self.MonsterUniqueId == MonsterUniqueId then
    return
  end
  self.WidgetBP.MonsterUniqueId = MonsterUniqueId
  self.MonsterUniqueId = MonsterUniqueId
end

function c_UMG_ExecutionMark:SetUseLockPosition(bUseLockPosition)
  self.WidgetBP.bUseLockPosition = bUseLockPosition
  self.bUseLockPosition = bUseLockPosition
end

function c_UMG_ExecutionMark:UpdateExecutionPercent(Percent)
  local material = self.WidgetBP.Image_ProgressBar:GetDynamicMaterial()
  if material then
    material:SetScalarParameterValue("Percent", Percent)
  end
end

function c_UMG_ExecutionMark:UpdateExecutionText()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000012151)
end

function c_UMG_ExecutionMark:RegisterCommonStateAnimationEnd()
  self.OnCommonInAnimationEndRegisterId = self:RegisterCommonInAnimationEndDelegate(self, self.OnCommonInAnimationEnd)
  self.OnCommonOutAnimationEndRegisterId = self:RegisterCommonOutAnimationEndDelegate(self, self.OnCommonOutAnimationEnd)
end

function c_UMG_ExecutionMark:UnregisterCommonStateAnimationEnd()
  if self.OnCommonInAnimationEndRegisterId then
    self:UnRegisterCommonInAnimationEndDelegate(self.OnCommonInAnimationEndRegisterId)
  end
  if self.OnCommonOutAnimationEndRegisterId then
    self:UnRegisterCommonOutAnimationEndDelegate(self.OnCommonOutAnimationEndRegisterId)
  end
end

function c_UMG_ExecutionMark:OnCommonInAnimationEnd()
  self:PlayAnimation("Default", 0, 1, 0, 1)
end

function c_UMG_ExecutionMark:OnCommonOutAnimationEnd()
end

function c_UMG_ExecutionMark:PlayCommonInAnimation()
  self:StopAnimation("Execute_PC")
  self:UpdateExecutionText()
  if self.bIsShow then
    self:PlayCommonStateAnimation("Common_In")
  else
    self:OnShow_ControllerBase()
  end
end

function c_UMG_ExecutionMark:PlayCommonOutAnimation()
  self:StopAnimation("Execute_PC")
  if self.bIsShow then
    self:OnHide_ControllerBase()
  end
end

function c_UMG_ExecutionMark:DirectlyShowForGuide()
  self:StopAnimation("Common_In")
  self:PlayAnimation("Default", 0, 1, 0, 1)
  self.bIsShow = true
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdateExecutionVisibility(true)
end

function c_UMG_ExecutionMark:Execute_PC_OnAnimationEnd()
  self:UpdateExecutionVisibility(false)
end

function c_UMG_ExecutionMark:Execute_Mobile_OnAnimationEnd()
  self:UpdateExecutionVisibility(false)
end

return c_UMG_ExecutionMark
