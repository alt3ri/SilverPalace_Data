local c_UMG_PSNBind_Success = _SP.MakeClass("StartUpDev/MainModule_VersionUpdate/SM_VU_PSNBind/ControllerBase/c_UMG_PSNBind_Success_Base")
local NavigationSource = "PSNBind"
local TextID = {
  BindingSuccess = 1010000170,
  BindingSuccessText = 1010000171,
  BindingPlatformText = 1010000172,
  Close = 1000002004
}

function c_UMG_PSNBind_Success:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_BindSuccessTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_BindSuccessText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_BindPlatformText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CloseTimer = nil
  self.CloseRemainingSec = 0
  self.CoreTickHandle = nil
end

function c_UMG_PSNBind_Success:OnUnInitialize()
  self:StopCloseTimer()
end

function c_UMG_PSNBind_Success:OnShow()
  local args = self.ParentSubModule and self.ParentSubModule.BindingSuccessArgs or {"", ""}
  self:SetWidgetLuaBindingLocalizedText("TextBlock_BindSuccessTitle_Text", TextID.BindingSuccess)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_BindSuccessText_Text", TextID.BindingSuccessText, nil, args[1], args[2])
  self:SetWidgetLuaBindingLocalizedText("TextBlock_BindPlatformText_Text", TextID.BindingPlatformText)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Close_Text", TextID.Close)
  self:StartCloseTimer()
  if _SP.UIManager and _SP.UIManager.ActiveUINavigation then
    _SP.UIManager:ActiveUINavigation(NavigationSource)
  end
  if self.WidgetBP and _SP.UIManager and _SP.UIManager.SwitchFocus then
    _SP.UIManager:SwitchFocus(self.WidgetBP.TextBlock_Close, true, true)
  end
end

function c_UMG_PSNBind_Success:OnHidden()
  self:StopCloseTimer()
end

function c_UMG_PSNBind_Success:ClosePanel()
  if self.ParentSubModule then
    self.ParentSubModule:CloseAllPSNBindWidgets()
  end
end

function c_UMG_PSNBind_Success:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:ClosePanel()
    return true
  end
  return false
end

function c_UMG_PSNBind_Success:StartCloseTimer()
  self:StopCloseTimer()
  self.CloseRemainingSec = 5
  self.CloseTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.CloseTimer:Bind(self, self.OnCloseTimerTick)
  self.CloseTimer:Start(true, 1.0)
  self:EnsureCoreTick()
end

function c_UMG_PSNBind_Success:StopCloseTimer()
  if self.CloseTimer then
    self.CloseTimer:UnBind()
    self.CloseTimer:Reset()
    self.CloseTimer = nil
  end
  self.CloseRemainingSec = 0
  self:ReleaseCoreTickIfIdle()
end

function c_UMG_PSNBind_Success:OnCloseTimerTick()
  self.CloseRemainingSec = self.CloseRemainingSec - 1
  if self.CloseRemainingSec <= 0 then
    self:ClosePanel()
  end
end

function c_UMG_PSNBind_Success:EnsureCoreTick()
  if self.CoreTickHandle ~= nil then
    return
  end
  if nil == _SP.LuaCoreTicker then
    _SP.Logger.LogError("[PSNBind.Success] LuaCoreTicker is nil")
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_PSNBind_Success:ReleaseCoreTickIfIdle()
  if self.CoreTickHandle == nil or nil ~= self.CloseTimer then
    return
  end
  if _SP.LuaCoreTicker then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  end
  self.CoreTickHandle = nil
end

function c_UMG_PSNBind_Success:OnCoreTick(deltaTime)
  if self.CloseTimer then
    self.CloseTimer:TickEvent(deltaTime)
  end
  self:ReleaseCoreTickIfIdle()
end

return c_UMG_PSNBind_Success
