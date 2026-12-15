local MusicManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
local Layer, Event, StateConfig = MusicDefine.Layer, MusicDefine.Event, MusicDefine.StateConfig
local LogLevel = MusicDefine.LogLevel
local REPOST_MAP_SKIP_TICKS = 30
local EventNames = {}
for Name, EventID in pairs(Event) do
  EventNames[EventID] = Name
end
local ValidSlots = {}
for Type, Config in pairs(StateConfig) do
  ValidSlots[Type] = {}
  for _, SlotName in ipairs(Config.Slots) do
    ValidSlots[Type][SlotName] = true
  end
end

local function GetType(Key)
  return string.match(tostring(Key), "^([^:]+)")
end

local function ApplyPostLast(Config, Events)
  if Config.PostLast == nil or nil == Events then
    return Events
  end
  local Ordered, Tail = {}, {}
  for _, EventID in ipairs(Events) do
    table.insert(Config.PostLast[EventID] and Tail or Ordered, EventID)
  end
  for _, EventID in ipairs(Tail) do
    table.insert(Ordered, EventID)
  end
  return Ordered
end

local function CountEntries(Entries)
  local Count = 0
  for _ in pairs(Entries or {}) do
    Count = Count + 1
  end
  return Count
end

local function PrintEvent(EventID)
  return tostring(EventNames[EventID] or _SP.AudioUtil.GetShortEventName(EventID)) .. "(" .. tostring(EventID) .. ")"
end

local function PrintEvents(Events)
  local Names = {}
  for _, EventID in ipairs(Events or {}) do
    table.insert(Names, PrintEvent(EventID))
  end
  return "[" .. table.concat(Names, ",") .. "]"
end

local function PrintRequest(Request)
  if nil == Request then
    return "None"
  end
  return string.format("%s(%s/%s)", tostring(Request.Key), tostring(Request.Layer), tostring(Request.Priority))
end

local function PrintSlots(Request)
  local Slots = {}
  for _, SlotName in ipairs(Request.Config.Slots) do
    if Request.Slots[SlotName] ~= nil then
      table.insert(Slots, SlotName .. "=" .. PrintEvents(Request.Slots[SlotName]))
    end
  end
  return table.concat(Slots, " ")
end

local function GetCaller(Caller)
  if nil ~= Caller then
    return tostring(Caller)
  end
  local Info = debug and debug.getinfo and debug.getinfo(3, "Sl")
  if nil == Info then
    return "Unknown"
  end
  local Source = tostring(Info.source or Info.short_src):match("([^/\\@]+)$") or "Unknown"
  return Source .. ":" .. tostring(Info.currentline)
end

function MusicManager:IsLogEnabled(Level)
  return Level > LogLevel.Off and Level <= (self.LogLevel or MusicDefine.DefaultLogLevel)
end

local function PrintLog(Level, Category, Action, Source, Detail, EventID, PlayingID)
  local Parts = {
    "[Music][" .. tostring(Category) .. "]",
    tostring(Action)
  }
  if nil ~= Source and "" ~= Source then
    table.insert(Parts, tostring(Source))
  end
  if nil ~= EventID then
    table.insert(Parts, PrintEvent(EventID))
  end
  if nil ~= PlayingID then
    table.insert(Parts, "pid=" .. tostring(PlayingID))
  end
  if nil ~= Detail and "" ~= Detail then
    table.insert(Parts, Detail)
  end
  local Message = table.concat(Parts, " ")
  if "Warning" == Level then
    _SP.Logger.LogWarn("%s", Message)
  elseif "Error" == Level then
    _SP.Logger.LogError("%s", Message)
  else
    _SP.Logger.Log(Message)
  end
end

function MusicManager:Log(Level, Category, Action, Source, Detail, EventID, PlayingID)
  if not self:IsLogEnabled(Level) then
    return
  end
  PrintLog(Level, Category, Action, Source, Detail, EventID, PlayingID)
end

function MusicManager:Warn(Category, Action, Source, Detail, EventID, PlayingID)
  PrintLog("Warning", Category, Action, Source, Detail, EventID, PlayingID)
end

function MusicManager:Error(Category, Action, Source, Detail, EventID, PlayingID)
  PrintLog("Error", Category, Action, Source, Detail, EventID, PlayingID)
