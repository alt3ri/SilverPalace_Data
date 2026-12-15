local s_CSM_GM_GMOperator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DebugPanelAltCursorInstigator = "GMOperator_DebugPanel"
local DebugPanelInputCursorInstigator = "GMOperator_DebugPanelInput"
local InputHandleFields = {
  "TabPressedHandles",
  "TabReleasedHandles",
  "CtrlPressedHandles",
  "CtrlReleasedHandles",
  "ShiftPressedHandles",
  "ShiftReleasedHandles",
  "AltPressedHandles"
}

function s_CSM_GM_GMOperator:OnConstruct()
  if self.BoundInputSystem and self:OnUnInitialize() == false then
    return false
  end
  local InputSys = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSys then
    local InputStateCfg = _SP.DataManager.DataEnumTypeConfig.InputState
    local InputLogicKeyCfg = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
    local TargetInputStates = {
      InputStateCfg.BigWorldNormal,
      InputStateCfg.Fighting,
      InputStateCfg.DungeonNormal,
      InputStateCfg.NewPlayerGuideInFight,
      InputStateCfg.RadialMenu
    }
    self.BoundInputSystem = InputSys
    self.TabPressedHandles = {}
    self.TabReleasedHandles = {}
    self.CtrlPressedHandles = {}
    self.CtrlReleasedHandles = {}
    self.ShiftPressedHandles = {}
    self.ShiftReleasedHandles = {}
    self.AltPressedHandles = {}
    for _, State in ipairs(TargetInputStates) do
      self.TabPressedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_Tab, UE.ESPInputTriggerType.Pressed, self, self._OnTabPressed)
      self.TabReleasedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_Tab, UE.ESPInputTriggerType.Released, self, self._OnTabReleased)
      self.CtrlPressedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Pressed, self, self._OnCtrlPressed)
      self.CtrlReleasedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Released, self, self._OnCtrlReleased)
      self.ShiftPressedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_LeftShift, UE.ESPInputTriggerType.Pressed, self, self._OnShiftPressed)
      self.ShiftReleasedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_LeftShift, UE.ESPInputTriggerType.Released, self, self._OnShiftReleased)
      self.AltPressedHandles[State] = InputSys:BindLogicKeyClickEvent(State, InputLogicKeyCfg.LK_Key_Alt, UE.ESPInputTriggerType.Pressed, self, self._OnAltPressed)
    end
  end
end

function s_CSM_GM_GMOperator:OnInitialize()
  self.debugTextWidget = nil
  if nil ~= self.ParentSubModule:GetViewModel() then
    self.debugTextWidget = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Common_DebugText")
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if UE.USPGameSystemManager.Get(_SP.OwningGameInstance) then
    self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  end
  self.locationFormat = "Location: %.0f,%.0f,%.0f  Yaw:%.0f"
  self.currentTime = 0
  self.TotalTime = 1
  self.currentMapID = nil
  self.currentLocation = nil
  self.Transform = nil
  self.bSuccess = false
  self.location = nil
  self.yaw = nil
  self.bDebugPanelAltCursorShown = false
  self.bWasDebugPanelShowing = false
end

function s_CSM_GM_GMOperator:OnUnInitialize()
  local InputSys = self.BoundInputSystem or self:GetOtherSubModule("InputSystem")
  local released = true
  for _, Field in ipairs(InputHandleFields) do
    local Handles = self[Field]
    if Handles then
      for State, Handle in pairs(Handles) do
        local ok, result = false, "InputSystem is unavailable"
        if InputSys then
          ok, result = pcall(InputSys.UnBindLogicKeyEvent, InputSys, Handle)
        end
        if ok and false ~= result then
          Handles[State] = nil
        else
          released = false
          _SP.Logger.LogWarn("[GMOperator] failed to release input binding: %s", tostring(result))
        end
      end
      if nil == next(Handles) then
        self[Field] = nil
      end
    end
  end
  if released then
    self.BoundInputSystem = nil
  end
  self:ForceHideDebugPanelAltCursor()
  if self.bDebugPanelInputCursorShown then
    self.bDebugPanelInputCursorShown = false
    _SP.SPUtil.ShowMouseCursor(false, DebugPanelInputCursorInstigator)
  end
  self.bTabPressed = nil
  self.bCtrlPressed = nil
  self.bShiftPressed = nil
  self.bWasDebugPanelShowing = nil
  return released
end

function s_CSM_GM_GMOperator:_GetViewModel()
  return self.ParentSubModule and self.ParentSubModule:GetViewModel()
end

function s_CSM_GM_GMOperator:_IsWidgetShowing(widgetName)
  local viewModel = self:_GetViewModel()
  if not viewModel then
    return false
  end
  local controller = viewModel:GetWidgetLuaObject(widgetName)
  return controller and controller.bIsShow == true
end

function s_CSM_GM_GMOperator:ForceHideDebugPanelAltCursor()
  _SP.SPUtil.ShowMouseCursor(false, DebugPanelAltCursorInstigator)
  self.bDebugPanelAltCursorShown = false
end

