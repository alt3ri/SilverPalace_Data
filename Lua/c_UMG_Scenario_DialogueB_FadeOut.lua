local c_UMG_Scenario_DialogueB_FadeOut = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DialogueB_FadeOut:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_Scenario_DialogueB_FadeOut:OnUnInitialize()
end

function c_UMG_Scenario_DialogueB_FadeOut:OnShow()
end

function c_UMG_Scenario_DialogueB_FadeOut:OnHidden()
end

function c_UMG_Scenario_DialogueB_FadeOut:PrepareFadeOut()
  local type = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoardFocus
  self.PrepareTransitionID = _SP.UIManager:StartTransition(type, 0, "Scenario_DialogueB_FadeOut:PrepareFadeOut", {
    self.WidgetBP.Image
  })
end

function c_UMG_Scenario_DialogueB_FadeOut:StartFadeOut(TransitionTime)
  TransitionTime = TransitionTime and TransitionTime > 0 and TransitionTime or 0.01
  local type = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoardFocus
  self.FadeOutTransitionID = _SP.UIManager:StartTransition(type, 0, "Scenario_DialogueB_FadeOut:StartFadeOut", {
    self.WidgetBP.Image
  })
  if self.FadeOutTransitionID then
    _SP.UIManager:EndTransition(self.FadeOutTransitionID, TransitionTime, "Scenario_DialogueB_FadeOut:StartFadeOut")
  end
  self.startTime = os.clock()
  self.transitionTime = TransitionTime
  self.ViewModel:StartTimer_Callback(TransitionTime, self, self.TransitionFinish, {})
end

function c_UMG_Scenario_DialogueB_FadeOut:TransitionFinish()
  if self.ParentSubModule.SubSystems.ScenarioUISys then
    self.ParentSubModule.SubSystems.ScenarioUISys:CloseBlackBorderFadeOut()
  end
end

function c_UMG_Scenario_DialogueB_FadeOut:IsTransitioning()
  if self.startTime and self.transitionTime then
    local remainTime = self.transitionTime - (os.clock() - self.startTime)
    if remainTime > 0 then
      return remainTime > 0, remainTime
    end
  end
  self.startTime = 0
  return false, 0
end

return c_UMG_Scenario_DialogueB_FadeOut