end

function MusicManager:SetLogLevel(Level)
  if type(Level) ~= "number" or 0 ~= Level % 1 or Level < LogLevel.Off or Level > LogLevel.Verbose then
    self:Warn("Lifecycle", "SetLogLevel", nil, "invalid=" .. tostring(Level) .. " expected=0/1/2/3")
    return
  end
  self.LogLevel = Level
  PrintLog("Control", "Lifecycle", "SetLogLevel", nil, "level=" .. tostring(Level))
end

function MusicManager:OnInitialize()
  self.StateRequests = {}
  self.CurrentMap = nil
  self.OverlayRefs = {}
  self.OverlayLeaveCallers = {}
  self.LastPosted = {}
  self.OverlayLeaveQueue = {}
  self.bDirty = false
  self.AcquireOrder = 0
  self.PostCount = 0
  self.TickCount = 0
  self.bInLogin = false
  self.bLoadingInLogin = false
  self.LogLevel = MusicDefine.DefaultLogLevel
  self.bPreloaded = false
  self.AllPakMountedHandle = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnAllPakMounted)
end

function MusicManager:OnPostInitialize()
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnTick)
  self.SwitchHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self.WSEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self:Acquire("Explore", {
    State = {
      Event.AKE_Set_State_Gameplay_Explore
    }
  })
  self:_UpdateLoginState()
  self:Log(LogLevel.Verbose, "Lifecycle", "Ready", nil, "logLevel=" .. tostring(self.LogLevel) .. " login=" .. tostring(self.bInLogin))
end

function MusicManager:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.TickHandle)
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.WSEnterHandle)
  _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.AllPakMountedHandle)
  if self.bPreloaded then
    self.bPreloaded = false
    _SP.AudioUtil.ReleaseAudioEventAssetByTab(MusicDefine.PreloadEvents)
  end
end

function MusicManager:OnAllPakMounted()
  if self.bPreloaded then
    return
  end
  self.bPreloaded = true
  self:Log(LogLevel.Verbose, "Lifecycle", "Preload", nil, PrintEvents(MusicDefine.PreloadEvents))
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(MusicDefine.PreloadEvents, "MusicManager")
end

function MusicManager:Acquire(Key, Slots, Caller)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("Acquire", Key, Caller) then
    return
  end
  local Type = GetType(Key) or ""
  local Config = StateConfig[Type]
  if nil == Config then
    self:Warn("Request", "UnknownType", Key, "@" .. Caller)
    return
  end
  self.AcquireOrder = self.AcquireOrder + 1
  local Request = {
    Key = Key,
    Type = Type,
    Config = Config,
    Layer = Config.Layer,
    Priority = Config.Priority,
    AcquireOrder = self.AcquireOrder,
    Slots = {},
    SlotCallers = {},
    Caller = Caller
  }
  for SlotName, Events in pairs(Slots or {}) do
    if ValidSlots[Type][SlotName] then
      Request.Slots[SlotName] = ApplyPostLast(Config, Events)
      Request.SlotCallers[SlotName] = Caller
    else
      self:Warn("Request", "UnknownSlot", Key, "slot=" .. tostring(SlotName) .. " @" .. Caller)
    end
  end
  local bReplace = nil ~= self.StateRequests[Key]
  self.StateRequests[Key] = Request
  self.bDirty = true
  self:Log(LogLevel.Flow, "Request", bReplace and "Reacquire" or "Acquire", PrintRequest(Request), PrintSlots(Request) .. " @" .. Caller)
end

function MusicManager:Update(Key, SlotName, Events, Caller)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("Update", Key, Caller) then
    return
  end
  if self:_SetSlot(Key, SlotName, Events, Caller) then
    self:Log(LogLevel.Flow, "Request", "Update", Key, tostring(SlotName) .. "=" .. PrintEvents(Events) .. " @" .. Caller)
  end
end

function MusicManager:_SetSlot(Key, SlotName, Events, Caller)
  local Request = self.StateRequests[Key]
  if nil == Request then
    self:Warn("Request", "UpdateNoRequest", Key, tostring(SlotName) .. "=" .. PrintEvents(Events) .. " @" .. Caller)
    return false
  end
  if not ValidSlots[Request.Type][SlotName] then
    self:Warn("Request", "UnknownSlot", Key, "slot=" .. tostring(SlotName) .. " @" .. Caller)
    return false
  end
  Request.Slots[SlotName] = ApplyPostLast(Request.Config, Events)
  Request.SlotCallers[SlotName] = Caller
  self.bDirty = true
  return true
