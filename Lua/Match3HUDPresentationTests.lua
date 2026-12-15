local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Json = require("Util/Json/dkjson")
local Match3HUDPresentationTests = {}

local function Near(Actual, Expected)
  if not (math.abs(Actual - Expected) < 1.0E-6) then
    return Match3Failure.Reject(tostring(Actual) .. " != " .. tostring(Expected))
  end
end

function Match3HUDPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load({
    LevelOverrides = {
      HUD = {ScoreCountDurationSeconds = 1, StarFeedbackDurationSeconds = 0.4}
    }
  })
  local Board = {
    score = 300,
    moves = 3,
    status = "playing",
    level = {
      stars = {
        50,
        150,
        250
      }
    }
  }
  local Packet = {
    initialHUD = {Score = 0, Moves = 4},
    duration = 0.5,
    markers = {
      {
        time = 0,
        hud = {Score = 100, Moves = 3}
      },
      {
        time = 0.5,
        hud = {Score = 200, Moves = 3}
      },
      {
        time = 0.5,
        hud = {Score = 300, Moves = 3}
      }
    }
  }
  Match3HUDPresentation.Append(Packet, Board, Config)
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Score", "number", 0.25), 25)
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Score", "number", 0.5), 50)
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Score", "number", 1), 175)
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Score", "number", Packet.duration), 300)
  if 3 ~= Match3HUDPresentation.Sample(Packet, "HUD.Moves", "number", 0) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for Index, Channel in ipairs(Match3HUDPresentation.Sample(Packet, "HUD.Moves", "color", 0)) do
    Near(Channel, Config.HUD.LowMovesTint[Index])
  end
  if 0 ~= Match3HUDPresentation.Sample(Packet, "HUD.Stars", "number", 0.49) then
    return Match3Failure.Reject("\228\184\141\232\131\189\230\143\144\229\137\141\228\186\174\230\152\159")
  end
  if 1 ~= Match3HUDPresentation.Sample(Packet, "HUD.Stars", "number", 0.5) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Match3HUDPresentation.Sample(Packet, "HUD.Stars", "number", 0.9) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 3 ~= Match3HUDPresentation.Sample(Packet, "HUD.Stars", "number", 1.3) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (Packet.duration >= 1.699999) then
    return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\233\162\151\230\152\159\232\132\137\229\134\178\231\187\147\230\157\159\229\137\141\228\184\141\232\131\189\230\129\162\229\164\141\232\190\147\229\133\165")
  end
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Stars", "scale", Packet.duration)[1], 1)
  Near(Match3HUDPresentation.Sample(Packet, "HUD.Score", "number", 0.25), 25)
  local Ends = {}
  for _, Track in ipairs(Packet.textTracks) do
    local Key = Track.id .. ":" .. Track.channel
    if not (Track.delay >= (Ends[Key] or 0) - 1.0E-6) then
      return Match3Failure.Reject("\229\144\140\233\128\154\233\129\147\228\184\141\229\190\151\233\135\141\229\143\160")
    end
    Ends[Key] = Track.delay + Track.duration
  end
  local Terminal = {
    markers = {},
    duration = 0
  }
  Board.status = "won"
  Match3HUDPresentation.Append(Terminal, Board, Config)
  if 0 ~= Terminal.duration or 0 ~= #Terminal.textTracks then
    return Match3Failure.Reject("\232\131\156\232\180\159\229\191\171\231\133\167\228\185\159\229\191\133\233\161\187\230\152\175\233\157\153\230\128\129\229\191\171\231\133\167")
  end
  for _, Overrides in ipairs({
    {ScoreWidgetName = ""},
    {
      ScoreWidgetName = "Text_MovesValue"
    },
    {StarFeedbackScale = 5}
  }) do
    local bSuccess = Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {HUD = Overrides}
    })
    if bSuccess then
      return Match3Failure.Reject("\233\157\158\230\179\149HUD\233\133\141\231\189\174\228\184\141\232\131\189\233\157\153\233\187\152\229\191\189\231\149\165")
    end
  end
  local Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"), Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = 3,
    c = 3
  })
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Session.board)
  local Plan = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "HUDTest", 1)
  if not (#Plan.textTracks > 0) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Near(Match3HUDPresentation.Sample(Plan, "HUD.Score", "number", Plan.duration), Session.board.score)
  if Authority ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("\232\161\168\231\142\176\230\158\132\229\187\186\228\184\141\232\131\189\230\148\185\230\157\131\229\168\129")
  end
  local DemoLevel = require(Match3ModulePath .. "Session/Match3LevelRepository").Load("HUDDemo")
  local Demo = Match3Session.New(DemoLevel, Catalog)
  local DemoBefore = Demo:Snapshot()
  local DemoResult = Demo:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  })
  if not DemoResult.ok or 3 ~= Demo.board.moves or not (Demo.board.score >= 30) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local DemoConfig = Match3ConfigLoader.Load({
    LevelOverrides = DemoLevel.presentationOverrides
  })
  local DemoPlan = Match3PresentationPlan.Build(Demo.board, DemoBefore, DemoResult.trace, DemoConfig, "HUDDemo", 1)
  Near(Match3HUDPresentation.Sample(DemoPlan, "HUD.Moves", "color", DemoPlan.duration)[2], DemoConfig.HUD.LowMovesTint[2])
  if not (Match3HUDPresentation.Sample(DemoPlan, "HUD.Stars", "number", DemoPlan.duration) >= 1) then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Widget = {}
  local bSupportsText = true
  local bSupportsProjectText = true
  local Bindings = {}
  
  function Widget:GetCapabilities()
    return Json.encode({
      version = 2,
      lifecycle = true,
      pooledUMG = true,
      visualStateVersion = 1,
      inputContextVersion = 1,
      textPresentationVersion = bSupportsText and 1 or nil,
      imagePresentationVersion = 1,
      projectTextTargetsVersion = bSupportsProjectText and 1 or nil,
      screenEffects = true,
      anchorEffectsVersion = 1
    })
  end
  
  function Widget:PrepareResources()
    return true
  end
  
  function Widget:SetVisualStateContext()
    return true
  end
  
  function Widget:BindTextPresentationTarget(Id, Target)
    Bindings[Id] = Target
    return true
  end
  
  function Widget:BindImagePresentationTarget(Id, Target)
    Bindings[Id] = Target
    return true
  end
  
  function Widget:GetLastError()
    return "Rejected"
  end
  
  local Adapter = Match3NativeAdapter.New(Widget, "HUDTest", Config, function()
  end)
  if Match3Failure.Try(Adapter.BindHUD, Adapter, {}) then
    return Match3Failure.Reject("\231\188\186\229\176\145\231\156\159\229\174\158\229\143\152\233\135\143\228\184\141\232\131\189\229\189\147\230\136\144\231\187\145\229\174\154\230\136\144\229\138\159")
  end
  local WidgetBlueprint = {
    Text_ScoreValue = {},
    Text_MovesValue = {},
    Text_StarsValue = {},
    Text_Goal1Value = {},
    Text_Goal2Value = {},
    Text_Goal3Value = {}
  }
  for _, Binding in ipairs(Config.Inventory.ItemBindings) do
    WidgetBlueprint[Binding.WidgetName] = {}
  end
  for _, Field in ipairs({
    "GoalWidgetNames",
    "StarUnlitWidgetNames",
    "StarLitWidgetNames"
  }) do
    for _, Name in ipairs(Config.HUDGraphics[Field]) do
      WidgetBlueprint[Name] = {}
    end
  end
  Adapter:BindHUD(WidgetBlueprint)
  if Bindings["HUD.Score"] ~= WidgetBlueprint.Text_ScoreValue then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Bindings["HUD.Goal.3"] ~= WidgetBlueprint.Text_Goal3Value then
    return Match3Failure.Reject("Tests/Match3HUDPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  bSupportsProjectText = false
  local EngineTextOnlyAdapter = Match3NativeAdapter.New(Widget, "EngineTextOnlyHUD", Config, function()
  end)
  if Match3Failure.Try(EngineTextOnlyAdapter.BindHUD, EngineTextOnlyAdapter, WidgetBlueprint) then
    return Match3Failure.Reject("\228\187\133\230\148\175\230\140\129\229\142\159\231\148\159TextBlock\228\184\141\232\131\189\229\134\146\229\133\133\233\161\185\231\155\174\228\184\187UMG\230\148\175\230\140\129")
  end
  bSupportsText = false
  local OldAdapter = Match3NativeAdapter.New(Widget, "OldHUD", Config, function()
  end)
  if Match3Failure.Try(OldAdapter.BindHUD, OldAdapter, WidgetBlueprint) then
    return Match3Failure.Reject("\230\151\167\229\142\159\231\148\159\229\191\133\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157\231\187\145\229\174\154")
  end
end

return Match3Failure.Expose(Match3HUDPresentationTests)
