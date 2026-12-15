local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local ResultPresentation = require("Module/CommonSubModule/SubModule_QAGM/QAGMResultPresentation")
local Content = {}
local COLUMN_GAP, ROW_GAP, SCROLLBAR_WIDTH = 24, 16, 8

local function GetScrollbarWidth(compact)
  if true ~= compact then
    return SCROLLBAR_WIDTH
  end
  local cppUtil = _SP and _SP.CPPUtil
  if nil ~= cppUtil and type(cppUtil.IsMobilePlatform) == "function" then
    local ok, isMobile = pcall(cppUtil.IsMobilePlatform)
    if ok and true == isMobile then
      return SCROLLBAR_WIDTH * 2
    end
  end
  return SCROLLBAR_WIDTH
end

local TWO_COLUMN_MIN_CONTENT_WIDTH = 960
local SNAP_QUIET_SECONDS, SNAP_LIMIT_SECONDS = 0.18, 3
local CARD_MIN_HEIGHT, CARD_MAX_HEIGHT = 144, 360
local COMPACT_CARD_MIN_HEIGHT = 300
local STATE_REFRESH_BATCH_SIZE = 8
local CancelStateRefresh, CancelStructureRefresh

local function ScheduleStructureRefresh(owner, preview, state)
  if nil == owner or nil == preview or nil == state then
    return nil
  end
  local generation, mode = preview.Generation, preview.MountedMode
  local pending = owner.QAGMStructureRefresh
  if nil ~= pending and pending.Preview == preview and pending.State == state and pending.Generation == generation and pending.Mode == mode then
    return Support.Result(true, "Deferred", "QAGM structure refresh already scheduled")
  end
  if nil ~= pending and nil ~= CancelStructureRefresh and not CancelStructureRefresh(owner) then
    return Support.Result(false, "CleanupFailed", "QAGM previous structure refresh cleanup failed")
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    Content.SaveScroll(owner)
    if "function" == type(owner.BuildExamplePreview) then
      return owner:BuildExamplePreview({
        Snapshot = preview.Catalog,
        CategoryKey = state:GetNavigation(),
        TabKey = state:GetTab(),
        Mode = mode
      })
    end
    return nil
  end
  local task = {
    Owner = owner,
    Preview = preview,
    State = state,
    Generation = generation,
    Mode = mode,
    Cancelled = false
  }
  owner.QAGMStructureRefresh = task
  task.TickHandle = ticker:RegisterLuaCoreTick(task, function(current)
    if owner.QAGMStructureRefresh ~= current then
      return
    end
    if current.Cancelled then
      CancelStructureRefresh(owner)
      return
    end
    if not CancelStructureRefresh(owner) then
      return
    end
    if not (owner.ExamplePreview == current.Preview and current.Preview.Mounted) or current.Preview.Generation ~= current.Generation or current.Preview.MountedMode ~= current.Mode or (not owner.ProductionState and owner.ExamplePreview and owner.ExamplePreview.State) ~= current.State then
      return
    end
    Content.SaveScroll(owner)
    if type(owner.BuildExamplePreview) == "function" then
      owner:BuildExamplePreview({
        Snapshot = current.Preview.Catalog,
        CategoryKey = current.State:GetNavigation(),
        TabKey = current.State:GetTab(),
        Mode = current.Mode
      })
    end
  end)
  if nil == task.TickHandle then
    owner.QAGMStructureRefresh = nil
    return nil
  end
  return Support.Result(true, "Deferred", "QAGM structure refresh scheduled")
end

local function Metric(owner, name, amount)
  owner.ContentMetrics = owner.ContentMetrics or {}
  owner.ContentMetrics[name] = (owner.ContentMetrics[name] or 0) + (amount or 1)
end

local function Registry(owner)
  return (not owner.ExamplePreview or not owner.ExamplePreview.Registry) and owner.GetQAGMSystem and owner:GetQAGMSystem("QAGMMacroRegistry")
end

local function State(owner)
  return not owner.ProductionState and owner.ExamplePreview and owner.ExamplePreview.State
end

