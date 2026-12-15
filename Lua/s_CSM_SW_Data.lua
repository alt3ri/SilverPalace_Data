local ConnectEventType = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig").ConnectEvent
local s_CSM_SW_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SW_Data:OnConstruct()
  self:_BuildCodePointRangeCache()
  self._sensitive_word_cache = {}
  for _, fence_event_type in pairs(_SP.MsgEnum.FenceEventType) do
    if fence_event_type ~= _SP.MsgEnum.FenceEventType.ENM_FENCE_EVENT_INVALID and fence_event_type ~= _SP.MsgEnum.FenceEventType.ENM_FENCE_EVENT_MAX then
      self._sensitive_word_cache[fence_event_type] = {}
    end
  end
  self._check_text_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CHECK_TEXT.cmd, self, self._Response_CheckText)
  self._net_disconnected_event_id = _SP.NetWork:RegisterNetHandler(ConnectEventType.DisConnected, self, self._OnDisConnected)
  self._net_establish_event_id = _SP.NetWork:RegisterNetHandler(ConnectEventType.OnEstablish, self, self._OnNetEstablish)
end

function s_CSM_SW_Data:OnInitialize()
end

function s_CSM_SW_Data:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._net_establish_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._net_disconnected_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._check_text_event_id)
end

function s_CSM_SW_Data.CodePointRangeSorter(left_range, right_range)
  return left_range.start_code_point < right_range.start_code_point
end

function s_CSM_SW_Data:_BuildCodePointRangeCache()
  local table_type = _SP.DataManager.DBConfig.TableType
  local double_width_ranges = self:_ReadCodePointRanges(table_type.P_DoubleWidthCodePointTable, "P_DoubleWidthCodePointTable", false)
  local allowed_space_ranges = self:_ReadCodePointRanges(table_type.P_WhiteSpaceCodePointTable, "P_WhiteSpaceCodePointTable", false)
  local number_ranges = self:_ReadCodePointRanges(table_type.P_NumberCodePointTable, "P_NumberCodePointTable", false)
  local valid_ranges = self:_ReadCodePointRanges(table_type.P_ValidCodePointTable, "P_ValidCodePointTable", true)
  valid_ranges = self:_FilterValidCodePointRanges(valid_ranges, double_width_ranges)
  self._const_valid_code_point_ranges = _SP.SPUtil.MakeDeepConst(valid_ranges)
  self._const_double_width_code_point_ranges = _SP.SPUtil.MakeDeepConst(double_width_ranges)
  self._const_allowed_space_code_point_ranges = _SP.SPUtil.MakeDeepConst(allowed_space_ranges)
  self._const_number_code_point_ranges = _SP.SPUtil.MakeDeepConst(number_ranges)
end

