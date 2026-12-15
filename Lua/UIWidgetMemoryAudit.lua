local UIWidgetMemoryAudit = {}

local function ToBool(value, defaultValue)
  if nil == value or "" == value then
    return defaultValue
  end
  if type(value) == "boolean" then
    return value
  end
  local text = string.lower(tostring(value))
  if "true" == text or "1" == text or "yes" == text or "on" == text then
    return true
  end
  if "false" == text or "0" == text or "no" == text or "off" == text then
    return false
  end
  return defaultValue
end

local function ToNumber(value, defaultValue)
  local numberValue = tonumber(value)
  if nil == numberValue then
    return defaultValue
  end
  return numberValue
end

local function IsValidText(value)
  return nil ~= value and tostring(value) ~= ""
end

local function SanitizeLabel(value)
  local text = tostring(value or "Unknown")
  text = string.gsub(text, "[^%w_%.%-]+", "_")
  if string.len(text) > 96 then
    text = string.sub(text, string.len(text) - 95)
  end
  if "" == text then
    text = "Unknown"
  end
  return text
end

local function ExtractObjectName(path)
  local text = tostring(path or "")
  local objectName = string.match(text, "%.([^%.]+)$")
  if nil ~= objectName and "" ~= objectName then
    return objectName
  end
  objectName = string.match(text, "([^/]+)$")
  return objectName or text
end

local function SafeCall(name, func)
  local ok, result = pcall(func)
  if not ok then
    if _SP and _SP.Logger then
      _SP.Logger.LogWarn("[UIWidgetMemoryAudit] %s failed: %s", tostring(name), tostring(result))
    end
    return false, nil
  end
  return true, result
end

function UIWidgetMemoryAudit:OnConstruct()
  self.NextRecordID = 0
  self.ActiveRecords = {}
  self.ActiveRecordCount = 0
  self.ControllerRecordMap = {}
  self.PendingStopSeconds = nil
  self.bMonitorRunning = false
  self.LastManifestPath = nil
  self:RefreshConfig(nil)
end

function UIWidgetMemoryAudit:OnInitialize(Config)
  self:RefreshConfig(Config)
end

function UIWidgetMemoryAudit:OnUnInitialize()
  self.ActiveRecords = {}
  self.ActiveRecordCount = 0
  self.ControllerRecordMap = {}
  self.PendingStopSeconds = nil
  self:StopNativeMonitor("UnInitialize")
end

function UIWidgetMemoryAudit:GetIniValue(Key)
  if _SP == nil or nil == _SP.CPPUtil or nil == _SP.CPPUtil.GetIniInfo then
    return nil
  end
  local ok, result = SafeCall("GetIniInfo." .. tostring(Key), function()
    return _SP.CPPUtil.GetIniInfo("GMDebug.ini", "WidgetMemoryAudit", Key)
  end)
  if true ~= ok then
    return nil
  end
  return result
end

function UIWidgetMemoryAudit:RefreshConfig(Config)
  local cfg = Config
  if nil == cfg and nil ~= _SP and nil ~= _SP.UIManager and nil ~= _SP.UIManager.UIManagerConfig then
    cfg = _SP.UIManager.UIManagerConfig.WidgetMemoryAudit
  end
  cfg = cfg or {}
  self.bEnabled = ToBool(self:GetIniValue("AutoMonitor"), ToBool(cfg.bAutoMonitor, false))
  self.bTraceUILoader = ToBool(self:GetIniValue("TraceUILoader"), ToBool(cfg.bTraceUILoader, true))
  self.bTraceWidgetLifecycle = ToBool(self:GetIniValue("TraceWidgetLifecycle"), ToBool(cfg.bTraceWidgetLifecycle, true))
  self.bTraceSceneWidget = ToBool(self:GetIniValue("TraceSceneWidget"), ToBool(cfg.bTraceSceneWidget, true))
  self.bTracePool = ToBool(self:GetIniValue("TracePool"), ToBool(cfg.bTracePool, true))
  self.bMonitorWidgetOpen = ToBool(self:GetIniValue("MonitorWidgetOpen"), ToBool(cfg.bMonitorWidgetOpen, false))
  self.bUseNativeLibrary = ToBool(self:GetIniValue("UseNativeLibrary"), ToBool(cfg.bUseNativeLibrary, true))
  self.bUseConsoleFallback = ToBool(self:GetIniValue("UseConsoleFallback"), ToBool(cfg.bUseConsoleFallback, true))
  self.bVerboseLog = ToBool(self:GetIniValue("VerboseLog"), ToBool(cfg.bVerboseLog, true))
  self.IntervalSeconds = ToNumber(self:GetIniValue("IntervalSeconds"), ToNumber(cfg.IntervalSeconds, 0.5))
  self.MinTotalMB = ToNumber(self:GetIniValue("MinTotalMB"), ToNumber(cfg.MinTotalMB, 0.0))
  self.StopDelaySeconds = ToNumber(self:GetIniValue("StopDelaySeconds"), ToNumber(cfg.StopDelaySeconds, 1.0))
  self.MaxSessionSeconds = ToNumber(self:GetIniValue("MaxSessionSeconds"), ToNumber(cfg.MaxSessionSeconds, 30.0))
  self.OutputDirectory = self:GetIniValue("OutputDirectory")
  if not IsValidText(self.OutputDirectory) then
    self.OutputDirectory = cfg.OutputDirectory or ""
  end
