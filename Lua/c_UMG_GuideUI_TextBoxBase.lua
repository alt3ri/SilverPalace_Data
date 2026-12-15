local c_UMG_GuideUI_TextBoxBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_TextBoxBase:OnInitialize()
  self.UISystem = self:GetSubModuleSystem("UISystem")
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_GuideUI_TextBoxBase:OnInitialize() UISystem is nil")
    return
  end
  self.OnCoreTickHandle = self.UISystem.OnCoreTickMultiDelegate:Register(self, self.OnCoreTick)
  self.ShowDescTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ShowDescTimer:Bind(self, self.OpenUIWidget)
  self:ResetParam()
  self:SetStaticText()
end

function c_UMG_GuideUI_TextBoxBase:OnUnInitialize()
  if self.OnCoreTickHandle then
    self.UISystem.OnCoreTickMultiDelegate:UnRegister(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.ShowDescTimer then
    self.ShowDescTimer:UnBind()
    self.ShowDescTimer = nil
  end
end

function c_UMG_GuideUI_TextBoxBase:ResetParam()
  self.bCoreTick = false
  self.GuideInfo = nil
  self.ShowDescTimer:Reset()
  self:ResetParamCustom()
end

function c_UMG_GuideUI_TextBoxBase:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  if self.ShowDescTimer then
    self.ShowDescTimer:TickEvent(DeltaTime)
  end
  self:OnTickProgress(self.UISystem:GetStepTimeElapsedPercent())
end

function c_UMG_GuideUI_TextBoxBase:OpenUIWidget()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_GuideUI_TextBoxBase:SetGuideInfo(GuideInfo, ShowArrow, GuideDispatcherSystem)
  if not GuideInfo then
    _SP.Logger.LogWarn("c_UMG_GuideUI_TextBoxBase:SetGuideInfo() GuideInfo is nil")
    return
  end
  if not GuideDispatcherSystem then
    _SP.Logger.LogWarn("c_UMG_GuideUI_TextBoxBase:SetGuideInfo() GuideDispatcherSystem is nil")
    return
  end
  self.GuideInfo = GuideInfo
  self:OnSetGuideInfo(ShowArrow)
  local TextFrameDelay = GuideInfo.TextFrameDelay or 0
  if TextFrameDelay > 0 then
    self.ShowDescTimer:Start(false, TextFrameDelay)
  else
    self:OpenUIWidget()
  end
  self.bCoreTick = true
end

function c_UMG_GuideUI_TextBoxBase:SetStaticText()
end

function c_UMG_GuideUI_TextBoxBase:ResetParamCustom()
end

function c_UMG_GuideUI_TextBoxBase:OnSetGuideInfo(ShowArrow)
end

function c_UMG_GuideUI_TextBoxBase:OnTickProgress(Percent)
end

function c_UMG_GuideUI_TextBoxBase:OnSuccess()
end

function c_UMG_GuideUI_TextBoxBase:GetSuccessAnimationTime()
  return 0
end

return c_UMG_GuideUI_TextBoxBase
