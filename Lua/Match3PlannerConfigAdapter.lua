local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3PlannerConfigContract = require(Match3ModulePath .. "Contracts/Match3PlannerConfigContract")
local Match3ConfigSchema = require(Match3ModulePath .. "Contracts/Match3ConfigSchema")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3PlannerConfigAdapter = {}

function Match3PlannerConfigAdapter.Capture(ReadPlannerTable)
  if type(ReadPlannerTable) ~= "function" then
    return Match3Failure.Reject("Match3\231\173\150\229\136\146\233\133\141\231\189\174\231\188\186\229\176\145\230\152\190\229\188\143ReadPlannerTable\228\190\157\232\181\150\239\188\155\231\166\129\230\173\162\229\155\158\233\128\128Lua\230\151\167\229\128\188/\231\166\187\231\186\191\230\160\183\230\156\172")
  end
  local RowsBySheet = {}
  for _, TableDefinition in ipairs(Match3PlannerConfigContract.Tables) do
    local Sheet = TableDefinition.Sheet
    local Rows = ReadPlannerTable(Sheet)
    if type(Rows) ~= "table" then
      return Match3Failure.Reject(Match3PlannerConfigContract.Workbook .. "/" .. Sheet .. "\239\188\154\231\188\186\232\161\168\230\136\150\232\175\187\229\143\150\229\164\177\232\180\165")
    end
    local CanonicalRows = Match3Util.Copy(Rows)
    for _, Row in pairs(CanonicalRows) do
      for _, Column in ipairs(TableDefinition.Columns) do
        local Value = Row[Column.Name]
        if "None" == Value or "" == Value then
          Row[Column.Name] = nil
        elseif Column.Definition.Type == "boolean" and type(Value) == "string" then
          if "true" ~= Value and "false" ~= Value then
            return Match3Failure.Reject(Sheet .. "/ID=" .. tostring(Row.ID) .. "/" .. Column.Name .. "\239\188\154\229\143\170\230\142\165\229\143\151\230\150\135\230\156\172true/false")
          end
          Row[Column.Name] = "true" == Value
        end
      end
      Row.ScopeId = Row.ScopeId or ""
    end
    RowsBySheet[Sheet] = CanonicalRows
  end
  return RowsBySheet
end