end

function MusicManager:Release(Key, Caller, Reason)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("Release", Key, Caller) then
    return
  end
  local Request = self.StateRequests[Key]
  if nil == Request then
    self:Log(LogLevel.Verbose, "Skip", "ReleaseNoRequest", Key, "@" .. Caller)
    return
  end
  self.StateRequests[Key] = nil
  self.bDirty = true
  self:Log(LogLevel.Flow, "Request", "Release", PrintRequest(Request), (Reason and "reason=" .. Reason .. " " or "") .. "@" .. Caller)
end

function MusicManager:HasRequest(Key)
  return self.StateRequests[Key] ~= nil
end

function MusicManager:SetMap(MapID, Events, Caller, bAreaDriven)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("SetMap", MapID, Caller) then
    return
  end
  if self.CurrentMap and self.CurrentMap.MapID == MapID then
    self:Log(LogLevel.Verbose, "Skip", "SetMapSame", "map=" .. tostring(MapID), "@" .. Caller)
    return
  end
  local GameplayEvents = MusicDefine.MapGameplay[MapID] or {
    Event.AKE_Set_State_Gameplay_Explore
  }
  self.CurrentMap = {
    MapID = MapID,
    Events = Events or {},
    Caller = Caller
  }
  local bSkipPost = true == bAreaDriven and self.LastPosted.MapID ~= nil and nil == self.StateRequests.Loading and not self:_IsOverlayHeld("BlackScreen")
  if bSkipPost then
    self.LastPosted.MapID = MapID
  end
  self:Log(LogLevel.Flow, "Request", "SetMap", "map=" .. tostring(MapID), PrintEvents(Events) .. " explore=" .. PrintEvents(GameplayEvents) .. (bSkipPost and " areaDriven=1" or "") .. " @" .. Caller)
  self:_SetSlot("Explore", "State", GameplayEvents, Caller)
  self.bDirty = true
end

function MusicManager:PushOverlay(Name, RefKey, Caller)
  Caller = GetCaller(Caller)
  local Source = Name .. "/" .. tostring(RefKey)
  if self:_IgnoreInLogin("PushOverlay", Source, Caller) then
    return
  end
  local Refs = self.OverlayRefs[Name] or {}
  self.OverlayRefs[Name] = Refs
  if nil ~= Refs[RefKey] then
    self:Log(LogLevel.Verbose, "Skip", "PushOverlayDup", Source, "@" .. Caller)
    return
  end
  local bWasEmpty = nil == next(Refs)
  Refs[RefKey] = true
  self:Log(LogLevel.Flow, "Request", "PushOverlay", Source, "refs=" .. CountEntries(Refs) .. " @" .. Caller)
  if bWasEmpty then
    if self:_CancelOverlayLeave(Name) then
      self:Log(LogLevel.Verbose, "Skip", "OverlayLeaveCancelled", Name, "reason=RepushBeforeFlush")
    else
      self:_PostEvent(MusicDefine.Overlay[Name].Enter, "Overlay:" .. Name, Caller)
    end
  end
end

function MusicManager:PopOverlay(Name, RefKey, Caller, Reason)
  Caller = GetCaller(Caller)
  local Source = Name .. "/" .. tostring(RefKey)
  if self:_IgnoreInLogin("PopOverlay", Source, Caller) then
    return
  end
  local Refs = self.OverlayRefs[Name]
  if nil == Refs or nil == Refs[RefKey] then
    self:Log(LogLevel.Verbose, "Skip", "PopOverlayNoRef", Source, "@" .. Caller)
    return
  end
  Refs[RefKey] = nil
  self:Log(LogLevel.Flow, "Request", "PopOverlay", Source, "refs=" .. CountEntries(Refs) .. (Reason and " reason=" .. Reason or "") .. " @" .. Caller)
  if nil == next(Refs) then
    self.OverlayLeaveCallers[Name] = Caller
    self:_CancelOverlayLeave(Name)
    table.insert(self.OverlayLeaveQueue, Name)
    self.bDirty = true
  end
