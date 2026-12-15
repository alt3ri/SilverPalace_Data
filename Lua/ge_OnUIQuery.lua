local ge_OnUIQuery = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideEvents/ge_ScriptBase")
local t_insert = table.insert
local QUERY_POLL_INTERVAL
QUERY_POLL_INTERVAL = 0.2
local EUIQueryResult = _SP.DataManager.DataEnumTypeConfig.EUIQueryResult

function ge_OnUIQuery:OnInitialize()
  self._param_to_bucket = {}
  self._active_sessions = {}
  self._poll_elapsed = 0
end

function ge_OnUIQuery:_ParseParam(param)
  if type(param) ~= "string" then
    self:Error(string.format("\229\143\130\230\149\176\233\157\158\230\179\149\239\188\136\230\156\159\230\156\155\229\173\151\231\172\166\228\184\178\239\188\137\239\188\154%s", tostring(param)))
    return nil
  end
  local param_text = param:match("^%s*(.-)%s*$")
  local umg_name, call_part = param_text:match("^([^#]+)#(.+)$")
  if not umg_name then
    self:Error(string.format("\229\143\130\230\149\176\231\188\186\229\176\145 \"UMG\229\144\141\231\167\176#\229\135\189\230\149\176\229\144\141\" \231\187\147\230\158\132\239\188\154%s", param_text))
    return nil
  end
  umg_name = umg_name:match("^%s*(.-)%s*$")
  if "" == umg_name then
    self:Error(string.format("\229\143\130\230\149\176 UMG \229\144\141\231\167\176\228\184\186\231\169\186\239\188\154%s", param_text))
    return nil
  end
  local func_name, arg_text
  if call_part:find("%(", 1, false) then
    func_name, arg_text = call_part:match("^%s*([%w_.]+)%s*%((.*)%)%s*$")
  else
    func_name = call_part:match("^%s*([%w_.]+)%s*$")
  end
  if not func_name or "" == func_name then
    self:Error(string.format("\229\143\130\230\149\176\229\135\189\230\149\176\229\144\141\233\157\158\230\179\149\230\136\150\230\139\172\229\143\183\230\156\170\230\136\144\229\175\185\233\151\173\229\144\136\239\188\154%s", param_text))
    return nil
  end
  local args = {}
  if arg_text and arg_text:match("%S") then
    args = self:_SplitArgs(arg_text)
    if nil == args then
      return nil
    end
  end
  return {
    umg_name = umg_name,
    name_pattern = umg_name .. ".",
    func_name = func_name,
    args = args
  }
end

function ge_OnUIQuery:_SplitArgs(arg_text)
  local args = {}
  local i, n = 1, #arg_text
  while i <= n do
    while i <= n and (arg_text:sub(i, i) == " " or arg_text:sub(i, i) == "\t" or arg_text:sub(i, i) == ",") do
      i = i + 1
    end
    if n < i then
      break
    end
    if arg_text:sub(i, i) == "\"" then
      local close = arg_text:find("\"", i + 1, true)
      if nil == close then
        self:Error(string.format("\229\143\130\230\149\176\229\188\149\229\143\183\230\156\170\233\151\173\229\144\136\239\188\154%s", arg_text))
        return nil
      end
      local rest = arg_text:sub(close + 1)
      if "" ~= rest and not rest:match("^[%s,]") then
        self:Error(string.format("\229\143\130\230\149\176\229\188\149\229\143\183\229\144\142\229\173\152\229\156\168\229\164\154\228\189\153\229\173\151\231\172\166\239\188\154%s", arg_text))
        return nil
      end
      args[#args + 1] = arg_text:sub(i + 1, close - 1)
      i = close + 1
    else
      local next_comma = arg_text:find(",", i, true) or n + 1
      args[#args + 1] = self:_ConvertBareArg(arg_text:sub(i, next_comma - 1))
      i = next_comma
    end
  end
  return args
end

function ge_OnUIQuery:_ConvertBareArg(raw)
  local text = raw:match("^%s*(.-)%s*$")
  if "true" == text then
    return true
  end
  if "false" == text then
    return false
  end
  if text:match("^-?%d+$") or text:match("^-?%d+%.%d+$") then
    return tonumber(text)
  end
  return text
end

function ge_OnUIQuery:Subscribe(subscription_id, table_cfg)
  local param = table_cfg
  if not param then
    self:Error("ge_OnUIQuery:Subscribe \231\188\186\229\176\145 table_cfg \229\143\130\230\149\176")
    return
  end
  if self._param_to_bucket[param] == nil then
    local parse = self:_ParseParam(param)
    if nil == parse then
      return
    end
    self._param_to_bucket[param] = {
      parse = parse,
      subscription_ids = {}
    }
  end
  t_insert(self._param_to_bucket[param].subscription_ids, subscription_id)
end

function ge_OnUIQuery:UnSubscribe(subscription_id)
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

function ge_OnUIQuery:OnActivate()
  self.Super.Super.OnActivate(self)
  if next(self._param_to_bucket) == nil then
    self:Warning("\230\178\161\230\156\137\233\133\141\231\189\174\228\187\187\228\189\149 UI \230\159\165\232\175\162\230\157\161\228\187\182\232\174\162\233\152\133\239\188\140\228\186\139\228\187\182\232\132\154\230\156\172\230\151\160\233\156\128\229\144\175\229\138\168")
    return
  end
  if _SP.UIManager then
    self._ui_open_handle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self._OnUIOpened)
    self._ui_close_handle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self._OnUIClosed)
  end
  self._poll_elapsed = 0
  self._ticker_id = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self._OnFastTick)
