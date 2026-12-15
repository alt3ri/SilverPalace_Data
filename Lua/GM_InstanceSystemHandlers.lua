local FilterTypeDisplayName = {
  [0] = "None",
  [1] = "Newspaper"
}
local FilterTypeHints = {}
for FilterTypeId, DisplayName in pairs(FilterTypeDisplayName) do
  if 0 ~= FilterTypeId then
    FilterTypeHints[#FilterTypeHints + 1] = string.format("%d=%s", FilterTypeId, DisplayName)
  end
end
table.sort(FilterTypeHints)

local function Trim(Value)
  return tostring(Value or ""):match("^%s*(.-)%s*$")
end

local function GetFilterTypeDisplayName(FilterTypeId)
  return FilterTypeDisplayName[FilterTypeId] or tostring(FilterTypeId)
end

local function GetInstanceSystem()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.USPLEInstanceManager.StaticClass())
end

local function ParseIDs(IdsStr)
  local Ids = UE.TArray(UE.int64)
  local Text = Trim(IdsStr)
  if "" == Text then
    return Ids, nil
  end
  local InvalidTokens = {}
  for Token in string.gmatch(Text, "[^,]+") do
    local TrimmedToken = Trim(Token)
    local Value = math.tointeger(tonumber(TrimmedToken))
    if nil == Value then
      InvalidTokens[#InvalidTokens + 1] = TrimmedToken
    else
      Ids:Add(Value)
    end
  end
  if #InvalidTokens > 0 then
    return nil, string.format("\233\157\158\230\179\149ID:%s", table.concat(InvalidTokens, ","))
  end
  return Ids, nil
end

return function(GMSystem)
  function GMSystem:SPLE_SetExternalFilter(Param1, Param2)
    local TypeText = Trim(Param1 and Param1[1])
    
    local IdsStr = Param1 and Param1[2]
    if "" == TypeText then
      _SP.Logger.Log(string.format("[SPLEGM] \231\177\187\229\158\139\228\184\186\231\169\186\239\188\140\229\143\175\231\148\168\229\128\188:%s", table.concat(FilterTypeHints, ",")))
      return
    end
    local FilterTypeId = math.tointeger(tonumber(TypeText))
    if nil == FilterTypeId or nil == FilterTypeDisplayName[FilterTypeId] then
      _SP.Logger.Log(string.format("[SPLEGM] \233\157\158\230\179\149\231\177\187\229\158\139\229\128\188:%s\239\188\140\229\143\175\231\148\168\229\128\188:%s", TypeText, table.concat(FilterTypeHints, ",")))
      return
    end
    if 0 == FilterTypeId then
      _SP.Logger.Log(string.format("[SPLEGM] \231\177\187\229\158\139\229\128\188\228\184\141\232\131\189\228\184\186 0(None)\239\188\140\229\143\175\231\148\168\229\128\188:%s", table.concat(FilterTypeHints, ",")))
      return
    end
    local InstanceSystem = GetInstanceSystem()
    if nil == InstanceSystem then
      _SP.Logger.Log("[SPLEGM] USPLEInstanceManager \228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\229\133\136\232\191\155\229\133\165 world")
      return
    end
    local Ids, ParseError = ParseIDs(IdsStr)
    if nil == Ids then
      _SP.Logger.Log(string.format("[SPLEGM] \231\177\187\229\158\139:%s %s", GetFilterTypeDisplayName(FilterTypeId), ParseError))
      return
    end
    InstanceSystem:UpdateExternalFilterInfo(FilterTypeId, Ids)
  end
end
