local s_CSM_G_TriggerManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")

function s_CSM_G_TriggerManager:OnConstruct()
  self._trigger_map = {}
  self._input_lock_mgr = nil
end

function s_CSM_G_TriggerManager:SetInputLockMgr(input_lock_mgr)
  self._input_lock_mgr = input_lock_mgr
end

function s_CSM_G_TriggerManager:OnInitialize()
  self._trigger_constructors = {
    [SubModuleConfig.HighlightStepTrigger.PressKey] = self._trigger_press_key,
    [SubModuleConfig.HighlightStepTrigger.AxisKey] = self._trigger_axis_key,
    [SubModuleConfig.HighlightStepTrigger.ReleaseKey] = self._trigger_release_key,
    [SubModuleConfig.HighlightStepTrigger.HoldKey] = self._trigger_hold_key,
    [SubModuleConfig.HighlightStepTrigger.ClickWidget] = self._trigger_click_widget,
    [SubModuleConfig.HighlightStepTrigger.ClickAllWidgets] = self._trigger_click_all_widgets,
    [SubModuleConfig.HighlightStepTrigger.ClickDynWidget] = self._trigger_click_dyn_widget,
    [SubModuleConfig.HighlightStepTrigger.TimeToSkip] = self._trigger_time_to_skip,
    [SubModuleConfig.HighlightStepTrigger.ClickAnywhere] = self._trigger_click_any_where,
    [SubModuleConfig.HighlightStepTrigger.ClickAnyHighlightArea] = self._trigger_click_any_highlight_area,
    [SubModuleConfig.HighlightStepTrigger.ClickAnySimulateButtons] = self._trigger_click_any_simulate_buttons,
    [SubModuleConfig.HighlightStepTrigger.DragWidget] = self._trigger_drag_widget,
    [SubModuleConfig.HighlightStepTrigger.DragWidgetMove] = self._trigger_drag_widget_move,
    [SubModuleConfig.HighlightStepTrigger.TouchEventPanelMove] = self._trigger_touch_event_panel_move,
    [SubModuleConfig.HighlightStepTrigger.OnDragSurfaceDrag] = self._trigger_on_drag_surface_drag,
    [SubModuleConfig.HighlightStepTrigger.ListViewScrolled] = self._trigger_list_view_scrolled,
    [SubModuleConfig.HighlightStepTrigger.ActivePointMove] = self._trigger_active_point_move,
    [SubModuleConfig.HighlightStepTrigger.CardDrag] = self._trigger_card_drag,
    [SubModuleConfig.HighlightStepTrigger.OnUIOpen] = self._trigger_on_uiopen,
    [SubModuleConfig.HighlightStepTrigger.OnUIClose] = self._trigger_on_uiclose,
    [SubModuleConfig.HighlightStepTrigger.SystemActive] = self._trigger_system_active,
    [SubModuleConfig.HighlightStepTrigger.TimeOut] = self._trigger_timeout
  }
end

function s_CSM_G_TriggerManager:OnUnInitialize()
  self:_ResetTriggers()
end

function s_CSM_G_TriggerManager:_RegisterGuideStepTrigger(trigger_type)
  local trigger_class_path = SubModuleConfig.StepTriggerPath[trigger_type]
  if not trigger_class_path then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_RegisterGuideStepTrigger: trigger_type %d is not support !", trigger_type)
    return nil
  end
  return _SP.MakeClass(trigger_class_path).New(trigger_type)
end

function s_CSM_G_TriggerManager:_GetTrigger(trigger_type)
  local trigger_obj = self:_RegisterGuideStepTrigger(trigger_type)
  if nil == trigger_obj then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_GetTrigger: trigger_type %s register failed !", tostring(trigger_type))
    return nil
  end
  self._trigger_map[trigger_obj] = true
  return trigger_obj
end

function s_CSM_G_TriggerManager:GetTrigger(stepcfg, trigger_type, cfg_params, luaobject, callback_func, ...)
  local constructor_func = self._trigger_constructors[trigger_type]
  if not constructor_func then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:GetTrigger: trigger_type %d is not support !", trigger_type)
    return nil
  end
  return constructor_func(self, stepcfg, cfg_params, luaobject, callback_func, ...)
end

function s_CSM_G_TriggerManager:ReturnTrigger(trigger_obj)
  if not trigger_obj then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:ReturnTrigger: trigger_obj is nil!")
    return
  end
  if not self._trigger_map[trigger_obj] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:ReturnTrigger: trigger_obj (type=%s) not registered in trigger_map !", tostring(trigger_obj.GetTriggerType and trigger_obj:GetTriggerType() or "?"))
    return
  end
  trigger_obj:OnUnInitialize()
  self._trigger_map[trigger_obj] = nil
end

function s_CSM_G_TriggerManager:_ResetTriggers()
  for trigger_obj, _ in pairs(self._trigger_map) do
    if trigger_obj and trigger_obj.OnUnInitialize then
      trigger_obj:OnUnInitialize()
    end
  end
  self._trigger_map = {}
end