function s_CSM_GM_GMOperator:_UpdateDebugPanelAltCursorOnClose()
  local isDebugPanelShowing = self:_IsWidgetShowing("UMG_Common_DebugPanel")
  if self.bWasDebugPanelShowing and not isDebugPanelShowing then
    self:ForceHideDebugPanelAltCursor()
  end
  self.bWasDebugPanelShowing = isDebugPanelShowing
end

function s_CSM_GM_GMOperator:ToggleGMPanel()
  local viewModel = self:_GetViewModel()
  if not viewModel then
    return
  end
  if self:_IsWidgetShowing("UMG_Common_GMUI") then
    viewModel:CloseWidget("UMG_Common_GMUI")
    viewModel:OpenWidget("UMG_Common_GMEntrance")
  else
    if self.ParentSubModule.IsTearingDown == true or self.ParentSubModule.bIsActive == false or self.ParentSubModule:IsConflictingQAGMPanelOpen() then
      return false
    end
    viewModel:CloseWidget("UMG_Common_DebugPanel")
    self:ForceHideDebugPanelAltCursor()
    return self.ParentSubModule:OpenGMPanel("UMG_Common_GMUI")
  end
end

function s_CSM_GM_GMOperator:ToggleDebugPanel()
  local viewModel = self:_GetViewModel()
  if not viewModel then
    return
  end
  if self:_IsWidgetShowing("UMG_Common_DebugPanel") then
    viewModel:CloseWidget("UMG_Common_DebugPanel")
    self:ForceHideDebugPanelAltCursor()
    viewModel:OpenWidget("UMG_Common_GMEntrance")
  else
    if self.ParentSubModule.IsTearingDown == true or self.ParentSubModule.bIsActive == false or self.ParentSubModule:IsConflictingQAGMPanelOpen() then
      return false
    end
    viewModel:CloseWidget("UMG_Common_GMUI")
    return self.ParentSubModule:OpenGMPanel("UMG_Common_DebugPanel")
  end
end

function s_CSM_GM_GMOperator:_ClearComboKeyState()
  self.bCtrlPressed = nil
  self.bTabPressed = nil
  self.bShiftPressed = nil
end

function s_CSM_GM_GMOperator:_OnCtrlTabCombo()
  self:_ClearComboKeyState()
end

function s_CSM_GM_GMOperator:_OnShiftTabCombo()
  self:_ClearComboKeyState()
end

function s_CSM_GM_GMOperator:_OnTabPressed()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.bTabPressed = nil
    return
  end
  self.bTabPressed = true
  if true == self.bCtrlPressed then
    self:_OnCtrlTabCombo()
  elseif true == self.bShiftPressed then
    self:_OnShiftTabCombo()
  end
end

function s_CSM_GM_GMOperator:_OnTabReleased()
  self.bTabPressed = nil
end

function s_CSM_GM_GMOperator:_OnCtrlPressed()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.bCtrlPressed = nil
    return
  end
  self.bCtrlPressed = true
  if true == self.bTabPressed then
    self:_OnCtrlTabCombo()
  end
end

function s_CSM_GM_GMOperator:_OnCtrlReleased()
  self.bCtrlPressed = nil
end

function s_CSM_GM_GMOperator:_OnShiftPressed()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.bShiftPressed = nil
    return
  end
  self.bShiftPressed = true
  if true == self.bTabPressed then
    self:_OnShiftTabCombo()
  end
end

function s_CSM_GM_GMOperator:_OnShiftReleased()
  self.bShiftPressed = nil
end

function s_CSM_GM_GMOperator:_OnAltPressed()
  if not self:_IsWidgetShowing("UMG_Common_DebugPanel") then
    return
  end
  self.bDebugPanelAltCursorShown = true
  _SP.SPUtil.ShowMouseCursor(true, DebugPanelAltCursorInstigator)
end

function s_CSM_GM_GMOperator:_UpdateDebugPanelAltCursorOnRelease()
  if not self.bDebugPanelAltCursorShown then
    return
  end
  local input = UE.UKismetInputLibrary
  if input.ModifierKeysState_IsAltDown(input.GetModifierKeysState()) then
    return
  end
  self:ForceHideDebugPanelAltCursor()
end

function s_CSM_GM_GMOperator:_UpdateDebugPanelInputCursor()
  local viewModel = self:_GetViewModel()
  local panel = viewModel and viewModel:GetWidgetLuaObject("UMG_Common_DebugPanel")
  local widget = panel and panel.bIsShow == true and panel.WidgetBP or nil
  local focused = nil ~= widget and true == widget:HasFocusedDescendants()
  if focused == (true == self.bDebugPanelInputCursorShown) then
    return
  end
  self.bDebugPanelInputCursorShown = focused
  _SP.SPUtil.ShowMouseCursor(focused, DebugPanelInputCursorInstigator)
end

function s_CSM_GM_GMOperator:OnCoreTick(DeltaTime)
  self:_UpdateDebugPanelAltCursorOnClose()
  self:_UpdateDebugPanelAltCursorOnRelease()
  self:_UpdateDebugPanelInputCursor()
end

return s_CSM_GM_GMOperator
