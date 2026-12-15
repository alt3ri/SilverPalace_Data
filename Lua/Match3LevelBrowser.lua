local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3LevelBrowser = {}
local Filters = {
  "registered",
  "unregistered",
  "diagnostic",
  "campaign"
}
local FilterLabels = {
  registered = "\230\173\163\229\188\143\229\183\178\230\179\168\229\134\140",
  unregistered = "\230\173\163\229\188\143\230\156\170\230\179\168\229\134\140",
  diagnostic = "\232\175\138\230\150\173\230\160\183\228\190\139",
  campaign = "\229\133\168\233\131\168500\229\133\179"
}

local function Trim(Value)
  return Value:match("^%s*(.-)%s*$")
end

local function LevelNumber(Text)
  if type(Text) ~= "string" or not Text:match("^%d+$") then
    return nil
  end
  local Number = tonumber(Text)
  if Number and Number >= 1 and Number <= 500 then
    return Number
  end
  return nil
end

function Match3LevelBrowser.New(Entries, ExperienceIndex)
  local Browser = setmetatable({
    Rows = {},
    ById = {},
    Filter = "registered",
    Query = "",
    Registered = 0,
    Diagnostic = 0
  }, {__index = Match3LevelBrowser})
  for Number = 1, 500 do
    local Id = string.format("Campaign%03d", Number)
    local Row = {
      Id = Id,
      SourceNumber = Number,
      Kind = "campaign",
      Selectable = false,
      RegistrationStatus = "unregistered",
      AcceptanceStatus = "pending",
      StatusText = "\230\156\170\230\179\168\229\134\140 \194\183 \230\173\163\229\184\184\233\128\154\229\133\179/Editor\230\156\170\229\174\140\230\136\144"
    }
    Browser.Rows[#Browser.Rows + 1], Browser.ById[Id] = Row, Row
  end
  local Seen, DiagnosticRows = {}, {}
  for _, Entry in ipairs(Entries) do
    if "string" ~= type(Entry.Id) or Seen[Entry.Id] then
      return Match3Failure.Reject("\230\181\143\232\167\136\231\155\174\229\189\149\229\173\152\229\156\168\230\151\160\230\149\136/\233\135\141\229\164\141\230\179\168\229\134\140ID\239\188\154" .. tostring(Entry.Id))
    end
    Seen[Entry.Id] = true
    if Entry.EvidenceClass == "normal_candidate" then
      local Row = Browser.ById[Entry.Id]
      if not Row then
        return Match3Failure.Reject("\230\173\163\229\184\184\230\157\165\230\186\144ID\228\184\141\229\156\168Campaign001\226\128\148500\232\140\131\229\155\180\239\188\154" .. Entry.Id)
      end
      Row.Selectable, Row.RegistrationStatus = true, "registered"
      Row.StatusText = "\229\183\178\230\179\168\229\134\140\229\128\153\233\128\137 \194\183 \230\173\163\229\184\184\233\128\154\229\133\179/Editor\229\190\133\231\139\172\231\171\139\233\170\140\232\175\129"
      Browser.Registered = Browser.Registered + 1
    elseif Entry.EvidenceClass == "diagnostic" then
      if Browser.ById[Entry.Id] then
        return Match3Failure.Reject("\232\175\138\230\150\173ID\228\184\141\232\131\189\229\141\160\231\148\168\230\173\163\229\184\184\230\157\165\230\186\144\228\189\141\231\189\174\239\188\154" .. Entry.Id)
      end
      local Row = {
        Id = Entry.Id,
        Kind = "diagnostic",
        Selectable = true,
        SourceNumber = LevelNumber(Entry.Id:match("^Source(%d+)$")),
        RegistrationStatus = "diagnostic",
        AcceptanceStatus = "ineligible",
        StatusText = "\232\175\138\230\150\173\229\186\147\229\173\152/\231\155\152\233\157\162 \194\183 \228\184\141\232\174\161\230\173\163\229\184\184\233\128\154\229\133\179"
      }
      DiagnosticRows[#DiagnosticRows + 1], Browser.ById[Entry.Id] = Row, Row
      Browser.Diagnostic = Browser.Diagnostic + 1
    else
      return Match3Failure.Reject("\230\181\143\232\167\136\231\155\174\229\189\149\231\188\186\229\176\145\230\152\142\231\161\174\231\154\132\232\175\129\230\141\174\229\136\134\231\177\187\239\188\154" .. Entry.Id)
    end
  end
  table.sort(DiagnosticRows, function(Left, Right)
    return Left.Id < Right.Id
  end)
  for _, Row in ipairs(DiagnosticRows) do
    Browser.Rows[#Browser.Rows + 1] = Row
  end
  if ExperienceIndex then
    Browser:ApplyExperienceIndex(ExperienceIndex)
  end
  return Browser
end

function Match3LevelBrowser:ApplyExperienceIndex(Index)
  if type(Index) ~= "table" or 1 ~= Index.schemaVersion or "table" ~= type(Index.levels) or #Index.levels ~= 500 then
    return Match3Failure.Reject("\228\189\147\233\170\140\231\155\174\229\189\149\229\191\133\233\161\187\229\174\140\230\149\180\229\140\133\229\144\171500\229\133\179")
  end
  for Number = 1, 500 do
    local Entry, Row = Index.levels[Number], self.Rows[Number]
    local Registered = Row.RegistrationStatus == "registered"
    local ExpectedId = string.format(Registered and "Campaign%03d" or "Experience%03d", Number)
    if type(Entry) ~= "table" or Entry.number ~= Number or Entry.id ~= Row.Id or Entry.registered ~= Registered or Entry.loadId ~= ExpectedId or not Registered and Entry.experimentalPath ~= string.format("Levels/Match3Experience%03d.json", Number) or Entry.knownPath and (not Registered or Entry.knownPath.path ~= string.format("Replays/Match3KnownPath%03d.json", Number)) then
      return Match3Failure.Reject("\228\189\147\233\170\140\231\155\174\229\189\149\228\184\142\230\173\163\229\188\143\230\179\168\229\134\140/\229\155\186\229\174\154\232\183\175\229\190\132\228\184\141\228\184\128\232\135\180\239\188\154" .. Number)
    end
  end
  for Number = 1, 500 do
    local Row, Entry = self.Rows[Number], Match3Util.Copy(Index.levels[Number])
    Row.Experience, Row.LoadId, Row.Selectable = Entry, Entry.loadId, true
    Row.StatusText = (Entry.registered and "\230\173\163\229\188\143\229\128\153\233\128\137" or "\229\174\158\233\170\140\194\183\230\156\186\229\136\182\229\143\151\233\153\144\194\183\228\184\141\232\174\161\233\128\154\229\133\179") .. (true == Entry.reviewed and " \194\183 \229\183\178\229\174\161\230\160\184" or " \194\183 \230\156\170\229\174\140\230\136\144\229\174\161\230\160\184") .. (Entry.knownPath and " \194\183 \229\183\178\230\156\137\231\166\187\231\186\191\233\128\154\229\133\179\232\183\175\229\190\132\239\188\136\230\156\170\232\175\129\230\156\128\228\188\152\239\188\137" or " \194\183 \230\156\170\231\161\174\232\174\164\229\143\175\233\128\154\229\133\179") .. (true == Entry.editorAccepted and " \194\183 Editor\229\183\178\233\170\140\230\148\182" or " \194\183 Editor\229\190\133\233\170\140\230\148\182")
  end
  self.Filter, self.Page = "campaign", 1
end

function Match3LevelBrowser:SetFilter(Filter)
  if not FilterLabels[Filter] then
    return false, "\230\156\170\231\159\165\229\133\179\229\141\161\231\173\155\233\128\137"
  end
  self.Filter = Filter
  return true
end

function Match3LevelBrowser:NextFilter()
  for Index, Filter in ipairs(Filters) do
    if Filter == self.Filter then
      self:SetFilter(Filters[Index % #Filters + 1])
      return
    end
  end
end

function Match3LevelBrowser:SetQuery(Query)
  if type(Query) ~= "string" or #Query > 64 then
    return false, "\232\175\183\232\190\147\229\133\165\228\184\141\232\182\133\232\191\13564\229\173\151\232\138\130\231\154\132\231\188\150\229\143\183\227\128\129\230\179\168\229\134\140ID\230\136\150\229\133\179\233\148\174\232\175\141"
  end
  self.Query = Trim(Query)
  return true
end

function Match3LevelBrowser:_Matches(Row)
  local Filter = self.Filter
  if "diagnostic" == Filter and "diagnostic" ~= Row.Kind or "diagnostic" ~= Filter and Row.Kind ~= "campaign" or "registered" == Filter and "registered" ~= Row.RegistrationStatus or "unregistered" == Filter and Row.RegistrationStatus ~= "unregistered" then
    return false
  end
  if self.Query == "" then
    return true
  end
  local Number = LevelNumber(self.Query)
  if self.Query:match("^%d+$") then
    return nil ~= Number and Row.SourceNumber == Number
  end
  return nil ~= Row.Id:lower():find(self.Query:lower(), 1, true)
end

function Match3LevelBrowser:Matches()
  local Rows = {}
  for _, Row in ipairs(self.Rows) do
    if self:_Matches(Row) then
      Rows[#Rows + 1] = Match3Util.Copy(Row)
    end
  end
  return Rows
end

function Match3LevelBrowser:IndexOfId(Id)
  local Index = 0
  for _, Row in ipairs(self.Rows) do
    if self:_Matches(Row) then
      Index = Index + 1
      if Row.Id == Id then
        return Index
      end
    end
  end
  return nil
end

function Match3LevelBrowser:Stats()
  local KnownPath, Experimental = 0, 0
  for Number = 1, 500 do
    local Experience = self.Rows[Number] and self.Rows[Number].Experience
    if Experience then
      if Experience.knownPath then
        KnownPath = KnownPath + 1
      end
      if Experience.registered == false then
        Experimental = Experimental + 1
      end
    end
  end
  local Stats = {
    Total = 500,
    Registered = self.Registered,
    Unregistered = 500 - self.Registered,
    Diagnostic = self.Diagnostic,
    Experimental = Experimental,
    KnownPath = KnownPath,
    FilterLabel = FilterLabels[self.Filter]
  }
  return Stats
end

function Match3LevelBrowser:Resolve(Value)
  local Text = type(Value) == "number" and 0 == Value % 1 and tostring(math.floor(Value)) or Value
  if type(Text) ~= "string" or #Text > 64 then
    return nil, "\232\175\183\232\190\147\229\133\1651\226\128\148500\230\149\180\230\149\176\230\136\150\229\174\140\230\149\180\230\179\168\229\134\140ID"
  end
  Text = Trim(Text)
  local Number = LevelNumber(Text)
  local Row = self.ById[Number and string.format("Campaign%03d", Number) or Text]
  if not Row then
    return nil, "\230\156\170\231\159\165\231\188\150\229\143\183/\230\179\168\229\134\140ID\239\188\155\228\184\141\228\188\154\228\187\142\228\187\187\230\132\143\232\183\175\229\190\132\229\138\160\232\189\189\230\136\150\229\155\158\233\128\128\232\175\138\230\150\173\229\133\179"
  end
  if not Row.Selectable then
    return nil, Row.Id .. " \229\176\154\230\156\170\230\179\168\229\134\140\239\188\155\228\184\141\228\188\154\229\155\158\233\128\128\229\136\176\229\144\140\229\143\183\232\175\138\230\150\173\229\133\179"
  end
  return Match3Util.Copy(Row)
end

return Match3Failure.Expose(Match3LevelBrowser)
