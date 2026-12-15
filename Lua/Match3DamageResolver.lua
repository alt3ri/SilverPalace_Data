local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3SpawnResolver = require(Match3ModulePath .. "Core/Match3SpawnResolver")
local Match3CoverResolver = require(Match3ModulePath .. "Core/Match3CoverResolver")
local Match3FootprintResolver = require(Match3ModulePath .. "Core/Match3FootprintResolver")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3StableAbilityResolver = require(Match3ModulePath .. "Core/Match3StableAbilityResolver")
local Match3ShuffleResolver = require(Match3ModulePath .. "Core/Match3ShuffleResolver")
local Match3DamageResolver = {}

function Match3DamageResolver.NewRuntime()
  local DamageRuntime = {
    hits = {},
    blockedCells = {},
    blockedContents = {},
    activated = {},
    immune = {},
    feedbackHits = {},
    restrictedCells = {},
    multiplier = 1
  }
  return DamageRuntime
end

function Match3DamageResolver.Apply(Board, Catalog, RuleContext, Effects, DamageRuntime)
  local Queue = Match3Util.Copy(Effects)
  local Index = 1
  
  local function Emit(Entity)
    Match3GoalTracker.Emit(Board, Catalog, Entity)
  end
  
  local function Enqueue(List)
    Match3Util.Append(Queue, List)
  end
  
  local function Activate(Entity, Cell, ParentAttackId, SourceEntityId)
    if not Entity.special or DamageRuntime.activated[Entity.id] then
      return
    end
    DamageRuntime.activated[Entity.id] = true
    Match3ResolveTrace.Record(Board, "activate", {
      EntityId = Entity.id,
      SpecialId = Entity.special,
      Row = Cell.r,
      Column = Cell.c,
      SourceEntityId = SourceEntityId and Entity.id or nil
    })
    Emit({
      kind = "activated",
      id = Entity.id,
      special = Entity.special,
      r = Cell.r,
      c = Cell.c
    })
    Enqueue(RuleContext:WithAttackCause(ParentAttackId, Entity.id, {
      r = Cell.r,
      c = Cell.c
    }, function()
      return RuleContext:WithPresentationBinding("special", Entity.special, function()
        return Catalog.Get("Specials", Entity.special).Activate(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell))
      end)
    end))
  end
  
  local function HitSlot(Cell, Slot, HitRequest)
    local Entity = Cell[Slot]
    if not Entity then
      return false
    end
    local Definition = Catalog.Get("Entities", Entity.type)
    local PartOwner
    if Definition.isFootprintBody then
      local Owner = Match3Footprint.Owner(Board, Cell.r, Cell.c, Slot, Catalog)
      local OwnerDefinition = Catalog.Get("Entities", Owner.entity.type)
      if OwnerDefinition.segmentedFootprintDamage then
        PartOwner = Owner
        if type(OwnerDefinition.HitPart) ~= "function" then
          return Match3Failure.Reject("\231\139\172\231\171\139\233\131\168\228\187\182\231\188\186\229\176\145HitPart\230\142\165\229\143\163")
        end
      elseif OwnerDefinition.sharedFootprintDamage then
        Cell = Match3BoardModel.Get(Board, Owner.r, Owner.c)
        Entity = Owner.entity
        Definition = Catalog.Get("Entities", Entity.type)
      end
    end
    if Definition.sharedFootprintDamage then
      Match3Footprint.Parts(Board, Cell.r, Cell.c, Slot, Catalog)
    end
    if Entity.id == HitRequest.excludedEntityId then
      return false
    end
    if DamageRuntime.immune[Entity.id] and HitRequest.source == "match" then
      return false
    end
    if Definition.routeObstacle then
      return require(Match3ModulePath .. "Core/Match3RouteObstacleResolver").Hit(Board, Catalog, RuleContext, Cell, Slot, HitRequest, DamageRuntime)
    end
    local Key = HitRequest.attack .. ":" .. Entity.id
    if DamageRuntime.hits[Key] then
      return false
    end
    local Outcome = RuleContext:WithAttackCause(HitRequest.attack, Entity.id, {
      r = Cell.r,
      c = Cell.c
    }, function()
      return RuleContext:WithPresentationBinding("entity", Entity.type, function()
        if PartOwner then
          return Catalog.Get("Entities", PartOwner.entity.type).HitPart(RuleContext, Match3Util.Copy(PartOwner.entity), Match3Util.Copy(Entity), Match3Util.Copy(Cell), HitRequest)
        end
        return Catalog.Get("Entities", Entity.type).Hit(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell), HitRequest)
      end)
    end)
    if Outcome.reaction ~= nil and (type(Outcome.reaction) ~= "string" or Outcome.reaction == "") then
      return Match3Failure.Reject("\229\143\151\229\135\187\229\143\141\229\186\148\229\191\133\233\161\187\230\156\137\231\168\179\229\174\154\232\131\189\229\138\155ID")
    end
    local bEffective = nil ~= Outcome.loss or Outcome.remove == true or nil ~= Outcome.patch or true == Outcome.activate or Outcome.reaction ~= nil
    if bEffective then
      DamageRuntime.hits[Key] = true
    end
    local FeedbackKind = bEffective and (Outcome.remove and "Clear" or Outcome.feedback == "StateChange" and "StateChange" or "Hit") or Outcome.feedback == "Immune" and HitRequest.source ~= "adjacent" and "Immune"
    if FeedbackKind and not DamageRuntime.feedbackHits[Key] then
      Match3ResolveTrace.Record(Board, "entityFeedback", {
        AttackId = HitRequest.attack,
        Source = HitRequest.source,
        FeedbackKind = FeedbackKind,
        Loss = Outcome.loss,
        State = {
          Entity = Entity,
          Row = Cell.r,
          Column = Cell.c,
          Slot = Slot
        }
      })
      DamageRuntime.feedbackHits[Key] = true
    end
    if Outcome.loss then
      Emit({
        kind = "damaged",
        id = Entity.id,
        type = PartOwner and PartOwner.entity.type or Entity.type,
        amount = Outcome.loss,
        r = Cell.r,
        c = Cell.c,
        attack = HitRequest.attack,
        source = HitRequest.source
      })
      Match3GoalTracker.AddScore(Board, Catalog, 10 * Outcome.loss * DamageRuntime.multiplier)
    end
    if Outcome.movesDelta then
      if not (type(Outcome.movesDelta) == "number" and 0 == Outcome.movesDelta % 1 and Outcome.movesDelta >= 0) or not (Outcome.movesDelta <= 999) then
        return Match3Failure.Reject("\233\157\158\230\179\149\230\173\165\230\149\176\229\165\150\229\138\177")
      end
      if Board.status == "playing" and Outcome.movesDelta > 0 then
        Board.moves = Board.moves + Outcome.movesDelta
        Emit({
          kind = "movesGranted",
          amount = Outcome.movesDelta,
          id = Entity.id,
          type = Entity.type,
          r = Cell.r,
          c = Cell.c
        })
      end
    end
    if Outcome.activate then
      Activate(Entity, Cell, HitRequest.attack)
    end
    if Outcome.reaction then
      Emit({
        kind = "reacted",
        id = Entity.id,
        type = Entity.type,
        ability = Outcome.reaction,
        r = Cell.r,
        c = Cell.c,
        attack = HitRequest.attack,
        source = HitRequest.source
      })
    end
    if Outcome.remove then
      if Definition.sharedFootprintDamage then
        Match3FootprintResolver.Remove(Board, Catalog, Cell.r, Cell.c, Slot)
      else
        Cell[Slot] = nil
      end
      Emit({
        kind = "removed",
        id = Entity.id,
        type = Entity.type,
        color = Entity.color,
        r = Cell.r,
        c = Cell.c,
        attack = HitRequest.attack,
        source = HitRequest.source
      })
      if "content" == Slot and Catalog.Get("Entities", Entity.type).matchable then
        local Adjacent = {}
        for _, Position in ipairs(RuleContext:Neighbors(Cell.r, Cell.c)) do
          Adjacent[#Adjacent + 1] = {
            kind = "hit",
            r = Position.r,
            c = Position.c,
            source = "adjacent",
            attack = HitRequest.attack,
            attackClass = HitRequest.attackClass
          }
        end
        Enqueue(Adjacent)
      end
    elseif Outcome.patch then
      for Name, Value in pairs(Outcome.patch) do
        Entity[Name] = Value
      end
    end
    if bEffective and Outcome.effects then
      if type(Outcome.effects) ~= "table" then
        return Match3Failure.Reject("\229\143\151\229\135\187\229\144\142\231\187\173\230\149\136\230\158\156\229\191\133\233\161\187\228\184\186\230\149\176\231\187\132")
      end
      Enqueue(Outcome.effects)
    end
    return true == Outcome.blocks, bEffective
  end
  
  while Index <= #Queue do
    if not (Index <= 50000) then
      return Match3Failure.Reject("\229\141\149\230\172\161\230\149\136\230\158\156\232\175\183\230\177\130\232\182\133\233\153\144")
    end
    local Effect = Queue[Index]
    Index = Index + 1
    local Cell = Effect.r and Match3BoardModel.GetPlayable(Board, Effect.r, Effect.c) or nil
    local CaptureKind, FeedbackSequence = Effect.kind
    if Effect.kind == "hit" then
      if not Effect.attack or not Effect.source then
        return Match3Failure.Reject("\230\148\187\229\135\187\231\188\186\229\176\145\230\157\165\230\186\144/ID")
      end
      local CellKey = Effect.attack .. ":" .. Effect.r .. ":" .. Effect.c
      local bCanReceive = false
      if Cell and not Cell.hole then
        local MechanismId, Reason
        bCanReceive, MechanismId, Reason = RuleContext:CanReceiveAttack(Effect.r, Effect.c, Effect)
        local RestrictionKey = CellKey .. ":" .. tostring(Effect.attackClass)
        if not bCanReceive and MechanismId and not DamageRuntime.restrictedCells[RestrictionKey] then
          Match3ResolveTrace.Record(Board, "mechanismFeedback", {
            MechanismId = MechanismId,
            AttackId = Effect.attack,
            AttackClass = Effect.attackClass,
            Source = Effect.source,
            Row = Effect.r,
            Column = Effect.c,
            Reason = Reason
          })
          DamageRuntime.restrictedCells[RestrictionKey] = true
        end
      end
      if bCanReceive then
        require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").HitCell(Board, Catalog, RuleContext, Cell, Effect, DamageRuntime)
      end
      if bCanReceive and not DamageRuntime.blockedCells[CellKey] then
        local bCovered, bEffective = HitSlot(Cell, "cover", Effect)
        if bCovered and bEffective then
          DamageRuntime.blockedCells[CellKey] = true
        end
        if not bCovered and not DamageRuntime.blockedContents[CellKey] and not HitSlot(Cell, "content", Effect) then
          HitSlot(Cell, "ground", Effect)
        end
      end
    elseif Effect.kind == "transform" then
      if Effect.id ~= nil and (type(Effect.id) ~= "number" or 0 ~= Effect.id % 1 or not (Effect.id > 0)) then
        return Match3Failure.Reject("\232\189\172\230\141\162\232\186\171\228\187\189\233\157\158\230\179\149")
      end
      if Effect.id == nil or Cell and Cell.content and Cell.content.id == Effect.id then
        if not Cell or not Cell.content then
          return Match3Failure.Reject("\232\189\172\230\141\162\229\175\185\232\177\161\228\184\162\229\164\177")
        end
        if Effect.special then
          Cell.content.special = Effect.special
        end
        if Effect.color then
          Cell.content.color = Effect.color
        end
        if Effect.protect then
          DamageRuntime.immune[Cell.content.id] = true
        end
        Emit({
          kind = "transformed",
          id = Cell.content.id,
          r = Cell.r,
          c = Cell.c,
          special = Effect.special,
          color = Effect.color
        })
        if Effect.activate then
          Enqueue({
            {
              kind = "activate",
              r = Cell.r,
              c = Cell.c,
              id = Cell.content.id,
              sourceEntityId = Effect.sourceEntityId
            }
          })
        end
      end
    elseif Effect.kind == "activate" then
      if Cell and Cell.content and Cell.content.id == Effect.id then
        local Entity = Cell.content
        Activate(Entity, Cell, Effect.attack, Effect.sourceEntityId)
        Enqueue(RuleContext:Attack({Cell}, "special"))
      end
    elseif Effect.kind == "stableAbility" then
      local Requests
      Requests, FeedbackSequence = Match3StableAbilityResolver.Apply(Board, Catalog, RuleContext, Effect)
      for RequestIndex = #Requests, 1, -1 do
        table.insert(Queue, Index, Requests[RequestIndex])
      end
    elseif Effect.kind == "footprintAbility" or Effect.kind == "areaVolley" then
      local Resolver = Effect.kind == "footprintAbility" and "Match3FootprintAbilityResolver" or "Match3AreaVolleyResolver"
      local Requests = require(Match3ModulePath .. "Core/" .. Resolver).Apply(Board, Catalog, RuleContext, Effect)
      for RequestIndex = #Requests, 1, -1 do
        table.insert(Queue, Index, Requests[RequestIndex])
      end
    elseif Effect.kind == "release" then
      if "content" ~= Effect.slot and "cover" ~= Effect.slot and "ground" ~= Effect.slot then
        return Match3Failure.Reject("\233\135\138\230\148\190\229\177\130\230\167\189\233\157\158\230\179\149")
      end
      local Entity = Cell and Cell[Effect.slot]
      if Entity and Entity.id == Effect.id then
        local Ability = Catalog.Get("Abilities", Effect.ability)
        Cell[Effect.slot] = nil
        Emit({
          kind = "removed",
          id = Entity.id,
          type = Entity.type,
          r = Cell.r,
          c = Cell.c,
          source = "release"
        })
        Enqueue(RuleContext:WithPresentationBinding("entity", Entity.type, function()
          return Ability.Build(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell), Effect.parameters)
        end))
      end
    elseif Effect.kind == "spawnFromBuilders" then
      Match3SpawnResolver.SpawnContent(Board, Catalog, Effect)
    elseif Effect.kind == "scatterCovers" then
      Match3SpawnResolver.ScatterCovers(Board, Catalog, Effect)
    elseif Effect.kind == "hopCover" then
      Match3CoverResolver.Hop(Board, Catalog, Effect)
    elseif Effect.kind == "splitCover" then
      Match3CoverResolver.Split(Board, Catalog, Effect)
    elseif Effect.kind == "directionalCover" then
      require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver").Apply(Board, Catalog, Effect)
    elseif Effect.kind == "rescueFootprint" then
      Match3FootprintResolver.Rescue(Board, Catalog, Effect)
    elseif Effect.kind == "collectQuota" then
      FeedbackSequence = require(Match3ModulePath .. "Core/Match3CollectionQuotaResolver").Collect(Board, Catalog, Effect)
    elseif Effect.kind == "grantItems" then
      Catalog.Get("Abilities", "InventoryReward").Validate(Effect.rewards, Catalog)
      for _, Reward in ipairs(Effect.rewards) do
        local CurrentCount = Board.items[Reward.item] or 0
        if not (0 == CurrentCount % 1 and CurrentCount >= 0) or not (CurrentCount + Reward.count <= 1000000000) then
          return Match3Failure.Reject("\233\129\147\229\133\183\229\186\147\229\173\152\232\182\138\231\149\140")
        end
        Board.items[Reward.item] = CurrentCount + Reward.count
        Emit({
          kind = "itemGranted",
          item = Reward.item,
          amount = Reward.count,
          sourceEntityId = Effect.sourceEntityId
        })
      end
    elseif Effect.kind == "patchEntity" then
      if "content" ~= Effect.slot and "cover" ~= Effect.slot and "ground" ~= Effect.slot then
        return Match3Failure.Reject("\232\161\165\228\184\129\229\177\130\230\167\189\233\157\158\230\179\149")
      end
      local Entity = Cell and Cell[Effect.slot]
      if Entity and Entity.id == Effect.id then
        local Definition = Catalog.Get("Entities", Entity.type)
        local bChanged = false
        for Field, Value in pairs(Effect.patch) do
          if not (Definition.runtimeFields or {})[Field] then
            return Match3Failure.Reject("\230\156\170\229\163\176\230\152\142\232\191\144\232\161\140\230\151\182\232\161\165\228\184\129\229\173\151\230\174\181\239\188\154" .. Field)
          end
          bChanged = bChanged or Entity[Field] ~= Value
        end
        if bChanged then
          if Effect.feedback then
            if Effect.feedback ~= "StateChange" then
              return Match3Failure.Reject("\230\156\170\231\159\165\231\138\182\230\128\129\229\143\152\229\140\150\229\143\141\233\166\136")
            end
            FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
              FeedbackKind = "StateChange",
              Source = Effect.source,
              State = {
                Entity = Entity,
                Row = Cell.r,
                Column = Cell.c,
                Slot = Effect.slot
              }
            })
          end
          for Field, Value in pairs(Effect.patch) do
            Entity[Field] = Value
          end
          if Definition.Validate then
            Definition.Validate(Entity)
          end
          Emit({
            kind = "stateChanged",
            type = Entity.type,
            id = Entity.id,
            r = Cell.r,
            c = Cell.c,
            reason = Effect.source
          })
        end
      end
    elseif Effect.kind == "retire" then
      if "content" ~= Effect.slot and "cover" ~= Effect.slot and "ground" ~= Effect.slot then
        return Match3Failure.Reject("\233\128\128\229\135\186\229\177\130\230\167\189\233\157\158\230\179\149")
      end
      local Entity = Cell and Cell[Effect.slot]
      if Entity and Entity.id == Effect.id then
        Cell[Effect.slot] = nil
        Emit({
          kind = "expired",
          type = Entity.type,
          id = Entity.id,
          r = Cell.r,
          c = Cell.c
        })
        CaptureKind = "expire"
      end
    elseif Effect.kind == "reset" then
      if not Cell or not Cell.content then
        return Match3Failure.Reject("\229\143\141\229\186\148\229\175\185\232\177\161\228\184\162\229\164\177")
      end
      if Effect.feedback then
        if Effect.feedback ~= "StateChange" then
          return Match3Failure.Reject("\229\164\141\228\189\141\228\187\133\230\148\175\230\140\129StateChange\229\143\141\233\166\136")
        end
        FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
          FeedbackKind = "StateChange",
          Source = "reset",
          State = {
            Entity = Cell.content,
            Row = Cell.r,
            Column = Cell.c,
            Slot = "content"
          }
        })
      end
      Cell.content.hp = Effect.hp
      Cell.content.ready = Effect.ready
    elseif Effect.kind == "spread" then
      local Position = Effect.candidates[Match3Random.Index(Board.rng, #Effect.candidates)]
      local Target = Match3BoardModel.GetPlayable(Board, Position.r, Position.c)
      local Origin = Effect.origins and Effect.origins[Position.r .. "," .. Position.c]
      Target.content = Match3BoardModel.Entity(Board, {
        type = Effect.type
      })
      Emit({
        kind = "spread",
        type = Effect.type,
        r = Position.r,
        c = Position.c
      })
      FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
        FeedbackKind = "Spawn",
        Source = "spread",
        SourceEntityId = Origin and Origin.id,
        BindingKind = Origin and "entity",
        BindingId = Origin and Origin.type,
        State = {
          Entity = Target.content,
          Row = Target.r,
          Column = Target.c,
          Slot = "content"
        }
      })
    elseif Effect.kind == "swap" then
      local Other = Match3BoardModel.Get(Board, Effect.tr, Effect.tc)
      Cell.content, Other.content = Other.content, Cell.content
      Emit({
        kind = "swapped",
        r = Cell.r,
        c = Cell.c,
        tr = Other.r,
        tc = Other.c
      })
    elseif Effect.kind == "advanceRoute" then
      require(Match3ModulePath .. "Core/Match3RouteMotionResolver").Advance(Board, Catalog, Effect, DamageRuntime)
    elseif Effect.kind == "settleRouteQueues" then
      require(Match3ModulePath .. "Core/Match3RouteQueueResolver").Settle(Board, Catalog)
    elseif Effect.kind == "advanceRouteProduction" then
      require(Match3ModulePath .. "Core/Match3RouteQueueResolver").AdvanceProduction(Board, Catalog, DamageRuntime)
    elseif Effect.kind == "shuffle" then
      local Count
      if nil ~= Effect.order then
        Count = Match3ShuffleResolver.ApplyOrder(Board, Catalog, Effect.order)
      else
        Count = Match3ShuffleResolver.Shuffle(Board, Catalog)
      end
      Emit({kind = "shuffled", count = Count})
    else
      return Match3Failure.Reject("\230\156\170\231\159\165\230\149\136\230\158\156\239\188\154" .. tostring(Effect.kind))
    end
    Match3ResolveTrace.Capture(Board, CaptureKind, {
      AttackId = Effect.attack,
      Source = Effect.source,
      SourceEntityId = Effect.sourceEntityId,
      BindingKind = Effect.presentationBindingKind,
      BindingId = Effect.presentationBindingId,
      Row = Effect.r,
      Column = Effect.c,
      FeedbackSequence = FeedbackSequence,
      EntityId = Effect.kind == "release" and Effect.id or nil
    })
  end
end

return Match3Failure.Expose(Match3DamageResolver)