local function BusinessKey(Row, TableDefinition, Source)
  local Parts = {}
  for _, Field in ipairs(TableDefinition.Keys) do
    local Value = Row[Field]
    if type(Value) ~= "string" or "" == Value or not not Value:find("|", 1, true) then
      return Match3Failure.Reject(Source .. "/" .. Field .. "\239\188\154\229\164\141\229\144\136\233\148\174\229\191\133\233\161\187\228\184\186\233\157\158\231\169\186\230\150\135\230\156\172\239\188\140\228\184\141\232\131\189\229\140\133\229\144\171|")
    end
    Parts[#Parts + 1] = Value
  end
  return table.concat(Parts, "|")
end

local function ResolveTarget(Root, DefaultRoot, Path)
  local Target, DefaultTarget = Root, DefaultRoot
  for Index, Key in ipairs(Path) do
    local DefaultChild = DefaultTarget and DefaultTarget[Key]
    if nil == Target[Key] then
      local bArray = type(Path[Index + 1]) == "number" or "ColorNames" == Key or "ItemBindings" == Key or "Layers" == Key
      Target[Key] = bArray and Match3Util.Copy(DefaultChild or {}) or {}
    end
    if type(Target[Key]) ~= "table" then
      return Match3Failure.Reject("Match3\231\173\150\229\136\146\229\144\136\229\144\140\232\183\175\229\190\132\229\134\178\231\170\129\239\188\154" .. tostring(Key))
    end
    Target, DefaultTarget = Target[Key], DefaultChild
  end
  return Target
end

function Match3PlannerConfigAdapter.Apply(Config, RowsBySheet)
  if type(RowsBySheet) ~= "table" then
    return Match3Failure.Reject("Match3\231\188\186\229\176\145\231\173\150\229\136\146\232\161\140\230\149\176\230\141\174")
  end
  local AudioSwitches, SeenIds, Origins = {}, {}, {}
  for _, ScopeKind in ipairs({
    "Default",
    "Profile",
    "Platform"
  }) do
    for _, TableDefinition in ipairs(Match3PlannerConfigContract.Tables) do
      local Sheet = TableDefinition.Sheet
      local Rows = RowsBySheet[Sheet]
      if not Rows then
        return Match3Failure.Reject(Match3PlannerConfigContract.Workbook .. "/" .. Sheet .. "\239\188\154\231\188\186\232\161\168")
      end
      local OrderedRows, Columns, SeenKeys = {}, {}, {}
      for _, Column in ipairs(TableDefinition.Columns) do
        Columns[Column.Name] = Column
      end
      for _, Row in pairs(Rows) do
        if type(Row) ~= "table" then
          return Match3Failure.Reject(Sheet .. "\239\188\154\232\161\140\229\191\133\233\161\187\228\184\186table")
        end
        if Row.ScopeKind == ScopeKind then
          OrderedRows[#OrderedRows + 1] = Row
        elseif "Default" ~= Row.ScopeKind and "Profile" ~= Row.ScopeKind and "Platform" ~= Row.ScopeKind then
          return Match3Failure.Reject(Sheet .. "/ID=" .. tostring(Row.ID) .. "/ScopeKind\239\188\154\233\157\158\230\179\149\232\140\131\229\155\180")
        end
      end
      table.sort(OrderedRows, function(Left, Right)
        return (tonumber(Left.ID) or -1) < (tonumber(Right.ID) or -1)
      end)
      for _, Row in ipairs(OrderedRows) do
        local Source = Match3PlannerConfigContract.Workbook .. "/" .. Sheet .. "/ID=" .. tostring(Row.ID)
        for Field, Value in pairs(Row) do
          local Column = Columns[Field]
          if not Column then
            return Match3Failure.Reject(Source .. "/" .. tostring(Field) .. "\239\188\154\230\156\170\231\159\165\229\173\151\230\174\181")
          end
          Match3ConfigSchema.Validate(Value, Column.Definition, Source .. "/" .. Field)
        end
        for _, Column in ipairs(TableDefinition.Columns) do
          if Column.Required and Row[Column.Name] == nil then
            return Match3Failure.Reject(Source .. "/" .. Column.Name .. "\239\188\154\229\191\133\229\161\171\229\173\151\230\174\181\231\188\186\229\164\177")
          end
        end
        if 0 ~= Row.ID % 1 then
          return Match3Failure.Reject(Source .. "/ID\239\188\154\229\191\133\233\161\187\228\184\186uint32\230\149\180\230\149\176")
        end
        SeenIds[Sheet] = SeenIds[Sheet] or {}
        if SeenIds[Sheet][Row.ID] then
          return Match3Failure.Reject(Source .. "/ID\239\188\154\233\135\141\229\164\141\232\174\176\229\189\149ID")
        end
        SeenIds[Sheet][Row.ID] = true
        local ScopeId = Row.ScopeId or ""
        if "Default" == ScopeKind and "" ~= ScopeId then
          return Match3Failure.Reject(Source .. "/ScopeId\239\188\154Default\229\191\133\233\161\187\231\149\153\231\169\186")
        end
        local Root = Config
        if "Default" ~= ScopeKind then
          Root = Config["Profile" == ScopeKind and "Profiles" or "Platforms"][ScopeId]
          if not Root then
            return Match3Failure.Reject(Source .. "/ScopeId\239\188\154\230\156\170\230\179\168\229\134\140\232\140\131\229\155\180 " .. ScopeId)
          end
        end
        local Key = BusinessKey(Row, TableDefinition, Source)
        local DuplicateKey = ScopeId .. "|" .. Key
        if SeenKeys[DuplicateKey] then
          return Match3Failure.Reject(Source .. "\239\188\154\229\164\141\229\144\136\228\184\154\229\138\161\233\148\174\233\135\141\229\164\141 " .. Key)
        end
        SeenKeys[DuplicateKey] = true
        local Route = TableDefinition.Routes[Key]
        if not Route then
          return Match3Failure.Reject(Source .. "\239\188\154\230\156\170\230\179\168\229\134\140\228\184\154\229\138\161\233\148\174 " .. Key .. "\239\188\155\230\150\176\229\162\158\232\131\189\229\138\155\229\133\136\231\187\180\230\138\164\229\144\136\229\144\140")
        end
        local Target = ResolveTarget(Root, Config, Route.Path)
        if "Default" == ScopeKind or "Profile" == ScopeKind and ScopeId == Config.ProfileId or "Platform" == ScopeKind and ScopeId == Config.PlatformId then
          local PathParts = {}
          for _, Part in ipairs(Route.Path) do
            PathParts[#PathParts + 1] = tostring(Part)
          end
          local Prefix = table.concat(PathParts, ".")
          for ColumnName, Mapping in pairs(Route.Fields) do
            if nil ~= Row[ColumnName] then
              Origins[Prefix .. "." .. tostring(Mapping.Field)] = Source .. "/" .. ColumnName
            end
          end
          for EnableColumn, RuntimeField in pairs(Route.Switches) do
            if nil ~= Row[EnableColumn] then
              Origins[Prefix .. "." .. RuntimeField] = Source .. "/" .. (Route.SwitchValueColumn or RuntimeField)
            end
          end
        end
        local Allowed = {
          ID = true,
          ScopeKind = true,
          ScopeId = true,
          ClearTextFields = true
        }
        for _, Field in ipairs(TableDefinition.Keys) do
          Allowed[Field] = true
        end
        local Components = {}
        local ClearFields = {}
        for _, Field in ipairs(Row.ClearTextFields or {}) do
          if ClearFields[Field] or nil ~= Row[Field] then
            return Match3Failure.Reject(Source .. "/ClearTextFields\239\188\154\233\135\141\229\164\141\230\136\150\228\184\142\229\183\178\229\161\171\229\128\188\229\134\178\231\170\129 " .. Field)
          end
          local Mapping = Route.Fields[Field]
          if not Mapping or Mapping.Component or Columns[Field].Definition.Type ~= "string" then
            return Match3Failure.Reject(Source .. "/ClearTextFields\239\188\154\229\143\170\232\131\189\230\184\133\231\169\186\229\189\147\229\137\141\232\174\176\229\189\149\231\154\132\230\150\135\230\156\172\229\128\188\229\136\151 " .. Field)
          end
          ClearFields[Field] = true
        end
        for ColumnName, Mapping in pairs(Route.Fields) do
          Allowed[ColumnName] = true
          local Value = Row[ColumnName]
          if ClearFields[ColumnName] then
            Value = ""
          end
          if Mapping.Component then
            local Group = Components[Mapping.Field] or {
              Count = Mapping.Count,
              Values = {},
              Present = 0
            }
            Components[Mapping.Field] = Group
            if nil ~= Value then
              Group.Values[Mapping.Component], Group.Present = Value, Group.Present + 1
            end
          elseif nil ~= Value then
            Target[Mapping.Field] = Value
          end
        end
        for Field, Group in pairs(Components) do
          if 0 ~= Group.Present and Group.Present ~= Group.Count then
            return Match3Failure.Reject(Source .. "/" .. Field .. "\239\188\154\230\149\176\231\187\132\229\136\134\233\135\143\229\191\133\233\161\187\229\144\140\230\151\182\229\161\171\229\134\153\230\136\150\229\144\140\230\151\182\231\149\153\231\169\186")
          end
          if Group.Present > 0 then
            Target[Field] = Group.Values
          end
        end
        for EnableColumn, RuntimeField in pairs(Route.Switches) do
          local ValueColumn = Route.SwitchValueColumn or RuntimeField
          Allowed[EnableColumn], Allowed[ValueColumn] = true, true
          local bEnabled, EffectId = Row[EnableColumn], Row[ValueColumn]
          if nil ~= EffectId and true ~= bEnabled then
            return Match3Failure.Reject(Source .. "/" .. ValueColumn .. "\239\188\154\230\149\136\230\158\156ID\229\191\133\233\161\187\229\144\140\230\151\182\230\152\142\231\161\174\229\144\175\231\148\168")
          end
          if nil ~= bEnabled then
            if bEnabled and (type(EffectId) ~= "string" or "" == EffectId) then
              return Match3Failure.Reject(Source .. "/" .. ValueColumn .. "\239\188\154\229\144\175\231\148\168\230\151\182\231\188\186\229\176\145\230\149\136\230\158\156ID")
            end
            Target[RuntimeField] = bEnabled and EffectId or ""
          end
        end
        if "C_Match3Audio" == Sheet then
          Allowed.bEnabled = true
          local ScopeKey = ScopeKind .. "/" .. ScopeId
          AudioSwitches[ScopeKey] = AudioSwitches[ScopeKey] or {}
          AudioSwitches[ScopeKey][Row.Process] = Row.bEnabled
          if Row.bEnabled and nil == Row.AudioID then
            return Match3Failure.Reject(Source .. "/AudioID\239\188\154\229\144\175\231\148\168\230\151\182\229\191\133\233\161\187\229\161\171\229\134\153\231\156\159\229\174\158ID")
          end
          if nil ~= Row.AudioID and 0 ~= Row.AudioID % 1 then
            return Match3Failure.Reject(Source .. "/AudioID\239\188\154\229\191\133\233\161\187\228\184\186\230\149\180\230\149\176")
          end
          if not Row.bEnabled then
            Root.Audio.Bindings[Row.Process] = nil
          end
        end
        for Field in pairs(Row) do
          if Route.bTextSpacing and ("LeadingSpaces" == Field or "TrailingSpaces" == Field) then
            Allowed[Field] = true
          end
          if not Allowed[Field] then
            return Match3Failure.Reject(Source .. "/" .. Field .. "\239\188\154\228\184\141\233\128\130\231\148\168\228\186\142\229\189\147\229\137\141\228\184\154\229\138\161\233\148\174/\233\152\182\230\174\181")
          end
        end
        if Route.bTextSpacing then
          local TextField = Route.Fields.Text.Field
          local Leading, Trailing = Row.LeadingSpaces or 0, Row.TrailingSpaces or 0
          if 0 ~= Leading % 1 or 0 ~= Trailing % 1 then
            return Match3Failure.Reject(Source .. "/\231\169\186\230\160\188\230\149\176\239\188\154\229\191\133\233\161\187\228\184\186\230\149\180\230\149\176")
          end
          if nil ~= Row.Text or ClearFields.Text then
            Target[TextField] = string.rep(" ", Leading) .. Target[TextField] .. string.rep(" ", Trailing)
          elseif 0 ~= Leading or 0 ~= Trailing then
            return Match3Failure.Reject(Source .. "/Text\239\188\154\230\140\135\229\174\154\231\169\186\230\160\188\230\149\176\230\151\182\229\191\133\233\161\187\229\161\171\229\134\153\230\150\135\230\156\172")
          end
        end
        if "C_Match3GameConfig" == Sheet then
          local Parameter = Match3PlannerConfigContract.Parameters[Row.Key]
          local Field = Parameter.Path[#Parameter.Path]
          if nil ~= Target[Field] then
            Match3ConfigSchema.Validate(Target[Field], Parameter.Definition, Source .. "/Key=" .. Row.Key)
          end
        end
      end
    end
  end
  return AudioSwitches, Origins
end

function Match3PlannerConfigAdapter.LocateError(Reason, Origins)
  local BestPath, BestSource = ""
  for RuntimePath, Source in pairs(Origins) do
    if #RuntimePath > #BestPath and Reason:find(RuntimePath, 1, true) then
      BestPath, BestSource = RuntimePath, Source
    end
  end
  return BestSource and BestSource .. "\239\188\154" .. Reason or Reason
end

return Match3Failure.Expose(Match3PlannerConfigAdapter)
