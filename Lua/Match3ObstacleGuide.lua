local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ObstacleGuide = {}

function Match3ObstacleGuide.FindPresent(Board)
  local Present = {}
  
  local function AddEntity(Entity)
    if Entity then
      Present["Entities/" .. Entity.type] = true
      if Entity.special then
        Present["Specials/" .. Entity.special] = true
      end
    end
  end
  
  for _, Cell in ipairs(Board.cells) do
    for _, Slot in ipairs({
      "underlay",
      "ground",
      "content",
      "cover"
    }) do
      AddEntity(Cell[Slot])
    end
  end
  for _, Edge in pairs(Board.edgeObstacles or {}) do
    AddEntity(Edge.entity)
  end
  for _, RouteState in pairs(Board.routeStates or {}) do
    AddEntity(RouteState.producer)
    for _, Node in ipairs(RouteState.nodes or {}) do
      AddEntity(Node)
    end
  end
  local MechanismFields = {
    ropes = "Rope",
    portals = "Portal",
    producers = "Producer",
    collectors = "Collector"
  }
  for Field, MechanismId in pairs(MechanismFields) do
    if next(Board.level[Field] or {}) then
      Present["Mechanisms/" .. MechanismId] = true
    end
  end
  for _, Flags in pairs(Board.level.restrictions or {}) do
    if Flags.specialConvertible == false or false == Flags.throwTarget or next(Flags.lowPriorityThrow or {}) then
      Present["Mechanisms/ThrowRestriction"] = true
    end
    if next(Flags.prohibitAttack or {}) then
      Present["Mechanisms/AttackRestriction"] = true
    end
  end
  for _, Producer in pairs(Board.level.producers or {}) do
    for _, Entry in ipairs(Producer.queue or {}) do
      if Entry.aliveMax ~= nil or nil ~= Entry.totalMax then
        Present["Mechanisms/SpawnLimit"] = true
      end
    end
  end
  local Shared = Board.level.sharedProduction
  for _, Producer in pairs(Board.level.producers or {}) do
    if Producer.sharedGroup and Shared then
      Present["Mechanisms/SharedProduction"] = true
      for _, RuleId in ipairs(Shared.groups[Producer.sharedGroup]) do
        local Rule = Shared.rules[RuleId]
        if Rule.aliveMax ~= nil or nil ~= Rule.totalMax or nil ~= Rule.perCommandMax or (Rule.minimumSwaps or 0) > 0 or (Rule.intervalSwaps or 0) > 0 then
          Present["Mechanisms/SpawnLimit"] = true
        end
      end
    end
  end
  if Board.level.digMode then
    Present["Mechanisms/DigWindow"] = true
  end
  for _, Route in ipairs(Board.level.routes or {}) do
    Present["Mechanisms/" .. Route.kind] = true
  end
  for _, Initializer in ipairs(Board.level.initializers or {}) do
    Present["Mechanisms/" .. Initializer.kind] = true
  end
  return Present
end

function Match3ObstacleGuide.New(Seen)
  local Guide = {
    Seen = Seen or {},
    Cards = {},
    Index = 0,
    bAutomatic = false
  }
  
  function Guide:Start(Board, Config)
    self:Cancel()
    if not Config.Guide.bEnabled or 0 == Config.HUD.ObstacleIntroSeconds or Board.status ~= "playing" then
      return nil
    end
    local Present = Match3ObstacleGuide.FindPresent(Board)
    for FeatureKey, Card in pairs(Config.Guide.Entries) do
      if Present[FeatureKey] and Card.bAutoIntroduce and not self.Seen[FeatureKey] then
        self.Cards[#self.Cards + 1] = {Key = FeatureKey, Definition = Card}
      end
    end
    table.sort(self.Cards, function(Left, Right)
      return Left.Key < Right.Key
    end)
    self.Index, self.bAutomatic = 1, true
    return self:Current()
  end
  
  function Guide:OpenHelp(Config)
    self:Cancel()
    for FeatureKey, Card in pairs(Config.Guide.Entries) do
      self.Cards[#self.Cards + 1] = {Key = FeatureKey, Definition = Card}
    end
    table.sort(self.Cards, function(Left, Right)
      return Left.Key < Right.Key
    end)
    self.Index = 1
    return self:Current()
  end
  
  function Guide:Current()
    return self.Cards[self.Index]
  end
  
  function Guide:Advance()
    local Card = self:Current()
    if not Card then
      return nil
    end
    self.Seen[Card.Key] = true
    self.Index = self.Index + 1
    return self:Current()
  end
  
  function Guide:Navigate(Direction)
    if self.bAutomatic or -1 ~= Direction and 1 ~= Direction then
      return Match3Failure.Reject("\229\184\174\229\138\169\231\191\187\233\161\181\230\150\185\229\144\145\229\191\133\233\161\187\228\184\186-1/1\228\184\148\228\184\141\232\131\189\230\152\175\232\135\170\229\138\168\228\187\139\231\187\141")
    end
    if 0 == #self.Cards then
      return nil
    end
    self.Seen[self:Current().Key] = true
    self.Index = (self.Index - 1 + Direction) % #self.Cards + 1
    return self:Current()
  end
  
  function Guide:Dismiss()
    if self.bAutomatic then
      for _, Card in ipairs(self.Cards) do
        self.Seen[Card.Key] = true
      end
    elseif self:Current() then
      self.Seen[self:Current().Key] = true
    end
    self:Cancel()
  end
  
  function Guide:Cancel()
    self.Cards, self.Index, self.bAutomatic = {}, 0, false
  end
  
  return Match3Failure.Expose(Guide)
end

return Match3Failure.Expose(Match3ObstacleGuide)