local function Finite(value)
  return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function LocalSize(widget)
  if not Support.IsWidgetValid(widget) then
    return 0, 0
  end
  local size = UE.USlateBlueprintLibrary.GetLocalSize(widget:GetCachedGeometry())
  return size.X, size.Y
end

local function Diagnose(owner, message)
  owner.ContentDiagnostic = tostring(message)
  local registry = Registry(owner)
  if registry and registry.AddDiagnostic then
    registry:AddDiagnostic(owner.ContentDiagnostic)
  end
end

local function Current(owner, resources)
  local preview = owner.ExamplePreview
  return nil ~= resources and owner.QAGMContentLayout == resources and preview == resources.Preview and preview.Mounted == true and preview.Generation == resources.Generation and preview.MountedMode == resources.Mode and Registry(owner):GetMountedContentBox(resources.Host) == resources.Scroll
end

local function StopSnap(owner, resources)
  if resources and resources.TickHandle ~= nil then
    local handle = resources.TickHandle
    local ok, result = pcall(function()
      local unregistered = _SP.LuaCoreTicker:UnRegisterLuaCoreTick(handle)
      return unregistered
    end)
    if not ok or false == result then
      Diagnose(owner, ok and "QAGM snap ticker unregister rejected" or result)
      return false
    end
    resources.TickHandle = nil
    Metric(owner, "ActiveSnapTickers", -1)
  end
  return true
end

local function Release(owner, resources)
  if nil == resources then
    return
  end
  local released = StopSnap(owner, resources)
  if nil ~= resources.ScrollHandle then
    local ok, result = pcall(function()
      return _SP.DelegateEntry:UnRegisterCppMulticastDelegate(resources.ScrollHandle)
    end)
    if ok and false ~= result then
      resources.ScrollHandle = nil
      Metric(owner, "ActiveScrollDelegates", -1)
    else
      Diagnose(owner, ok and "QAGM scroll delegate unregister rejected" or result)
      released = false
    end
  end
  owner.PendingContentReleases = owner.PendingContentReleases or {}
  owner.PendingContentReleases[resources] = not released or nil
end