local function _parseKeyParam(raw)
  if type(raw) ~= "string" or "" == raw then
    return nil, nil
  end
  local in_param = _SP.SPUtil.split(raw, "#")
  if not in_param or 0 == #in_param then
    return nil, nil
  end
  local input_logic_key = in_param[1]
  local input_state = #in_param > 1 and in_param[2] or "NewPlayerGuide"
  local input_state_enum = _SP.DataManager.DataEnumTypeConfig.InputState[input_state]
  local logic_key_enum = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[input_logic_key]
  return input_state_enum, logic_key_enum
end

local function _parseHoldTime(raw)
  if type(raw) ~= "string" then
    return nil
  end
  local in_param = _SP.SPUtil.split(raw, "#")
  local hold_time = in_param and tonumber(in_param[3])
  if hold_time and hold_time > 0 then
    return hold_time
  end
  return nil
end

function s_CSM_G_TriggerManager:_trigger_press_key(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.PressKey)
  if not trigger_obj then
    return
  end
  if not params or nil == params[1] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_trigger_press_key: params[1] is nil")
    self:ReturnTrigger(trigger_obj)
    return nil
  end
  local input_state_enum, logic_key_enum = _parseKeyParam(params[1])
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg and 1 == stepcfg.IsForce, input_state_enum, logic_key_enum, nil, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_axis_key(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.AxisKey)
  if not trigger_obj then
    return
  end
  if not params or nil == params[1] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_trigger_axis_key: params[1] is nil")
    self:ReturnTrigger(trigger_obj)
    return nil
  end
  local input_state_enum, logic_key_enum = _parseKeyParam(params[1])
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg and 1 == stepcfg.IsForce, input_state_enum, logic_key_enum, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_release_key(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ReleaseKey)
  if not trigger_obj then
    return
  end
  if not params or nil == params[1] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_trigger_release_key: params[1] is nil")
    self:ReturnTrigger(trigger_obj)
    return nil
  end
  local input_state_enum, logic_key_enum = _parseKeyParam(params[1])
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg and 1 == stepcfg.IsForce, input_state_enum, logic_key_enum, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_hold_key(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.HoldKey)
  if not trigger_obj then
    return
  end
  if not params or nil == params[1] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_trigger_hold_key: params[1] is nil")
    self:ReturnTrigger(trigger_obj)
    return nil
  end
  local input_state_enum, logic_key_enum = _parseKeyParam(params[1])
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg and 1 == stepcfg.IsForce, input_state_enum, logic_key_enum, _parseHoldTime(params[1]), self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_widget(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickWidget)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg, self:_GetWidgetFinder(), self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_all_widgets(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAllWidgets)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg, self:_GetWidgetFinder(), self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_dyn_widget(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickDynWidget)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg, self:_GetWidgetFinder(), self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_any_where(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnywhere)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_any_simulate_buttons(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnySimulateButtons)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(stepcfg, self:_GetWidgetFinder(), self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_click_any_highlight_area(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ClickAnyHighlightArea)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(self:_GetGuideUISystem(), stepcfg and 1 == stepcfg.IsForce, self._input_lock_mgr)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_GetWidgetFinder()
  return self:GetSubModuleOtherSystem("WidgetFinder")
end

function s_CSM_G_TriggerManager:_GetGuideUISystem()
  local guide_ui_module = self:GetOtherSubModule("GuideUIModule")
  if not guide_ui_module then
    return nil
  end
  return guide_ui_module:GetSubModuleSystem("UISystem")
end

function s_CSM_G_TriggerManager:_trigger_card_drag(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.CardDrag)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_touch_event_panel_move(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TouchEventPanelMove)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_list_view_scrolled(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ListViewScrolled)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_active_point_move(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.ActivePointMove)
  if not trigger_obj then
    return
  end
  if not params or nil == params[1] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_TriggerManager:_trigger_active_point_move: params[1] is nil")
    self:ReturnTrigger(trigger_obj)
    return nil
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params[1])
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_on_drag_surface_drag(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.OnDragSurfaceDrag)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_drag_widget_move(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.DragWidgetMove)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_drag_widget(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.DragWidget)
  if not trigger_obj then
    return
  end
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(params and params[1], self:_GetWidgetFinder())
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_on_uiopen(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.OnUIOpen)
  if not trigger_obj then
    return
  end
  local widget_name = params[1]
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(widget_name)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_on_uiclose(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.OnUIClose)
  if not trigger_obj then
    return
  end
  local widget_name = params[1]
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(widget_name)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_system_active(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.SystemActive)
  if not trigger_obj then
    return
  end
  local system_function_type = params[1]
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(system_function_type)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_timeout(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeOut)
  if not trigger_obj then
    return
  end
  local duration = params[1]
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(duration)
  return trigger_obj
end

function s_CSM_G_TriggerManager:_trigger_time_to_skip(stepcfg, params, luaobject, callback_func, ...)
  local trigger_obj = self:_GetTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeToSkip)
  if not trigger_obj then
    return
  end
  local duration = params[1]
  trigger_obj:RegisterOnStepTrigger(luaobject, callback_func, ...)
  trigger_obj:OnInitialize(duration)
  return trigger_obj
end

return s_CSM_G_TriggerManager
