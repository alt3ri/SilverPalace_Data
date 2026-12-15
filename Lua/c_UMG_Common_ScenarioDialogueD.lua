local c_UMG_Common_ScenarioDialogueD = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_ScenarioDialogueD:OnInitialize()
  self:TextQueueCreate()
  self.ScenarioNPCWidgetSystem = self.ParentSubModule:GetSubModuleSystem("ScenarioNPCWidgetSystem")
  self.ScenarioNPCWidgetSystem:RegisterWidgetController(self.SceneWidgetComponentID, self)
  self.bIsShow = true
  self.bIsPause = false
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_Common_ScenarioDialogueD:OnUnInitialize()
  self.ParentSubModule:GetSubModuleSystem("ScenarioNPCWidgetSystem"):UnRegisterWidgetController(self.SceneWidgetComponentID)
  if self.CloseTimer ~= nil then
    self.CloseTimer:Reset()
    self.CloseTimer:UnBind()
    self.CloseTimer = nil
  end
  if nil ~= self.HiddenTimer then
    self.HiddenTimer:Reset()
    self.HiddenTimer:UnBind()
    self.HiddenTimer = nil
  end
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function c_UMG_Common_ScenarioDialogueD:OnShow()
end

function c_UMG_Common_ScenarioDialogueD:SetIsPause(bIsPause)
  self.bIsPause = bIsPause
end

function c_UMG_Common_ScenarioDialogueD:OnFastCoreTick(DeltaTime)
  if self.CloseTimer ~= nil then
    self.CloseTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.HiddenTimer then
    self.HiddenTimer:TickEvent(DeltaTime)
  end
  if self.RootOpacityHoldFrames and self.RootOpacityHoldFrames > 0 then
    self.RootOpacityHoldFrames = self.RootOpacityHoldFrames - 1
    if 0 == self.RootOpacityHoldFrames and self.WidgetBP and self.WidgetBP.SetRenderOpacity then
      self.WidgetBP:SetRenderOpacity(1)
    end
  end
end

function c_UMG_Common_ScenarioDialogueD:PrepareShowWithFadeIn()
  if not self.WidgetBP or not self.WidgetBP.SetRenderOpacity then
    return
  end
  if self.RootOpacityHoldFrames and self.RootOpacityHoldFrames > 0 then
    return
  end
  self.WidgetBP:SetRenderOpacity(0)
  self.RootOpacityHoldFrames = 2
end

function c_UMG_Common_ScenarioDialogueD:OnConstructContent(needPlayAnim)
  _SP.Logger.LogFormat("c_UMG_Common_ScenarioDialogueD: OnConstructContent %s", self.SceneWidgetComponentID)
  if needPlayAnim then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_Common_ScenarioDialogueD:OnDestroyContent()
  _SP.Logger.LogFormat("c_UMG_Common_ScenarioDialogueD: OnDestroyContent %s", self.SceneWidgetComponentID)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  self.CloseTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.CloseTimer:Bind(self, self.Common_Out_OnAnimationEnd)
  self.CloseTimer:Start(false, self.WidgetBP.Common_Out:GetEndTime())
end

function c_UMG_Common_ScenarioDialogueD:OnShowContent(Content)
  _SP.Logger.LogFormat("c_UMG_Common_ScenarioDialogueD: OnShowContent %s", self.SceneWidgetComponentID)
  self:TextQueueEnque(Content)
  if self.HiddenTimer == nil then
    self:UpdateText(self:TextQueueDeque())
    self:PrepareShowWithFadeIn()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Text_In)
    self:SetVisibilityState(true)
  end
end

function c_UMG_Common_ScenarioDialogueD:OnHideContent(bInstantly)
  _SP.Logger.LogFormat("c_UMG_Common_ScenarioDialogueD: OnHideContent %s %s", self.SceneWidgetComponentID, bInstantly and "Instantly" or "not Instantly")
  self.RootOpacityHoldFrames = 0
  if self.WidgetBP and self.WidgetBP.SetRenderOpacity then
    self.WidgetBP:SetRenderOpacity(1)
  end
  if bInstantly then
    self:SetVisibilityState(false)
  else
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.Text_In)
    self.HiddenTimer = _SP.DeclarationUtil.LuaTimerEvent()
    self.HiddenTimer:Bind(self, self.Text_In_OnAnimationReverseEnd)
    self.HiddenTimer:Start(false, self.WidgetBP.Text_In:GetEndTime())
  end
end

function c_UMG_Common_ScenarioDialogueD:UpdateText(InText)
  self:SetComponentText_Scenario_Temp("SPRichTextBlock", InText)
  _SP.Logger.LogFormat("c_UMG_Common_ScenarioDialogueD: UpdateText %s Content = %s", self.SceneWidgetComponentID, InText)
end

function c_UMG_Common_ScenarioDialogueD:Common_Out_OnAnimationEnd()
  if self.CloseTimer ~= nil then
    self.CloseTimer:Reset()
    self.CloseTimer:UnBind()
    self.CloseTimer = nil
    _SP.UIManager:DestroySceneWidget(self.SceneWidgetComponentID)
  end
end

function c_UMG_Common_ScenarioDialogueD:Text_In_OnAnimationReverseEnd()
  if self.HiddenTimer ~= nil then
    self.HiddenTimer:Reset()
    self.HiddenTimer:UnBind()
    self.HiddenTimer = nil
    if not self.bIsPause and self:TextQueueLength() > 0 then
      self:UpdateText(self:TextQueueDeque())
      self:PrepareShowWithFadeIn()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Text_In)
      self:SetVisibilityState(true)
    else
      self:SetVisibilityState(false)
    end
  end
end

function c_UMG_Common_ScenarioDialogueD:TextQueueCreate()
  self.TextQueue = {}
end

function c_UMG_Common_ScenarioDialogueD:TextQueueEnque(InText)
  if self.TextQueue then
    self.TextQueue[#self.TextQueue + 1] = InText
  end
end

function c_UMG_Common_ScenarioDialogueD:TextQueueDeque()
  if self.TextQueue and #self.TextQueue > 0 then
    local OutText = self.TextQueue[1]
    table.remove(self.TextQueue, 1)
    return OutText
  end
  return nil
end

function c_UMG_Common_ScenarioDialogueD:TextQueueLength()
  if self.TextQueue then
    return #self.TextQueue
  end
  return 0
end

function c_UMG_Common_ScenarioDialogueD:SetVisibilityState(state)
  self.bState = state
  self:RefreshVisibility()
end

function c_UMG_Common_ScenarioDialogueD:RefreshVisibility()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  if self.ScenarioNPCWidgetSystem and not self.ScenarioNPCWidgetSystem.bShowDPlayerWidget then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if self.bState then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Common_ScenarioDialogueD