end

function UIWidgetMemoryAudit:IsEnabled()
  return self.bEnabled == true
end

function UIWidgetMemoryAudit:SetEnabled(bEnabled)
  self.bEnabled = true == bEnabled
  self:Log("Auto monitor enabled=%s", tostring(self.bEnabled))
  if self.bEnabled ~= true then
    self.ActiveRecords = {}
    self.ActiveRecordCount = 0
    self.ControllerRecordMap = {}
    self.PendingStopSeconds = nil
    self:StopNativeMonitor("Disabled")
  end
end

function UIWidgetMemoryAudit:GetLastManifestPath()
  return self.LastManifestPath
end

function UIWidgetMemoryAudit:Log(...)
  if self.bVerboseLog == true and _SP ~= nil and nil ~= _SP.Logger then
    _SP.Logger.LogWithGFrameNumber("[UIWidgetMemoryAudit] " .. string.format(...))
  end
end

function UIWidgetMemoryAudit:BuildRecordLabel(Source, Tag, WidgetInfoTbl)
  local firstAsset
  if type(WidgetInfoTbl) == "table" then
    for i = 1, #WidgetInfoTbl do
      if nil ~= WidgetInfoTbl[i] and IsValidText(WidgetInfoTbl[i].WidgetPath) then
        firstAsset = WidgetInfoTbl[i].WidgetPath
        break
      end
    end
  end
  local countText = "0"
  if type(WidgetInfoTbl) == "table" then
    countText = tostring(#WidgetInfoTbl)
  end
  return SanitizeLabel(string.format("LuaUI_%s_%s_%s_n%s", tostring(Source or "Unknown"), tostring(Tag or "NoTag"), ExtractObjectName(firstAsset or "NoAsset"), countText))
end

function UIWidgetMemoryAudit:StartNativeMonitor(Label)
  if self.bMonitorRunning == true then
    return true
  end
  local finalLabel = SanitizeLabel(Label)
  local library = UE and UE.UWidgetMemoryAuditLibrary or nil
  if true == self.bUseNativeLibrary and nil ~= library and nil ~= library.StartRuntimeLoadMonitor then
    local ok, result = SafeCall("StartRuntimeLoadMonitor", function()
      return library.StartRuntimeLoadMonitor(finalLabel, self.OutputDirectory or "", self.IntervalSeconds or 0.5, self.MinTotalMB or 0.0)
    end)
    if true == ok and true == result then
      self.bMonitorRunning = true
      self:Log("native monitor started label=%s", finalLabel)
      return true
    end
    if true == ok then
      self:Log("native monitor did not start label=%s", finalLabel)
      return false
    end
  end
  if true == self.bUseConsoleFallback and nil ~= _SP and nil ~= _SP.CPPUtil and nil ~= _SP.CPPUtil.ExecuteConsoleCommand then
    local command
    if IsValidText(self.OutputDirectory) then
      command = string.format("WidgetMem.Monitor.Start %s %s %.3f %.3f", finalLabel, tostring(self.OutputDirectory), self.IntervalSeconds or 0.5, self.MinTotalMB or 0.0)
    else
      command = string.format("WidgetMem.Monitor.Start %s", finalLabel)
    end
    _SP.CPPUtil.ExecuteConsoleCommand(command)
    self.bMonitorRunning = true
    self:Log("native monitor start command=%s", command)
    return true
  end
  self:Log("native monitor unavailable label=%s", finalLabel)
  return false
end

function UIWidgetMemoryAudit:StopNativeMonitor(Reason)
  if self.bMonitorRunning ~= true then
    return nil
  end
  local manifestPath
  local library = UE and UE.UWidgetMemoryAuditLibrary or nil
  if true == self.bUseNativeLibrary and nil ~= library and nil ~= library.StopRuntimeLoadMonitor then
    local ok, result = SafeCall("StopRuntimeLoadMonitor", function()
      return library.StopRuntimeLoadMonitor()
    end)
    if true == ok then
      manifestPath = result
    end
  elseif true == self.bUseConsoleFallback and nil ~= _SP and nil ~= _SP.CPPUtil and nil ~= _SP.CPPUtil.ExecuteConsoleCommand then
    _SP.CPPUtil.ExecuteConsoleCommand("WidgetMem.Monitor.Stop")
  end
  self.bMonitorRunning = false
  self.PendingStopSeconds = nil
  if IsValidText(manifestPath) then
    self.LastManifestPath = manifestPath
  end
  self:Log("native monitor stopped reason=%s manifest=%s", tostring(Reason), tostring(manifestPath))
  return manifestPath
end

function UIWidgetMemoryAudit:BeginTrace(Source, Tag, WidgetInfoTbl)
  if self:IsEnabled() ~= true then
    return nil
  end
  self.NextRecordID = self.NextRecordID + 1
  local recordID = self.NextRecordID
  local label = self:BuildRecordLabel(Source, Tag, WidgetInfoTbl)
  local assetPaths = {}
  if type(WidgetInfoTbl) == "table" then
    for i = 1, #WidgetInfoTbl do
      local info = WidgetInfoTbl[i]
      if nil ~= info and IsValidText(info.WidgetPath) then
        assetPaths[#assetPaths + 1] = info.WidgetPath
      end
    end
  end
  self.ActiveRecords[recordID] = {
    RecordID = recordID,
    Source = Source,
    Tag = Tag,
    Label = label,
    AssetPaths = assetPaths,
    Elapsed = 0
  }
  self.ActiveRecordCount = self.ActiveRecordCount + 1
  self.PendingStopSeconds = nil
  self:StartNativeMonitor(label)
  self:Log("begin record=%s source=%s tag=%s assets=%s", tostring(recordID), tostring(Source), tostring(Tag), tostring(#assetPaths))
  return recordID
end

function UIWidgetMemoryAudit:EndTrace(RecordID, Reason)
  if nil == RecordID or nil == self.ActiveRecords[RecordID] then
    return
  end
  local record = self.ActiveRecords[RecordID]
  self.ActiveRecords[RecordID] = nil
  self.ActiveRecordCount = math.max(0, self.ActiveRecordCount - 1)
  self:Log("end record=%s source=%s reason=%s active=%s", tostring(RecordID), tostring(record.Source), tostring(Reason), tostring(self.ActiveRecordCount))
  if self.ActiveRecordCount <= 0 then
    self.PendingStopSeconds = math.max(0.0, self.StopDelaySeconds or 0.0)
  end
end

function UIWidgetMemoryAudit:OnCoreTick(DeltaTime)
  if self:IsEnabled() ~= true then
    return
  end
  local timeoutRecords = {}
  for recordID, record in pairs(self.ActiveRecords) do
    record.Elapsed = (record.Elapsed or 0) + DeltaTime
    if self.MaxSessionSeconds ~= nil and self.MaxSessionSeconds > 0 and record.Elapsed >= self.MaxSessionSeconds then
      timeoutRecords[#timeoutRecords + 1] = recordID
    end
  end
  for i = 1, #timeoutRecords do
    self:EndTrace(timeoutRecords[i], "Timeout")
  end
  if nil ~= self.PendingStopSeconds and self.ActiveRecordCount <= 0 then
    self.PendingStopSeconds = self.PendingStopSeconds - DeltaTime
    if self.PendingStopSeconds <= 0 then
      self:StopNativeMonitor("Idle")
    end
  end
end

function UIWidgetMemoryAudit:BeginUILoad(Source, Tag, WidgetInfoTbl)
  if self.bTraceUILoader ~= true then
    return nil
  end
  return self:BeginTrace(Source, Tag, WidgetInfoTbl)
end

function UIWidgetMemoryAudit:MarkUILoaded(RecordID, Reason)
  if nil ~= RecordID and nil ~= self.ActiveRecords[RecordID] then
    self.ActiveRecords[RecordID].bLoaded = true
    self:Log("loaded record=%s reason=%s", tostring(RecordID), tostring(Reason))
  end
end

function UIWidgetMemoryAudit:MarkUserWidgetCreateRequested(RecordID, ControllerID, LoadingHandleID, WidgetInfo)
  if nil == RecordID then
    return
  end
  self.ControllerRecordMap[ControllerID] = {
    RecordID = RecordID,
    LoadingHandleID = LoadingHandleID,
    WidgetPath = WidgetInfo and WidgetInfo.WidgetPath or nil,
    WidgetName = WidgetInfo and WidgetInfo.WidgetName or nil
  }
  self:Log("create request record=%s controller=%s path=%s", tostring(RecordID), tostring(ControllerID), tostring(WidgetInfo and WidgetInfo.WidgetPath))
end

function UIWidgetMemoryAudit:MarkUserWidgetCreateFinished(RecordID, ControllerIDList)
  if nil == RecordID then
    return
  end
  if type(ControllerIDList) == "table" then
    for i = 1, #ControllerIDList do
      local controllerID = ControllerIDList[i]
      if nil ~= self.ControllerRecordMap[controllerID] then
        self.ControllerRecordMap[controllerID].bCreated = true
      end
    end
  end
  self:EndTrace(RecordID, "UserWidgetCreated")
end

function UIWidgetMemoryAudit:MarkUIAssetRelease(AssetLoadHandle, Path)
  if self:IsEnabled() ~= true or true ~= self.bTraceUILoader then
    return
  end
  self:Log("release asset handle=%s path=%s", tostring(AssetLoadHandle), tostring(Path))
end

function UIWidgetMemoryAudit:BeginSceneWidgetLoad(ViewModelName, WidgetPath, ActorID)
  if self.bTraceSceneWidget ~= true then
    return nil
  end
  return self:BeginTrace("UIManager.SceneWidget", tostring(ViewModelName or ActorID), {
    {WidgetPath = WidgetPath}
  })
end

function UIWidgetMemoryAudit:EndSceneWidgetLoad(RecordID, ActorID, WidgetPath)
  self:Log("scene widget created record=%s actor=%s path=%s", tostring(RecordID), tostring(ActorID), tostring(WidgetPath))
  self:EndTrace(RecordID, "SceneWidgetCreated")
end

function UIWidgetMemoryAudit:BeginUIPoolLoad(AssetPath, Count)
  if self.bTracePool ~= true then
    return nil
  end
  return self:BeginTrace("UIManager.UIPool", tostring(Count or 0), {
    {WidgetPath = AssetPath}
  })
end

function UIWidgetMemoryAudit:EndUIPoolLoad(RecordID, DelegateID, AssetPath)
  self:Log("pool created record=%s delegate=%s path=%s", tostring(RecordID), tostring(DelegateID), tostring(AssetPath))
  self:EndTrace(RecordID, "UIPoolCreated")
end

function UIWidgetMemoryAudit:OnWidgetCreated(Widget, ControllerID, ViewModelID, WindowLayer)
  if self:IsEnabled() ~= true or true ~= self.bTraceWidgetLifecycle then
    return
  end
  local info = self.ControllerRecordMap[ControllerID]
  if nil ~= info then
    info.ViewModelID = ViewModelID
    info.WindowLayer = WindowLayer
    info.Widget = Widget
  end
  self:Log("widget created controller=%s vm=%s layer=%s path=%s", tostring(ControllerID), tostring(ViewModelID), tostring(WindowLayer), tostring(info and info.WidgetPath))
end

function UIWidgetMemoryAudit:OnWidgetOpened(ControllerID, WidgetPath)
  if self:IsEnabled() ~= true or true ~= self.bTraceWidgetLifecycle then
    return
  end
  self:Log("widget opened controller=%s path=%s", tostring(ControllerID), tostring(WidgetPath))
  if true == self.bMonitorWidgetOpen then
    local recordID = self:BeginTrace("UIManager.WidgetOpened", tostring(ControllerID), {
      {WidgetPath = WidgetPath}
    })
    self:EndTrace(recordID, "WidgetOpened")
  end
end

function UIWidgetMemoryAudit:OnWidgetClosed(ControllerID, bExitFromKey)
  if self:IsEnabled() ~= true or true ~= self.bTraceWidgetLifecycle then
    return
  end
  self:Log("widget closed controller=%s exitFromKey=%s", tostring(ControllerID), tostring(bExitFromKey))
end

function UIWidgetMemoryAudit:OnWidgetDestroyed(ControllerID)
  if self:IsEnabled() ~= true or true ~= self.bTraceWidgetLifecycle then
    return
  end
  self.ControllerRecordMap[ControllerID] = nil
  self:Log("widget destroyed controller=%s", tostring(ControllerID))
end

return UIWidgetMemoryAudit
