local ge_CheckWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local CHECK_POLL_INTERVAL = 0.2

function ge_CheckWidget:OnInitialize()
  self._param_to_bucket = {}
  self._active_sessions = {}
  self._poll_elapsed = 0
end

function ge_CheckWidget:_ParseParam(param)
  if type(param) ~= "string" then
    self:Error(string.format("\229\143\130\230\149\176\233\157\158\230\179\149\239\188\136\230\156\159\230\156\155\229\173\151\231\172\166\228\184\178\239\188\137\239\188\154%s", tostring(param)))
    return nil
  end
  local text = param:match("^%s*(.-)%s*$")
  local path = {}
  for segment in (text .. "#"):gmatch("(.-)#") do
    segment = segment:match("^%s*(.-)%s*$")
    if "" == segment then
      self:Error(string.format("\230\142\167\228\187\182\232\183\175\229\190\132\229\173\152\229\156\168\231\169\186\229\177\130\231\186\167\239\188\154%s", text))
      return nil
    end
    path[#path + 1] = segment
  end
  if #path < 2 then
    self:Error(string.format("\229\143\130\230\149\176\230\160\188\229\188\143\233\157\158\230\179\149\239\188\140\230\156\159\230\156\155 UMG\229\144\141\231\167\176#\230\142\167\228\187\182\232\183\175\229\190\132\239\188\154%s", text))
    return nil
  end
  for i = 2, #path do
    local list_index = tonumber(path[i])
    if list_index then
      list_index = math.tointeger(list_index)
      if nil == list_index then
        self:Error(string.format("\229\136\151\232\161\168\231\180\162\229\188\149\229\191\133\233\161\187\228\184\186\230\149\180\230\149\176\239\188\154%s", text))
        return nil
      end
      if list_index < 1 then
        self:Error(string.format("\229\136\151\232\161\168\231\180\162\229\188\149\229\191\133\233\161\187 >= 1\239\188\154%s", text))
        return nil
      end
      path[i] = list_index - 1
    end
  end
  return {
    umg_name = path[1],
    name_pattern = path[1] .. ".",
    widget_path = path
  }
end

function ge_CheckWidget:Subscribe(subscription_id, table_cfg)
  if not table_cfg then
    self:Error("ge_CheckWidget:Subscribe \231\188\186\229\176\145 table_cfg \229\143\130\230\149\176")
    return
  end
  local bucket = self._param_to_bucket[table_cfg]
  if not bucket then
    local parse = self:_ParseParam(table_cfg)
    if not parse then
      return
    end
    bucket = {
      parse = parse,
      subscription_ids = {}
    }
    self._param_to_bucket[table_cfg] = bucket
  end
  t_insert(bucket.subscription_ids, subscription_id)
end

function ge_CheckWidget:UnSubscribe(subscription_id)
  for param, bucket in pairs(self._param_to_bucket) do
    for i, id in ipairs(bucket.subscription_ids) do
      if id == subscription_id then
        table.remove(bucket.subscription_ids, i)
        if 0 == #bucket.subscription_ids then
          self._param_to_bucket[param] = nil
          self._active_sessions[param] = nil
        end
        return
      end
    end
  end
end

function ge_CheckWidget:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._param_to_bucket) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149\230\142\167\228\187\182\230\163\128\230\159\165\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  if _SP.UIManager then
    self._ui_open_handle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self._OnUIOpened)
    self._ui_close_handle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self._OnUIClosed)
  end
  self._poll_elapsed = 0
  self._ticker_id = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnFastTick)
end

function ge_CheckWidget:OnDeactivate()
  self.Super.Super.OnDeactivate(self)
  if _SP.UIManager then
    if self._ui_open_handle then
      _SP.UIManager:UnRegisterListenOnWidgetOpened(self._ui_open_handle)
      self._ui_open_handle = nil
    end
    if self._ui_close_handle then
      _SP.UIManager:UnRegisterListenOnWidgetClosed(self._ui_close_handle)
      self._ui_close_handle = nil
    end
  end
  if self._ticker_id then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._ticker_id)
    self._ticker_id = nil
  end
  self._active_sessions = {}
end

function ge_CheckWidget:_OnUIOpened(controllerID, widgetPath)
  if not self.isActive or type(widgetPath) ~= "string" then
    return
  end
  for param, bucket in pairs(self._param_to_bucket) do
    if string.find(widgetPath, bucket.parse.name_pattern, 1, true) and self._active_sessions[param] == nil then
      local controller = _SP.UIManager and _SP.UIManager:FindControllerByID(controllerID) or nil
      if controller then
        self._active_sessions[param] = {controller_id = controllerID, controller = controller}
      end
    end
  end
end

function ge_CheckWidget:_OnUIClosed(controllerID)
  if not self.isActive then
    return
  end
  for param, session in pairs(self._active_sessions) do
    if session.controller_id == controllerID then
      self._active_sessions[param] = nil
    end
  end
end

function ge_CheckWidget:_OnFastTick(delta_time)
  if not self.isActive or next(self._active_sessions) == nil then
    return
  end
  self._poll_elapsed = self._poll_elapsed + delta_time
  if self._poll_elapsed < CHECK_POLL_INTERVAL then
    return
  end
  for param in pairs(self._active_sessions) do
    self:_PollSession(param)
  end
  self._poll_elapsed = 0
end

function ge_CheckWidget:_PollSession(param)
  local session = self._active_sessions[param]
  local bucket = self._param_to_bucket[param]
  if not session or not bucket then
    self._active_sessions[param] = nil
    return
  end
  local root_widget = session.controller.WidgetBP
  local target_widget
  if root_widget and UE and UE.USPUIFunctionLibrary and UE.USPUIFunctionLibrary.FindWidgetByName then
    target_widget = root_widget
    for i = 2, #bucket.parse.widget_path do
      local widget_name = bucket.parse.widget_path[i]
      if type(widget_name) == "number" then
        if not target_widget.GetEntryWidgetFromItem then
          self:Error(string.format("\232\183\175\229\190\132\231\172\172 %d \230\174\181\228\184\186\229\136\151\232\161\168\231\180\162\229\188\149\239\188\140\228\189\134\229\137\141\231\189\174\230\142\167\228\187\182\228\184\141\230\148\175\230\140\129 GetEntryWidgetFromItem\239\188\140\230\156\172\228\188\154\232\175\157\231\187\147\230\157\159\239\188\154%s", i, param))
          self._active_sessions[param] = nil
          return
        end
        target_widget = target_widget:GetEntryWidgetFromItem(widget_name)
      else
        target_widget = UE.USPUIFunctionLibrary.FindWidgetByName(target_widget, widget_name)
      end
      if not target_widget then
        break
      end
    end
  end
  if not target_widget then
    return
  end
  if UE.UUWidgetExtensionHelper.IsWidgetRealVisible(target_widget, false, true, true) ~= true then
    return
  end
  local subscription_ids = {
    table.unpack(bucket.subscription_ids)
  }
  for _, subscription_id in ipairs(subscription_ids) do
    self:NotifyListeners(subscription_id)
  end
  self._active_sessions[param] = nil
end

function ge_CheckWidget:Cleanup()
  self.Super.Super.Cleanup(self)
  self._param_to_bucket = {}
  self._active_sessions = {}
end

return ge_CheckWidget