function s_CSM_SW_Data:_ReadCodePointRanges(table_type, sheet_name, has_char_length)
  local data_table = _SP.DataManager:GetTable(table_type)
  if nil == data_table then
    _SP.Logger.LogError("s_CSM_SW_Data:_ReadCodePointRanges: table not found, sheet = %s", sheet_name)
    return {}
  end
  local raw_ranges = {}
  for row_id, row in pairs(data_table) do
    local raw_range = self:_ValidateCodePointRow(row_id, row, sheet_name, has_char_length)
    if nil ~= raw_range then
      table.insert(raw_ranges, raw_range)
    end
  end
  if 0 == #raw_ranges then
    _SP.Logger.LogError("s_CSM_SW_Data:_ReadCodePointRanges: table is empty or has no valid row, sheet = %s", sheet_name)
    return {}
  end
  table.sort(raw_ranges, s_CSM_SW_Data.CodePointRangeSorter)
  local merged_ranges = {}
  for _, raw_range in ipairs(raw_ranges) do
    local last_range = merged_ranges[#merged_ranges]
    if nil == last_range then
      table.insert(merged_ranges, raw_range)
    elseif raw_range.start_code_point <= last_range.end_code_point then
      _SP.Logger.LogError("s_CSM_SW_Data:_ReadCodePointRanges: overlap range, sheet = %s, row_id = %s, begin = %s, end = %s, previous row_id = %s, end = %s", sheet_name, tostring(raw_range.row_id), tostring(raw_range.start_code_point), tostring(raw_range.end_code_point), tostring(last_range.row_id), tostring(last_range.end_code_point))
    elseif raw_range.start_code_point == last_range.end_code_point + 1 and raw_range.length == last_range.length then
      last_range.end_code_point = raw_range.end_code_point
    else
      table.insert(merged_ranges, raw_range)
    end
  end
  local runtime_ranges = {}
  for _, raw_range in ipairs(merged_ranges) do
    if has_char_length then
      table.insert(runtime_ranges, {
        raw_range.start_code_point,
        raw_range.end_code_point,
        raw_range.length
      })
    else
      table.insert(runtime_ranges, {
        raw_range.start_code_point,
        raw_range.end_code_point
      })
    end
  end
  return runtime_ranges
end

function s_CSM_SW_Data:_ValidateCodePointRow(row_id, row, sheet_name, has_char_length)
  local code_point_begin = row.CodePointBegin
  local code_point_end = row.CodePointEnd
  if _G.type(code_point_begin) ~= "number" or _G.type(code_point_end) ~= "number" then
    _SP.Logger.LogError("s_CSM_SW_Data:_ValidateCodePointRow: invalid code point type, sheet = %s, row_id = %s, begin = %s, end = %s", sheet_name, tostring(row_id), tostring(code_point_begin), tostring(code_point_end))
    return nil
  end
  if code_point_begin ~= math.floor(code_point_begin) or code_point_end ~= math.floor(code_point_end) then
    _SP.Logger.LogError("s_CSM_SW_Data:_ValidateCodePointRow: code point must be integer, sheet = %s, row_id = %s, begin = %s, end = %s", sheet_name, tostring(row_id), tostring(code_point_begin), tostring(code_point_end))
    return nil
  end
  if code_point_begin < 1 or code_point_end > 1114111 or code_point_begin > code_point_end then
    _SP.Logger.LogError("s_CSM_SW_Data:_ValidateCodePointRow: invalid code point range, sheet = %s, row_id = %s, begin = %s, end = %s", sheet_name, tostring(row_id), tostring(code_point_begin), tostring(code_point_end))
    return nil
  end
  local raw_range = {
    start_code_point = code_point_begin,
    end_code_point = code_point_end,
    row_id = row_id
  }
  if has_char_length then
    local char_length = row.CharLength
    if 1 ~= char_length and 2 ~= char_length then
      _SP.Logger.LogError("s_CSM_SW_Data:_ValidateCodePointRow: invalid char length, sheet = %s, row_id = %s, char_length = %s", sheet_name, tostring(row_id), tostring(char_length))
      return nil
    end
    raw_range.length = char_length
  end
  return raw_range
end

function s_CSM_SW_Data:_FilterValidCodePointRanges(valid_ranges, double_width_ranges)
  local filtered_ranges = {}
  for _, valid_range in ipairs(valid_ranges) do
    local begin_is_double_width = self:_IsCodePointInRanges(valid_range[1], double_width_ranges)
    local end_is_double_width = self:_IsCodePointInRanges(valid_range[2], double_width_ranges)
    if begin_is_double_width ~= end_is_double_width then
      _SP.Logger.LogError("s_CSM_SW_Data:_FilterValidCodePointRanges: range crosses double width boundary, sheet = P_ValidCodePointTable, begin = %s, end = %s", tostring(valid_range[1]), tostring(valid_range[2]))
    else
      local expected_length = begin_is_double_width and 2 or 1
      if valid_range[3] ~= expected_length then
        _SP.Logger.LogError("s_CSM_SW_Data:_FilterValidCodePointRanges: char length mismatch, sheet = P_ValidCodePointTable, begin = %s, end = %s, char_length = %s, expected = %s", tostring(valid_range[1]), tostring(valid_range[2]), tostring(valid_range[3]), tostring(expected_length))
      else
        table.insert(filtered_ranges, valid_range)
      end
    end
  end
  return filtered_ranges
end

function s_CSM_SW_Data:_Request_CheckText(type, text)
  _SP.Logger.LogWithGFrameNumber("s_CSM_SW_Data:_Request_CheckText: type = %s, text = %s", tostring(type), tostring(text))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CHECK_TEXT, {event_type = type, text = text}, false)
  return true
end

