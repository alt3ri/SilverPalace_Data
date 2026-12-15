local UIAudioManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local UIAudioDefine = require("Global/GlobalSystem/UIAudioManager/UIAudioDefine")
local PanelConfig = UIAudioDefine.Panel
local DEBUG_FLOW = false
local DEBUG_SWITCH = true
local LOG_PREFIX = "[UIAudio:"

local function DBG(Category, Fmt, ...)
  local bOn
  if "flow" == Category then
    bOn = DEBUG_FLOW
  elseif "switch" == Category then
    bOn = DEBUG_SWITCH
  end
  if not bOn then
    return
  end
  _SP.Logger.Log(LOG_PREFIX .. Category .. "] " .. string.format(Fmt, ...))
end

local function INFO(Category, Fmt, ...)
  _SP.Logger.Log(LOG_PREFIX .. Category .. "] " .. string.format(Fmt, ...))
end

local function WARN(Category, Fmt, ...)
  _SP.Logger.LogWarn(LOG_PREFIX .. Category .. "] " .. string.format(Fmt, ...))
end

local function GetMusicKey(Name)
  return "UI:" .. Name
end

local function GetValidEvents(Events)
  local Result = {}
  for _, EventID in ipairs(Events or {}) do
    if type(EventID) == "number" and EventID > 0 then
      table.insert(Result, EventID)
    end
  end
  return Result
end

local PreloadEvents = {}
do
  local Seen = {}
  
  local function Collect(Events)
    for _, EventID in ipairs(GetValidEvents(Events)) do
      if not Seen[EventID] then
        Seen[EventID] = true
        table.insert(PreloadEvents, EventID)
      end
    end
  end
  
  for _, Config in pairs(PanelConfig) do
    Collect(Config.Music)
    Collect(Config.Detail)
    for _, Preset in pairs(Config.Presets or {}) do
      Collect(Preset.Music)
      Collect(Preset.Detail)
    end
  end
end

local function PrintEvents(Events)
  return "[" .. table.concat(Events or {}, ",") .. "]"
end

function UIAudioManager:OnInitialize()
  self.OpenedPanels = {}
  self.ReleaseQueue = {}
  self.SwitchLockTicks = 0
  self.bPreloaded = false
  self.AllPakMountedHandle = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnAllPakMounted)
end

function UIAudioManager:OnPostInitialize()
  self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnTick)
  self.OpenedHandle = _SP.UIManager:RegisterListenOnWidgetOpened(self, self.OnWidgetOpened)
  self.ClosedHandle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self.OnWidgetClosed)
  self.SwitchHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function UIAudioManager:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.TickHandle)
  _SP.UIManager:UnRegisterListenOnWidgetOpened(self.OpenedHandle)
  _SP.UIManager:UnRegisterListenOnWidgetClosed(self.ClosedHandle)
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchHandle)
  _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.AllPakMountedHandle)
  if self.bPreloaded then
    self.bPreloaded = false
    _SP.AudioUtil.ReleaseAudioEventAssetByTab(PreloadEvents)
  end
end

function UIAudioManager:OnAllPakMounted()
  if self.bPreloaded then
    return
  end
  self.bPreloaded = true
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(PreloadEvents, "UIAudioManager")
end