end

function MusicManager:_IsOverlayHeld(Name)
  local Refs = self.OverlayRefs[Name]
  return nil ~= Refs and nil ~= next(Refs)
end

function MusicManager:_CancelOverlayLeave(Name)
  local bCancelled = false
  local Remaining = {}
  for _, QueuedName in ipairs(self.OverlayLeaveQueue) do
    if QueuedName == Name then
      bCancelled = true
    else
      table.insert(Remaining, QueuedName)
    end
  end
  self.OverlayLeaveQueue = Remaining
  return bCancelled
end

function MusicManager:BeginLoading(Caller)
  Caller = GetCaller(Caller)
  self:_UpdateLoginState()
  if self.bInLogin then
    self:_PostEvent(Event.AKE_Set_State_Process_Loading, "Loading/Login", Caller)
    self.bLoadingInLogin = true
    return
  end
  self:Acquire("Loading", {
    State = {
      Event.AKE_Set_State_Process_Loading
    }
  }, Caller)
end

function MusicManager:EndLoading(Caller, Reason)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("EndLoading", "Loading", Caller) then
    return
  end
  self:Release("Loading", Caller, Reason)
  if not self:HasRequest("Map") then
    self:Acquire("Map", {
      State = {
        Event.AKE_Set_State_Process_Map
      }
    }, Caller)
  end
end

function MusicManager:OnMainLevelSwitchStateChange(TargetModuleType, ArriveState)
  self:Log(LogLevel.Verbose, "Lifecycle", "MainLevelSwitch", nil, string.format("target=%s state=%s", tostring(TargetModuleType), tostring(ArriveState)))
  self:_UpdateLoginState()
  if self.bInLogin then
    if ArriveState == UE.ESPGameMainLevelSwitchState.AfterHideLoading then
      self.bLoadingInLogin = false
    end
    return
  end
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.ShowLoading then
    local PreviousMapID = self.CurrentMap and self.CurrentMap.MapID
    self.CurrentMap = nil
    local Released = {}
    for Key, Request in pairs(self.StateRequests) do
      if not Request.Config.bKeepOnModuleSwitch then
        table.insert(Released, Key)
        self:Release(Key, "MainLevelSwitch", "MainLevelSwitch")
      end
    end
    local Popped = {}
    for Name, Refs in pairs(self.OverlayRefs) do
      for RefKey in pairs(Refs) do
        if string.sub(RefKey, 1, 11) ~= "Transition:" then
          table.insert(Popped, Name .. "/" .. RefKey)
          self:PopOverlay(Name, RefKey, "MainLevelSwitch", "MainLevelSwitch")
        end
      end
    end
    self:Log(LogLevel.Flow, "Lifecycle", "ShowLoading", nil, string.format("target=%s prevMap=%s released=[%s] popped=[%s]", tostring(TargetModuleType), tostring(PreviousMapID), table.concat(Released, ","), table.concat(Popped, ",")))
  elseif ArriveState == SwitchState.AfterHideLoading then
    self:EndLoading("AfterHideLoading")
  end
end

local function IsLoginModule(ModuleType)
  local Types = _SP.CommonDefine.ModuleType
  if nil == ModuleType and _SP.SceneManager and _SP.SceneManager.CurrentSwitcher and _SP.SceneManager.CurrentSwitcher.LoadingInfo then
    ModuleType = _SP.SceneManager.CurrentSwitcher.LoadingInfo.SwitchToModule
  end
  ModuleType = ModuleType or _SP.SceneManager and _SP.SceneManager:GetCurrentModuleType() or _SP.ModuleManager and _SP.ModuleManager.CurrentModuleType
  return ModuleType == Types.Login or ModuleType == Types.LoginV1 or ModuleType == Types.Splash or ModuleType == Types.VersionUpdate
end

