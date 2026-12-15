local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3MaterialTimeline = require(Match3ModulePath .. "Presentation/Match3MaterialTimeline")
local Match3GravityPresentationPaths = require(Match3ModulePath .. "Presentation/Match3GravityPresentationPaths")
local Match3PresentationPlan = {}
local Match3VisualStateMetadata = require(Match3ModulePath .. "Presentation/Match3VisualStateMetadata")
local Match3EntityFeedbackPresentation = require(Match3ModulePath .. "Presentation/Match3EntityFeedbackPresentation")
local Match3ActionEffectPresentation = require(Match3ModulePath .. "Presentation/Match3ActionEffectPresentation")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3HUDGraphicPresentation = require(Match3ModulePath .. "Presentation/Match3HUDGraphicPresentation")
local Match3GoalCollectionPresentation = require(Match3ModulePath .. "Presentation/Match3GoalCollectionPresentation")
local Match3InventoryPresentation = require(Match3ModulePath .. "Presentation/Match3InventoryPresentation")
local Match3AttackFlightPresentation = require(Match3ModulePath .. "Presentation/Match3AttackFlightPresentation")
local Match3PointFlightPresentation = require(Match3ModulePath .. "Presentation/Match3PointFlightPresentation")
local Match3DigCameraPresentation = require(Match3ModulePath .. "Presentation/Match3DigCameraPresentation")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")