function UIAudioManager:OnMainLevelSwitchStateChange(_, ArriveState)
  if ArriveState ~= UE.ESPGameMainLevelSwitchState.ShowLoading then
    return
  end
  if #self.OpenedPanels > 0 or next(self.ReleaseQueue) ~= nil then
    INFO("panel", "Reset reason=ShowLoading panels=%d", #self.OpenedPanels)
  end
  self.OpenedPanels = {}
  self.ReleaseQueue = {}
end

function UIAudioManager:OnWidgetOpened(ControllerID)
  local Controller = _SP.UIManager:FindControllerByID(ControllerID)
  local Name = Controller and Controller.WidgetName
  self:_LogWidgetFlow("Open", Name, Controller)
  local Config = Name and PanelConfig[Name]
  if nil == Config then
    return
  end
  self:_RemovePanel(Name)
  self.ReleaseQueue[Name] = nil
  local Panel = {
    Name = Name,
    ControllerID = ControllerID,
    Music = GetValidEvents(Config.Music),
    Detail = GetValidEvents(Config.Detail)
  }
  table.insert(self.OpenedPanels, Panel)
  _SP.MusicManager:Acquire(GetMusicKey(Name), {
    State = Panel.Music,
    Detail = Panel.Detail
  }, "UIAudio:Open")
  INFO("panel", "Open %s depth=%d", Name, #self.OpenedPanels)
end

function UIAudioManager:OnWidgetClosed(ControllerID, WidgetName)
  if DEBUG_FLOW then
    self:_LogWidgetFlow("Close", WidgetName, _SP.UIManager:FindControllerByID(ControllerID))
  end
  if nil == PanelConfig[WidgetName] or nil == self:_RemovePanel(WidgetName) then
    return
  end
  self.ReleaseQueue[WidgetName] = true
  INFO("panel", "Close %s depth=%d", WidgetName, #self.OpenedPanels)
end

function UIAudioManager:_FindPanel(Name)
  for _, Panel in ipairs(self.OpenedPanels) do
    if Panel.Name == Name then
      return Panel
    end
  end
  return nil
end

function UIAudioManager:_GetTopName()
  local Top = self.OpenedPanels[#self.OpenedPanels]
  return Top and Top.Name
end

function UIAudioManager:_RemovePanel(Name)
  for Index, Panel in ipairs(self.OpenedPanels) do
    if Panel.Name == Name then
      return table.remove(self.OpenedPanels, Index)
    end
  end
  return nil
end

function UIAudioManager:SetDetail(Name, Events)
  local Panel = self:_FindPanel(Name)
  if nil == Panel then
    WARN("api", "SetDetailNotOpen %s events=%s", tostring(Name), PrintEvents(Events))
    return
  end
  local Detail = GetValidEvents(Events)
  if 0 == #Detail then
    Detail = GetValidEvents(PanelConfig[Name].Detail)
  end
  Panel.Detail = Detail
  _SP.MusicManager:Update(GetMusicKey(Name), "Detail", Panel.Detail, "UIAudio:SetDetail")
end

function UIAudioManager:UsePreset(Name, PresetName)
  local Panel = self:_FindPanel(Name)
  local Presets = PanelConfig[tostring(Name)] and PanelConfig[Name].Presets
  local Preset = Presets and Presets[PresetName]
  if nil == Panel or nil == Preset then
    WARN("api", "UsePresetInvalid %s preset=%s open=%s", tostring(Name), tostring(PresetName), tostring(nil ~= Panel))
    return
  end
  local Key = GetMusicKey(Name)
  if Preset.Music then
    Panel.Music = GetValidEvents(Preset.Music)
    _SP.MusicManager:Update(Key, "State", Panel.Music, "UIAudio:Preset:" .. PresetName)
  end
  if Preset.Detail then
    Panel.Detail = GetValidEvents(Preset.Detail)
    _SP.MusicManager:Update(Key, "Detail", Panel.Detail, "UIAudio:Preset:" .. PresetName)
  end
  INFO("api", "UsePreset %s preset=%s", Name, PresetName)
end

function UIAudioManager:OnTick()
  if DEBUG_SWITCH then
    self:_BindSwitchFlowLog()
  end
  if next(self.ReleaseQueue) == nil then
    return
  end
  if _SP.SystemFunctionController:IsMutexOrBackgroundSwitching() then
    self.SwitchLockTicks = self.SwitchLockTicks + 1
    if 1 == self.SwitchLockTicks then
      INFO("panel", "Defer reason=MutexOrBackgroundSwitching top=%s", tostring(self:_GetTopName()))
    end
    if self.SwitchLockTicks <= UIAudioDefine.SwitchLockTimeoutTicks then
      return
    end
    if self.SwitchLockTicks == UIAudioDefine.SwitchLockTimeoutTicks + 1 then
      WARN("panel", "SwitchLockTimeout ticks=%d, stop deferring", self.SwitchLockTicks)
    end
  else
    self.SwitchLockTicks = 0
  end
  for Name in pairs(self.ReleaseQueue) do
    _SP.MusicManager:Release(GetMusicKey(Name), "UIAudio:Close")
    INFO("panel", "Release %s top=%s", Name, tostring(self:_GetTopName()))
  end
  self.ReleaseQueue = {}
end

function UIAudioManager:SetDebug(Category, bEnable)
  bEnable = bEnable and true or false
  if "flow" == Category or "all" == Category then
    DEBUG_FLOW = bEnable
  end
  if "switch" == Category or "all" == Category then
    DEBUG_SWITCH = bEnable
  end
  INFO("debug", "SetDebug %s=%s flow=%s switch=%s", tostring(Category), tostring(bEnable), tostring(DEBUG_FLOW), tostring(DEBUG_SWITCH))
end

function UIAudioManager:_LogWidgetFlow(Action, Name, Controller)
  if not DEBUG_FLOW then
    return
  end
  local SystemFunctionType = Controller and Controller.SystemFunctionType
  local Config = _SP.SystemFunctionController.Config
  local SystemName = SystemFunctionType and Config and Config.SystemID2Name and Config.SystemID2Name[SystemFunctionType]
  DBG("flow", "%s %s sft=%s configured=%s switching=%s top=%s", Action, tostring(Name), tostring(SystemName or SystemFunctionType), tostring(PanelConfig[tostring(Name)] ~= nil), tostring(_SP.SystemFunctionController:IsMutexOrBackgroundSwitching()), tostring(self:_GetTopName()))
end

function UIAudioManager:_BindSwitchFlowLog()
  local Module = _SP.SystemFunctionController:GetModule(true)
  if Module == (self.SwitchLogModuleRef and self.SwitchLogModuleRef.Module) then
    return
  end
  self.SwitchLogModuleRef = setmetatable({Module = Module}, {__mode = "v"})
  if nil ~= Module then
    Module:RegisterSwitchStartDelegate(self, self._OnSwitchStartFlow)
    Module:RegisterSwitchFinishDelegate(self, self._OnSwitchFinishFlow)
  end
end

function UIAudioManager:_OnSwitchStartFlow(GroupFrom, GroupTo)
  if not DEBUG_SWITCH then
    return
  end
  DBG("switch", "SwitchStart %s(%s) -> %s(%s)", tostring(GroupFrom), self:_GetGroupCategoryName(GroupFrom), tostring(GroupTo), self:_GetGroupCategoryName(GroupTo))
end

function UIAudioManager:_OnSwitchFinishFlow(GroupFrom, GroupTo, Result)
  DBG("switch", "SwitchFinish %s -> %s result=%s", tostring(GroupFrom), tostring(GroupTo), tostring(Result))
end

function UIAudioManager:_GetGroupCategoryName(Group)
  if nil == Group then
    return "-"
  end
  local Category = _SP.SystemFunctionController:GetSystemFunctionGroupCategory(Group)
  local Categories = _SP.SystemFunctionController.Config.GroupCategory or {}
  for Name, Value in pairs(Categories) do
    if Value == Category then
      return Name
    end
  end
  return tostring(Category)
end

function UIAudioManager:Dump()
  local Released = {}
  for Name in pairs(self.ReleaseQueue) do
    table.insert(Released, Name)
  end
  INFO("dump", "lockTicks=%d releaseQueue=[%s] flow=%s switch=%s", self.SwitchLockTicks, table.concat(Released, ","), tostring(DEBUG_FLOW), tostring(DEBUG_SWITCH))
  for Index = #self.OpenedPanels, 1, -1 do
    local Panel = self.OpenedPanels[Index]
    INFO("dump", "%s music=%s detail=%s", Panel.Name, PrintEvents(Panel.Music), PrintEvents(Panel.Detail))
  end
end

return UIAudioManager