function MusicManager:_UpdateLoginState()
  local bInLogin = IsLoginModule()
  if self.bInLogin == bInLogin then
    return
  end
  self:Log(LogLevel.Flow, "Lifecycle", bInLogin and "LoginEnter" or "LoginLeave", nil, string.format("reset stateRequests=%d map=%s", CountEntries(self.StateRequests), tostring(self.CurrentMap and self.CurrentMap.MapID)))
  self.bInLogin = bInLogin
  local bLoadingInLogin = self.bLoadingInLogin
  self:_ResetState()
  if not bInLogin and bLoadingInLogin then
    self:Acquire("Loading", {
      State = {
        Event.AKE_Set_State_Process_Loading
      }
    }, "LoginLeave")
    self.LastPosted[Layer.Process] = {
      Key = "Loading",
      SlotEvents = {
        State = tostring(Event.AKE_Set_State_Process_Loading)
      }
    }
  end
end

function MusicManager:_ResetState()
  local LeftOverlays = {}
  for Name, Config in pairs(MusicDefine.Overlay) do
    local bQueued = false
    for _, QueuedName in ipairs(self.OverlayLeaveQueue) do
      if QueuedName == Name then
        bQueued = true
        break
      end
    end
    if self:_IsOverlayHeld(Name) or bQueued then
      table.insert(LeftOverlays, Name)
      self:_PostEvent(Config.Leave, "Overlay:" .. Name, "ResetState")
    end
  end
  if #LeftOverlays > 0 then
    self:Log(LogLevel.Flow, "Lifecycle", "OverlayResetLeave", nil, "overlays=[" .. table.concat(LeftOverlays, ",") .. "]")
  end
  local Explore = self.StateRequests.Explore
  self.StateRequests = {}
  if Explore then
    Explore.Slots = {
      State = {
        Event.AKE_Set_State_Gameplay_Explore
      }
    }
    Explore.SlotCallers = {}
    self.StateRequests.Explore = Explore
  end
  self.CurrentMap = nil
  self.OverlayRefs = {}
  self.OverlayLeaveCallers = {}
  self.LastPosted = {}
  self.OverlayLeaveQueue = {}
  self.bDirty = false
  self.bLoadingInLogin = false
end

function MusicManager:_IgnoreInLogin(Action, Key, Caller)
  if not self.bInLogin then
    return false
  end
  self:Log(LogLevel.Verbose, "Skip", "IgnoredInLogin", tostring(Key), "action=" .. Action .. " @" .. tostring(Caller))
  return true
end

function MusicManager:OnWorldStateEnter(From, To)
  if self:_IgnoreInLogin("WorldStateEnter", tostring(To.EWS), "EWS") then
    return
  end
  if To.EWS == UE.EWorldState.EWS_UISystem then
    self:PushOverlay("FullScreenUI", "EWS", "EWS")
  elseif From.EWS == UE.EWorldState.EWS_UISystem then
    self:PopOverlay("FullScreenUI", "EWS", "EWS")
  end
  if To.EWS == UE.EWorldState.EWS_Normal then
    for Key, Request in pairs(self.StateRequests) do
      if Request.Config.bReleaseOnNormalWorld then
        self:Release(Key, "EWS", "NormalWorld")
      end
    end
    if MusicDefine.bRepostMapOnNormalWorld then
      self:RepostMap("EWS", "NormalWorld")
    end
  end
end

function MusicManager:ReleaseOnWorldChange(Caller, Reason)
  Caller = GetCaller(Caller)
  Reason = Reason or "WorldChange"
  if self:_IgnoreInLogin("ReleaseOnWorldChange", Reason, Caller) then
    return
  end
  local Keys = {}
  for Key, Request in pairs(self.StateRequests) do
    if Request.Config.bReleaseOnWorldChange then
      table.insert(Keys, Key)
    end
  end
  for _, Key in ipairs(Keys) do
    self:Release(Key, Caller, Reason)
  end
  self:Log(LogLevel.Verbose, "Lifecycle", "WorldChange", nil, "reason=" .. Reason .. " released=[" .. table.concat(Keys, ",") .. "] @" .. Caller)
end

