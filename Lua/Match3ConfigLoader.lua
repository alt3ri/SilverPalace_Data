local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ConfigSchema = require(Match3ModulePath .. "Contracts/Match3ConfigSchema")
local Match3ConfigManifest = require(Match3ModulePath .. "Config/Match3ConfigManifest")
local Match3PlannerConfigAdapter = require(Match3ModulePath .. "Presentation/Match3PlannerConfigAdapter")
local Match3ConfigLoader = {}

local function EncodeConfiguration(Value)
  if type(Value) == "number" then
    return string.format("%.17g", Value)
  elseif type(Value) ~= "table" then
    return string.format("%q", tostring(Value))
  end
  local Keys, Parts = {}, {}
  for Key in pairs(Value) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys, function(Left, Right)
    return tostring(Left) < tostring(Right)
  end)
  for _, Key in ipairs(Keys) do
    Parts[#Parts + 1] = EncodeConfiguration(Key) .. ":" .. EncodeConfiguration(Value[Key])
  end
  return "{" .. table.concat(Parts, ",") .. "}"
end

local function ValidateTechnical(Value, Definition, Path)
  if Definition.Type == "record" or Definition.Type == "dictionary" or Definition.Type == "array" then
    if type(Value) ~= "table" then
      return Match3Failure.Reject(Path .. "\239\188\154\229\191\133\233\161\187\228\184\186\230\138\128\230\156\175\230\149\176\230\141\174\232\161\168")
    end
    for Key, Child in pairs(Value) do
      local Field = Definition.Type == "record" and Definition.Fields[Key] or Definition.Element
      if not Field then
        return Match3Failure.Reject(Path .. "." .. tostring(Key) .. "\239\188\154\230\156\170\231\159\165\229\173\151\230\174\181")
      end
      ValidateTechnical(Child, Field, Path .. "." .. tostring(Key))
    end
  else
    Match3ConfigSchema.Validate(Value, Definition, Path)
  end
end

local function Freeze(Value)
  if type(Value) ~= "table" then
    return Value
  end
  local Storage = {}
  for Key, Child in pairs(Value) do
    Storage[Key] = Freeze(Child)
  end
  local ConfigurationSnapshot = {}
  local ReadOnlyMetatable = {
    __index = Storage,
    __metatable = "Match3ConfigSnapshot"
  }
  
  function ReadOnlyMetatable.__len()
    return #Storage
  end
  
  function ReadOnlyMetatable.__pairs()
    return next, Storage, nil
  end
  
  function ReadOnlyMetatable.__newindex()
    return Match3Failure.Reject("Match3\228\188\154\232\175\157\233\133\141\231\189\174\229\143\170\232\175\187\239\188\155\228\191\174\230\148\185\233\133\141\231\189\174\229\144\142\233\135\141\230\150\176\230\137\147\229\188\128\230\181\139\232\175\149")
  end
  
  setmetatable(ConfigurationSnapshot, ReadOnlyMetatable)
  return ConfigurationSnapshot
end

function Match3ConfigLoader.Merge(Base, Override, Definition)
  local Result = Match3Util.Copy(Base)
  for Key, Value in pairs(Override) do
    local Field = Definition.Type == "dictionary" and Definition.Element or Definition.Fields[Key]
    if (Field.Type == "record" or Field.Type == "dictionary") and Result[Key] then
      Result[Key] = Match3ConfigLoader.Merge(Result[Key], Value, Field)
    else
      Result[Key] = Match3Util.Copy(Value)
    end
  end
  return Result
end

local function ValidateReferences(Config)
  local GuideCatalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
  for Key, Value in pairs(Config.Result) do
    if type(Value) == "string" and (not Value:match("%S") or not (#Value <= 512)) then
      return Match3Failure.Reject("Result." .. Key .. "\239\188\154\233\156\128\232\166\1291\226\128\148512\229\173\151\232\138\130\233\157\158\231\169\186\230\150\135\230\161\136")
    end
  end
  for _, Field in ipairs({"WonTitle", "LostTitle"}) do
    if not (#Config.Result[Field] <= 128) then
      return Match3Failure.Reject("Result." .. Field .. "\239\188\154\229\155\186\229\174\154\230\160\135\233\162\152\230\156\128\229\164\154128\229\173\151\232\138\130\239\188\140\233\149\191\232\175\180\230\152\142\232\175\183\230\148\190Description")
    end
  end
  for _, Field in ipairs({
    "RetryLabel",
    "ReviewLabel",
    "ExitLabel",
    "SummaryLabel"
  }) do
    if not (#Config.Result[Field] <= 32) then
      return Match3Failure.Reject("Result." .. Field .. "\239\188\154\230\140\137\233\146\174\230\150\135\230\161\136\230\156\128\229\164\15432\229\173\151\232\138\130")
    end
  end
  for Index, ColorName in ipairs(Config.Result.ColorNames) do
    if not ColorName:match("%S") or not (#ColorName <= 32) then
      return Match3Failure.Reject("Result.ColorNames[" .. Index .. "]\239\188\154\233\156\1281\226\128\14832\229\173\151\232\138\130\233\157\158\231\169\186\229\144\141\231\167\176")
    end
  end
  for GoalId, GoalName in pairs(Config.Result.GoalKindNames) do
    if not GuideCatalog.loaded["Goals/" .. GoalId] then
      return Match3Failure.Reject("Result.GoalKindNames\239\188\154\230\156\170\231\159\165\231\155\174\230\160\135 " .. GoalId)
    end
    if not GoalName:match("%S") or not (#GoalName <= 64) then
      return Match3Failure.Reject("Result.GoalKindNames." .. GoalId .. "\239\188\154\233\156\1281\226\128\14864\229\173\151\232\138\130\233\157\158\231\169\186\229\144\141\231\167\176")
    end
  end
  for _, Feature in ipairs(GuideCatalog.entries) do
    if Feature.category == "Goals" and not Config.Result.GoalKindNames[Feature.id] then
      return Match3Failure.Reject("Result.GoalKindNames\239\188\154\231\188\186\229\176\145\231\155\174\230\160\135\229\144\141\231\167\176 " .. Feature.id)
    end
  end
  for FeatureKey, Card in pairs(Config.Guide.Entries) do
    local Category, FeatureId = FeatureKey:match("^(%a+)/([%w_]+)$")
    if not Category or not GuideCatalog.loaded[FeatureKey] then
      return Match3Failure.Reject("Guide.Entries." .. FeatureKey .. "\239\188\154\230\156\170\231\159\165\229\138\159\232\131\189\229\188\149\231\148\168")
    end
    if "Entities" ~= Category and "Specials" ~= Category and "Combos" ~= Category and "Items" ~= Category and "Mechanisms" ~= Category then
      return Match3Failure.Reject("Guide.Entries." .. FeatureKey .. "\239\188\154\228\184\141\230\152\175\229\143\175\229\177\149\231\164\186\232\138\130\231\130\185\231\177\187\229\136\171")
    end
    if not Card.Title:match("%S") or not (#Card.Title <= 128) then
      return Match3Failure.Reject("Guide.Entries." .. FeatureKey .. ".Title\239\188\154\233\156\1281\226\128\148128\229\173\151\232\138\130\233\157\158\231\169\186\230\160\135\233\162\152")
    end
    if not Card.Description:match("%S") or not (#Card.Description <= 2048) then
      return Match3Failure.Reject("Guide.Entries." .. FeatureKey .. ".Description\239\188\154\233\156\1281\226\128\1482048\229\173\151\232\138\130\233\157\158\231\169\186\232\175\180\230\152\142")
    end
  end
  for _, Feature in ipairs(GuideCatalog.entries) do
    if (Feature.category == "Entities" or Feature.category == "Specials" or Feature.category == "Combos" or Feature.category == "Items" or Feature.category == "Mechanisms") and not Config.Guide.Entries[Feature.category .. "/" .. Feature.id] then
      return Match3Failure.Reject("Guide.Entries\239\188\154\229\138\159\232\131\189\231\188\186\229\176\145\232\175\180\230\152\142\229\141\161 " .. Feature.category .. "/" .. Feature.id)
    end
  end
  if not (#Config.Diagnostics.SpeedSteps > 0) then
    return Match3Failure.Reject("Diagnostics.SpeedSteps\239\188\154\229\128\141\233\128\159\230\149\176\231\187\132\228\184\141\232\131\189\228\184\186\231\169\186")
  end
  local HUDWidgets = {}
  local HUDFields = {
    "ScoreWidgetName",
    "MovesWidgetName",
    "StarsWidgetName"
  }
  for Index in ipairs(Config.HUD.GoalWidgetNames) do
    HUDFields[#HUDFields + 1] = "GoalWidgetNames[" .. Index .. "]"
  end
  for Index, Field in ipairs(HUDFields) do
    local Name = Index <= 3 and Config.HUD[Field] or Config.HUD.GoalWidgetNames[Index - 3]
    if not Name:match("^[%a_][%w_]*$") or not (#Name <= 128) then
      return Match3Failure.Reject("HUD." .. Field .. "\239\188\154\233\156\128\232\166\129\230\156\137\230\149\136TextBlock\229\143\152\233\135\143\229\144\141")
    end
    if HUDWidgets[Name] then
      return Match3Failure.Reject("HUD." .. Field .. "\239\188\154\228\184\141\232\131\189\228\184\142\229\133\182\228\187\150\230\150\135\230\156\172\232\190\147\229\135\186\231\187\145\229\174\154\229\144\140\228\184\128\230\142\167\228\187\182")
    end
    HUDWidgets[Name] = true
  end
  for _, Field in ipairs({
    "ScoreTextPrefix",
    "MovesTextPrefix",
    "StarsTextPrefix"
  }) do
    if not (#Config.HUD[Field] <= 128) then
      return Match3Failure.Reject("HUD." .. Field .. "\239\188\154\230\150\135\230\156\172\229\137\141\231\188\128\232\182\133\232\191\135128\229\173\151\232\138\130")
    end
  end
  local InventoryIds = {}
  for Index, Binding in ipairs(Config.Inventory.ItemBindings) do
    local Path = "Inventory.ItemBindings[" .. Index .. "]"
    GuideCatalog.Get("Items", Binding.ItemId)
    if InventoryIds[Binding.ItemId] then
      return Match3Failure.Reject(Path .. ".ItemId\239\188\154\233\135\141\229\164\141\233\129\147\229\133\183")
    end
    InventoryIds[Binding.ItemId] = true
    local Name = Binding.WidgetName
    if not Name:match("^[%a_][%w_]*$") or not (#Name <= 128) then
      return Match3Failure.Reject(Path .. ".WidgetName\239\188\154\230\151\160\230\149\136\230\142\167\228\187\182\229\144\141")
    end
    if HUDWidgets[Name] then
      return Match3Failure.Reject(Path .. ".WidgetName\239\188\154\228\184\142\229\133\182\228\187\150\230\150\135\230\156\172\231\187\145\229\174\154\233\135\141\229\164\141")
    end
    HUDWidgets[Name] = true
    if not (#Binding.Label <= 32) then
      return Match3Failure.Reject(Path .. ".Label\239\188\154\230\150\135\230\161\136\232\182\133\232\191\13532\229\173\151\232\138\130")
    end
  end
  if 6 ~= #Config.Inventory.ItemBindings then
    return Match3Failure.Reject("Inventory.ItemBindings\239\188\154\229\191\133\233\161\187\229\174\140\230\149\180\233\133\141\231\189\174\229\133\173\231\167\141\233\129\147\229\133\183")
  end
  
  local function Resource(ResourceId, Source, ExpectedType)
    local Definition = Config.Resources[ResourceId]
    if not Definition then
      return Match3Failure.Reject(Source .. "\239\188\154\230\156\170\230\179\168\229\134\140\232\181\132\230\186\144 " .. tostring(ResourceId))
    end
    if ExpectedType and Definition.Type ~= ExpectedType then
      return Match3Failure.Reject(Source .. "\239\188\154\232\181\132\230\186\144\231\177\187\229\158\139\228\184\141\229\140\185\233\133\141 " .. ResourceId)
    end
    if not Definition.Path:match("^/Game/") and not Definition.Path:match("^/Engine/") then
      return Match3Failure.Reject(Source .. "\239\188\154\233\157\158\230\179\149\232\181\132\230\186\144\232\183\175\229\190\132 " .. Definition.Path)
    end
  end
  
  for ResourceId, Definition in pairs(Config.Resources) do
    Resource(ResourceId, "Resources." .. ResourceId)
  end
  
  local function ImageResource(ResourceId, Path)
    Resource(ResourceId, Path)
    local ResourceType = Config.Resources[ResourceId].Type
    if "Texture" ~= ResourceType and "Material" ~= ResourceType then
      return Match3Failure.Reject(Path .. "\239\188\154\233\156\128\232\166\129Texture\230\136\150UI Material")
    end
  end
  
  for _, Field in ipairs({
    "GoalWidgetNames",
    "StarUnlitWidgetNames",
    "StarLitWidgetNames"
  }) do
    for Index, Name in ipairs(Config.HUDGraphics[Field]) do
      local Path = "HUDGraphics." .. Field .. "[" .. Index .. "]"
      if not Name:match("^[%a_][%w_]*$") or not (#Name <= 128) then
        return Match3Failure.Reject(Path .. "\239\188\154\233\156\128\232\166\129\230\156\137\230\149\136Image\229\143\152\233\135\143\229\144\141")
      end
      if HUDWidgets[Name] then
        return Match3Failure.Reject(Path .. "\239\188\154\228\184\142\229\133\182\228\187\150HUD\232\190\147\229\135\186\231\187\145\229\174\154\233\135\141\229\164\141")
      end
      HUDWidgets[Name] = true
    end
  end
  ImageResource(Config.HUDGraphics.StarUnlitResourceId, "HUDGraphics.StarUnlitResourceId")
  ImageResource(Config.HUDGraphics.StarLitResourceId, "HUDGraphics.StarLitResourceId")
  for _, Field in ipairs({
    "KindIcons",
    "ColorIcons",
    "EntityIcons"
  }) do
    for Key, Icon in pairs(Config.HUDGraphics[Field]) do
      local Path = "HUDGraphics." .. Field .. "." .. Key
      if "KindIcons" == Field then
        GuideCatalog.Get("Goals", Key)
      elseif "EntityIcons" == Field then
        GuideCatalog.Get("Entities", Key)
      elseif not Key:match("^[1-6]$") then
        return Match3Failure.Reject(Path .. "\239\188\154\233\162\156\232\137\178\233\148\174\229\143\170\232\131\189\228\184\186\229\173\151\231\172\166\228\184\1781\226\128\1486")
      end
      ImageResource(Icon.ResourceId, Path .. ".ResourceId")
    end
  end
  for _, Feature in ipairs(GuideCatalog.entries) do
    if Feature.category == "Goals" and not Config.HUDGraphics.KindIcons[Feature.id] then
      return Match3Failure.Reject("HUDGraphics.KindIcons\239\188\154\231\188\186\229\176\145\231\155\174\230\160\135\231\167\141\231\177\187 " .. Feature.id)
    end
  end
  for ColorIndex = 1, 6 do
    if not Config.HUDGraphics.ColorIcons[tostring(ColorIndex)] then
      return Match3Failure.Reject("HUDGraphics.ColorIcons\239\188\154\231\188\186\229\176\145\233\162\156\232\137\178 " .. ColorIndex)
    end
  end
  local StateNames = {
    Normal = true,
    Hovered = true,
    Pressed = true,
    Selected = true,
    Hinted = true,
    Locked = true
  }
  
  local function StateReferences(Bindings, Source)
    for StateName, StateId in pairs(Bindings or {}) do
      if not StateNames[StateName] then
        return Match3Failure.Reject(Source .. "\239\188\154\230\156\170\231\159\165\231\138\182\230\128\129 " .. StateName)
      end
      if not Config.VisualStates[StateId] then
        return Match3Failure.Reject(Source .. "." .. StateName .. "\239\188\154\230\156\170\230\179\168\229\134\140\231\138\182\230\128\129 " .. StateId)
      end
    end
  end
  
  local function AnimationReferences(Animations, Source, bAllowsUMG)
    for StateName, AnimationName in pairs(Animations or {}) do
      if not StateNames[StateName] then
        return Match3Failure.Reject(Source .. "\239\188\154\229\138\168\231\148\187\231\187\145\229\174\154\230\156\170\231\159\165\231\138\182\230\128\129 " .. StateName)
      end
      if "" == AnimationName then
        return Match3Failure.Reject(Source .. "." .. StateName .. "\239\188\154\232\135\170\232\186\171\229\138\168\231\148\187\229\144\141\228\184\141\232\131\189\228\184\186\231\169\186")
      end
      if not bAllowsUMG then
        return Match3Failure.Reject(Source .. "\239\188\154\232\135\170\232\186\171\229\138\168\231\148\187\228\187\133\233\128\130\231\148\168\228\186\142UMG")
      end
    end
  end
  
  for _, Target in ipairs({"Cell", "Entity"}) do
    StateReferences(Config.VisualStateBindings[Target], "VisualStateBindings." .. Target)
    for StateName in pairs(StateNames) do
      if not Config.VisualStateBindings[Target][StateName] then
        return Match3Failure.Reject("VisualStateBindings." .. Target .. "\239\188\154\231\188\186\229\176\145" .. StateName)
      end
    end
  end
  for StateId, State in pairs(Config.VisualStates) do
    local Source = "VisualStates." .. StateId
    if State.StateId ~= StateId then
      return Match3Failure.Reject(Source .. "\239\188\154\232\166\134\231\155\150\228\184\141\229\190\151\230\148\185\229\143\152ID")
    end
    if not (State.Scale[1] > 0) or not (State.Scale[2] > 0) then
      return Match3Failure.Reject(Source .. "\239\188\154\231\188\169\230\148\190\229\191\133\233\161\187\228\184\186\230\173\163")
    end
    for Field, ResourceType in pairs({
      ScaleCurveId = "CurveVector",
      OffsetCurveId = "CurveVector",
      RotationCurveId = "CurveFloat",
      TintCurveId = "CurveLinearColor",
      OpacityCurveId = "CurveFloat"
    }) do
      if "" ~= State[Field] then
        Resource(State[Field], Source .. "." .. Field, ResourceType)
      end
    end
    for _, ParameterKind in ipairs({
      "MaterialScalars",
      "MaterialVectors"
    }) do
      for Parameter, Definition in pairs(State[ParameterKind]) do
        if "" == Parameter then
          return Match3Failure.Reject(Source .. "." .. ParameterKind .. "\239\188\154\229\143\130\230\149\176\229\144\141\228\184\141\232\131\189\228\184\186\231\169\186")
        end
        if "" ~= Definition.CurveId then
          Resource(Definition.CurveId, Source .. "." .. Parameter, "MaterialScalars" == ParameterKind and "CurveFloat" or "CurveLinearColor")
        end
      end
    end
    if State.Decoration then
      local Decoration = State.Decoration
      if not Decoration.WidgetResourceId then
        return Match3Failure.Reject(Source .. ".Decoration\231\188\186\229\176\145\232\181\132\230\186\144")
      end
      Resource(Decoration.WidgetResourceId, Source .. ".Decoration", "Widget")
      if not (Decoration.AnimationName and "" ~= Decoration.AnimationName and Decoration.ReferenceSize) or not Decoration.SizeCells then
        return Match3Failure.Reject(Source .. ".Decoration\229\173\151\230\174\181\228\184\141\229\174\140\230\149\180")
      end
      if not (Decoration.MaxConcurrent and Decoration.PoolPrewarm) or 0 ~= Decoration.PoolPrewarm % 1 or 0 ~= Decoration.MaxConcurrent % 1 or not (Decoration.PoolPrewarm <= Decoration.MaxConcurrent) then
        return Match3Failure.Reject(Source .. ".Decoration\230\177\160\229\143\130\230\149\176\230\151\160\230\149\136")
      end
    end
  end
  for _, Kind in ipairs({
    "GemStyles",
    "ObstacleStyles",
    "SpecialStyles"
  }) do
    for StyleId, Style in pairs(Config[Kind]) do
      StateReferences(Style.VisualStates, Kind .. "." .. StyleId)
      AnimationReferences(Style.StateAnimations, Kind .. "." .. StyleId .. ".StateAnimations", "SpecialStyles" == Kind or Style.Renderer == "UMG")
      for LayerIndex, Layer in ipairs(Style.Layers or {}) do
        StateReferences(Layer.VisualStates, Kind .. "." .. StyleId .. ".Layers[" .. LayerIndex .. "]")
        AnimationReferences(Layer.StateAnimations, Kind .. "." .. StyleId .. ".Layers[" .. LayerIndex .. "].StateAnimations", Style.Renderer == "UMG")
      end
      for ColorId, Override in pairs(Style.ColorOverrides or {}) do
        StateReferences(Override.VisualStates, Kind .. "." .. StyleId .. ".ColorOverrides." .. ColorId)
        AnimationReferences(Override.StateAnimations, Kind .. "." .. StyleId .. ".ColorOverrides." .. ColorId .. ".StateAnimations", true)
      end
      if "SpecialStyles" == Kind then
        for _, GemStyle in pairs(Config.GemStyles) do
          local Source = Kind .. "." .. StyleId .. "/" .. GemStyle.StyleId
          AnimationReferences(Style.StateAnimations, Source, GemStyle.Renderer == "UMG")
          local ColorOverride = Style.ColorOverrides[tostring(GemStyle.ColorId)]
          if ColorOverride then
            AnimationReferences(ColorOverride.StateAnimations, Source .. ".ColorOverrides", GemStyle.Renderer == "UMG")
          end
        end
      end
    end
  end
  for _, Kind in ipairs({
    "GemStyles",
    "ObstacleStyles"
  }) do
    for StyleId, Style in pairs(Config[Kind]) do
      Resource(Style.ResourceId, Kind .. "." .. StyleId .. ".ResourceId", ({
        Sprite = "Texture",
        Material = "Material",
        UMG = "Widget"
      })[Style.Renderer])
      if not (Style.SizeCells[1] > 0) or not (Style.SizeCells[2] > 0) then
        return Match3Failure.Reject(Kind .. "." .. StyleId .. "\239\188\154\229\176\186\229\175\184\229\191\133\233\161\187\228\184\186\230\173\163")
      end
      local Source = Kind .. "." .. StyleId
      for LayerIndex, Layer in ipairs(Style.Layers or {}) do
        local LayerSource = Source .. ".Layers[" .. LayerIndex .. "]"
        if Layer.ResourceId then
          Resource(Layer.ResourceId, LayerSource .. ".ResourceId", ({
            Sprite = "Texture",
            Material = "Material",
            UMG = "Widget"
          })[Style.Renderer])
        end
        if Layer.SizeCells and (not (Layer.SizeCells[1] > 0) or not (Layer.SizeCells[2] > 0)) then
          return Match3Failure.Reject(LayerSource .. "\239\188\154\229\176\186\229\175\184\229\191\133\233\161\187\228\184\186\230\173\163")
        end
      end
      if Style.Material and Style.Renderer ~= "Material" then
        return Match3Failure.Reject(Source .. ".Material\239\188\154\229\143\170\233\128\130\231\148\168\228\186\142Material\230\184\178\230\159\147\229\153\168")
      end
      if Style.Widget and Style.Renderer ~= "UMG" then
        return Match3Failure.Reject(Source .. ".Widget\239\188\154\229\143\170\233\128\130\231\148\168\228\186\142UMG\230\184\178\230\159\147\229\153\168")
      end
      if Style.Widget then
        do
          local LabelWidgetName = Style.Widget.LabelWidgetName or ""
          if not (#LabelWidgetName <= 128) or LabelWidgetName:lower() == "none" or "" ~= LabelWidgetName and not LabelWidgetName:match("^[%a_][%w_]*$") then
            return Match3Failure.Reject(Source .. ".Widget.LabelWidgetName\239\188\154\233\156\128\228\184\186\231\169\186\230\136\150\230\156\128\233\149\191128\229\173\151\232\138\130\231\154\132\230\142\167\228\187\182\230\160\135\232\175\134\229\144\141")
          end
          local Maximum = Style.Widget.MaxConcurrent or 128
          local Prewarm = Style.Widget.PoolPrewarm or 0
          if 0 ~= Maximum % 1 or 0 ~= Prewarm % 1 or not (Maximum >= Prewarm) then
            return Match3Failure.Reject(Source .. ".Widget\239\188\154\230\177\160\229\143\130\230\149\176\230\151\160\230\149\136")
          end
        end
      end
      for _, TrackKind in ipairs({
        "ScalarTracks",
        "VectorTracks"
      }) do
        local Seen = {}
        for _, Track in ipairs(Style.Material and Style.Material[TrackKind] or {}) do
          if "" == Track.Parameter then
            return Match3Failure.Reject(Source .. ".Material\239\188\154\229\143\130\230\149\176\229\144\141\228\184\141\232\131\189\228\184\186\231\169\186")
          end
          local Key = Track.Parameter .. ":" .. Track.Trigger
          if Seen[Key] then
            return Match3Failure.Reject(Source .. ".Material\239\188\154\229\144\140\228\184\128\232\167\166\229\143\145\231\130\185\233\135\141\229\164\141\229\143\130\230\149\176\232\189\168\233\129\147 " .. Key)
          end
          Seen[Key] = true
        end
      end
    end
  end
  for ColorIndex = 1, 6 do
    if not Config.GemsByColor[ColorIndex] then
      return Match3Failure.Reject("GemStyles\239\188\154\231\188\186\229\164\177\233\162\156\232\137\178 " .. ColorIndex)
    end
  end
  for _, EntityType in ipairs({
    "Snow",
    "Ice",
    "Cage",
    "Coin",
    "Venom",
    "Roost",
    "Pod"
  }) do
    if not Config.ObstacleStyles["Obstacle." .. EntityType] then
      return Match3Failure.Reject("ObstacleStyles\239\188\154\231\188\186\229\176\145 " .. EntityType)
    end
  end
  local Registry = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry")
  for EntityType, Presenter in pairs(Registry.Entities) do
    for _, StyleId in ipairs(Presenter.RequiredStyleIds or {}) do
      local Style = Config.ObstacleStyles[StyleId]
      if not Style then
        return Match3Failure.Reject("ObstacleStyles\239\188\154\231\188\186\229\176\145 " .. StyleId)
      end
      if Style.EntityType ~= EntityType then
        return Match3Failure.Reject("ObstacleStyles." .. StyleId .. ".EntityType\228\184\141\229\140\185\233\133\141 " .. EntityType)
      end
    end
  end
  for _, SpecialId in ipairs({
    "LineH",
    "LineV",
    "Bomb",
    "Bird"
  }) do
    if not Config.SpecialStyles["Special." .. SpecialId] then
      return Match3Failure.Reject("SpecialStyles\239\188\154\231\188\186\229\176\145 " .. SpecialId)
    end
  end
  for MechanismId, Presenter in pairs(Registry.Mechanisms) do
    for _, StyleId in ipairs(Presenter.RequiredStyleIds) do
      local Style = Config.ObstacleStyles[StyleId]
      if not Style then
        return Match3Failure.Reject("\231\188\186\229\176\145\230\156\186\229\136\182\230\160\183\229\188\143\239\188\154" .. StyleId)
      end
      if Style.EntityType ~= MechanismId then
        return Match3Failure.Reject("\230\156\186\229\136\182\230\160\183\229\188\143EntityType\228\184\141\229\140\185\233\133\141\239\188\154" .. StyleId)
      end
      if Presenter.RequiredLayerCount and (not Style.Layers or #Style.Layers ~= Presenter.RequiredLayerCount) then
        return Match3Failure.Reject("\230\156\186\229\136\182\230\160\183\229\188\143\229\167\191\230\128\129\229\177\130\230\149\176\233\135\143\233\148\153\232\175\175\239\188\154" .. StyleId .. "\239\188\140\233\156\128\232\166\129" .. Presenter.RequiredLayerCount)
      end
    end
  end
  for StyleId, Style in pairs(Config.SpecialStyles) do
    for ColorKey, Override in pairs(Style.ColorOverrides) do
      local ColorId = tonumber(ColorKey)
      if not (ColorId and 0 == ColorId % 1 and ColorId >= 1) or not (ColorId <= 6) then
        return Match3Failure.Reject("SpecialStyles." .. StyleId .. ".ColorOverrides\239\188\154\233\157\158\230\179\149\233\162\156\232\137\178 " .. ColorKey)
      end
      if Override.ResourceId then
        local BaseStyle = Config.GemsByColor[ColorId]
        Resource(Override.ResourceId, "SpecialStyles." .. StyleId .. ".ColorOverrides." .. ColorKey, ({
          Sprite = "Texture",
          Material = "Material",
          UMG = "Widget"
        })[BaseStyle.Renderer])
      end
    end
  end
  local Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
  for _, Kind in ipairs({
    "SpecialEffectBindings",
    "ItemEffectBindings",
    "EntityEffectBindings",
    "MechanismEffectBindings",
    "MechanismFeedbackEffectBindings",
    "EntityFeedbackEffectBindings",
    "EntityFeedbackBindings",
    "MechanismFeedbackBindings"
  }) do
    local Category = ({
      SpecialEffectBindings = "Specials",
      ItemEffectBindings = "Items",
      EntityEffectBindings = "Entities",
      MechanismEffectBindings = "Mechanisms",
      MechanismFeedbackEffectBindings = "Mechanisms",
      EntityFeedbackEffectBindings = "Entities",
      EntityFeedbackBindings = "Entities",
      MechanismFeedbackBindings = "Mechanisms"
    })[Kind]
    for FeatureId in pairs(Config.Bindings[Kind]) do
      Catalog.Get(Category, FeatureId)
    end
  end
  for EffectId, Effect in pairs(Config.Effects) do
    Resource(Effect.WidgetResourceId, "Effects." .. EffectId .. ".WidgetResourceId", "Widget")
    if "" == Effect.AnimationName then
      return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\229\138\168\231\148\187\229\144\141\228\184\141\232\131\189\228\184\186\231\169\186")
    end
    if not (Effect.AnimationStartNormalized < Effect.AnimationEndNormalized) then
      return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\229\138\168\231\148\187\229\140\186\233\151\180\230\151\160\230\149\136")
    end
    if 0 ~= Effect.PoolPrewarm % 1 or 0 ~= Effect.MaxConcurrent % 1 or not (Effect.PoolPrewarm <= Effect.MaxConcurrent) then
      return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\230\177\160\229\143\130\230\149\176\230\151\160\230\149\136")
    end
    if Effect.Placement == "AttackTraceFlights" or Effect.Placement == "ActionTraceFlights" then
      if Effect.Layer ~= "BoardEffects" or 1 ~= Effect.ImpactNormalizedTime then
        return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\230\163\139\231\155\152\233\163\158\232\161\140\229\191\133\233\161\187\228\184\186BoardEffects\228\184\148ImpactNormalizedTime=1")
      end
      if not (Effect.FlightArcHeightCells ~= nil and Effect.FlightCurve) or not Effect.FlightTint then
        return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\230\163\139\231\155\152\233\163\158\232\161\140\231\188\186\229\176\145FlightArcHeightCells/FlightCurve/FlightTint")
      end
    elseif Effect.FlightArcHeightCells ~= nil or nil ~= Effect.FlightCurve or nil ~= Effect.FlightTint then
      return Match3Failure.Reject("Effects." .. EffectId .. "\239\188\154\233\163\158\232\161\140\229\173\151\230\174\181\229\143\170\232\131\189\231\148\168\228\186\142AttackTraceFlights/ActionTraceFlights")
    end
  end
  
  local function EffectReference(EffectId, Source)
    if "" ~= EffectId and not Config.Effects[EffectId] then
      return Match3Failure.Reject(Source .. "\239\188\154\230\156\170\230\179\168\229\134\140\230\149\136\230\158\156 " .. EffectId)
    end
  end
  
  local function ValidateFlightBinding(Binding, Source, Presenter, bAction)
    if Binding.FlightEffectId == nil then
      return
    end
    Source = Source .. ".FlightEffectId"
    EffectReference(Binding.FlightEffectId, Source)
    local Flight = Config.Effects[Binding.FlightEffectId]
    local Capability = bAction and "bSupportsActionFlights" or "bSupportsAttackFlights"
    local Placement = bAction and "ActionTraceFlights" or "AttackTraceFlights"
    if Flight and (not Presenter or not Presenter[Capability]) then
      return Match3Failure.Reject(Source .. "\239\188\154\232\161\168\231\142\176\230\178\161\230\156\137\230\152\142\231\161\174\230\157\165\230\186\144\231\154\132\229\175\185\229\186\148\233\163\158\232\161\140\232\131\189\229\138\155")
    end
    if Flight and Flight.Placement ~= Placement then
      return Match3Failure.Reject(Source .. "\239\188\154\229\191\133\233\161\187\229\188\149\231\148\168" .. Placement)
    end
  end
  
  local function ValidateGemFeedback(Binding, Source)
    for Field, EffectId in pairs(Binding) do
      EffectReference(EffectId, Source .. "." .. Field)
      local Effect = Config.Effects[EffectId]
      if Effect and Effect.Placement ~= "AttackTraceCells" then
        return Match3Failure.Reject(Source .. "." .. Field .. "\239\188\154\229\174\157\231\159\179\229\143\141\233\166\136\233\156\128\232\166\129\229\141\149\230\160\188AttackTraceCells\229\174\154\228\189\141")
      end
    end
  end
  
  for ColorKey, Binding in pairs(Config.GemFeedback.Colors) do
    local ColorId = tonumber(ColorKey)
    if not (ColorId and 0 == ColorId % 1 and ColorId >= 1 and ColorId <= 6) or tostring(ColorId) ~= ColorKey then
      return Match3Failure.Reject("GemFeedback.Colors\239\188\154\233\162\156\232\137\178\233\148\174\229\191\133\233\161\187\228\184\1861\226\128\1486\231\154\132\232\167\132\232\140\131\229\173\151\231\172\166\228\184\178 " .. ColorKey)
    end
    ValidateGemFeedback(Binding, "GemFeedback.Colors." .. ColorKey)
  end
  for ColorId = 1, 6 do
    if not Config.GemFeedback.Colors[tostring(ColorId)] then
      return Match3Failure.Reject("GemFeedback.Colors\239\188\154\231\188\186\229\176\145\233\162\156\232\137\178 " .. ColorId)
    end
  end
  for SpecialId, Binding in pairs(Config.GemFeedback.Specials) do
    Catalog.Get("Specials", SpecialId)
    ValidateGemFeedback(Binding, "GemFeedback.Specials." .. SpecialId)
  end
  for _, Feature in ipairs(Catalog.entries) do
    if Feature.category == "Specials" and not Config.GemFeedback.Specials[Feature.id] then
      return Match3Failure.Reject("GemFeedback.Specials\239\188\154\231\188\186\229\176\145\231\137\185\230\174\138\229\143\141\233\166\136 " .. Feature.id)
    end
  end
  EffectReference(Config.HUD.GoalCollectEffectId, "HUD.GoalCollectEffectId")
  local GoalEffect = Config.Effects[Config.HUD.GoalCollectEffectId]
  if GoalEffect and (GoalEffect.Renderer ~= "UMG" or GoalEffect.Layer ~= "ScreenEffects") then
    return Match3Failure.Reject("HUD.GoalCollectEffectId\239\188\154\233\156\128\232\166\129\229\133\168\229\177\143\229\177\130UMG")
  end
  local GoalLabel = Config.HUD.GoalFlyLabelWidgetName
  if not (#GoalLabel <= 128) or GoalLabel:lower() == "none" or GoalLabel ~= "" and not GoalLabel:match("^[%a_][%w_]*$") then
    return Match3Failure.Reject("HUD.GoalFlyLabelWidgetName\239\188\154\233\156\128\232\166\129\230\156\137\230\149\136\230\142\167\228\187\182\229\144\141\230\136\150\231\169\186\229\173\151\231\172\166\228\184\178")
  end
  
  local function ValidateRewardEffect(EffectId, Source)
    EffectReference(EffectId, Source)
    local RewardEffect = Config.Effects[EffectId]
    if RewardEffect and (RewardEffect.Renderer ~= "UMG" or RewardEffect.Layer ~= "ScreenEffects" or RewardEffect.Placement ~= "EntityFootprint" or 1 ~= RewardEffect.ImpactNormalizedTime) then
      return Match3Failure.Reject(Source .. "\239\188\154\233\156\128\232\166\129\229\133\168\229\177\143\229\177\130EntityFootprint UMG\228\184\148\229\145\189\228\184\173\228\184\186\229\136\176\232\190\1901")
    end
  end
  
  ValidateRewardEffect(Config.Inventory.RewardEffectId, "Inventory.RewardEffectId")
  for Index, Binding in ipairs(Config.Inventory.ItemBindings) do
    if Binding.RewardEffectId ~= nil then
      ValidateRewardEffect(Binding.RewardEffectId, "Inventory.ItemBindings[" .. Index .. "].RewardEffectId")
    end
  end
  local RewardLabel = Config.Inventory.LabelWidgetName
  if not (#RewardLabel <= 128) or RewardLabel:lower() == "none" or RewardLabel ~= "" and not RewardLabel:match("^[%a_][%w_]*$") then
    return Match3Failure.Reject("Inventory.LabelWidgetName\239\188\154\233\156\128\232\166\129\230\156\137\230\149\136\230\142\167\228\187\182\229\144\141\230\136\150\231\169\186\229\173\151\231\172\166\228\184\178")
  end
  for _, Kind in ipairs({
    "SpecialEffectBindings",
    "ItemEffectBindings",
    "EntityEffectBindings"
  }) do
    for FeatureId, Binding in pairs(Config.Bindings[Kind]) do
      EffectReference(Binding.ActivateEffectId, "Bindings." .. Kind .. "." .. FeatureId)
      local Effect = Config.Effects[Binding.ActivateEffectId]
      local ActionBindings = require(Match3ModulePath .. "Presentation/Match3ActionEffectPresentation").SupportedBindings
      local bAction = "ItemEffectBindings" == Kind and true == ActionBindings.item[FeatureId] or "EntityEffectBindings" == Kind and true == ActionBindings.entity[FeatureId]
      if Effect and Effect.Placement == "ActionTraceCells" ~= bAction then
        return Match3Failure.Reject("Bindings." .. Kind .. "." .. FeatureId .. "\239\188\154\233\157\158\230\148\187\229\135\187\229\138\168\228\189\156\229\191\133\233\161\187\228\189\191\231\148\168ActionTraceCells\239\188\155\230\148\187\229\135\187\228\184\141\232\131\189\228\189\191\231\148\168\232\175\165\229\174\154\228\189\141")
      end
      if Effect and (Effect.Placement == "EntityFootprint" or Effect.Placement == "RouteTraceCells" or Effect.Placement == "AttackTraceFlights" or Effect.Placement == "ActionTraceFlights") then
        return Match3Failure.Reject("Bindings." .. Kind .. "." .. FeatureId .. "\239\188\154\230\148\187\229\135\187\231\187\145\229\174\154\228\184\141\232\131\189\228\189\191\231\148\168\229\174\158\228\189\147/\232\183\175\231\186\191\228\184\147\231\148\168\229\174\154\228\189\141")
      end
      local Registry = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry")
      local Presenters = "SpecialEffectBindings" == Kind and Registry.Specials or Registry.Entities
      ValidateFlightBinding(Binding, "Bindings." .. Kind .. "." .. FeatureId, Presenters[FeatureId], bAction)
    end
  end
  for MechanismId, Binding in pairs(Config.Bindings.MechanismEffectBindings) do
    local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Mechanisms[MechanismId]
    if not Presenter or type(Presenter.AppendMotion) ~= "function" then
      return Match3Failure.Reject("Bindings.MechanismEffectBindings\239\188\154\230\156\186\229\136\182\230\178\161\230\156\137\231\186\191\232\183\175\232\161\168\231\142\176\232\131\189\229\138\155 " .. MechanismId)
    end
    EffectReference(Binding.ActivateEffectId, "Bindings.MechanismEffectBindings." .. MechanismId)
    local Effect = Config.Effects[Binding.ActivateEffectId]
    if Effect and Effect.Placement ~= "RouteTraceCells" then
      return Match3Failure.Reject("\231\186\191\232\183\175\230\156\186\229\136\182\230\149\136\230\158\156\229\191\133\233\161\187\228\189\191\231\148\168RouteTraceCells\239\188\154" .. MechanismId)
    end
  end
  for MechanismId, Binding in pairs(Config.Bindings.MechanismFeedbackEffectBindings) do
    local Source = "Bindings.MechanismFeedbackEffectBindings." .. MechanismId
    local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Mechanisms[MechanismId]
    if not Presenter or type(Presenter.AppendFeedback) ~= "function" then
      return Match3Failure.Reject(Source .. "\239\188\154\230\156\186\229\136\182\230\178\161\230\156\137\229\141\149\230\160\188\229\143\141\233\166\136\232\131\189\229\138\155")
    end
    EffectReference(Binding.ActivateEffectId, Source .. ".ActivateEffectId")
    local Effect = Config.Effects[Binding.ActivateEffectId]
    if Effect and Effect.Placement ~= "AttackTraceCells" then
      return Match3Failure.Reject(Source .. "\239\188\154\230\156\186\229\136\182\229\143\141\233\166\136\229\191\133\233\161\187\228\189\191\231\148\168\229\141\149\230\160\188AttackTraceCells")
    end
  end
  for MechanismId, Presenter in pairs(require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Mechanisms) do
    if Presenter.AppendFeedback and not Config.Bindings.MechanismFeedbackEffectBindings[MechanismId] then
      return Match3Failure.Reject("\231\188\186\229\176\145\230\156\186\229\136\182\229\143\141\233\166\136\231\187\145\229\174\154\239\188\154" .. MechanismId)
    end
  end
  for SequenceId, Sequence in pairs(Config.Sequences) do
    local ComboId = SequenceId:match("^Combo%.(%w+)$")
    if not ComboId then
      return Match3Failure.Reject("Sequences." .. SequenceId .. "\239\188\154\229\191\133\233\161\187\228\184\186Combo.\229\138\159\232\131\189ID")
    end
    if ComboId ~= "BirdAnimal" then
      Catalog.Get("Combos", ComboId)
    end
    EffectReference(Sequence.ActivateEffectId, "Sequences." .. SequenceId)
    local Effect = Config.Effects[Sequence.ActivateEffectId]
    local ActionBindings = require(Match3ModulePath .. "Presentation/Match3ActionEffectPresentation").SupportedBindings
    local bAction = true == ActionBindings.combo[ComboId]
    if Effect and Effect.Placement == "ActionTraceCells" ~= bAction then
      return Match3Failure.Reject("Sequences." .. SequenceId .. "\239\188\154\232\189\172\230\141\162\231\187\132\229\144\136\229\191\133\233\161\187\228\189\191\231\148\168ActionTraceCells\239\188\155\230\148\187\229\135\187\231\187\132\229\144\136\228\184\141\232\131\189\228\189\191\231\148\168\232\175\165\229\174\154\228\189\141")
    end
    if Effect and (Effect.Placement == "EntityFootprint" or Effect.Placement == "RouteTraceCells" or Effect.Placement == "AttackTraceFlights" or Effect.Placement == "ActionTraceFlights") then
      return Match3Failure.Reject("Sequences." .. SequenceId .. "\239\188\154\231\187\132\229\144\136\228\184\141\232\131\189\228\189\191\231\148\168\229\174\158\228\189\147/\232\183\175\231\186\191\228\184\147\231\148\168\229\174\154\228\189\141")
    end
    local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Combos[ComboId]
    ValidateFlightBinding(Sequence, "Sequences." .. SequenceId, Presenter, bAction)
    if Config.Effects[Sequence.FlightEffectId] and type(Presenter.GetFlightOrigin) ~= "function" then
      return Match3Failure.Reject("Sequences." .. SequenceId .. "\239\188\154\231\187\132\229\144\136\233\163\158\232\161\140\231\188\186\229\176\145\230\157\165\230\186\144\230\159\165\232\175\162\230\142\165\229\143\163")
    end
  end
  for EntityType, Binding in pairs(Config.Bindings.EntityFeedbackEffectBindings) do
    local Source = "Bindings.EntityFeedbackEffectBindings." .. EntityType
    local Definition = Catalog.Get("Entities", EntityType)
    
    local function ValidateFeedback(Feedback, Path)
      for _, Field in ipairs({
        "HitEffectId",
        "ClearEffectId",
        "ImmuneEffectId",
        "CollectEffectId",
        "StateChangeEffectId",
        "ExpireEffectId",
        "SpawnEffectId",
        "MoveEffectId"
      }) do
        if nil ~= Feedback[Field] then
          EffectReference(Feedback[Field], Path .. "." .. Field)
          local Effect = Config.Effects[Feedback[Field]]
          if Effect and Effect.Placement ~= "AttackTraceCells" and (Effect.Placement ~= "EntityFootprint" or nil == Definition.footprints) then
            return Match3Failure.Reject(Path .. "." .. Field .. "\239\188\154\229\174\158\228\189\147\229\143\141\233\166\136\228\187\133\230\148\175\230\140\129AttackTraceCells\230\136\150\229\183\178\229\163\176\230\152\142\229\135\160\228\189\149\231\154\132EntityFootprint")
          end
        end
      end
    end
    
    ValidateFeedback(Binding, Source)
    local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Entities[EntityType]
    for AppearanceKey, AppearanceBinding in pairs(Binding.Appearances or {}) do
      if not (Presenter and Presenter.FeedbackAppearanceKeys) or not Presenter.FeedbackAppearanceKeys[AppearanceKey] then
        return Match3Failure.Reject(Source .. ".Appearances\239\188\154\230\156\170\229\163\176\230\152\142\229\143\141\233\166\136\229\167\191\230\128\129 " .. AppearanceKey)
      end
      ValidateFeedback(AppearanceBinding, Source .. ".Appearances." .. AppearanceKey)
    end
    for LayerKey, Layer in pairs(Binding.Layers or {}) do
      local LayerIndex = tonumber(LayerKey)
      if not (LayerIndex and tostring(LayerIndex) == LayerKey and 0 == LayerIndex % 1 and LayerIndex >= 1) or not (LayerIndex <= (Definition.maxHp or 1)) then
        return Match3Failure.Reject(Source .. ".Layers\239\188\154\233\157\158\230\179\149\229\143\151\229\135\187\229\137\141\229\177\130\230\149\176 " .. LayerKey)
      end
      ValidateFeedback(Layer, Source .. ".Layers." .. LayerKey)
    end
  end
  local AudioProcesses = {
    swap = true,
    clear = true,
    hit = true,
    entityFeedback = true,
    move = true,
    routeMove = true,
    routeQueueMove = true,
    pathLight = true,
    hopCover = true,
    splitCover = true,
    spawn = true,
    produce = true,
    credit = true,
    grantItems = true,
    collect = true,
    rescueFootprint = true,
    transform = true,
    spread = true,
    reset = true,
    shuffle = true,
    reward = true,
    won = true,
    lost = true
  }
  for Marker, Binding in pairs(Config.Audio.Bindings) do
    if not AudioProcesses[Marker] then
      local Prefix, FeatureId = Marker:match("^(%w+)%.(%w+)$")
      local Category = ({
        activate = "Specials",
        combo = "Combos",
        item = "Items",
        entity = "Entities"
      })[Prefix]
      if not Category then
        return Match3Failure.Reject("Audio.Bindings\239\188\154\230\156\170\231\159\165\230\160\135\232\174\176 " .. Marker)
      end
      if Prefix ~= "combo" or FeatureId ~= "BirdAnimal" then
        Catalog.Get(Category, FeatureId)
      end
    end
    if 0 ~= Binding.AudioID % 1 then
      return Match3Failure.Reject("Audio.Bindings." .. Marker .. ".AudioID\239\188\154\229\191\133\233\161\187\228\184\186\230\149\180\230\149\176")
    end
  end
  if not (Config.Input.DragDeadZoneCells <= Config.Input.AxisLockDistanceCells) then
    return Match3Failure.Reject("Input\239\188\154\230\173\187\229\140\186\228\184\141\232\131\189\229\164\167\228\186\142\230\150\185\229\144\145\233\148\129\232\183\157\231\166\187")
  end
  if not (Config.Input.AxisLockDistanceCells <= Config.Input.SwapTriggerDistanceCells) then
    return Match3Failure.Reject("Input\239\188\154\230\150\185\229\144\145\233\148\129\232\183\157\231\166\187\228\184\141\232\131\189\229\164\167\228\186\142\228\186\164\230\141\162\233\152\136\229\128\188")
  end
  if not (Config.Actions.FallMinDurationSeconds <= Config.Actions.FallMaxDurationSeconds) then
    return Match3Failure.Reject("Actions\239\188\154\230\142\137\232\144\189\230\156\128\231\159\173\230\151\182\233\149\191\229\164\167\228\186\142\230\156\128\233\149\191\230\151\182\233\149\191")
  end
end

function Match3ConfigLoader.Load(Options)
  Options = Options or {}
  local Config = {
    GemsByColor = {},
    Effects = {},
    GemStyles = {},
    ObstacleStyles = {},
    SpecialStyles = {},
    Sequences = {},
    Profiles = {},
    Platforms = {},
    Sources = {},
    VisualStates = {}
  }
  local ValidatedKinds = {}
  for _, Entry in ipairs(Match3ConfigManifest) do
    if not Entry.Module:match("^Config/[%w/]+$") or not not Entry.Module:find("..", 1, true) then
      return Match3Failure.Reject("\233\133\141\231\189\174\230\184\133\229\141\149\232\183\175\229\190\132\233\157\158\230\179\149")
    end
    local SourcePath = Match3ModulePath .. Entry.Module .. ".lua"
    local Definition
    if Options.ReadSource then
      local Source = Options.ReadSource(SourcePath)
      if not Source then
        return Match3Failure.Reject("\232\175\187\229\143\150\233\133\141\231\189\174\229\164\177\232\180\165\239\188\154" .. SourcePath)
      end
      if not (#Source <= 131072) then
        return Match3Failure.Reject(SourcePath .. "\239\188\154\233\133\141\231\189\174\232\191\135\229\164\167")
      end
      Source = Source:gsub("^\239\187\191", "")
      local Chunk, CompileError = load(Source, "@" .. SourcePath, "t", {})
      if not Chunk then
        return Match3Failure.Reject(SourcePath .. "\239\188\154" .. tostring(CompileError))
      end
      Definition = Chunk()
    else
      Definition = Match3Util.Copy(require(Match3ModulePath .. Entry.Module))
    end
    local bOverride = "Profiles" == Entry.Kind or "Platforms" == Entry.Kind
    ValidateTechnical(Definition, Match3ConfigSchema[Entry.Kind], SourcePath)
    local bIndexed = Config[Entry.Kind] ~= nil
    local Id = bIndexed and (Definition.StateId or Definition.EffectId or Definition.StyleId or Definition.SequenceId or Definition.ProfileId or Definition.PlatformId)
    if Id then
      if Config[Entry.Kind][Id] then
        return Match3Failure.Reject(SourcePath .. "\239\188\154\233\135\141\229\164\141ID " .. Id)
      end
      Config[Entry.Kind][Id] = Definition
    else
      if Config[Entry.Kind] ~= nil then
        return Match3Failure.Reject(SourcePath .. "\239\188\154\233\135\141\229\164\141\233\133\141\231\189\174\231\177\187\229\136\171")
      end
      Config[Entry.Kind] = Definition
    end
    if "GemStyles" == Entry.Kind then
      if Config.GemsByColor[Definition.ColorId] then
        return Match3Failure.Reject(SourcePath .. "\239\188\154\233\135\141\229\164\141\233\162\156\232\137\178\231\188\150\229\143\183")
      end
      Config.GemsByColor[Definition.ColorId] = Definition
    end
    Config.Sources[#Config.Sources + 1] = SourcePath
  end
  Config.ProfileId = Options.ProfileId or Config.Entry.ProfileId
  Config.PlatformId = Options.PlatformId or Config.Entry.PlatformId
  local PlannerRows = Match3PlannerConfigAdapter.Capture(Options.ReadPlannerTable)
  local AudioSwitches, PlannerOrigins = Match3PlannerConfigAdapter.Apply(Config, PlannerRows)
  for _, Entry in ipairs(Match3ConfigManifest) do
    local bIndexed = "Effects" == Entry.Kind or "GemStyles" == Entry.Kind or "ObstacleStyles" == Entry.Kind or "SpecialStyles" == Entry.Kind or "Sequences" == Entry.Kind or "VisualStates" == Entry.Kind or "Profiles" == Entry.Kind or "Platforms" == Entry.Kind
    if ValidatedKinds[Entry.Kind] then
    elseif not bIndexed then
      Match3ConfigSchema.Validate(Config[Entry.Kind], Match3ConfigSchema[Entry.Kind], "C_Match3GameConfig.xlsx/" .. Entry.Kind)
    else
      for Id, Definition in pairs(Config[Entry.Kind]) do
        Match3ConfigSchema.Validate(Definition, Match3ConfigSchema[Entry.Kind], "C_Match3GameConfig.xlsx/" .. Entry.Kind .. "/" .. Id, "Profiles" == Entry.Kind or "Platforms" == Entry.Kind)
      end
    end
    ValidatedKinds[Entry.Kind] = true
  end
  Config.ProfileId = Options.ProfileId or Config.Entry.ProfileId
  Config.PlatformId = Options.PlatformId or Config.Entry.PlatformId
  local Profile = Config.Profiles[Config.ProfileId]
  if not Profile then
    return Match3Failure.Reject("\230\156\170\230\179\168\229\134\140\233\133\141\231\189\174\231\187\132\239\188\154" .. Config.ProfileId)
  end
  local Platform = Config.Platforms[Config.PlatformId]
  if not Platform then
    return Match3Failure.Reject("\230\156\170\230\179\168\229\134\140\229\185\179\229\143\176\239\188\154" .. Config.PlatformId)
  end
  local LevelOverrides = Options.LevelOverrides or {}
  Match3ConfigSchema.Validate(LevelOverrides, Match3ConfigSchema.Overrides, "Level.presentationOverrides", true)
  for Kind, Definition in pairs(Match3ConfigSchema.Overrides.Fields) do
    for _, Override in ipairs({
      Profile[Kind] or {},
      Platform[Kind] or {},
      LevelOverrides[Kind] or {}
    }) do
      Config[Kind] = Match3ConfigLoader.Merge(Config[Kind], Override, Definition)
    end
    Match3ConfigSchema.Validate(Config[Kind], Definition, "Resolved." .. Kind)
  end
  local EffectiveAudioSwitches = {}
  for _, ScopeKey in ipairs({
    "Default/",
    "Profile/" .. Config.ProfileId,
    "Platform/" .. Config.PlatformId
  }) do
    for Process, bEnabled in pairs(AudioSwitches[ScopeKey] or {}) do
      EffectiveAudioSwitches[Process] = bEnabled
    end
  end
  for Process, bEnabled in pairs(EffectiveAudioSwitches) do
    if not bEnabled and (not (LevelOverrides.Audio and LevelOverrides.Audio.Bindings) or not LevelOverrides.Audio.Bindings[Process]) then
      Config.Audio.Bindings[Process] = nil
    end
  end
  Config.GemsByColor = {}
  for StyleId, Style in pairs(Config.GemStyles) do
    if Style.StyleId ~= StyleId or not not Config.GemsByColor[Style.ColorId] then
      return Match3Failure.Reject("\230\160\183\229\188\143ID/\233\162\156\232\137\178\233\135\141\229\164\141\239\188\154" .. StyleId)
    end
    Config.GemsByColor[Style.ColorId] = Style
  end
  Config.DecorationDensity, Config.MaxEffectInstances = Platform.DecorationDensity, Platform.MaxEffectInstances
  local bReferencesValid, ReferenceError = Match3Failure.Try(ValidateReferences, Config)
  if not bReferencesValid then
    return Match3Failure.Reject(Match3PlannerConfigAdapter.LocateError(tostring(ReferenceError), PlannerOrigins))
  end
  local Encoded = EncodeConfiguration(Config)
  local Hash = 0
  for Index = 1, #Encoded do
    Hash = (Hash * 31 + Encoded:byte(Index)) % 4294967296
  end
  Config.VersionDigest = string.format("V%d-%08x", Config.Entry.ConfigVersion, Hash)
  Config.LoadMode = Options.ReadSource and "EditorSourceWhitelist" or "PackagedModules"
  Config.PlannerSource = Options.PlannerSource or "DataManager/Client/C_Match3GameConfig.xlsx"
  return Freeze(Config)
end

return Match3Failure.Expose(Match3ConfigLoader)
