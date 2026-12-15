local c_UMG_DungeonTestUI_Pause = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_Pause:OnInitialize()
  self._system = self:GetSubModuleSystem("PauseUI")
  self._actions = {
    "Continue",
    "Restart",
    "SelectDungeon"
  }
  self._owned_button_controller_ids = {}
  self._button_initialized_handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Buttons.BP_OnEntryInitialized, self, self._OnPauseButtonInitialized)
  self._button_released_handle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Buttons.BP_OnEntryReleased, self, self._OnPauseButtonReleased)
  _SP.Logger.LogWithGFrameNumber("[DungeonTestPause] List delegates registered, ControllerID=%s.", tostring(self.ControllerID))
end

function c_UMG_DungeonTestUI_Pause:OnShow()
  self:_ResetActionList()
end

function c_UMG_DungeonTestUI_Pause:OnHidden()
end

function c_UMG_DungeonTestUI_Pause:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._button_initialized_handle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._button_released_handle)
  self._button_initialized_handle = nil
  self._button_released_handle = nil
  self._owned_button_controller_ids = nil
end

function c_UMG_DungeonTestUI_Pause:_ResetActionList()
  self.WidgetBP.List_Buttons:BP_ResetItems(#self._actions)
end

function c_UMG_DungeonTestUI_Pause:_OnPauseButtonInitialized(delegate_id, index, widget)
  local view_model = _SP.UIManager.UILoader.CPPViewModel
  local controller_id = view_model:GetControllerIDByUserWidget(widget)
  if controller_id > 0 then
    if self._owned_button_controller_ids[controller_id] then
      local controller = view_model:GetWidgetLuaObjectByID(controller_id)
      if nil ~= controller then
        controller:OnEntryWidgetInitialized(index, widget)
      end
    end
    return
  end
  controller_id = view_model:CreateLuaControllerFromCPP("UMG_DungeonTestUI_PauseButton", widget, self.ControllerID, "List_Buttons", UE.UKismetSystemLibrary.GetPathName(widget:GetClass()), index)
  if nil == controller_id or controller_id <= 0 then
    _SP.Logger.LogError("[DungeonTestPause] Create button controller failed, ParentID=%s, Index=%s, Action=%s.", tostring(self.ControllerID), tostring(index), tostring(self:GetAction(index + 1)))
    return
  end
  self._owned_button_controller_ids[controller_id] = true
  widget:SetUserWidgetID(controller_id)
  widget:UpdateControllerIdToWidgetTree()
  widget:TryCreateSubControllerForSPUserWidgetBasesInWidgetTree()
  local controller = view_model:GetWidgetLuaObjectByID(controller_id)
  if nil == controller then
    _SP.Logger.LogError("[DungeonTestPause] Button controller missing after creation, ParentID=%s, ControllerID=%s, Index=%s, Action=%s.", tostring(self.ControllerID), tostring(controller_id), tostring(index), tostring(self:GetAction(index + 1)))
    return
  end
  controller:OnEntryWidgetInitialized_ControllerBase(index, widget)
  _SP.Logger.LogWithGFrameNumber("[DungeonTestPause] Button initialized, ParentID=%s, ControllerID=%s, Index=%s, Action=%s.", tostring(self.ControllerID), tostring(controller_id), tostring(index), tostring(self:GetAction(index + 1)))
end

function c_UMG_DungeonTestUI_Pause:_OnPauseButtonReleased(delegate_id, index, widget)
  local ui_loader = _SP.UIManager.UILoader
  local controller_id = ui_loader.CPPViewModel:GetControllerIDByUserWidget(widget)
  if not self._owned_button_controller_ids[controller_id] then
    return
  end
  self._owned_button_controller_ids[controller_id] = nil
  local controller = ui_loader.CPPViewModel:GetWidgetLuaObjectByID(controller_id)
  if nil ~= controller then
    controller:OnEntryWidgetReleased_ControllerBase(index, widget)
    ui_loader:DestroyCreatedDynamicController(controller_id)
  end
end

function c_UMG_DungeonTestUI_Pause:BindEvent_UMG_Close_Close_Btn_OnClicked()
  self:ExecuteAction("Continue")
end

function c_UMG_DungeonTestUI_Pause:GetAction(index)
  return self._actions[index]
end

function c_UMG_DungeonTestUI_Pause:ExecuteAction(action)
  local func = self._system["On" .. action]
  if nil == func then
    _SP.Logger.LogError("[DungeonTestPause] Action handler missing, ControllerID=%s, Action=%s.", tostring(self.ControllerID), tostring(action))
    return false
  end
  local result = func(self._system)
  _SP.Logger.LogWithGFrameNumber("[DungeonTestPause] Action executed, ControllerID=%s, Action=%s, Result=%s.", tostring(self.ControllerID), tostring(action), tostring(result))
  return result
end

return c_UMG_DungeonTestUI_Pause
