local M = {}
local INDENT = "    "
local KEY_ORDER = {
  "ParameterList",
  "desc",
  "Import",
  "TreeList",
  "Mode",
  "Gender",
  "GMCommandList",
  "RootNode",
  "StrategyName",
  "NodeType",
  "EnterCondition",
  "ExitCondition",
  "WaitTime",
  "Timeout",
  "KeepList",
  "ChildList",
  "ReferencedMode",
  "BindList",
  "AttributeList",
  "Key",
  "Value",
  "ContextName",
  "ParameterName"
}
local KEY_RANK = {}
for i = 1, #KEY_ORDER do
  KEY_RANK[KEY_ORDER[i]] = i
end

local function EscapeString(value)
  local s = tostring(value)
  s = string.gsub(s, "\\", "\\\\")
  s = string.gsub(s, "\"", "\\\"")
  s = string.gsub(s, "\n", "\\n")
  s = string.gsub(s, "\r", "\\r")
  s = string.gsub(s, "\t", "\\t")
  return "\"" .. s .. "\""
end

local function IsArray(value)
  if type(value) ~= "table" then
    return false
  end
  local count = 0
  local maxIndex = 0
  for k, _ in pairs(value) do
    if type(k) ~= "number" or k < 1 or 0 ~= k % 1 then
      return false
    end
    count = count + 1
    if k > maxIndex then
      maxIndex = k
    end
  end
  return 0 == count or count == maxIndex
end

local function SortedObjectKeys(value)
  local keys = {}
  for k, _ in pairs(value) do
    if type(k) == "string" then
      keys[#keys + 1] = k
    end
  end
  table.sort(keys, function(a, b)
    local ra = KEY_RANK[a] or math.huge
    local rb = KEY_RANK[b] or math.huge
    if ra ~= rb then
      return ra < rb
    end
    return a < b
  end)
  return keys
end

local function EncodeValue(value, level, out)
  local valueType = type(value)
  if "nil" == valueType then
    out[#out + 1] = "null"
  elseif "boolean" == valueType then
    out[#out + 1] = value and "true" or "false"
  elseif "number" == valueType then
    if value ~= value or value == math.huge or value == -math.huge then
      out[#out + 1] = "null"
    else
      out[#out + 1] = tostring(value)
    end
  elseif "string" == valueType then
    out[#out + 1] = EscapeString(value)
  elseif "table" == valueType then
    if IsArray(value) then
      local n = #value
      if 0 == n then
        out[#out + 1] = "[]"
        return
      end
      out[#out + 1] = "[\n"
      for i = 1, n do
        out[#out + 1] = string.rep(INDENT, level + 1)
        EncodeValue(value[i], level + 1, out)
        if i < n then
          out[#out + 1] = ",\n"
        else
          out[#out + 1] = "\n"
        end
      end
      out[#out + 1] = string.rep(INDENT, level)
      out[#out + 1] = "]"
    else
      local keys = SortedObjectKeys(value)
      if 0 == #keys then
        out[#out + 1] = "{}"
        return
      end
      out[#out + 1] = "{\n"
      for i = 1, #keys do
        local key = keys[i]
        out[#out + 1] = string.rep(INDENT, level + 1)
        out[#out + 1] = EscapeString(key)
        out[#out + 1] = ": "
        EncodeValue(value[key], level + 1, out)
        if i < #keys then
          out[#out + 1] = ",\n"
        else
          out[#out + 1] = "\n"
        end
      end
      out[#out + 1] = string.rep(INDENT, level)
      out[#out + 1] = "}"
    end
  else
    out[#out + 1] = EscapeString(tostring(value))
  end
end

function M.Encode(value)
  local out = {}
  EncodeValue(value, 0, out)
  out[#out + 1] = "\n"
  return table.concat(out)
end

return M