function MusicManager:RepostMap(Caller, Reason)
  Caller = GetCaller(Caller)
  if self:_IgnoreInLogin("RepostMap", "Map", Caller) then
    return
  end
  local LastPosted = self.LastPosted[Layer.Process]
  if nil == LastPosted or "Map" ~= LastPosted.Key then
    self:Log(LogLevel.Verbose, "Skip", "RepostMap", "Map", "reason=MapNotWinner posted=" .. tostring(LastPosted and LastPosted.Key) .. " @" .. Caller)
    return
  end
  if self.TickCount - (LastPosted.PostTick or 0) <= REPOST_MAP_SKIP_TICKS then
    self:Log(LogLevel.Verbose, "Skip", "RepostMap", "Map", "reason=JustPosted @" .. Caller)
    return
  end
  self:Log(LogLevel.Verbose, "Winner", "RepostMap", "Map", "reason=" .. tostring(Reason) .. " @" .. Caller)
  self.LastPosted[Layer.Process] = nil
  self.bDirty = true
end

function MusicManager:OnTick()
  if self.bInLogin then
    return
  end
  self.TickCount = self.TickCount + 1
  if self.bDirty then
    self.bDirty = false
    self:_Flush()
  end
  local LastPosted = self.LastPosted[Layer.Process]
  if LastPosted and LastPosted.Key == "Loading" and self.StateRequests.Loading and not _SP.SceneManager:IsLoading() then
    self:Warn("Lifecycle", "ForceEndLoading", "Loading", "reason=SceneLoadedButNoAfterHideLoading")
    self:EndLoading("ForceEndLoading", "SceneLoadedButNoAfterHideLoading")
  end
end

function MusicManager:_GetWinner(InLayer)
  local Winner
  for _, Request in pairs(self.StateRequests) do
    if Request.Layer == InLayer and (nil == Winner or Request.Priority > Winner.Priority or Request.Priority == Winner.Priority and Request.AcquireOrder > Winner.AcquireOrder) then
      Winner = Request
    end
  end
  return Winner
end

function MusicManager:_GetSortedRequests(InLayer)
  local Sorted = {}
  for _, Request in pairs(self.StateRequests) do
    if Request.Layer == InLayer then
      table.insert(Sorted, Request)
    end
  end
  table.sort(Sorted, function(A, B)
    if A.Priority ~= B.Priority then
      return A.Priority > B.Priority
    end
    return A.AcquireOrder > B.AcquireOrder
  end)
  return Sorted
end

function MusicManager:_LogArbitrate(InLayer, Winner)
  if not self:IsLogEnabled(LogLevel.Verbose) then
    return
  end
  local Suppressed = {}
  for _, Request in ipairs(self:_GetSortedRequests(InLayer)) do
    if Request ~= Winner then
      table.insert(Suppressed, PrintRequest(Request))
    end
  end
  self:Log(LogLevel.Verbose, "Winner", InLayer, nil, "winner=" .. PrintRequest(Winner) .. " suppressed=[" .. table.concat(Suppressed, ",") .. "]")
end

