local c_UMG_HorseRace_CountDown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_CountDown:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.VerticalBox_Content_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_HorseRace_CountDown:OnUnInitialize()
end

function c_UMG_HorseRace_CountDown:OnShow()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule and self.WidgetBP.NamedSlot_Content then
    self.OperationWidgetBP = CommonUISubModule:GetViewModel():GetWidgetBlueprintObject("UMG_Common_Operation")
    if self.OperationWidgetBP then
      self.WidgetBP.NamedSlot_Content:AddChild(self.OperationWidgetBP)
      CommonUISubModule:OpenWidget("UMG_Common_Operation")
      self.OperationWidgetBP:PlayAnimation(self.OperationWidgetBP.Common_In)
    end
  end
  local HorseRaceHUDSubModule = self:GetOtherSubModule("HorseRaceHUD")
  if HorseRaceHUDSubModule and self.WidgetBP.SPNamedSlot_Jump then
    self.JumpWidgetBP = HorseRaceHUDSubModule:GetViewModel():GetWidgetBlueprintObject("UMG_HorseRace_Jump")
    if self.JumpWidgetBP then
      self.WidgetBP.SPNamedSlot_Jump:AddChild(self.JumpWidgetBP)
      HorseRaceHUDSubModule:OpenWidget("UMG_HorseRace_Jump")
    end
  end
end

function c_UMG_HorseRace_CountDown:OnHidden()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    local Widget = CommonUISubModule:GetViewModel():GetWidgetBlueprintObject("UMG_MainUIController")
    if not Widget then
      return
    end
    if self.OperationWidgetBP and Widget.A7_Operation then
      Widget.A7_Operation:AddChild(self.OperationWidgetBP)
    end
    if self.JumpWidgetBP and Widget.A7_Operation_Btn then
      Widget.A7_Operation_Btn:AddChild(self.JumpWidgetBP)
    end
  end
end

function c_UMG_HorseRace_CountDown:Common_In_OnAnimationEnd()
  self.Super.Super.Common_In_OnAnimationEnd(self)
  self.ParentSubModule:TryExitSystem()
end

return c_UMG_HorseRace_CountDown
