local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Json = require("Util/Json/dkjson")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3AudioPlayer = require(Match3ModulePath .. "Presentation/Match3AudioPlayer")
local Match3NativeAdapter = {}

function Match3NativeAdapter.New(Widget, SessionId, Config, Notify)
  if not Widget or not Widget.GetCapabilities then
    return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\231\188\150\232\190\145\229\153\168\228\187\165\229\138\160\232\189\189 Match3SceneWidget \229\142\159\231\148\159\231\177\187")
  end
  local Capabilities = Json.decode(Widget:GetCapabilities())
  if not (Capabilities and 2 == Capabilities.version and Capabilities.lifecycle) or not Capabilities.pooledUMG then
    return Match3Failure.Reject("\233\156\128\232\166\129\229\142\159\231\148\159\232\161\168\231\142\176\229\141\143\232\174\174V2\239\188\136\231\148\159\229\145\189\229\145\168\230\156\159/\230\177\160\229\140\150UMG\239\188\137")
  end
  if 1 ~= Capabilities.visualStateVersion or not Widget.SetVisualStateContext then
    return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\229\164\154\230\128\129\229\141\143\232\174\174V1")
  end
  for EffectId, Effect in pairs(Config.Effects) do
    if Effect.Renderer ~= "UMG" then
      return Match3Failure.Reject("Effects." .. EffectId .. ".Renderer\239\188\154\229\189\147\229\137\141\229\142\159\231\148\159\229\143\170\230\148\175\230\140\129\230\177\160\229\140\150UMG\230\149\136\230\158\156")
    end
    if Effect.Layer == "ScreenEffects" and not Capabilities.screenEffects then
      return Match3Failure.Reject("Effects." .. EffectId .. ".Layer\239\188\154\229\174\191\228\184\187\230\156\170\232\191\158\230\142\165\229\133\168\229\177\143Canvas\230\136\150\229\142\159\231\148\159\231\137\136\230\156\172\232\191\135\230\151\167")
    end
  end
  for _, Kind in ipairs({
    "GemStyles",
    "ObstacleStyles"
  }) do
    for StyleId, Style in pairs(Config[Kind]) do
      if Style.Renderer == "UMG" and not Capabilities.persistentUMG then
        return Match3Failure.Reject(Kind .. "." .. StyleId .. "\239\188\154\229\142\159\231\148\159\231\188\186\229\176\145\229\184\184\233\169\187UMG\232\131\189\229\138\155")
      end
      if Style.Material and not Capabilities.materialTracks then
        return Match3Failure.Reject(Kind .. "." .. StyleId .. "\239\188\154\229\142\159\231\148\159\231\188\186\229\176\145\230\157\144\232\180\168\229\143\130\230\149\176\232\189\168\233\129\147\232\131\189\229\138\155")
      end
      if Style.Widget and (Style.Widget.LabelWidgetName or "") ~= "" and 1 ~= Capabilities.nodeLabelVersion then
        return Match3Failure.Reject(Kind .. "." .. StyleId .. ".Widget.LabelWidgetName\239\188\154\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\229\138\168\230\128\129\230\160\135\231\173\190\229\141\143\232\174\174V1")
      end
    end
  end
  local bPrepared = Widget:PrepareResources(Json.encode(Match3Util.Copy({
    Resources = Config.Resources,
    Effects = Config.Effects,
    Input = Config.Input,
    Styles = Match3StyleResolver.BuildPreparationStyles(Config),
    VisualStates = Config.VisualStates,
    VisualStateBindings = Config.VisualStateBindings,
    ConfigDigest = Config.VersionDigest,
    AnchorTemplates = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation").Preparation(Config)
  })))
  if not bPrepared then
    return Match3Failure.Reject("\233\133\141\231\189\174\232\181\132\230\186\144\229\135\134\229\164\135\229\164\177\232\180\165\239\188\154" .. tostring(Widget:GetLastError()))
  end
  local NativeAdapter = {
    Widget = Widget,
    SessionId = SessionId,
    BatchId = 0,
    Revision = 0,
    PendingBatchId = nil,
    bCancelled = false,
    bPlaying = false,
    bFaulted = false,
    State = "ready",
    Config = Config,
    VisualContextSequence = 0,
    AudioPlayer = Match3AudioPlayer.New(Config)
  }
  local Fault
  
  local function ValidateVisualHitRegions(Packet)
    if Packet.camera and 1 ~= Capabilities.cameraPresentationVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\232\135\170\229\138\168\232\167\134\231\170\151\229\141\143\232\174\174V1\239\188\136cameraPresentationVersion=1\239\188\137")
    end
    if Packet.textTargets and 1 ~= Capabilities.textPresentationVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\230\150\135\230\156\172\232\161\168\231\142\176\229\141\143\232\174\174V1")
    end
    if Packet.imageTargets and 1 ~= Capabilities.imagePresentationVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\229\155\190\229\131\143\232\161\168\231\142\176\229\141\143\232\174\174V1")
    end
    for _, Effect in ipairs(Packet.effects or {}) do
      if Effect.targetAnchor and 1 ~= Capabilities.anchorEffectsVersion then
        return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\231\156\159\229\174\158HUD\233\148\154\231\130\185\230\149\136\230\158\156\229\141\143\232\174\174V1")
      end
      if Effect.targetPosition and 1 ~= Capabilities.boardFlightVersion then
        return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\230\163\139\231\155\152\229\134\133\233\163\158\232\161\140\229\141\143\232\174\174V1\239\188\136boardFlightVersion=1\239\188\137")
      end
    end
    for _, Nodes in ipairs({
      Packet.nodes or {},
      Packet.finalNodes or {}
    }) do
      for _, Node in ipairs(Nodes) do
        if Node.pointerCells and 1 ~= Capabilities.visualHitRegionsVersion then
          return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\229\164\154\230\160\188\228\186\164\228\186\146\229\140\186\229\159\159\229\141\143\232\174\174V1\239\188\136visualHitRegionsVersion=1\239\188\137")
        end
      end
    end
  end
  
  function NativeAdapter:BindHUD(WidgetBlueprint)
    if 1 ~= Capabilities.inputContextVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\232\190\147\229\133\165\231\137\136\230\156\172\233\154\148\231\166\187\229\141\143\232\174\174V1\239\188\136inputContextVersion=1\239\188\137")
    end
    if 1 ~= Capabilities.textPresentationVersion or not self.Widget.BindTextPresentationTarget then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159\230\150\135\230\156\172\232\161\168\231\142\176\229\141\143\232\174\174V1")
    end
    if 1 ~= Capabilities.projectTextTargetsVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159SPTextBlock\232\190\147\229\135\186\231\171\175\230\148\175\230\140\129V1\239\188\155\233\161\185\231\155\174\230\150\135\230\156\172\228\184\141\230\152\175UE TextBlock\229\173\144\231\177\187")
    end
    local Bindings = {
      {
        Id = "HUD.Score",
        Name = self.Config.HUD.ScoreWidgetName
      },
      {
        Id = "HUD.Moves",
        Name = self.Config.HUD.MovesWidgetName
      },
      {
        Id = "HUD.Stars",
        Name = self.Config.HUD.StarsWidgetName
      }
    }
    for _, Binding in ipairs(Bindings) do
      local Target = WidgetBlueprint[Binding.Name]
      if not Target then
        return Match3Failure.Reject("HUD\231\188\186\229\176\145\231\156\159\229\174\158TextBlock\229\143\152\233\135\143\239\188\154" .. Binding.Name)
      end
      if not self.Widget:BindTextPresentationTarget(Binding.Id, Target) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
    end
    for _, Binding in ipairs(self.Config.Inventory.ItemBindings) do
      local Target = WidgetBlueprint[Binding.WidgetName]
      if not Target then
        return Match3Failure.Reject("\229\186\147\229\173\152\231\188\186\229\176\145\231\156\159\229\174\158TextBlock\229\143\152\233\135\143\239\188\154" .. Binding.WidgetName)
      end
      if not self.Widget:BindTextPresentationTarget("HUD.Item." .. Binding.ItemId, Target) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
    end
    if 1 ~= Capabilities.anchorEffectsVersion then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\231\156\159\229\174\158HUD\233\148\154\231\130\185\230\149\136\230\158\156\229\141\143\232\174\174V1")
    end
    for Index, Name in ipairs(self.Config.HUD.GoalWidgetNames) do
      local Target = WidgetBlueprint[Name]
      if not Target then
        return Match3Failure.Reject("HUD\231\188\186\229\176\145\231\156\159\229\174\158\231\155\174\230\160\135TextBlock\229\143\152\233\135\143\239\188\154" .. Name)
      end
      if not self.Widget:BindTextPresentationTarget("HUD.Goal." .. Index, Target) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
    end
    if 1 ~= Capabilities.imagePresentationVersion or not self.Widget.BindImagePresentationTarget then
      return Match3Failure.Reject("\233\156\128\232\166\129\233\135\141\229\187\186\229\142\159\231\148\159Image\232\190\147\229\135\186\231\171\175\229\141\143\232\174\174V1")
    end
    for _, Binding in ipairs({
      {
        Field = "GoalWidgetNames",
        Id = "HUD.GoalIcon."
      },
      {
        Field = "StarUnlitWidgetNames",
        Id = "HUD.StarUnlit."
      },
      {
        Field = "StarLitWidgetNames",
        Id = "HUD.StarLit."
      }
    }) do
      for Index, Name in ipairs(self.Config.HUDGraphics[Binding.Field]) do
        local Target = WidgetBlueprint[Name]
        if not Target then
          return Match3Failure.Reject("HUD\231\188\186\229\176\145\231\156\159\229\174\158Image\229\143\152\233\135\143\239\188\154" .. Name)
        end
        if not self.Widget:BindImagePresentationTarget(Binding.Id .. Index, Target) then
          return Match3Failure.Reject(self.Widget:GetLastError())
        end
      end
    end
  end
  
  function NativeAdapter:SetVisualContext(Selected, Hints, bSuspended, Mode)
    if self.bCancelled or self.bFaulted then
      return
    end
    self.VisualContextSequence = self.VisualContextSequence + 1
    local Context = {
      session = self.SessionId,
      revision = self.Revision,
      sequence = self.VisualContextSequence,
      selected = Selected and {
        Selected.c - 1,
        Selected.r - 1
      } or {-1, -1},
      hints = {},
      bSuspended = bSuspended or false,
      mode = Mode or "Play"
    }
    for _, Cell in ipairs(Hints or {}) do
      Context.hints[#Context.hints + 1] = {
        Cell.c - 1,
        Cell.r - 1
      }
    end
    local bApplied, Reason = Match3Failure.Try(function()
      if not self.Widget:SetVisualStateContext(Json.encode(Context)) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
    end)
    if not bApplied then
      Fault(Reason)
      return false, Reason, "faulted"
    end
    return true
  end
  
  function NativeAdapter:DescribeCellVisuals(RowIndex, ColumnIndex)
    local DisplayState = Json.decode(self.Widget:GetPlaybackState()) or {}
    local Lines = {
      "\230\152\190\231\164\186\233\133\141\231\189\174=" .. tostring(DisplayState.visualConfigDigest),
      "\228\184\138\228\184\139\230\150\135=" .. tostring(DisplayState.visualContextMode)
    }
    for _, Node in ipairs(DisplayState.visualNodes or {}) do
      local bMatches = Node.row == RowIndex - 1 and Node.column == ColumnIndex - 1
      if Node.pointerCells and #Node.pointerCells > 0 then
        bMatches = false
        for _, Coordinate in ipairs(Node.pointerCells) do
          bMatches = bMatches or Coordinate[1] == ColumnIndex - 1 and Coordinate[2] == RowIndex - 1
        end
      end
      if bMatches then
        Lines[#Lines + 1] = string.format("\230\152\190\231\164\186\232\138\130\231\130\185%d %s | %s/%s | Locked=%s | \229\138\168\231\148\187=%s | \232\163\133\233\165\176=%s\n\230\157\165\230\186\144=%s", Node.nodeId, Node.cellFeedback and "\230\160\188\229\173\144" or "\229\174\158\228\189\147", Node.state or "Normal", Node.stateId or "\230\156\170\233\135\135\230\160\183", tostring(Node.locked), Node.animation or "\230\151\160", tostring(Node.decoration or false), Node.source)
        if self.Widget.GetNodeDisplayState then
          local NodeState = Json.decode(self.Widget:GetNodeDisplayState(Node.nodeId)) or {}
          if (NodeState.labelWidgetName or "") ~= "" then
            Lines[#Lines + 1] = string.format("\230\160\135\231\173\190\230\142\167\228\187\182=%s | \230\156\159\230\156\155=%s | \229\174\158\233\153\133=%s | \231\180\175\232\174\161\230\150\135\230\156\172\229\134\153\229\133\165=%d", NodeState.labelWidgetName, NodeState.label or "", NodeState.displayedLabel or "\230\156\170\229\136\155\229\187\186", NodeState.labelWriteCount or 0)
          end
        end
      end
    end
    return table.concat(Lines, "\n")
  end
  
  function Fault(Reason, RecoveryReason)
    NativeAdapter.bFaulted = true
    NativeAdapter.State = "faulted"
    NativeAdapter.PendingBatchId = nil
    NativeAdapter.PendingRevision = nil
    NativeAdapter.DeferredEvents = nil
    NativeAdapter.bPlaying = false
    NativeAdapter.Failure = {
      reason = Reason,
      recoveryReason = RecoveryReason,
      state = "faulted"
    }
    Match3Failure.Try(function()
      NativeAdapter.AudioPlayer:Reset()
    end)
    local bDisabled, DisableReason = Match3Failure.Try(function()
      NativeAdapter.Widget:SetInteractionPolicy(false)
    end)
    if not bDisabled then
      NativeAdapter.Failure.inputReason = DisableReason
    end
  end
  
  function NativeAdapter:Snapshot(Board)
    if self.bCancelled or self.bFaulted then
      return false, self.Failure and self.Failure.reason or "\228\188\154\232\175\157\229\183\178\229\143\150\230\182\136", self.State
    end
    self.State = "recovering"
    self.PendingBatchId = nil
    self.PendingRevision = nil
    self.DeferredEvents = nil
    self.bPlaying = false
    local bApplied, Reason = Match3Failure.Try(function()
      self.Widget:SetInteractionPolicy(false)
      self.AudioPlayer:Reset()
      local Packet = Match3PresentationPlan.Build(Board, nil, nil, self.Config, self.SessionId, self.BatchId)
      ValidateVisualHitRegions(Packet)
      if not self.Widget:ApplySnapshot(Json.encode(Packet)) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
      self.VisualContextSequence = self.VisualContextSequence + 1
      if not self.Widget:SetVisualStateContext(Json.encode({
        session = self.SessionId,
        revision = Board.revision,
        sequence = self.VisualContextSequence,
        selected = {-1, -1},
        hints = {},
        bSuspended = false,
        mode = "Play"
      })) then
        return Match3Failure.Reject(self.Widget:GetLastError())
      end
      self.Widget:SetInteractionPolicy(Board.status == "playing")
    end)
    if not bApplied then
      Fault(Reason)
      return false, Reason, "faulted"
    end
    self.Revision = Board.revision
    self.State = "ready"
    return true, nil, "ready"
  end
  
  local function SubmitPacket(Board, BuildPacket)
    if NativeAdapter.bCancelled or NativeAdapter.bFaulted or NativeAdapter.bPlaying then
      return false, "\228\188\154\232\175\157\229\183\178\229\143\150\230\182\136\227\128\129\230\149\133\233\154\156\230\136\150\229\183\178\230\156\137\230\180\187\229\138\168\230\137\185\230\172\161", NativeAdapter.State
    end
    NativeAdapter.BatchId = NativeAdapter.BatchId + 1
    NativeAdapter.State = "submitting"
    NativeAdapter.bPlaying = true
    NativeAdapter.PendingBatchId = NativeAdapter.BatchId
    NativeAdapter.PendingRevision = Board.revision
    NativeAdapter.DeferredEvents = {}
    local bSubmitted, Reason = Match3Failure.Try(function()
      NativeAdapter.Widget:SetInteractionPolicy(false)
      local Packet = BuildPacket(NativeAdapter.BatchId)
      if not Packet then
        return Match3Failure.Reject("\230\178\161\230\156\137\229\143\175\230\143\144\228\186\164\231\154\132\232\161\168\231\142\176\229\140\133")
      end
      ValidateVisualHitRegions(Packet)
      local Text = Json.encode(Packet)
      NativeAdapter.AudioPlayer:SetBatch(Packet)
      if not NativeAdapter.Widget:SubmitBatch(Text) then
        return Match3Failure.Reject(NativeAdapter.Widget:GetLastError())
      end
    end)
    if not bSubmitted then
      NativeAdapter.State = "recovering"
      NativeAdapter.DeferredEvents = nil
      local bRecovered, RecoveryReason = NativeAdapter:Snapshot(Board)
      if not bRecovered then
        Fault(Reason, RecoveryReason)
        return false, Reason, "faulted"
      end
      NativeAdapter.Failure = {reason = Reason, state = "recovered"}
      return false, Reason, "recovered"
    end
    NativeAdapter.Revision = Board.revision
    NativeAdapter.State = "playing"
    NativeAdapter.Failure = nil
    local Events = NativeAdapter.DeferredEvents
    NativeAdapter.DeferredEvents = nil
    for _, Text in ipairs(Events) do
      NativeAdapter:Receive(Text)
    end
    return true, nil, "submitted"
  end
  
  function NativeAdapter:Submit(Board, Previous, Trace)
    return SubmitPacket(Board, function(BatchId)
      return Match3PresentationPlan.Build(Board, Previous, Trace, self.Config, self.SessionId, BatchId)
    end)
  end
  
  function NativeAdapter:TimedFeedback(Board, DurationSeconds)
    return SubmitPacket(Board, function(BatchId)
      return Match3PresentationPlan.BuildTimedFeedback(Board, DurationSeconds, self.Config, self.SessionId, BatchId)
    end)
  end
  
  function NativeAdapter:Receive(Text)
    if self.bCancelled or self.bFaulted or self.State == "recovering" then
      return
    end
    local Event = Json.decode(Text)
    if not Event or Event.session ~= self.SessionId then
      return
    end
    if self.State == "submitting" then
      if (Event.kind == "idle" or Event.kind == "marker") and Event.batch == self.PendingBatchId and Event.revision == self.PendingRevision then
        self.DeferredEvents[#self.DeferredEvents + 1] = Text
      end
      return
    end
    if Event.kind == "idle" or Event.kind == "marker" then
      if Event.batch ~= self.PendingBatchId or Event.revision ~= self.Revision then
        return
      end
      if Event.kind == "idle" then
        self.bPlaying = false
        self.State = "ready"
        self.PendingBatchId = nil
        self.PendingRevision = nil
        self.AudioPlayer:Reset()
      else
        local _, AudioError = self.AudioPlayer:Receive(Event)
        if AudioError then
          Notify({
            kind = "audioError",
            reason = AudioError,
            session = self.SessionId,
            batch = self.PendingBatchId,
            revision = self.Revision
          })
        end
      end
    elseif self.bPlaying then
      return
    elseif 1 == Capabilities.inputContextVersion and (Event.batch ~= self.BatchId or Event.revision ~= self.Revision) then
      return
    elseif (Event.kind == "cell" or Event.kind == "swap") and 1 ~= Capabilities.inputContextVersion then
      return
    end
    if Event.r then
      Event.r = Event.r + 1
      Event.c = Event.c + 1
    end
    if Event.tr then
      Event.tr = Event.tr + 1
      Event.tc = Event.tc + 1
    end
    Notify(Event)
  end
  
  function NativeAdapter:InvalidSwap(Board, Command)
    return SubmitPacket(Board, function(BatchId)
      return Match3PresentationPlan.BuildInvalidSwap(Board, Command, self.Config, self.SessionId, BatchId)
    end)
  end
  
  function NativeAdapter:Pause(bPaused, Speed)
    if self.bCancelled or self.bFaulted then
      return false
    end
    self.PlaybackSpeed = Speed or self.PlaybackSpeed or 1
    local bApplied, Reason = Match3Failure.Try(function()
      self.Widget:SetPlaybackState(bPaused, self.PlaybackSpeed)
    end)
    if not bApplied then
      Fault(Reason)
    end
    return bApplied, Reason
  end
  
  function NativeAdapter:Seek(TimeSeconds)
    if self.bCancelled or self.bFaulted or not self.bPlaying then
      return false, "\230\178\161\230\156\137\229\143\175\229\174\154\228\189\141\231\154\132\230\180\187\229\138\168\230\137\185\230\172\161"
    end
    local bCalled, bSuccess, Reason = Match3Failure.Try(function()
      local bSought = self.Widget:SeekPlayback(TimeSeconds)
      return bSought, not bSought and self.Widget:GetLastError() or nil
    end)
    if not bCalled then
      Fault(bSuccess)
      return false, bSuccess
    end
    return bSuccess, Reason
  end
  
  function NativeAdapter:Step()
    if self.bCancelled or self.bFaulted or not self.bPlaying then
      return false, "\230\178\161\230\156\137\229\143\175\230\173\165\232\191\155\231\154\132\230\180\187\229\138\168\230\137\185\230\172\161"
    end
    local bPaused, PauseReason = self:Pause(true)
    if not bPaused then
      return false, PauseReason
    end
    local bRead, State = Match3Failure.Try(function()
      local Value = Json.decode(self.Widget:GetPlaybackState())
      if not Value or type(Value.time) ~= "number" or "number" ~= type(Value.duration) then
        return Match3Failure.Reject("\229\142\159\231\148\159\230\173\165\232\191\155\231\138\182\230\128\129\231\188\186\229\176\145time/duration")
      end
      return Value
    end)
    if not bRead then
      Fault(State)
      return false, State
    end
    local NextTime = State.nextMarkerTime
    if not NextTime or NextTime <= State.time then
      NextTime = State.time + self.Config.Diagnostics.StepSeconds
    end
    return self:Seek(math.min(State.duration, NextTime))
  end
  
  function NativeAdapter:Cancel()
    if self.bCancelled then
      return
    end
    self.bCancelled = true
    self.State = "cancelled"
    self.PendingBatchId, self.PendingRevision, self.DeferredEvents = nil, nil, nil
    self.bPlaying = false
    Match3Failure.Try(function()
      self.AudioPlayer:Reset()
    end)
    Match3Failure.Try(function()
      self.Widget:SetInteractionPolicy(false)
    end)
    Match3Failure.Try(function()
      self.Widget:CancelSession()
    end)
  end
  
  return Match3Failure.Expose(NativeAdapter)
end

return Match3Failure.Expose(Match3NativeAdapter)
