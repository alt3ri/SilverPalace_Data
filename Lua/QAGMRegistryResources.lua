local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local LayoutParser = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMLayoutParser")
local Resources = {}

function Resources.ReleaseParserResources(owner, handlers, content, acquired)
  local released = {}
  local remainingHandlers, remainingWidgets = {}, {}
  
  local function ReleaseHandle(handle)
    if nil == handle or released[handle] then
      return
    end
    released[handle] = true
    if nil ~= _SP.DelegateEntry and type(_SP.DelegateEntry.UnRegisterCppMulticastDelegate) == "function" then
      local ok, result = Support.GuardedCall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
      if not ok or false == result or type(result) == "table" and false == result.Accepted then
        owner:AddDiagnostic("QAGM delegate cleanup: " .. tostring(result))
        remainingHandlers[#remainingHandlers + 1] = handle
      end
    else
      remainingHandlers[#remainingHandlers + 1] = handle
    end
  end
  
  for _, handle in ipairs(acquired and acquired.Handlers or {}) do
    ReleaseHandle(handle)
  end
  for _, group in pairs(type(handlers) == "table" and handlers or {}) do
    if type(group) == "table" then
      for _, handle in pairs(group) do
        ReleaseHandle(handle)
      end
    else
      ReleaseHandle(group)
    end
  end
  local removed = {}
  
  local function Remove(widget)
    if nil == widget or removed[widget] then
      return
    end
    removed[widget] = true
    local ok, result = Support.GuardedCall(function()
      if Support.IsWidgetValid(widget) and type(widget.RemoveFromParent) == "function" then
        return widget:RemoveFromParent()
      end
      return true
    end)
    if not ok or false == result or type(result) == "table" and false == result.Accepted then
      owner:AddDiagnostic("QAGM widget cleanup: " .. tostring(result))
      remainingWidgets[#remainingWidgets + 1] = widget
    end
  end
  
  Remove(content)
  local widgets = acquired and acquired.Widgets or {}
  for index = #widgets, 1, -1 do
    Remove(widgets[index])
  end
  acquired = acquired or {}
  acquired.Widgets, acquired.Handlers = remainingWidgets, remainingHandlers
  return 0 == #remainingWidgets and 0 == #remainingHandlers, acquired
end

function Resources.PrepareParserLayout(owner, runtimeLayout)
  local errorMessage
  Tree.Visit(runtimeLayout.content, function(node)
    node.params = node.params or {}
    if node.type == "qagmcard" or node.params.contents ~= nil then
      errorMessage = "QAGM opaque node rejected: " .. tostring(node.path)
    end
    node.params.childs = node.childs
  end)
  if nil ~= errorMessage then
    return nil, errorMessage
  end
  return runtimeLayout
end

function Resources.ConfigureMountedSlot(owner, slot)
  if nil == slot or false == slot then
    return false, "PanelSlot\228\184\186\231\169\186"
  end
  return Support.GuardedCall(function()
    if type(slot.SetAnchors) == "function" then
      if "function" ~= type(slot.SetOffsets) or "function" ~= type(slot.SetAlignment) then
        error("CanvasPanelSlot\231\188\186\229\176\145\229\184\131\229\177\128\230\142\165\229\143\163")
      end
      local anchors = UE.FAnchors()
      anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 0), UE.FVector2D(1, 1)
      slot:SetAnchors(anchors)
      slot:SetOffsets(UE.FMargin(0, 0, 0, 0))
      if "function" == type(slot.SetAutoSize) then
        slot:SetAutoSize(false)
      end
      slot:SetAlignment(UE.FVector2D(0, 0))
    else
      if "function" ~= type(slot.SetHorizontalAlignment) or "function" ~= type(slot.SetVerticalAlignment) then
        error("PanelSlot\231\188\186\229\176\145Fill\229\184\131\229\177\128\230\142\165\229\143\163")
      end
      slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
      slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
    end
  end)
end

function Resources.BuildCandidate(owner, parser, entry, panelBaseData, mountOptions, mountToken)
  local runtimeLayout = Tree.Copy(entry.layout)
  local projection = panelBaseData and panelBaseData.QAGMProjection or {}
  local layoutMode = projection.LayoutMode or projection.Mode
  local dynamicCards = false
  Tree.Visit(runtimeLayout.content, function(node)
    local params = node.params or {}
    if params.role == "command_grid" or params.role == "compact_list" then
      node.type = "compact" == layoutMode and "verticalbox" or "wrapbox"
    elseif params.qagmCard then
      dynamicCards = true
      if projection.CardWidth ~= nil then
        params.width = projection.CardWidth
      end
      params.height = "compact" == layoutMode and projection.PageHeight or nil
    end
  end)
  owner:PrepareNodeCallbacks(entry, runtimeLayout.content, mountToken)
  local parserLayout, failure = owner:PrepareParserLayout(runtimeLayout)
  if nil == parserLayout then
    return nil, Support.Result(false, "InvalidLayout", failure)
  end
  local acquired = {
    Widgets = {},
    Handlers = {}
  }
  local options = {}
  for key, value in pairs(panelBaseData or {}) do
    options[key] = value
  end
  options.LayoutVersion = 1
  options.RootType = options.RootType or parserLayout.RootType or "scrollbox"
  options.RootParams = options.RootParams or parserLayout.RootParams
  options.Resources = acquired
  local tab = {
    name = "QAGM/" .. entry.gmKey,
    contenttype = parserLayout.contenttype,
    content = parserLayout.content
  }
  local ok, handlers, textWidgets, content = xpcall(LayoutParser.ParseContentBox, debug.traceback, parser, tab, options)
  if not ok or nil == content then
    owner:AddDiagnostic("WidgetParser\231\148\159\230\136\144\229\164\177\232\180\165: " .. tostring(handlers))
    owner:ReleaseParserResources(ok and handlers or nil, content, acquired)
    return nil, Support.Result(false, "ParserFailed", tostring(handlers))
  end
  if dynamicCards then
    local configured, configureError = Support.GuardedCall(content.ForceVolatile, content, true)
    if not configured then
      owner:AddDiagnostic("QAGM\229\138\168\230\128\129\230\160\145\233\133\141\231\189\174\229\164\177\232\180\165: " .. tostring(configureError))
      owner:ReleaseParserResources(handlers, content, acquired)
      return nil, Support.Result(false, "ParserFailed", tostring(configureError))
    end
  end
  local byId, byPath, count = {}, {}, 0
  Tree.Visit(runtimeLayout.content, function(node)
    if node.widget == nil then
      failure = "Parser\230\156\170\229\155\158\229\161\171Widget: " .. tostring(node.path)
    end
    if node.params and node.params.role == "trigger_area" and nil ~= node.params.triggerScale and type(node.widget.SetRenderScale) == "function" then
      node.widget:SetRenderScale(UE.FVector2D(node.params.triggerScale, node.params.triggerScale))
    end
    count = count + 1
    byId[node.widgetId], byPath[node.path] = node, node
  end)
  if nil ~= failure then
    owner:ReleaseParserResources(handlers, content, acquired)
    return nil, Support.Result(false, "ParserFailed", failure)
  end
  return {
    Layout = runtimeLayout,
    Nodes = runtimeLayout.content,
    ParserNodes = runtimeLayout.content,
    Handlers = handlers,
    TextWidgets = textWidgets,
    Content = content,
    Resources = acquired,
    NodeById = byId,
    NodeByPath = byPath,
    WidgetCount = count
  }, nil
end

function Resources.BindInputWidgets(owner, parserNodes)
  Tree.Visit(parserNodes, function(node)
    if node.type ~= "button" or node.params.inputwidget == nil then
      return
    end
    local inputs = node.params.inputwidget
    for index = #inputs, 1, -1 do
      inputs[index] = nil
    end
    Tree.Visit(node.childs, function(child)
      if child.widget ~= nil and child.type == "input" then
        inputs[#inputs + 1] = {
          EditableText_Para = Support.GetInputEditor(child.widget)
        }
      elseif child.widget ~= nil and (child.type == "gmcombobox" or child.type == "combobox") then
        inputs[#inputs + 1] = {
          ComboBox = child.type == "gmcombobox" and child.widget.ComboBox or child.widget,
          Params = child.params,
          LegacyPipe = child.type == "gmcombobox"
        }
      end
    end)
  end)
end

return Resources
