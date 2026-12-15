local Json = require("Util/Json/dkjson")
local Strict = {}

function Strict.Decode(content)
  if type(content) ~= "string" or "" == content then
    return nil, "empty JSON"
  end
  local pos, length = 1, #content
  
  local function fail(message)
    error(message .. " at byte " .. pos, 0)
  end
  
  local function char()
    return content:sub(pos, pos)
  end
  
  local function whitespace()
    while "" ~= char() and char():match("[ \t\r\n]") do
      pos = pos + 1
    end
  end
  
  local function stringValue()
    local start = pos
    if "\"" ~= char() then
      fail("expected quoted object key")
    end
    pos = pos + 1
    while pos <= length do
      local c = char()
      if "\"" == c then
        pos = pos + 1
        return Json.decode(content:sub(start, pos - 1))
      elseif "\\" == c then
        pos = pos + 1
        c = char()
        if "u" == c then
          if not content:sub(pos + 1, pos + 4):match("^%x%x%x%x$") then
            fail("invalid Unicode escape")
          end
          pos = pos + 5
        elseif "" ~= c and c:match("[\"\\/bfnrt]") then
          pos = pos + 1
        else
          fail("invalid string escape")
        end
      elseif c:byte() < 32 then
        fail("unescaped control character")
      else
        pos = pos + 1
      end
    end
    fail("unterminated string")
  end
  
  local value
  
  function value(depth)
    if depth > 128 then
      fail("JSON nesting exceeds 128")
    end
    whitespace()
    local c = char()
    if "{" == c or "[" == c then
      local object, seen = "{" == c, {}
      local close = object and "}" or "]"
      pos = pos + 1
      whitespace()
      if char() == close then
        pos = pos + 1
        return
      end
      while true do
        if object then
          local key = stringValue()
          if seen[key] then
            fail("duplicate object key " .. key)
          end
          seen[key] = true
          whitespace()
          if ":" ~= char() then
            fail("expected colon")
          end
          pos = pos + 1
        end
        value(depth + 1)
        whitespace()
        if char() == close then
          pos = pos + 1
          return
        end
        if "," ~= char() then
          fail("expected comma or " .. close)
        end
        pos = pos + 1
        whitespace()
        if char() == close then
          fail("trailing comma")
        end
      end
    elseif "\"" == c then
      stringValue()
    elseif "-" == c or c:match("%d") then
      local start = pos
      if "-" == c then
        pos = pos + 1
      end
      if "0" == char() then
        pos = pos + 1
      elseif char():match("[1-9]") then
        repeat
          pos = pos + 1
        until not char():match("%d")
      else
        fail("invalid number")
      end
      if "." == char() then
        pos = pos + 1
        if not char():match("%d") then
          fail("missing fraction digits")
        end
        repeat
          pos = pos + 1
        until not char():match("%d")
      end
      if "e" == char() or "E" == char() then
        pos = pos + 1
        if "+" == char() or "-" == char() then
          pos = pos + 1
        end
        if not char():match("%d") then
          fail("missing exponent digits")
        end
        repeat
          pos = pos + 1
        until not char():match("%d")
      end
      local number = tonumber(content:sub(start, pos - 1))
      if nil == number or number == math.huge or number == -math.huge then
        fail("non-finite number")
      end
    else
      for _, literal in ipairs({
        "true",
        "false",
        "null"
      }) do
        if content:sub(pos, pos + #literal - 1) == literal then
          pos = pos + #literal
          return
        end
      end
      fail("expected JSON value")
    end
  end
  
  local ok, failure = pcall(function()
    value(0)
    whitespace()
    if pos <= length then
      fail("trailing JSON content")
    end
  end)
  if not ok then
    return nil, failure
  end
  local decoded, _, decodeError = Json.decode(content, 1, Json.null)
  if decodeError then
    return nil, decodeError
  end
  if type(decoded) ~= "table" or decoded == Json.null or (getmetatable(decoded) or {}).__jsontype ~= "object" then
    return nil, "root must be an object"
  end
  return decoded, nil
end

return Strict