function s_CSM_SW_Data:_Response_CheckText(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_SW_Data:_Response_CheckText: %s", _SP.TableToString(msg, 1))
  local type = msg.event_type
  local text = msg.text
  local delegate = self._sensitive_word_cache[type][text]
  local is_sensitive_word = 0 ~= msg.result and not self:IsNameCheckUnavailableResult(msg.result)
  if nil ~= delegate then
    delegate:Broadcast(type, text, is_sensitive_word, msg.result)
    delegate:RemoveAll()
  end
  if is_sensitive_word then
    self._sensitive_word_cache[type][text] = is_sensitive_word
  else
    self._sensitive_word_cache[type][text] = nil
  end
end

function s_CSM_SW_Data:_OnDisConnected()
  _SP.Logger.LogWithGFrameNumber("s_CSM_SW_Data:_OnDisConnected: keep pending requests until reconnect")
end

function s_CSM_SW_Data:_OnNetEstablish()
  local resend_count = 0
  for fence_event_type, text_delegate_map in pairs(self._sensitive_word_cache) do
    for text, delegate in pairs(text_delegate_map) do
      if _G.type(delegate) ~= "boolean" then
        self:_Request_CheckText(fence_event_type, text)
        resend_count = resend_count + 1
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_SW_Data:_OnNetEstablish: resend_count: %s", tostring(resend_count))
end

function s_CSM_SW_Data:_FindCodePointRange(code_point, code_point_ranges)
  local left = 1
  local right = #code_point_ranges
  while left <= right do
    local middle = math.floor((left + right) / 2)
    local code_point_range = code_point_ranges[middle]
    if code_point < code_point_range[1] then
      right = middle - 1
    elseif code_point > code_point_range[2] then
      left = middle + 1
    else
      return code_point_range
    end
  end
  return nil
end

function s_CSM_SW_Data:_IsCodePointInRanges(code_point, code_point_ranges)
  return self:_FindCodePointRange(code_point, code_point_ranges) ~= nil
end

function s_CSM_SW_Data:GetValidCodePointRanges()
  return self._const_valid_code_point_ranges
end

function s_CSM_SW_Data:GetNumberCodePointRanges()
  return self._const_number_code_point_ranges
end

function s_CSM_SW_Data:GetTextLength(text)
  if type(text) ~= "string" or #text < 1 then
    return 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local GetUtf8CodePoint = _SP.SPUtil.GetUtf8CodePoint
  local double_width_ranges = self._const_double_width_code_point_ranges
  local text_length = 0
  local index = 1
  while index <= #text do
    local char_length = GetUtf8CharLength(string.byte(text, index))
    local utf8_char = string.sub(text, index, index + char_length - 1)
    local code_point = GetUtf8CodePoint(utf8_char)
    local double_width_range = self:_FindCodePointRange(code_point, double_width_ranges)
    text_length = text_length + (nil ~= double_width_range and 2 or 1)
    index = index + char_length
  end
  return text_length
end

function s_CSM_SW_Data:GetNumberCharacterCount(text)
  if type(text) ~= "string" or #text < 1 then
    return 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local GetUtf8CodePoint = _SP.SPUtil.GetUtf8CodePoint
  local number_ranges = self._const_number_code_point_ranges
  local number_length = 0
  local index = 1
  while index <= #text do
    local char_length = GetUtf8CharLength(string.byte(text, index))
    local utf8_char = string.sub(text, index, index + char_length - 1)
    local code_point = GetUtf8CodePoint(utf8_char)
    if self:_FindCodePointRange(code_point, number_ranges) ~= nil then
      number_length = number_length + 1
    end
    index = index + char_length
  end
  return number_length
end

function s_CSM_SW_Data:IsNameCheckUnavailableResult(result)
  local EnmTextCode = _SP.MsgEnum.EnmTextCode
  return result == EnmTextCode.ENM_TEXT_TEXT_CHECK_TIMEOUT_USE_DEFAULT or result == EnmTextCode.ENM_TEXT_TEXT_CHECK_TIMEOUT
end

function s_CSM_SW_Data:CheckValidWord(text, allow_space)
  if type(text) ~= "string" or #text < 1 then
    return false, 0
  end
  local length = self:GetTextLength(text)
  if length < 1 then
    return false, 0
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local GetUtf8CodePoint = _SP.SPUtil.GetUtf8CodePoint
  local result = true
  local index = 1
  while index <= #text do
    local char_length = GetUtf8CharLength(string.byte(text, index))
    if result then
      local utf8_char = string.sub(text, index, index + char_length - 1)
      local code_point = GetUtf8CodePoint(utf8_char)
      local found = self:_IsCodePointInRanges(code_point, self._const_valid_code_point_ranges)
      if not found and true == allow_space then
        found = self:_IsCodePointInRanges(code_point, self._const_allowed_space_code_point_ranges)
      end
      if not found then
        result = false
      end
    end
    index = index + char_length
  end
  return result, length
end

function s_CSM_SW_Data:CheckSensitiveWord(type, text, lua_object, callback)
  if _G.type(type) ~= "number" or self._sensitive_word_cache[type] == nil then
    _SP.Logger.LogWarn("s_CSM_SW_Data:CheckSensitiveWord: Invalid type = %s", tostring(type))
    return
  end
  if _G.type(text) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_SW_Data:CheckSensitiveWord: Invalid text = %s", tostring(text))
    return
  end
  if _G.type(callback) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_SW_Data:CheckSensitiveWord: Invalid callback function = %s", tostring(callback))
    return
  end
  local data = self._sensitive_word_cache[type][text]
  if true == data then
    callback(lua_object, type, text, true, 0)
    return
  end
  if nil == data then
    data = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self._sensitive_word_cache[type][text] = data
    self:_Request_CheckText(type, text)
  end
  data:Register(lua_object, callback)
end

return s_CSM_SW_Data
