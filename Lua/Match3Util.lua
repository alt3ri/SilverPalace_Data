local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = {}

function Match3Util.Copy(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Result = {}
  for Key, Child in pairs(Value) do
    Result[Key] = Match3Util.Copy(Child)
  end
  return Result
end

function Match3Util.Append(Target, Source)
  for _, Value in ipairs(Source) do
    Target[#Target + 1] = Value
  end
  return Target
end

function Match3Util.Encode(Value)
  if type(Value) ~= "table" then
    return string.format("%q", tostring(Value))
  end
  local Keys, Result = {}, {}
  for Key in pairs(Value) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys, function(LeftKey, RightKey)
    return tostring(LeftKey) < tostring(RightKey)
  end)
  for _, Key in ipairs(Keys) do
    Result[#Result + 1] = Match3Util.Encode(Key) .. ":" .. Match3Util.Encode(Value[Key])
  end
  return "{" .. table.concat(Result, ",") .. "}"
end

function Match3Util.Equal(Left, Right)
  if type(Left) ~= type(Right) then
    return false
  end
  if type(Left) ~= "table" then
    return Left == Right
  end
  for Key, Value in pairs(Left) do
    if not Match3Util.Equal(Value, Right[Key]) then
      return false
    end
  end
  for Key in pairs(Right) do
    if nil == Left[Key] then
      return false
    end
  end
  return true
end

return Match3Failure.Expose(Match3Util)