end

function ge_OnUIQuery:OnDeactivate()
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

function ge_OnUIQuery:_OnUIOpened(controllerID, WidgetPath)
  if not self.isActive then
    return
  end
  for param, bucket in pairs(self._param_to_bucket) do
    if string.find(WidgetPath, bucket.parse.name_pattern, 1, true) then
      local controller = _SP.UIManager and _SP.UIManager:FindControllerByID(controllerID) or nil
      if nil == controller then
        self:Warning(string.format("\231\149\140\233\157\162\230\137\147\229\188\128\228\189\134 Controller \230\156\170\232\167\163\230\158\144\229\136\176\239\188\154%s\239\188\136%s\239\188\137", WidgetPath, param))
      elseif nil == self._active_sessions[param] then
        self._active_sessions[param] = {controller_id = controllerID, controller = controller}
        self:Log(string.format("\229\188\128\229\144\175\230\159\165\232\175\162\228\188\154\232\175\157\239\188\154%s\239\188\136%s\239\188\137", WidgetPath, param))
        self:_PollSession(param)
      end
    end
  end
end

function ge_OnUIQuery:_OnUIClosed(controllerID)
  if not self.isActive then
    return
  end
  for param, session in pairs(self._active_sessions) do
    if session.controller_id == controllerID then
      self._active_sessions[param] = nil
      self:Log(string.format("\231\149\140\233\157\162\229\133\179\233\151\173\239\188\140\230\159\165\232\175\162\228\188\154\232\175\157\228\189\156\229\186\159\239\188\154%s", param))
    end
  end
end

function ge_OnUIQuery:_OnFastTick(DeltaTime)
  if not self.isActive or next(self._active_sessions) == nil then
    return
  end
  self._poll_elapsed = self._poll_elapsed + DeltaTime
  if self._poll_elapsed < QUERY_POLL_INTERVAL then
    return
  end
  for param in pairs(self._active_sessions) do
    self:_PollSession(param)
  end
  self._poll_elapsed = 0
end

function ge_OnUIQuery:_PollSession(param)
  local session = self._active_sessions[param]
  local bucket = self._param_to_bucket[param]
  if not session or not bucket then
    self._active_sessions[param] = nil
    return
  end
  local parse = bucket.parse
  local query_func = session.controller[parse.func_name]
  if type(query_func) ~= "function" then
    self:Warning(string.format("Controller \230\156\170\229\174\158\231\142\176\230\159\165\232\175\162\229\135\189\230\149\176\239\188\140\230\156\172\228\188\154\232\175\157\230\140\137 Discard \229\164\132\231\144\134\239\188\154%s", param))
    self._active_sessions[param] = nil
    return
  end
  local ok, result = pcall(query_func, session.controller, table.unpack(parse.args))
  if not ok then
    self:Warning(string.format("\230\159\165\232\175\162\229\135\189\230\149\176\230\137\167\232\161\140\229\188\130\229\184\184\239\188\140\230\156\172\228\188\154\232\175\157\230\140\137 Discard \229\164\132\231\144\134\239\188\154%s\239\188\140err=%s", param, tostring(result)))
    self._active_sessions[param] = nil
    return
  end
  if result == EUIQueryResult.Trigger then
    self:Log(string.format("\230\159\165\232\175\162\232\191\148\229\155\158 Trigger\239\188\154%s", tostring(result)))
    local subscription_ids = {
      table.unpack(bucket.subscription_ids)
    }
    for _, subscription_id in ipairs(subscription_ids) do
      self:NotifyListeners(subscription_id)
    end
    self._active_sessions[param] = nil
  elseif result ~= EUIQueryResult.Pending then
    if result ~= EUIQueryResult.Discard then
      self:Warning(string.format("\230\159\165\232\175\162\232\191\148\229\155\158\233\157\158\230\179\149\229\128\188\239\188\140\230\140\137 Discard \229\164\132\231\144\134\239\188\154%s\239\188\140result=%s", param, tostring(result)))
    end
    self:Log(string.format("\230\159\165\232\175\162\232\191\148\229\155\158 Discard/\233\157\158\230\179\149\229\128\188\239\188\140\228\188\154\232\175\157\231\187\147\230\157\159\239\188\140\231\173\137\229\190\133\228\184\139\230\172\161\231\149\140\233\157\162\230\137\147\229\188\128", tostring(result)))
    self._active_sessions[param] = nil
  end
end

function ge_OnUIQuery:Cleanup()
  self.Super.Super.Cleanup(self)
  self._param_to_bucket = {}
  self._active_sessions = {}
end

return ge_OnUIQuery