function MusicManager:_Flush()
  local ProcessWinner = self:_GetWinner(Layer.Process)
  self:_LogArbitrate(Layer.Process, ProcessWinner)
  local WinnerType = ProcessWinner and ProcessWinner.Type
  if nil == ProcessWinner then
  elseif "Loading" == WinnerType then
    if self:_PostRequest(ProcessWinner) then
      self.LastPosted[Layer.Gameplay] = nil
      self.LastPosted.MapID = nil
    end
  elseif "Freeze" == WinnerType then
    self:Log(LogLevel.Verbose, "Skip", "Blocked", ProcessWinner.Key, "reason=Freeze leaveQueue=" .. #self.OverlayLeaveQueue)
    return
  else
    local bBlackScreen = self:_IsOverlayHeld("BlackScreen")
    if bBlackScreen then
      self:Log(LogLevel.Verbose, "Skip", "MapDeferred", "map=" .. tostring(self.CurrentMap and self.CurrentMap.MapID), "reason=BlackScreen")
    end
    local bMapWinner = "Map" == WinnerType
    if not bBlackScreen or not bMapWinner then
      if not bMapWinner then
        self:_PostRequest(ProcessWinner)
      end
      if not bBlackScreen then
        self:_PostMap()
      end
      local GameplayWinner = self:_GetWinner(Layer.Gameplay)
      self:_LogArbitrate(Layer.Gameplay, GameplayWinner)
      if GameplayWinner then
        self:_PostRequest(GameplayWinner)
      end
      if bMapWinner then
        self:_PostRequest(ProcessWinner)
      end
    end
  end
  for _, Name in ipairs(self.OverlayLeaveQueue) do
    if self:_IsOverlayHeld(Name) then
      self:Log(LogLevel.Verbose, "Skip", "OverlayLeaveHeld", Name)
    else
      self:_PostEvent(MusicDefine.Overlay[Name].Leave, "Overlay:" .. Name, self.OverlayLeaveCallers[Name])
    end
  end
  self.OverlayLeaveQueue = {}
end

function MusicManager:_PostMap()
  local CurrentMap = self.CurrentMap
  if nil == CurrentMap or self.LastPosted.MapID == CurrentMap.MapID then
    return
  end
  for _, EventID in ipairs(CurrentMap.Events) do
    self:_PostEvent(EventID, "Map:" .. tostring(CurrentMap.MapID), CurrentMap.Caller)
  end
  self.LastPosted.MapID = CurrentMap.MapID
end

function MusicManager:_PostRequest(Request)
  local LastPosted = self.LastPosted[Request.Layer]
  if nil == LastPosted or LastPosted.Key ~= Request.Key then
    self:Log(LogLevel.Flow, "Winner", Request.Layer .. "Winner", nil, tostring(LastPosted and LastPosted.Key or "None") .. " -> " .. PrintRequest(Request))
    LastPosted = {
      Key = Request.Key,
      SlotEvents = {}
    }
    self.LastPosted[Request.Layer] = LastPosted
  end
  local bPosted = false
  for _, SlotName in ipairs(Request.Config.Slots) do
    local Events = Request.Slots[SlotName]
    local SlotEvents = Events and table.concat(Events, ",")
    if nil ~= Events and LastPosted.SlotEvents[SlotName] ~= SlotEvents then
      for _, EventID in ipairs(Events) do
        self:_PostEvent(EventID, Request.Key .. "/" .. SlotName, Request.SlotCallers[SlotName] or Request.Caller)
      end
      LastPosted.SlotEvents[SlotName] = SlotEvents
      LastPosted.PostTick = self.TickCount
      bPosted = true
    end
  end
  return bPosted
end

function MusicManager:_PostEvent(EventID, Source, Caller)
  Caller = Caller or Source
  if type(EventID) ~= "number" or EventID <= 0 then
    self:Error("Post", "InvalidEventID", Source, "id=" .. tostring(EventID) .. " @" .. Caller)
    return false
  end
  self.PostCount = self.PostCount + 1
  local Tag = "MusicManager|source=" .. Source .. "|caller=" .. Caller
  local PlayingID = _SP.AudioUtil.PlayAudioAt2DSync(EventID, Tag)
  if nil == PlayingID or 0 == PlayingID then
    self:Error("Post", "Failed", Source, "@" .. Caller, EventID, PlayingID)
    return false
  end
  self:Log(LogLevel.Post, "Post", PrintEvent(EventID), Source, "pid=" .. tostring(PlayingID) .. " @" .. Caller)
  return true
end

function MusicManager:Dump()
  PrintLog("Dump", "Dump", "Summary", nil, string.format("login=%s map=%s(posted=%s) dirty=%s leaveQueue=%d posts=%d", tostring(self.bInLogin), tostring(self.CurrentMap and self.CurrentMap.MapID), tostring(self.LastPosted.MapID), tostring(self.bDirty), #self.OverlayLeaveQueue, self.PostCount))
  for _, InLayer in ipairs({
    Layer.Process,
    Layer.Gameplay
  }) do
    local Posted = self.LastPosted[InLayer]
    PrintLog("Dump", "Dump", InLayer, nil, "posted=" .. tostring(Posted and Posted.Key))
    for Index, Request in ipairs(self:_GetSortedRequests(InLayer)) do
      PrintLog("Dump", "Dump", (1 == Index and "  *" or "   ") .. " " .. Request.Key, nil, "(" .. tostring(Request.Priority) .. ") " .. PrintSlots(Request) .. " @" .. tostring(Request.Caller))
    end
  end
  for Name, Refs in pairs(self.OverlayRefs) do
    local Keys = {}
    for RefKey in pairs(Refs) do
      table.insert(Keys, RefKey)
    end
    if #Keys > 0 then
      PrintLog("Dump", "Dump", "Overlay", Name, "refs=[" .. table.concat(Keys, ",") .. "]")
    end
  end
end

return MusicManager