local function States(Board)
  local Result = {}
  for _, Cell in ipairs(Match3Playfield.Cells(Board)) do
    for _, Slot in ipairs({
      "underlay",
      "ground",
      "content",
      "cover"
    }) do
      if Cell[Slot] then
        Result[#Result + 1] = {
          Entity = Cell[Slot],
          Row = Cell.r,
          Column = Cell.c,
          Slot = Slot
        }
      end
    end
  end
  Match3Util.Append(Result, require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").States(Board, true))
  Match3Util.Append(Result, require(Match3ModulePath .. "Core/Match3RouteQueueResolver").States(Board, true))
  return Result
end

local function SameAppearance(Before, After)
  return Before.Entity.type == After.Entity.type and Before.Entity.color == After.Entity.color and Before.Entity.special == After.Entity.special and Before.Entity.hp == After.Entity.hp and Match3StyleResolver.GetAppearanceKey(Before.Entity) == Match3StyleResolver.GetAppearanceKey(After.Entity) and Before.Slot == After.Slot
end

local function Position(State, Config)
  return Match3StyleResolver.Build(State, Config, 1).position
end

local function BuildPlan(Board, Previous, Trace, Config, SessionId, BatchId, DecorationSelection)
  local Packet = {
    version = 2,
    session = SessionId,
    batch = BatchId,
    fromRevision = Previous and Previous.revision or Board.revision,
    toRevision = Board.revision,
    rows = Board.rows,
    cols = Board.cols,
    nodes = {},
    finalNodes = {},
    tracks = {},
    effects = {},
    markers = {},
    duration = 0,
    configDigest = Config.VersionDigest,
    initialHUD = Trace and Match3Util.Copy(Trace.InitialHUD) or nil
  }
  Match3DigCameraPresentation.Initialize(Packet, Board, Previous)
  local Live, ReadyTimes, TraceStates = {}, {}, {}
  local StageStart, Horizon, AttackImpact = 0, 0, {}
  local GoalHorizon = 0
  local PreviousItems = Match3Util.Copy(Trace and Trace.InitialHUD.Items or Board.items or {})
  local StageSpawnCount = 0
  local AttackDefinitions, PlayedAttacks = {}, {}
  local LastHUDTime, LastHUDDigest = 0
  local LastSoundTimes = {}
  local PendingSoundMarkers = {}
  local DeferredDecorations = {
    Candidates = {},
    CandidateCount = 0,
    Selection = DecorationSelection
  }
  local EntityFeedbackTimes = {}
  local MotionGroupReadyTimes = {}
  local ActionContexts = {}
  
  local function AppearanceFeedback(Before, After, StartTime)
    local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Entities[After.Entity.type]
    local FeedbackKind = Presenter.GetAppearanceFeedbackKind and Presenter.GetAppearanceFeedbackKind(Before and Before.Entity, After.Entity)
    if FeedbackKind then
      return Match3EntityFeedbackPresentation.Append(Packet, After, FeedbackKind, Config, StartTime, DeferredDecorations)
    end
    return StartTime, StartTime
  end
  
  local function NewNode(State, BirthTime)
    local Node = Match3StyleResolver.Build(State, Config, #Packet.nodes + 1)
    Node.birth = BirthTime
    Packet.nodes[#Packet.nodes + 1] = Node
    Live[State.Entity.id] = Node
    return Node
  end
  
  for _, State in ipairs(States(Previous or Board)) do
    TraceStates[State.Entity.id] = State
    NewNode(State, 0)
  end
  if Previous and (not Trace or 1 ~= Trace.Version) then
    return Match3Failure.Reject("\230\136\144\229\138\159\229\145\189\228\187\164\231\188\186\229\176\145\229\174\140\230\149\180\232\191\135\231\168\139\232\174\176\229\189\149\239\188\140\230\139\146\231\187\157\228\187\165\231\187\136\230\128\129\229\183\174\229\136\134\228\187\163\230\155\191")
  end
  
  local function Track(Node, Channel, StartTime, Duration, From, To, Curve)
    local Entry = {
      id = Node.id,
      channel = Channel,
      delay = StartTime,
      duration = Duration,
      curve = Curve or "SmoothStep"
    }
    if "position" == Channel then
      Entry.path = {
        {point = From},
        {point = To}
      }
    else
      Entry.from = From
      Entry.to = To
    end
    Packet.tracks[#Packet.tracks + 1] = Entry
    Horizon = math.max(Horizon, StartTime + Duration)
  end
  
  local function FallDuration(Distance)
    return math.max(Config.Actions.FallMinDurationSeconds, math.min(Config.Actions.FallMaxDurationSeconds, math.sqrt(2 * Distance / Config.Actions.FallAccelerationCellsPerSecondSquared)))
  end
  
  local function FallTrack(Node, Change, StartTime, Duration, From, To)
    Track(Node, "position", StartTime, Duration, From, To, Config.Actions.FallCurve)
    if Change.MotionPath then
      local Points = {}
      if not Change.Before then
        Points[#Points + 1] = {
          point = Match3Util.Copy(From)
        }
      end
      for _, State in ipairs(Change.MotionPath) do
        Points[#Points + 1] = {
          point = Position(State, Config)
        }
      end
      if #Points >= 2 then
        Packet.tracks[#Packet.tracks].path = Points
      end
    end
  end
  
  local function Landing(Node, StartTime)
    local Duration = Config.Actions.LandingDurationSeconds
    local Peak = {
      1 / Config.Actions.LandingScale,
      Config.Actions.LandingScale
    }
    Track(Node, "scale", StartTime, Duration * 0.5, {1, 1}, Peak)
    Track(Node, "scale", StartTime + Duration * 0.5, Duration * 0.5, Peak, {1, 1})
    return Duration
  end
  
  local function EmitEffect(Record, BindingId, BindingKind, EarliestStart, bAction)
    local EffectStart = math.max(StageStart, EarliestStart or 0)
    if Record.Details.AttackId then
      AttackImpact[Record.Details.AttackId] = EffectStart
    end
    local Binding
    if "special" == BindingKind then
      Binding = Config.Bindings.SpecialEffectBindings[BindingId]
    elseif "item" == BindingKind then
      Binding = Config.Bindings.ItemEffectBindings[BindingId]
    elseif "entity" == BindingKind then
      Binding = Config.Bindings.EntityEffectBindings[BindingId]
    elseif "combo" == BindingKind then
      Binding = Config.Sequences["Combo." .. BindingId]
    end
    local FlightEnd = EffectStart
    if Binding and Binding.FlightEffectId then
      local Flight = Config.Effects[Binding.FlightEffectId]
      if "combo" == BindingKind then
        if Flight and Flight.bEnabled and #Record.Details.Cells > 0 then
          local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Combos[BindingId]
          local Context = ActionContexts["combo." .. BindingId]
          if not Context then
            return Match3Failure.Reject("\231\187\132\229\144\136\233\163\158\232\161\140\231\188\186\229\176\145\231\156\159\229\174\158\229\138\168\228\189\156\229\163\176\230\152\142")
          end
          local SourceStates = {}
          for _, EntityId in ipairs(Context.SourceEntityIds or {}) do
            local SourceState = TraceStates[EntityId]
            if not SourceState then
              return Match3Failure.Reject("\231\187\132\229\144\136\233\163\158\232\161\140\231\188\186\229\176\145\230\157\165\230\186\144\229\142\134\229\143\178\229\167\191\230\128\129")
            end
            SourceStates[#SourceStates + 1] = SourceState
          end
          local Origin = Presenter.GetFlightOrigin(SourceStates)
          FlightEnd = Match3PointFlightPresentation.Append(Packet, Origin, Record.Details.Cells, Flight, Config, EffectStart)
        end
      elseif bAction and Flight and Flight.bEnabled and #Record.Details.Cells > 0 then
        local SourceState = TraceStates[Record.Details.SourceEntityId]
        if not SourceState then
          return Match3Failure.Reject("\229\138\168\228\189\156\233\163\158\232\161\140\231\188\186\229\176\145\231\156\159\229\174\158\230\157\165\230\186\144\232\186\171\228\187\189")
        end
        if SourceState.Entity.type ~= BindingId then
          return Match3Failure.Reject("\229\138\168\228\189\156\233\163\158\232\161\140\230\157\165\230\186\144\228\184\142\231\187\145\229\174\154\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180")
        end
        local Origin = {
          r = SourceState.Row,
          c = SourceState.Column
        }
        FlightEnd = Match3PointFlightPresentation.Append(Packet, Origin, Record.Details.Cells, Flight, Config, EffectStart)
      elseif not bAction then
        FlightEnd = Match3AttackFlightPresentation.Append(Packet, Record, Flight, Config, EffectStart)
      end
      EffectStart = FlightEnd
      Horizon = math.max(Horizon, FlightEnd)
      if Record.Details.AttackId then
        AttackImpact[Record.Details.AttackId] = FlightEnd
      end
    end
    local EffectId = Binding and Binding.ActivateEffectId
    local Effect = EffectId and Config.Effects[EffectId]
    if not (Effect and Effect.bEnabled) or Record.Details.Source == "match" or Record.Details.Source == "adjacent" then
      return EffectStart, EffectStart
    end
    if Effect.Placement == "ActionTraceCells" ~= (true == bAction) then
      return EffectStart, EffectStart
    end
    local Cells = Record.Details.Cells
    if not Cells or 0 == #Cells then
      return EffectStart, EffectStart
    end
    local MinRow, MaxRow, MinColumn, MaxColumn = Cells[1].r, Cells[1].r, Cells[1].c, Cells[1].c
    for _, Cell in ipairs(Cells) do
      MinRow = math.min(MinRow, Cell.r)
      MaxRow = math.max(MaxRow, Cell.r)
      MinColumn = math.min(MinColumn, Cell.c)
      MaxColumn = math.max(MaxColumn, Cell.c)
    end
    local Areas = {}
    if Effect.Placement == "AttackTraceCells" or Effect.Placement == "ActionTraceCells" then
      local SeenCells = {}
      for _, Cell in ipairs(Cells) do
        local CellKey = Cell.r .. "," .. Cell.c
        if not SeenCells[CellKey] then
          SeenCells[CellKey] = true
          Areas[#Areas + 1] = {
            Cell.c - 1,
            Cell.r - 1,
            1,
            1
          }
        end
      end
    elseif Effect.Placement == "AttackTraceSegments" then
      local Rows = {}
      local bSingleColumn = MinColumn == MaxColumn
      for _, Cell in ipairs(Cells) do
        local Axis = bSingleColumn and Cell.c or Cell.r
        Rows[Axis] = Rows[Axis] or {}
        Rows[Axis][#Rows[Axis] + 1] = bSingleColumn and Cell.r or Cell.c
      end
      local Keys = {}
      for Key in pairs(Rows) do
        Keys[#Keys + 1] = Key
      end
      table.sort(Keys)
      for _, Key in ipairs(Keys) do
        table.sort(Rows[Key])
        local Start, Last
        
        local function Finish()
          if Start then
            Areas[#Areas + 1] = bSingleColumn and {
              Key - 1,
              Start - 1,
              1,
              Last - Start + 1
            } or {
              Start - 1,
              Key - 1,
              Last - Start + 1,
              1
            }
          end
        end
        
        for _, Value in ipairs(Rows[Key]) do
          if not Last or Value > Last + 1 then
            Finish()
            Start = Value
          end
          Last = Value
        end
        Finish()
      end
    else
      Areas = {
        {
          MinColumn - 1,
          MinRow - 1,
          MaxColumn - MinColumn + 1,
          MaxRow - MinRow + 1
        }
      }
    end
    local EffectDuration = "combo" == BindingKind and Binding.DurationSeconds or Effect.DurationSeconds
    local ImpactTime = "combo" == BindingKind and Binding.ImpactNormalizedTime or Effect.ImpactNormalizedTime
    local InstanceBudget = math.floor(Config.MaxEffectInstances * Config.DecorationDensity)
    local PreviousEffectCount = #Packet.effects
    for _, Area in ipairs(Areas) do
      if InstanceBudget <= #Packet.effects then
        break
      end
      Packet.effects[#Packet.effects + 1] = {
        resource = Effect.WidgetResourceId,
        animation = Effect.AnimationName,
        delay = EffectStart,
        duration = EffectDuration,
        position = {
          Area[1] + Area[3] * 0.5,
          Area[2] + Area[4] * 0.5
        },
        size = {
          Area[3] * Effect.DecorativeScale,
          Area[4] * Effect.DecorativeScale
        },
        pivot = Match3Util.Copy(Effect.Pivot),
        referenceSize = Match3Util.Copy(Effect.ReferenceSize),
        layer = Effect.Layer,
        rotation = 0,
        animationStart = Effect.AnimationStartNormalized,
        animationEnd = Effect.AnimationEndNormalized,
        maxConcurrent = Effect.MaxConcurrent,
        impact = ImpactTime,
        effectId = EffectId
      }
    end
    if #Packet.effects == PreviousEffectCount then
      return EffectStart, EffectStart
    end
    local ImpactSeconds = EffectStart + EffectDuration * ImpactTime
    if Record.Details.AttackId then
      AttackImpact[Record.Details.AttackId] = ImpactSeconds
    end
    Horizon = math.max(Horizon, EffectStart + EffectDuration)
    return ImpactSeconds, EffectStart + EffectDuration
  end
  
  local function EmitSound(SoundKey, SoundTime, Sequence)
    local SoundBinding = Config.Audio.bEnabled and Config.Audio.Bindings[SoundKey]
    if SoundBinding then
      PendingSoundMarkers[#PendingSoundMarkers + 1] = {
        SoundKey = SoundKey,
        time = SoundTime,
        sequence = Sequence,
        audioId = SoundBinding.AudioID
      }
    end
  end
  
  local function ActionReady(Details)
    local ActionContext = ActionContexts[tostring(Details.BindingKind) .. "." .. tostring(Details.BindingId)]
    local ReadyTime = math.max(StageStart, ReadyTimes[Details.SourceEntityId] or 0)
    for _, EntityId in ipairs(ActionContext and ActionContext.SourceEntityIds or {}) do
      ReadyTime = math.max(ReadyTime, ReadyTimes[EntityId] or 0)
    end
    return ReadyTime, ActionContext
  end
  
  local function EmitActionSound(ActionContext, ImpactTime)
    if ActionContext and not ActionContext.bSoundPlayed then
      EmitSound(ActionContext.SoundKey, ImpactTime, ActionContext.Sequence)
      ActionContext.bSoundPlayed = true
    end
  end
  
  for _, Record in ipairs(Match3GravityPresentationPaths.BuildRecords(Trace and Trace.Records)) do
    local CameraStartTime, CameraEndTime
    if Record.Kind == "combo" or Record.Kind == "item" then
      local BindingId = Record.Details.ComboId or Record.Details.ItemId
      local SoundKey = Record.Kind .. "." .. BindingId
      ActionContexts[SoundKey] = {
        SoundKey = SoundKey,
        Sequence = Record.Sequence,
        SourceEntityIds = Record.Details.SourceEntityIds
      }
    elseif Record.Kind == "activate" and Record.Details.EntityId and Record.Details.SpecialId then
      ActionContexts["special:" .. Record.Details.EntityId] = {
        SoundKey = "activate." .. Record.Details.SpecialId,
        Sequence = Record.Sequence,
        SourceEntityIds = {
          Record.Details.EntityId
        }
      }
    end
    if Record.Kind == "barrier" then
      local Gap = Record.Details.Phase == "reward" and Config.Actions.RewardGapSeconds or Config.Actions.WaveGapSeconds
      StageStart = Horizon + (Horizon > 0 and Gap or 0)
      StageSpawnCount = 0
    elseif Record.Kind == "camera" then
      StageStart = math.max(StageStart, Horizon, GoalHorizon)
      CameraStartTime = StageStart
      Horizon = Match3DigCameraPresentation.Append(Packet, Record, Config, StageStart)
      CameraEndTime = Horizon
      StageStart = Horizon
    elseif Record.Kind == "attack" then
      AttackDefinitions[Record.Details.AttackId] = {
        Record = Record,
        BindingId = Record.Details.BindingId,
        BindingKind = Record.Details.BindingKind
      }
    end
    if (Record.Kind == "hit" or Record.Kind == "entityFeedback" or Record.Kind == "mechanismFeedback") and Record.Details.AttackId ~= nil and not PlayedAttacks[Record.Details.AttackId] then
      local Definition = AttackDefinitions[Record.Details.AttackId]
      if Definition then
        local Details = Definition.Record.Details
        local AttackStart = math.max(StageStart, AttackImpact[Details.ParentAttackId] or 0, ReadyTimes[Details.EntityId] or 0)
        local ActionReadyTime, ActionContext = ActionReady(Details)
        AttackStart = math.max(AttackStart, ActionReadyTime)
        local ImpactTime = EmitEffect(Definition.Record, Definition.BindingId, Definition.BindingKind, AttackStart)
        EmitActionSound(ActionContext, ImpactTime)
        if Definition.BindingKind == "special" then
          EmitActionSound(ActionContexts["special:" .. tostring(Details.EntityId)], ImpactTime)
        end
        if Definition.BindingKind == "entity" then
          EmitSound("entity." .. Definition.BindingId, math.max(AttackStart, AttackImpact[Record.Details.AttackId] or 0), Definition.Record.Sequence)
        end
      end
      PlayedAttacks[Record.Details.AttackId] = true
    end
    local GroupReadyTime = MotionGroupReadyTimes[Record.Details.MotionGroupId] or 0
    local RecordEnd = math.max(StageStart, ReadyTimes[Record.Details.SourceEntityId] or 0, GroupReadyTime)
    local ActionImpactTime = StageStart
    local ActionCells = Match3ActionEffectPresentation.BuildCells(Record)
    if #ActionCells > 0 and Record.Details.BindingId then
      local ActionReadyTime, ActionContext = ActionReady(Record.Details)
      for _, Change in ipairs(Record.Changes or {}) do
        ActionReadyTime = math.max(ActionReadyTime, ReadyTimes[Change.Id] or 0)
      end
      local ActionRecord = {
        Details = Match3Util.Copy(Record.Details)
      }
      ActionRecord.Details.Cells = ActionCells
      local ActionEndTime
      ActionImpactTime, ActionEndTime = EmitEffect(ActionRecord, Record.Details.BindingId, Record.Details.BindingKind, ActionReadyTime, true)
      EmitActionSound(ActionContext, ActionImpactTime)
      RecordEnd = math.max(RecordEnd, ActionEndTime)
    end
    local RouteMotionStart = StageStart
    if Record.Kind == "routeMove" then
      local Registry = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry")
      local Presenter = Registry.Mechanisms[Record.Details.MechanismId]
      if not Presenter then
        return Match3Failure.Reject("\231\188\186\229\176\145\232\183\175\231\186\191\232\161\168\231\142\176\230\179\168\229\134\140")
      end
      local EffectEnd
      RouteMotionStart, EffectEnd = Presenter.AppendMotion(Packet, Record, Config, StageStart)
      RecordEnd = math.max(RecordEnd, EffectEnd)
    end
    local FeedbackImpactTime = StageStart
    if Record.Kind == "mechanismFeedback" then
      local Presenter = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry").Mechanisms[Record.Details.MechanismId]
      if not Presenter or not Presenter.AppendFeedback then
        return Match3Failure.Reject("\231\188\186\229\176\145\230\156\186\229\136\182\229\143\141\233\166\136\232\161\168\231\142\176\239\188\154" .. tostring(Record.Details.MechanismId))
      end
      local StartTime = math.max(StageStart, AttackImpact[Record.Details.AttackId] or 0)
      RecordEnd = math.max(RecordEnd, Presenter.AppendFeedback(Packet, Record, Config, StartTime))
    end
    if Record.Kind == "entityFeedback" then
      local State = Record.Details.State
      local EntityId = State.Entity.id
      local FeedbackKind = Record.Details.FeedbackKind
      if "Clear" == FeedbackKind and Config.Bindings.EntityFeedbackBindings[State.Entity.type] == "Collect" then
        FeedbackKind = "Collect"
      end
      local StartTime = math.max(StageStart, ActionImpactTime, GroupReadyTime, ReadyTimes[EntityId] or 0, AttackImpact[Record.Details.AttackId] or 0, ReadyTimes[Record.Details.SourceEntityId] or 0)
      local ImpactTime, EndTime = Match3EntityFeedbackPresentation.Append(Packet, State, FeedbackKind, Config, StartTime, DeferredDecorations)
      FeedbackImpactTime = ImpactTime
      local FeedbackKey = Record.Details.AttackId and Record.Details.AttackId .. ":" .. EntityId or "feedback:" .. Record.Sequence
      EntityFeedbackTimes[FeedbackKey] = {Impact = ImpactTime, End = EndTime}
      RecordEnd = math.max(RecordEnd, EndTime)
      if "Immune" == FeedbackKind then
        local Node = Live[EntityId]
        local Duration = Config.Actions.HitDurationSeconds
        if Node then
          local Peak = {
            Config.Actions.ImmuneScale,
            Config.Actions.ImmuneScale
          }
          Track(Node, "scale", ImpactTime, Duration * 0.5, {1, 1}, Peak)
          Track(Node, "scale", ImpactTime + Duration * 0.5, Duration * 0.5, Peak, {1, 1})
          Match3MaterialTimeline.Append(Packet, Node, "Hit", ImpactTime, Duration)
        end
        ReadyTimes[EntityId] = math.max(EndTime, ImpactTime + Duration)
        RecordEnd = math.max(RecordEnd, ReadyTimes[EntityId])
      end
    end
    local EntityImpactTimes = {}
    for _, Change in ipairs(Record.Changes or {}) do
      local Before, After = Change.Before, Change.After
      local Feedback = (not Record.Details.AttackId or not EntityFeedbackTimes[Record.Details.AttackId .. ":" .. Change.Id]) and Record.Details.FeedbackSequence and EntityFeedbackTimes["feedback:" .. Record.Details.FeedbackSequence]
      local StartTime = math.max(StageStart, RouteMotionStart, ActionImpactTime, GroupReadyTime, ReadyTimes[Change.Id] or 0, AttackImpact[Record.Details.AttackId] or 0, Feedback and Feedback.Impact or 0, ReadyTimes[Record.Details.SourceEntityId] or 0)
      local Duration = Config.Actions.HitDurationSeconds
      local Node = Live[Change.Id]
      EntityImpactTimes[Change.Id] = StartTime
      local MaterialTrigger
      local AppearanceEnd = 0
      if Record.Kind == "camera" then
        if nil == Before == (nil == After) then
          return Match3Failure.Reject("camera\229\143\152\229\140\150\229\143\170\232\131\189\230\152\175\232\191\155\229\133\165/\231\166\187\229\188\128\232\167\134\231\170\151")
        end
        StartTime, Duration = CameraEndTime, 0
        if After then
          Node = NewNode(After, CameraStartTime)
        else
          if not Node then
            return Match3Failure.Reject("camera\233\128\128\229\156\186\232\138\130\231\130\185\231\188\186\229\164\177\239\188\154" .. Change.Id)
          end
          Node.death = CameraEndTime
          Live[Change.Id] = nil
        end
      elseif not Before then
        StartTime = StartTime + StageSpawnCount * Config.Actions.SpawnStaggerSeconds
        StageSpawnCount = StageSpawnCount + 1
        StartTime, AppearanceEnd = AppearanceFeedback(nil, After, StartTime)
        Node = NewNode(After, StartTime)
        local Target = Position(After, Config)
        local First = Change.MotionPath and Position(Change.MotionPath[1], Config) or Target
        if Record.Kind == "produce" or Record.Kind == "spread" then
          Node.position = Target
          Duration = Config.Actions.MechanismDurationSeconds
          Track(Node, "scale", StartTime, Duration, {0.8, 0.8}, {1, 1})
        else
          Node.position = {
            First[1],
            First[2] - 1
          }
          Duration = FallDuration(math.abs(Target[2] - Node.position[2]))
          FallTrack(Node, Change, StartTime, Duration, Match3Util.Copy(Node.position), Target)
        end
        Track(Node, "opacity", StartTime, Duration, 0, 1)
        if Record.Kind == "spawn" then
          Duration = Duration + Landing(Node, StartTime + Duration)
        end
        MaterialTrigger = "Birth"
      elseif not After then
        if not Node then
          return Match3Failure.Reject("\232\191\135\231\168\139\228\184\162\229\164\177\233\128\128\229\135\186\229\174\158\228\190\139\239\188\154" .. Change.Id)
        end
        local bExpire = Record.Kind == "expire"
        local ExitTarget = Record.Details.ExitTarget
        local bCollect = not bExpire and (Record.Kind == "collect" or Config.Bindings.EntityFeedbackBindings[Before.Entity.type] == "Collect")
        if not Feedback then
          local ImpactTime, EndTime = Match3EntityFeedbackPresentation.Append(Packet, Before, bExpire and "Expire" or bCollect and "Collect" or "Clear", Config, StartTime, DeferredDecorations)
          StartTime = ImpactTime
          Feedback = {Impact = ImpactTime, End = EndTime}
        end
        Duration = bExpire and Config.Actions.ExpireDurationSeconds or ExitTarget and Config.Actions.RouteRetractDurationSeconds or bCollect and Config.Actions.CollectDurationSeconds or Config.Actions.ClearDurationSeconds
        if ExitTarget then
          local TargetState = Match3Util.Copy(Before)
          TargetState.Row, TargetState.Column = ExitTarget.r, ExitTarget.c
          Track(Node, "position", StartTime, Duration, Position(Before, Config), Position(TargetState, Config), Config.Actions.RouteRetractCurve)
        elseif bExpire then
          local Origin = Position(Before, Config)
          Track(Node, "position", StartTime, Duration, Origin, {
            Origin[1],
            Origin[2] - Config.Actions.ExpireRiseCells
          }, "CubicOut")
        end
        Track(Node, "scale", StartTime, Duration, {1, 1}, {
          Config.Actions.ClearEndScale,
          Config.Actions.ClearEndScale
        })
        Track(Node, "opacity", StartTime, Duration, 1, 0)
        Node.death = StartTime + Duration
        Live[Change.Id] = nil
        MaterialTrigger = "Clear"
      elseif not SameAppearance(Before, After) then
        StartTime, AppearanceEnd = AppearanceFeedback(Before, After, StartTime)
        Duration = Config.Actions.TransformDurationSeconds
        if Node then
          Node.death = StartTime
        end
        Node = NewNode(After, StartTime)
        Track(Node, "scale", StartTime, Duration, {0.8, 0.8}, {1, 1})
        MaterialTrigger = "Hit"
      elseif Before.Row ~= After.Row or Before.Column ~= After.Column then
        local bSwap = Record.Kind == "swap"
        local Distance = math.abs(After.Row - Before.Row) + math.abs(After.Column - Before.Column)
        if Record.Kind == "hopCover" then
          Duration = Config.Actions.CoverHopDurationSeconds
          local From, To = Position(Before, Config), Position(After, Config)
          Track(Node, "position", StartTime, Duration, From, To, "SmoothStep")
          Packet.tracks[#Packet.tracks].path = {
            {point = From},
            {
              point = {
                (From[1] + To[1]) * 0.5,
                (From[2] + To[2]) * 0.5 - Config.Actions.CoverHopHeightCells
              }
            },
            {point = To}
          }
        elseif Record.Kind == "move" and Record.Details.bPortal or Record.Kind == "routeMove" and Record.Details.WrappedEntityIds[Change.Id] then
          local FadeOut = Config.Actions.PortalFadeOutSeconds
          local HiddenTravel = Config.Actions.PortalHiddenTravelSeconds
          local FadeIn = Config.Actions.PortalFadeInSeconds
          Track(Node, "opacity", StartTime, FadeOut, 1, 0, "CubicOut")
          Track(Node, "position", StartTime + FadeOut, HiddenTravel, Position(Before, Config), Position(After, Config), "Linear")
          Track(Node, "opacity", StartTime + FadeOut + HiddenTravel, FadeIn, 0, 1, "CubicOut")
          Duration = FadeOut + HiddenTravel + FadeIn
        elseif Record.Kind == "routeMove" then
          Duration = Config.Actions.RouteMoveDurationSeconds
          Track(Node, "position", StartTime, Duration, Position(Before, Config), Position(After, Config), Config.Actions.RouteMoveCurve)
        elseif Record.Kind == "routeQueueMove" then
          Duration = Config.Actions.RouteQueueStepDurationSeconds
          Track(Node, "position", StartTime, Duration, Position(Before, Config), Position(After, Config), Config.Actions.RouteQueueStepCurve)
        elseif bSwap then
          Duration = Config.Actions.SwapDurationSeconds
          Track(Node, "position", StartTime, Duration, Position(Before, Config), Position(After, Config), Config.Actions.SwapCurve)
        else
          Duration = FallDuration(Distance)
          FallTrack(Node, Change, StartTime, Duration, Position(Before, Config), Position(After, Config))
          Duration = Duration + Landing(Node, StartTime + Duration)
        end
      else
        Duration = 0
      end
      Match3MaterialTimeline.Append(Packet, Node, MaterialTrigger, StartTime, Duration)
      ReadyTimes[Change.Id] = math.max(StartTime + Duration, Feedback and Feedback.End or 0, AppearanceEnd)
      RecordEnd = math.max(RecordEnd, ReadyTimes[Change.Id])
      TraceStates[Change.Id] = After or Before
    end
    local GoalFeedback = Record.Details.FeedbackSequence and EntityFeedbackTimes["feedback:" .. Record.Details.FeedbackSequence]
    local GoalStart = math.max(StageStart, GoalFeedback and GoalFeedback.Impact or 0, ReadyTimes[Record.Details.SourceEntityId] or 0)
    local GoalEnd = Match3GoalCollectionPresentation.Append(Packet, Record, Board, Config, GoalStart, EntityImpactTimes)
    local InventoryEnd = Match3InventoryPresentation.Append(Packet, Record, Board, Config, math.max(GoalStart, RecordEnd), TraceStates[Record.Details.SourceEntityId], PreviousItems)
    GoalHorizon = math.max(GoalHorizon, GoalEnd, InventoryEnd)
    Horizon = math.max(Horizon, RecordEnd)
    if Record.Details.MotionGroupId and Record.Changes and #Record.Changes > 0 then
      MotionGroupReadyTimes[Record.Details.MotionGroupId] = RecordEnd
    end
    if Record.Kind == "committed" then
      RecordEnd = math.max(Horizon, GoalHorizon)
    end
    local SoundKey = Record.Kind
    if Record.Kind == "activate" then
      SoundKey = "activate." .. tostring(Record.Details.SpecialId)
    end
    if Record.Kind == "combo" then
      SoundKey = "combo." .. tostring(Record.Details.ComboId)
    end
    if Record.Kind == "item" then
      SoundKey = "item." .. tostring(Record.Details.ItemId)
    end
    if Record.Kind == "attack" and Record.Details.BindingKind == "entity" then
      SoundKey = "entity." .. tostring(Record.Details.BindingId)
    end
    if Record.Kind == "committed" and Board.status ~= "playing" then
      SoundKey = Board.status
    end
    local LinkedFeedback = Record.Details.FeedbackSequence and EntityFeedbackTimes["feedback:" .. Record.Details.FeedbackSequence]
    local SoundTime = math.max(StageStart, ActionImpactTime, AttackImpact[Record.Details.AttackId] or 0, FeedbackImpactTime, LinkedFeedback and LinkedFeedback.Impact or 0, ReadyTimes[Record.Details.SourceEntityId] or 0)
    if Record.Kind == "committed" then
      for _, ActionContext in pairs(ActionContexts) do
        EmitActionSound(ActionContext, Horizon)
      end
    end
    if Record.Kind == "grantItems" then
      SoundTime = math.max(SoundTime, InventoryEnd)
    end
    if Record.Kind ~= "item" and Record.Kind ~= "combo" and Record.Kind ~= "activate" and (Record.Kind ~= "attack" or Record.Details.BindingKind ~= "entity") then
      EmitSound(SoundKey, SoundTime, Record.Sequence)
    end
    if Record.HUD then
      local HUDDigest = Match3Util.Encode(Record.HUD)
      if HUDDigest ~= LastHUDDigest then
        LastHUDTime = math.max(LastHUDTime, RecordEnd)
        Packet.markers[#Packet.markers + 1] = {
          time = LastHUDTime,
          sequence = Record.Sequence,
          hud = Match3Util.Copy(Record.HUD)
        }
        LastHUDDigest = HUDDigest
      end
    end
  end
  local EffectBudget = math.floor(Config.MaxEffectInstances * Config.DecorationDensity)
  local AcceptedDecorations, bRejectedDecoration = {}, false
  for _, Candidate in ipairs(DeferredDecorations.Candidates) do
    if EffectBudget <= #Packet.effects then
      bRejectedDecoration = true
    else
      AcceptedDecorations[Candidate.Id] = true
      Packet.effects[#Packet.effects + 1] = Candidate.Effect
    end
  end
  Packet.duration = Previous and math.max(Horizon, GoalHorizon) + (Board.status ~= "playing" and Config.HUD.ResultDelaySeconds or 0) or 0
  table.sort(PendingSoundMarkers, function(Left, Right)
    if Left.time ~= Right.time then
      return Left.time < Right.time
    end
    if Left.sequence ~= Right.sequence then
      return Left.sequence < Right.sequence
    end
    return Left.SoundKey < Right.SoundKey
  end)
  local AudioCueCount = 0
  for _, Marker in ipairs(PendingSoundMarkers) do
    local SoundKey = Marker.SoundKey
    if Marker.time - (LastSoundTimes[SoundKey] or -1000) >= Config.Audio.MergeWindowSeconds then
      LastSoundTimes[SoundKey] = Marker.time
      Marker.SoundKey = nil
      AudioCueCount = AudioCueCount + 1
      Marker.audioCueId = AudioCueCount
      Packet.markers[#Packet.markers + 1] = Marker
    end
  end
  for Index, Marker in ipairs(Packet.markers) do
    Marker.PresentationOrder = Index
  end
  table.sort(Packet.markers, function(Left, Right)
    if Left.time ~= Right.time then
      return Left.time < Right.time
    end
    if Left.sequence ~= Right.sequence then
      return Left.sequence < Right.sequence
    end
    return Left.PresentationOrder < Right.PresentationOrder
  end)
  for _, Marker in ipairs(Packet.markers) do
    Marker.PresentationOrder = nil
  end
  for Index, State in ipairs(States(Board)) do
    Packet.finalNodes[Index] = Match3StyleResolver.Build(State, Config, Index)
  end
  Match3VisualStateMetadata.Apply(Board, Packet.finalNodes, Config)
  Match3VisualStateMetadata.Apply(Previous or Board, Packet.nodes, Config)
  if not Previous then
    Packet.finalNodes = Match3Util.Copy(Packet.nodes)
  end
  Match3HUDPresentation.Append(Packet, Board, Config)
  Match3HUDGraphicPresentation.Append(Packet, Board, Config)
  return Packet, bRejectedDecoration and AcceptedDecorations or nil
end

function Match3PresentationPlan.Build(Board, Previous, Trace, Config, SessionId, BatchId)
  local Packet, AcceptedDecorations = BuildPlan(Board, Previous, Trace, Config, SessionId, BatchId)
  if AcceptedDecorations then
    Packet = BuildPlan(Board, Previous, Trace, Config, SessionId, BatchId, AcceptedDecorations)
  end
  return Packet
end

function Match3PresentationPlan.BuildTimedFeedback(Board, DurationSeconds, Config, SessionId, BatchId)
  if not (type(DurationSeconds) == "number" and DurationSeconds >= 0) or not (DurationSeconds <= 30) then
    return Match3Failure.Reject("\229\174\154\230\151\182\229\143\141\233\166\136\229\191\133\233\161\187\228\184\1860\226\128\14830\231\167\146\230\156\137\233\153\144\230\149\176\229\128\188")
  end
  local Packet = Match3PresentationPlan.Build(Board, nil, nil, Config, SessionId, BatchId)
  Packet.feedback = true
  Packet.duration = DurationSeconds
  return Packet
end

function Match3PresentationPlan.BuildInvalidSwap(Board, Command, Config, SessionId, BatchId)
  if Command.kind ~= "swap" or 1 ~= math.abs(Command.r - Command.tr) + math.abs(Command.c - Command.tc) then
    return nil
  end
  local Packet = Match3PresentationPlan.Build(Board, nil, nil, Config, SessionId, BatchId)
  Packet.feedback = true
  local OutSeconds = Config.Actions.InvalidSwapOutSeconds
  local ReturnSeconds = Config.Actions.InvalidSwapReturnSeconds
  for _, Node in ipairs(Packet.nodes) do
    local Direction
    if Node.bDraggable then
      if Node.cell[1] == Command.c - 1 and Node.cell[2] == Command.r - 1 then
        Direction = {
          Command.tc - Command.c,
          Command.tr - Command.r
        }
      elseif Node.cell[1] == Command.tc - 1 and Node.cell[2] == Command.tr - 1 then
        Direction = {
          Command.c - Command.tc,
          Command.r - Command.tr
        }
      end
    end
    if Direction then
      local Target = {
        Node.position[1] + Direction[1],
        Node.position[2] + Direction[2]
      }
      Packet.tracks[#Packet.tracks + 1] = {
        id = Node.id,
        channel = "position",
        curve = Config.Actions.SwapCurve,
        delay = 0,
        duration = OutSeconds,
        path = {
          {
            point = Match3Util.Copy(Node.position)
          },
          {point = Target}
        }
      }
      Packet.tracks[#Packet.tracks + 1] = {
        id = Node.id,
        channel = "position",
        curve = Config.Actions.SwapCurve,
        delay = OutSeconds,
        duration = ReturnSeconds,
        path = {
          {point = Target},
          {
            point = Match3Util.Copy(Node.position)
          }
        }
      }
    end
  end
  if 4 ~= #Packet.tracks then
    return nil
  end
  Packet.duration = OutSeconds + ReturnSeconds
  return Packet
end

return Match3Failure.Expose(Match3PresentationPlan)