local function RetryRelease(owner)
  local pending = {}
  for resources in pairs(owner.PendingContentReleases or {}) do
    pending[#pending + 1] = resources
  end
  for _, resources in ipairs(pending) do
    Release(owner, resources)
  end
end

local function CardTop(resources, index)
  if resources.Mode == "compact" then
    return (index - 1) * resources.PageHeight
  end
  local card = resources.Cards[index]
  if nil == card or not Support.IsWidgetValid(card.widget) then
    return nil
  end
  local width, height = LocalSize(card.widget)
  if width <= 0 or height <= 0 then
    return nil
  end
  local absolute = UE.USlateBlueprintLibrary.LocalToAbsolute(card.widget:GetCachedGeometry(), UE.FVector2D(0, 0))
  local localPosition = UE.USlateBlueprintLibrary.AbsoluteToLocal(resources.Scroll:GetCachedGeometry(), absolute)
  return localPosition.Y + resources.Scroll:GetScrollOffset()
end

local function AnchorIndex(owner, resources)
  local anchor = resources.SearchQuery and owner.QAGMCommandAnchor or owner.QAGMBrowseCommandAnchor
  if anchor and anchor.ViewKey == resources.ViewKey then
    for index, card in ipairs(resources.Cards) do
      if card.params.gmKey == anchor.CommandKey then
        return index
      end
    end
    return math.min(math.max(anchor.Index or 1, 1), math.max(#resources.Cards, 1))
  end
  return 1
end

local function SetAnchor(owner, resources, index)
  local card = resources.Cards[index]
  owner.QAGMCommandAnchor = {
    TabKey = resources.TabKey,
    Index = index,
    ViewKey = resources.ViewKey,
    CommandKey = card and card.params.gmKey or nil
  }
  if not resources.SearchQuery then
    owner.QAGMBrowseCommandAnchor = owner.QAGMCommandAnchor
  end
  resources.AnchorIndex = index
end

local function SetOffset(resources, offset)
  resources.ApplyingOffset = true
  resources.Scroll:EndInertialScrolling()
  resources.Scroll:SetScrollOffset(math.max(offset, 0))
  resources.ApplyingOffset = false
end

local function NeedsIntraCardScroll(resources)
  return resources.Mode == "compact" and resources.PageHeight ~= nil and nil ~= resources.Height and resources.PageHeight > resources.Height + 0.1
end

function Content.SaveScroll(owner)
  local resources = owner.QAGMContentLayout
  if not Current(owner, resources) or 0 == #resources.Cards then
    return
  end
  if not resources.UserScrolled and resources.AnchorIndex ~= nil then
    SetAnchor(owner, resources, resources.AnchorIndex)
    return
  end
  local offset = resources.Scroll:GetScrollOffset()
  if not Finite(offset) then
    return
  end
  local index = 1
  if resources.Mode == "compact" and resources.PageHeight and resources.PageHeight > 0 then
    local rounding = NeedsIntraCardScroll(resources) and 0 or 0.5
    index = math.floor(math.max(offset, 0) / resources.PageHeight + rounding) + 1
  else
    for candidate = 1, #resources.Cards do
      local top = CardTop(resources, candidate)
      if nil ~= top and top <= offset + 1 and (1 == candidate or top > (CardTop(resources, index) or -1) + 1) then
        index = candidate
      end
    end
  end
  SetAnchor(owner, resources, math.min(index, #resources.Cards))
end

local function OnScroll(owner, resources, offset)
  if not Current(owner, resources) or resources.ApplyingOffset or not Finite(offset) then
    return
  end
  resources.UserScrolled = true
  resources.LastOffset, resources.Quiet = offset, 0
  if NeedsIntraCardScroll(resources) then
    StopSnap(owner, resources)
    Content.SaveScroll(owner)
    return
  end
  if resources.Mode ~= "compact" or resources.TickHandle ~= nil or 0 == #resources.Cards then
    return
  end
  resources.Age = 0
  if nil == _SP.LuaCoreTicker then
    Diagnose(owner, "QAGM scroll snap ticker is unavailable")
    return
  end
  local handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(resources, function(current, deltaTime)
    if not Current(owner, current) or NeedsIntraCardScroll(current) then
      StopSnap(owner, current)
      return
    end
    Metric(owner, "SnapTicks")
    local elapsed = math.max(tonumber(deltaTime) or 0, 0)
    current.Age = current.Age + elapsed
    local value = current.Scroll:GetScrollOffset()
    if not Finite(value) then
      StopSnap(owner, current)
      return
    end
    if math.abs(value - current.LastOffset) > 0.1 then
      current.Quiet = 0
    else
      current.Quiet = current.Quiet + elapsed
    end
    current.LastOffset = value
    local captured = type(current.Scroll.HasMouseCapture) == "function" and current.Scroll:HasMouseCapture()
    if current.Quiet >= SNAP_QUIET_SECONDS and not captured and current.PageHeight and current.PageHeight > 0 then
      Content.SaveScroll(owner)
      SetOffset(current, (current.AnchorIndex - 1) * current.PageHeight)
      current.UserScrolled = false
      StopSnap(owner, current)
    elseif current.Age >= SNAP_LIMIT_SECONDS then
      StopSnap(owner, current)
    end
  end)
  resources.TickHandle = handle
  if nil ~= handle then
    Metric(owner, "ActiveSnapTickers")
  else
    Diagnose(owner, "QAGM scroll snap ticker registration failed")
  end
end

local function SameRoots(left, right)
  if left == right then
    return true
  end
  if type(left) ~= "table" or type(right) ~= "table" or #left ~= #right then
    return false
  end
  for index, node in ipairs(left) do
    if node ~= right[index] then
      return false
    end
  end
  return true
end

local function Bind(owner, preview, host, scroll, nodes)
  local previous = owner.QAGMContentLayout
  if previous and previous.Scroll == scroll and previous.Generation == preview.Generation and previous.Host == host and previous.Mode == preview.MountedMode and previous.PoolRevision == (preview.CardPoolRevision or 0) then
    return previous
  end
  Release(owner, previous)
  local resources = {
    Preview = preview,
    Generation = preview.Generation,
    Host = host,
    Scroll = scroll,
    Mode = preview.MountedMode,
    TabKey = preview.CurrentTabKey,
    Cards = {},
    Grids = {},
    Nodes = nodes,
    PoolRevision = preview.CardPoolRevision or 0
  }
  resources.SearchQuery = preview.CurrentSearchQuery
  resources.ViewKey = preview.CurrentSearchQuery and "search:" .. preview.CurrentSearchQuery .. ":page=" .. tostring(preview.CurrentSearchPage or 1) or tostring(preview.CurrentCategoryKey) .. "/" .. tostring(preview.CurrentTabKey)
  owner.QAGMContentLayout = resources
  local applied = owner.QAGMContentGeometryCache and owner.QAGMContentGeometryCache[scroll]
  local sameGeometry = applied and applied.Host == host and applied.Mode == resources.Mode and SameRoots(applied.Nodes, nodes)
  if sameGeometry then
    resources.Width, resources.Height = applied.Width, applied.Height
    resources.CardWidth, resources.PageHeight = applied.CardWidth, applied.PageHeight
  end
  if sameGeometry and applied.PoolRevision == resources.PoolRevision then
    resources.Cards, resources.Grids = applied.Cards, applied.Grids
  else
    Tree.Visit(nodes, function(node)
      if node.params and node.params.qagmCard and node.params.gmKey ~= nil then
        resources.Cards[#resources.Cards + 1] = node
      end
      if node.type == "wrapbox" and node.params and node.params.role == "command_grid" then
        resources.Grids[#resources.Grids + 1] = node
      end
    end)
    resources.TextPolicyPending = true == sameGeometry
  end
  if sameGeometry then
    resources.AnchorPending = AnchorIndex(owner, resources)
    SetAnchor(owner, resources, resources.AnchorPending)
  end
  local delegate = _SP.DelegateEntry
  if delegate and scroll.OnUserScrolled then
    resources.ScrollHandle = delegate:RegisterMulticastCPPDelegate(scroll.OnUserScrolled, resources, function(current, _, offset)
      OnScroll(owner, current, offset)
    end)
    if resources.ScrollHandle ~= nil then
      Metric(owner, "ActiveScrollDelegates")
    else
      Diagnose(owner, "QAGM OnUserScrolled binding failed")
    end
  else
    Diagnose(owner, "QAGM OnUserScrolled delegate is unavailable")
  end
  local scrollbarWidth = GetScrollbarWidth(resources.Mode == "compact")
  scroll:SetScrollbarThickness(UE.FVector2D(scrollbarWidth, scrollbarWidth))
  scroll:SetScrollbarPadding(UE.FMargin())
  scroll:SetAllowOverscroll(false)
  if UE.EWidgetClipping then
    scroll:SetClipping(UE.EWidgetClipping.ClipToBounds)
  end
  return resources
end

local function ApplyTextPolicy(owner, resources, commandKey, layout)
  local state = State(owner)
  local font
  
  local function TooltipFont()
    if nil == font then
      font = Visuals.Font()
    end
    return font
  end
  
  for _, card in ipairs(resources.Cards) do
    local key = card.params.gmKey
    if nil == commandKey or key == commandKey then
      local command = state and state.Catalog and state.Catalog.CommandByKey and state.Catalog.CommandByKey[key] or card.params.command or {}
      local fullText = tostring(command.DisplayName or "") .. "\n" .. tostring(command.Description or "")
      Tree.Visit(card.childs, function(node)
        local role, widget = node.params and node.params.role, node.widget
        if "execute" == role then
          Visuals.SetTooltip(widget, fullText, TooltipFont)
        end
        if "continuous" == role and type(command.Trigger or command.trigger) == "table" then
          local triggerState = state and type(state.GetTriggerState) == "function" and state:GetTriggerState(key) or nil
          Visuals.SetTooltip(widget, ResultPresentation.BuildTriggerTooltip(command, triggerState), TooltipFont)
        end
        if "name" == role or "description" == role then
          Visuals.SetTooltip(widget, tostring(node.params.context or ""), TooltipFont)
          if layout then
            widget:SetAutoWrapText("description" == role)
            widget:SetTextOverflowPolicy(UE.ETextOverflowPolicy.Ellipsis)
            widget:SetClipping(UE.EWidgetClipping.ClipToBounds)
            if "description" == role then
              local compact = resources.Mode == "compact"
              local size = UE.FSlateChildSize()
              size.SizeRule = compact and UE.ESlateSizeRule.Fill or UE.ESlateSizeRule.Automatic
              size.Value = 1
              widget.Slot:SetSize(size)
              widget.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
            end
          end
        end
      end)
    end
  end
end

function Content.UpdateLayout(owner)
  RetryRelease(owner)
  local preview = owner.ExamplePreview
  if nil == preview or not preview.Mounted then
    return false
  end
  local registry = Registry(owner)
  local host = owner:GetModeHost(preview.MountedMode)
  local width, height = LocalSize(host)
  local compact = preview.MountedMode == "compact"
  local scrollbarWidth = GetScrollbarWidth(compact)
  if not (Finite(width) and Finite(height)) or width <= scrollbarWidth or height <= 0 then
    return false
  end
  local scroll = registry and registry:GetMountedContentBox(host)
  if not Support.IsWidgetValid(scroll) then
    return false
  end
  local existing = owner.QAGMContentLayout
  local nodes = Current(owner, existing) and existing.Nodes or registry:GetMountedNodes(host)
  local resources = Bind(owner, preview, host, scroll, nodes)
  Metric(owner, "LayoutPasses")
  local contentWidth = math.max(width - scrollbarWidth, 1)
  local columns = compact and 1 or contentWidth >= TWO_COLUMN_MIN_CONTENT_WIDTH and 2 or 1
  local cardWidth = math.max((contentWidth - COLUMN_GAP * (columns - 1)) / columns, 1)
  local geometryChanged = resources.Width ~= width or resources.Height ~= height
  local policyChanged = resources.TextPolicyPending == true
  local deferAnchor = false
  if geometryChanged then
    if nil ~= resources.Width then
      Content.SaveScroll(owner)
    end
    StopSnap(owner, resources)
    local index = AnchorIndex(owner, resources)
    resources.Width, resources.Height, resources.CardWidth = width, height, cardWidth
    resources.PageHeight = math.min(math.max(height, COMPACT_CARD_MIN_HEIGHT), CARD_MAX_HEIGHT)
    for _, grid in ipairs(resources.Grids) do
      grid.widget:SetInnerSlotPadding(UE.FVector2D(COLUMN_GAP, ROW_GAP))
    end
    for _, card in ipairs(resources.Cards) do
      card.widget:SetWidthOverride(cardWidth)
      card.widget:SetClipping(UE.EWidgetClipping.ClipToBounds)
      if compact then
        card.widget:SetHeightOverride(resources.PageHeight)
        card.widget:SetMinDesiredHeight(COMPACT_CARD_MIN_HEIGHT)
        card.widget:SetMaxDesiredHeight(CARD_MAX_HEIGHT)
      else
        card.widget:ClearHeightOverride()
        card.widget:SetMinDesiredHeight(math.max(card.params.minheight or CARD_MIN_HEIGHT, CARD_MIN_HEIGHT))
        card.widget:SetMaxDesiredHeight(math.max(card.params.maxheight or CARD_MAX_HEIGHT, CARD_MIN_HEIGHT))
      end
      Metric(owner, "GeometryWrites")
    end
    ApplyTextPolicy(owner, resources, nil, true)
    resources.AnchorPending = index
    SetAnchor(owner, resources, index)
    if owner.WidgetBP and type(owner.WidgetBP.ForceLayoutPrepass) == "function" then
      owner.WidgetBP:ForceLayoutPrepass()
    end
    deferAnchor = not compact and index > 1
  elseif policyChanged then
    ApplyTextPolicy(owner, resources, nil, false)
    if (resources.AnchorPending or 1) > 1 and owner.WidgetBP and type(owner.WidgetBP.ForceLayoutPrepass) == "function" then
      owner.WidgetBP:ForceLayoutPrepass()
    end
    deferAnchor = not compact and (resources.AnchorPending or 1) > 1
  end
  if geometryChanged or policyChanged then
    resources.TextPolicyPending = nil
    owner.QAGMContentGeometryCache = owner.QAGMContentGeometryCache or setmetatable({}, {__mode = "k"})
    owner.QAGMContentGeometryCache[scroll] = {
      Nodes = nodes,
      Cards = resources.Cards,
      Grids = resources.Grids,
      Host = host,
      Mode = resources.Mode,
      PoolRevision = resources.PoolRevision,
      Width = width,
      Height = height,
      CardWidth = cardWidth,
      PageHeight = resources.PageHeight
    }
  end
  if deferAnchor then
    return false
  end
  if nil ~= resources.AnchorPending then
    local index = resources.AnchorPending
    local offset = 1 == index and 0 or CardTop(resources, index)
    if nil == offset then
      return false
    end
    SetOffset(resources, offset)
    resources.AnchorPending, resources.UserScrolled = nil, false
  end
  return true
end

function Content.UpdateState(owner, change)
  local preview, state, registry = owner.ExamplePreview, State(owner), Registry(owner)
  if not (preview and preview.Mounted and state) or not registry then
    return Support.Result(true, "NotMounted", "QAGM content is not mounted")
  end
  local stateRevision = type(state.GetCommandStateRevision) == "function" and state:GetCommandStateRevision() or nil
  if nil ~= change and not CancelStateRefresh(owner) then
    return Support.Result(false, "CleanupFailed", "QAGM previous state refresh cleanup failed")
  end
  local command = change and change.CommandKey and state.Catalog and state.Catalog.CommandByKey and state.Catalog.CommandByKey[change.CommandKey]
  local commands
  if nil ~= command then
    commands = {command}
  elseif type(preview.CurrentCommands) == "table" then
    commands = preview.CurrentCommands
  else
    commands = state:GetVisibleCommands()
  end
  local host = owner:GetModeHost(preview.MountedMode)
  local resources = owner.QAGMContentLayout
  if nil ~= resources and resources.PoolRevision ~= (preview.CardPoolRevision or 0) then
    if not CancelStateRefresh(owner) then
      return Support.Result(false, "CleanupFailed", "QAGM card pool state refresh cleanup failed")
    end
    return Support.Result(true, "Deferred", "QAGM card pool binding is refreshing")
  end
  if nil == change and #commands > STATE_REFRESH_BATCH_SIZE then
    if not CancelStateRefresh(owner) then
      return Support.Result(false, "CleanupFailed", "QAGM previous state refresh cleanup failed")
    end
    local ticker = _SP.LuaCoreTicker
    if nil ~= ticker and "function" == type(ticker.RegisterLuaCoreTick) then
      local task = {
        Owner = owner,
        Preview = preview,
        State = state,
        Registry = registry,
        Host = host,
        Generation = preview.Generation,
        Mode = preview.MountedMode,
        StateRevision = stateRevision,
        Commands = commands,
        Index = 1,
        Cancelled = false
      }
      owner.QAGMStateRefresh = task
      task.TickHandle = ticker:RegisterLuaCoreTick(task, function(current)
        if owner.QAGMStateRefresh ~= current then
          return
        end
        if current.Cancelled then
          CancelStateRefresh(owner)
          return
        end
        if not (owner.ExamplePreview == current.Preview and current.Preview.Mounted) or current.Preview.Generation ~= current.Generation or current.Preview.MountedMode ~= current.Mode or State(owner) ~= current.State then
          CancelStateRefresh(owner)
          return
        end
        local processed = 0
        while current.Index <= #current.Commands and processed < STATE_REFRESH_BATCH_SIZE do
          local item = current.Commands[current.Index]
          current.Index = current.Index + 1
          processed = processed + 1
          local result = current.Registry:ApplyItemState(current.State:ApplyItemState(item), current.Host)
          if result.Accepted ~= true then
            if not CancelStateRefresh(owner) then
              return
            end
            if result.Code == "StructureChanged" and type(owner.BuildExamplePreview) == "function" then
              ScheduleStructureRefresh(owner, current.Preview, current.State)
            else
              Diagnose(owner, result.Message)
            end
            return
          end
        end
        if current.Index > #current.Commands then
          if "function" == type(current.Preview.MarkStateRefreshed) and (current.StateRevision == nil or "function" ~= type(current.State.GetCommandStateRevision) or current.State:GetCommandStateRevision() == current.StateRevision) then
            current.Preview:MarkStateRefreshed(current.StateRevision)
          end
          local resources = owner.QAGMContentLayout
          if Current(owner, resources) then
            ApplyTextPolicy(owner, resources, nil, false)
          end
          CancelStateRefresh(owner)
        end
      end)
      if task.TickHandle ~= nil then
        return Support.Result(true, "Deferred", "QAGM whole-tab state refresh scheduled")
      end
      owner.QAGMStateRefresh = nil
    end
  end
  for _, current in ipairs(commands) do
    local result = registry:ApplyItemState(state:ApplyItemState(current), host)
    if result.Accepted ~= true then
      if result.Code == "StructureChanged" and type(owner.BuildExamplePreview) == "function" then
        if not CancelStateRefresh(owner) then
          return Support.Result(false, "CleanupFailed", "QAGM state refresh cleanup failed")
        end
        return ScheduleStructureRefresh(owner, preview, state)
      end
      Diagnose(owner, result.Message)
      return result
    end
  end
  if "function" == type(preview.MarkStateRefreshed) and (nil == stateRevision or "function" ~= type(state.GetCommandStateRevision) or state:GetCommandStateRevision() == stateRevision) then
    preview:MarkStateRefreshed(stateRevision)
  end
  resources = owner.QAGMContentLayout
  if Current(owner, resources) then
    ApplyTextPolicy(owner, resources, command and command.Key or nil, false)
  end
  return Support.Result(true, "Updated", "QAGM content fields updated")
end

function CancelStructureRefresh(owner)
  local task = owner and owner.QAGMStructureRefresh
  if nil == task then
    return true
  end
  task.Cancelled = true
  local handle = task.TickHandle
  if nil ~= handle then
    local ticker = _SP.LuaCoreTicker
    local ok, result = false
    if nil ~= ticker and type(ticker.UnRegisterLuaCoreTick) == "function" then
      ok, result = pcall(function()
        local unregistered = ticker:UnRegisterLuaCoreTick(handle)
        return unregistered
      end)
    end
    if not ok or false == result then
      return false
    end
    task.TickHandle = nil
  end
  owner.QAGMStructureRefresh = nil
  return true
end

function CancelStateRefresh(owner)
  local task = owner and owner.QAGMStateRefresh
  if nil == task then
    return true
  end
  task.Cancelled = true
  local handle = task.TickHandle
  if nil ~= handle then
    local ticker = _SP.LuaCoreTicker
    local ok, result = false
    if nil ~= ticker and type(ticker.UnRegisterLuaCoreTick) == "function" then
      ok, result = pcall(function()
        local unregistered = ticker:UnRegisterLuaCoreTick(handle)
        return unregistered
      end)
    end
    if not ok or false == result then
      return false
    end
    task.TickHandle = nil
  end
  owner.QAGMStateRefresh = nil
  return true
end

function Content.Destroy(owner)
  RetryRelease(owner)
  CancelStructureRefresh(owner)
  CancelStateRefresh(owner)
  local resources = owner.QAGMContentLayout
  owner.QAGMContentLayout = nil
  Release(owner, resources)
  owner.QAGMCommandAnchor = nil
  owner.QAGMBrowseCommandAnchor = nil
  owner.QAGMContentGeometryCache = nil
end

function Content.Find(owner)
  return owner.ExamplePreview and owner.ExamplePreview.CurrentRegistration
end

function Content.Execute(owner, command, values)
  local state = State(owner)
  return state and state:DispatchEvent("execute", {
    CommandKey = command and command.Key,
    Values = values
  }) or Support.Result(false, "Unavailable", "QAGM production state is unavailable")
end

function Content.SetChecked(owner, command, checked)
  local state = State(owner)
  local event = command and type(command.Trigger or command.trigger) == "table" and "trigger_changed" or "continuous_changed"
  return state and state:DispatchEvent(event, {
    CommandKey = command and command.Key,
    Checked = true == checked
  }) or Support.Result(false, "Unavailable", "QAGM production state is unavailable")
end

return Content
