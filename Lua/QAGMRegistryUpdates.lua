local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Result = Support.Result
local IsWidgetValid = Support.IsWidgetValid
local Updates = {}
local ComboOptions = require("Module/CommonSubModule/SubModule_QAGM/QAGMComboOptions")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local EditableChildrenCache = setmetatable({}, {__mode = "k"})

local function PrepareEditInputButton(target, payload)
  if target.type ~= "button" then
    return nil, Result(false, "InvalidUpdateTarget", "EDITINPUTBUTTON requires button")
  end
  local updates = type(payload) == "table" and (payload.updates or payload[3] or payload) or nil
  if type(updates) ~= "table" then
    return nil, Result(false, "InvalidUpdate", "EDITINPUTBUTTON\229\143\130\230\149\176\230\151\160\230\149\136")
  end
  local childNodes = target.childs
  local cached = EditableChildrenCache[target]
  local editableChildren = cached and cached.Children or nil
  if nil == editableChildren or cached.Nodes ~= childNodes then
    editableChildren = {}
    
    local function Collect(nodes)
      for _, child in ipairs(nodes or {}) do
        if child.type == "input" or child.type == "gmcombobox" or child.type == "combobox" then
          editableChildren[#editableChildren + 1] = child
        end
        Collect(child.childs)
      end
    end
    
    Collect(childNodes)
    EditableChildrenCache[target] = {Nodes = childNodes, Children = editableChildren}
  end
  local plan, byChild = {}, {}
  for i = 1, #updates do
    local change = updates[i]
    if "table" ~= type(change) or nil == tonumber(change.index) then
      return nil, Result(false, "InvalidUpdate", "EDITINPUTBUTTON\232\138\130\231\130\185\231\180\162\229\188\149\230\151\160\230\149\136")
    end
    local child = editableChildren[tonumber(change.index) + 1]
    if nil == child then
      return nil, Result(false, "UnknownWidget", "EDITINPUTBUTTON\232\138\130\231\130\185\228\184\141\229\173\152\229\156\168")
    end
    local staged = byChild[child]
    if nil == staged then
      local params = child.params or {}
      staged = {
        Child = child,
        Elements = params.elements,
        OptionValues = params.optionvalues,
        Value = params.value
      }
      byChild[child] = staged
      plan[#plan + 1] = staged
    end
    if nil ~= change.elements or nil ~= change.options then
      local labels, values, failure = ComboOptions.Normalize(change.options or change.elements)
      if nil == labels then
        return nil, Result(false, "InvalidOptions", failure)
      end
      staged.Elements, staged.OptionValues, staged.HasOptions = labels, values, true
    end
    if nil ~= change.value then
      staged.Value, staged.HasValue = Copy(change.value), true
    end
  end
  for _, staged in ipairs(plan) do
    local child = staged.Child
    if staged.HasValue and (child.type == "combobox" or child.type == "gmcombobox") then
      if nil == staged.OptionValues then
        local labels, values, failure = ComboOptions.Normalize((child.params or {}).options or staged.Elements or {})
        if nil == labels then
          return nil, Result(false, "InvalidOptions", failure)
        end
        staged.Elements, staged.OptionValues, staged.HasOptions = labels, values, true
      end
      local index = ComboOptions.FindIndex({
        elements = staged.Elements,
        optionvalues = staged.OptionValues
      }, staged.Value)
      if nil == index then
        return nil, Result(false, "InvalidOption", "\228\184\139\230\139\137\233\128\137\233\161\185\228\184\141\229\173\152\229\156\168: " .. tostring(staged.Value))
      end
      local value = staged.OptionValues[index]
      if nil == value then
        value = staged.Elements[index]
      end
      staged.Value = value
    end
  end
  return plan
end

local function ApplyEditInputButton(target, plan)
  target.params = target.params or {}
  for _, staged in ipairs(plan) do
    local child = staged.Child
    child.params = child.params or {}
    if staged.HasOptions then
      child.params.elements, child.params.optionvalues = staged.Elements, staged.OptionValues
    end
    if staged.HasValue then
      child.params.value = staged.Value
    end
    local widget = child.widget
    if IsWidgetValid(widget) and (child.type == "gmcombobox" or child.type == "combobox") then
      local combo = child.type == "gmcombobox" and widget.ComboBox or widget
      if staged.HasOptions then
        ComboOptions.Populate(combo, child.params)
      end
      if staged.HasValue then
        ComboOptions.Select(combo, child.params, staged.Value)
      end
    elseif IsWidgetValid(widget) and child.type == "input" and staged.HasValue then
      local edit = Support.GetInputEditor(widget)
      if nil ~= edit then
        edit:SetText(tostring(staged.Value))
      end
    end
  end
end

local function NodeIndex(entry, field, nodes)
  local index = entry[field]
  if nil ~= index and index.Nodes == nodes then
    return index
  end
  index = {
    Nodes = nodes,
    ById = {},
    ByCommand = {}
  }
  Tree.Visit(nodes, function(node)
    local id = tonumber(node.widgetId)
    if nil ~= id and nil == index.ById[id] then
      index.ById[id] = node
    end
    local key = node.params and node.params.gmKey
    if nil ~= key then
      local commandNodes = index.ByCommand[key]
      if nil == commandNodes then
        commandNodes = {}
        index.ByCommand[key] = commandNodes
      end
      commandNodes[#commandNodes + 1] = node
    end
  end)
  entry[field] = index
  return index
end

function Updates.ApplyItemState(owner, command, host)
  if type(command) ~= "table" then
    return Result(false, "InvalidUpdate", "Command is required")
  end
  local mount = host and owner.ActiveMounts[host] or owner.ActiveMount
  if nil == mount then
    return Result(true, "NotMounted", "Command has no visible tree")
  end
  local updates, found, structureChanged = {}, false, false
  local actions = {}
  for _, action in ipairs(command.DeclaredButtons or command.Buttons or {}) do
    local actionPath = action and (action.ActionPath or action.actionPath)
    if type(actionPath) == "string" and "" ~= actionPath then
      actions[actionPath] = action
    end
  end
  local entriesByCommand = mount.UpdateEntriesByCommand
  if nil == entriesByCommand then
    entriesByCommand = {}
    for _, entry in ipairs(mount.IsGroup and mount.Entries or {mount}) do
      local index = NodeIndex(entry, "UpdateNodeIndex", entry.nodes)
      for key, nodes in pairs(index.ByCommand) do
        local matches = entriesByCommand[key]
        if nil == matches then
          matches = {}
          entriesByCommand[key] = matches
        end
        matches[#matches + 1] = {Entry = entry, Nodes = nodes}
      end
    end
    mount.UpdateEntriesByCommand = entriesByCommand
  end
  for _, match in ipairs(entriesByCommand[command.Key] or {}) do
    local entry, actionNodes, entryFound = match.Entry, {}, false
    for _, node in ipairs(match.Nodes) do
      local params = node.params or {}
      found = true
      entryFound = true
      local kind, value
      if params.role == "name" then
        kind, value = "TEXT", command.DisplayName
      elseif params.role == "description" then
        kind, value = "TEXT", command.Description
      elseif params.role == "continuous" then
        local declaration = command.Trigger or command.trigger or command.Continuous or command.continuous
        local declared = type(declaration) == "table" and declaration.Visible ~= false and false ~= declaration.visible
        updates[#updates + 1] = {
          Entry = entry,
          Node = node,
          Kind = "VISIBLE",
          Value = declared
        }
        kind, value = "CHECKED", declared and declaration.defaultChecked == true or false
        updates[#updates + 1] = {
          Entry = entry,
          Node = node,
          Kind = "ENABLED",
          Value = declared
        }
      elseif params.role == "custom_action" then
        local actionPath = node.actionPath
        local action = type(actionPath) == "string" and "" ~= actionPath and actions[actionPath] or nil
        local placeholder = nil == action and type(actionPath) == "string" and nil ~= actionPath:match("^__qagm_%a+_slot_%d+$")
        if type(actionPath) == "string" and "" ~= actionPath and not placeholder then
          actionNodes[actionPath] = true
        elseif not placeholder then
          structureChanged = true
        end
        if nil == action and not placeholder then
          structureChanged = true
        elseif nil ~= action then
          kind, value = "ENABLED", false ~= action.Enabled
          updates[#updates + 1] = {
            Entry = entry,
            Node = node,
            Kind = "VISIBLE",
            Value = action.Visible ~= false and false ~= action.visible
          }
        end
      elseif params.role == "execute" then
        kind, value = "ENABLED", false ~= command.Enabled
      end
      if kind then
        updates[#updates + 1] = {
          Entry = entry,
          Node = node,
          Kind = kind,
          Value = value
        }
      end
    end
    if entryFound then
      for path in pairs(actions) do
        if not actionNodes[path] then
          structureChanged = true
        end
      end
    end
  end
  if structureChanged then
    return Result(false, "StructureChanged", "Command control declarations changed")
  end
  for _, update in ipairs(updates) do
    local entry = update.Entry
    local result = owner:Update(entry.ownerId, entry.gmId, update.Node.widgetId, entry.generation, update.Kind, update.Value)
    if true ~= result.Accepted then
      return result
    end
  end
  return Result(true, found and "Updated" or "NotMounted", "QAGM command state updated")
end

function Updates.BuildEvent(owner, entry, node, eventName)
  local params = node.params or {}
  return {
    ownerId = entry.ownerId,
    gmId = entry.gmId,
    widgetId = node.widgetId,
    generation = entry.generation,
    eventName = tostring(eventName or "changed"),
    nodePath = node.path,
    gmKey = params.gmKey or params.actionGmKey or entry.gmKey,
    actionGmKey = params.actionGmKey or params.gmKey or entry.gmKey,
    actionPath = node.actionPath,
    role = params.role,
    MountToken = entry.MountToken,
    OwnerId = entry.ownerId,
    GmId = entry.gmId,
    WidgetId = node.widgetId,
    Generation = entry.generation,
    EventName = tostring(eventName or "changed"),
    NodePath = node.path,
    GmKey = params.gmKey or params.actionGmKey or entry.gmKey,
    CommandKey = params.gmKey or params.actionGmKey or entry.gmKey,
    ActionPath = node.actionPath,
    Role = params.role
  }
end

function Updates.DispatchNodeEvent(owner, entry, node, eventName, mountToken, ...)
  if nil == entry or nil == node or entry.IsMounted ~= true or entry.MountToken ~= mountToken or true == entry.IsApplyingUpdate or not owner:IsCurrent(entry.ownerId, entry.gmId, entry.generation) then
    owner:AddDiagnostic("\228\184\162\229\188\131\229\164\177\230\149\136QAGM\232\138\130\231\130\185\228\186\139\228\187\182: " .. tostring(eventName))
    return Result(false, "StaleGeneration", "QAGM\229\174\143\232\138\130\231\130\185generation\229\183\178\229\164\177\230\149\136")
  end
  local params = node.params or {}
  local context = entry.context or {}
  local event = owner:BuildEvent(entry, node, eventName)
  if type(context.EventRouter) == "function" then
    local arguments = {
      ...
    }
    local payload = {
      CommandKey = event.CommandKey,
      ActionPath = event.ActionPath,
      actionGmKey = event.actionGmKey,
      Arguments = arguments,
      Value = arguments[1]
    }
    if node.type == "checkbox" then
      payload.Checked = true == arguments[1]
    end
    if node.type == "input" or node.type == "combobox" or node.type == "gmcombobox" then
      payload.Values = arguments[1]
      payload.ParameterName = params.parameterName
    end
    local ok, result = xpcall(context.EventRouter, debug.traceback, event, payload, context)
    if not ok then
      owner:AddDiagnostic("QAGM\232\138\130\231\130\185\228\186\139\228\187\182\232\183\175\231\148\177\229\164\177\232\180\165: " .. tostring(result))
      return Result(false, "InvocationError", tostring(result))
    end
    return result
  end
  local callback = params._qagmOriginalCallback
  if type(callback) ~= "function" then
    return Result(false, "MissingEventHandler", "QAGM\232\138\130\231\130\185\230\178\161\230\156\137\228\184\154\229\138\161\229\155\158\232\176\131")
  end
  local callbackOwner = params._qagmOriginalOwner
  local ok, result
  if node.type == "input" or node.type == "map" then
    ok, result = xpcall(callback, debug.traceback, ...)
  else
    ok, result = xpcall(callback, debug.traceback, callbackOwner, ...)
  end
  if not ok then
    owner:AddDiagnostic("QAGM\232\138\130\231\130\185\229\155\158\232\176\131\229\164\177\232\180\165: " .. tostring(result))
    return Result(false, "InvocationError", tostring(result))
  end
  return result
end

function Updates.PrepareNodeCallbacks(owner, entry, nodes, mountToken)
  local context = entry.context or {}
  local bindings = entry._QAGMCallbackBindings
  local sameNodes = entry._QAGMCallbacksNodes == nodes and type(bindings) == "table"
  if not sameNodes then
    bindings = {}
  end
  
  local function Wrap(node, collect, visitChildren)
    if type(node) ~= "table" then
      return
    end
    local params = node.params
    if type(params) == "table" then
      params._qagmOwnerId = entry.ownerId
      params._qagmGmId = entry.gmId
      params._qagmWidgetId = node.widgetId
      params._qagmActionId = node.actionId
      params._qagmGeneration = entry.generation
      local callback = params._qagmWrapped == true and params._qagmOriginalCallback or params.clickcallback or params.onvaluechanged or params.onmousedown
      local callbackOwner = params._qagmWrapped == true and params._qagmOriginalOwner or params.clickobject or params.callobject
      local hasRouter = type(context.EventRouter) == "function" and (params.qagmEvent ~= nil or nil ~= params.event)
      if type(callback) == "function" or hasRouter then
        if collect then
          bindings[#bindings + 1] = node
        end
        params._qagmOriginalCallback = callback
        params._qagmOriginalOwner = callbackOwner
        params._qagmWrapped = true
        local registry = owner
        local capturedMountToken = mountToken
        if node.type == "input" then
          function params.onvaluechanged(...)
            local eventName = node.params.qagmEvent or node.params.event or node.type
            
            return registry:DispatchNodeEvent(entry, node, eventName, capturedMountToken, ...)
          end
        elseif node.type == "map" then
          params.callobject = registry
          
          function params.onmousedown(...)
            local eventName = node.params.qagmEvent or node.params.event or node.type
            return registry:DispatchNodeEvent(entry, node, eventName, capturedMountToken, ...)
          end
        else
          params.clickobject = registry
          
          function params.clickcallback(_, ...)
            local eventName = node.params.qagmEvent or node.params.event or node.type
            return registry:DispatchNodeEvent(entry, node, eventName, capturedMountToken, ...)
          end
        end
      end
    end
    if false ~= visitChildren then
      for i = 1, #(node.childs or {}) do
        Wrap(node.childs[i], collect, true)
      end
    end
  end
  
  if sameNodes then
    for i = 1, #bindings do
      Wrap(bindings[i], false, false)
    end
  else
    for i = 1, #(nodes or {}) do
      Wrap(nodes[i], true)
    end
    entry._QAGMCallbackBindings = bindings
  end
  entry._QAGMCallbacksNodes = nodes
end

function Updates.ApplyNodeUpdate(owner, target, updateType, payload)
  local updateName = string.upper(tostring(updateType or ""))
  target.params = target.params or {}
  if "TEXT" == updateName or "SETTEXT" == updateName then
    if target.type ~= "text" and target.type ~= "richtext" then
      return Result(false, "InvalidUpdateTarget", "TEXT requires a text node")
    end
    target.params.context = tostring(payload or "")
    if IsWidgetValid(target.widget) then
      target.widget:SetText(target.params.context)
    end
  elseif "CHECKED" == updateName or "SETCHECKED" == updateName then
    if target.type ~= "checkbox" or type(payload) ~= "boolean" then
      return Result(false, "InvalidUpdateTarget", "CHECKED requires checkbox and boolean")
    end
    target.params.value = payload
    if IsWidgetValid(target.widget) then
      target.widget.CheckBox_RecentEntry:SetIsChecked(payload)
    end
  elseif "VISIBLE" == updateName or "SETVISIBLE" == updateName then
    if type(payload) ~= "boolean" then
      return Result(false, "InvalidUpdate", "VISIBLE requires boolean")
    end
    target.params.visibility = payload and "visible" or "collapsed"
    if IsWidgetValid(target.widget) then
      target.widget:SetVisibility(payload and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    end
  elseif "ENABLED" == updateName or "SETENABLED" == updateName then
    if type(payload) ~= "boolean" then
      return Result(false, "InvalidUpdate", "ENABLED requires boolean")
    end
    target.params.enabled = payload
    if IsWidgetValid(target.widget) then
      target.widget:SetIsEnabled(payload)
    end
  elseif "VALUE" == updateName or "SETINPUTVALUE" == updateName then
    if target.type ~= "input" then
      return Result(false, "InvalidUpdateTarget", "VALUE requires input")
    end
    target.params.value = tostring(payload or "")
    if IsWidgetValid(target.widget) then
      local edit = Support.GetInputEditor(target.widget)
      if nil ~= edit then
        edit:SetText(target.params.value)
      end
    end
  elseif "OPTIONS" == updateName then
    if target.type ~= "combobox" and target.type ~= "gmcombobox" or type(payload) ~= "table" then
      return Result(false, "InvalidUpdateTarget", "OPTIONS requires a combobox and options array")
    end
    local labels, values, failure = ComboOptions.Normalize(payload)
    if nil == labels then
      return Result(false, "InvalidOptions", failure)
    end
    target.params.elements, target.params.optionvalues = labels, values
    if IsWidgetValid(target.widget) then
      local widget = target.type == "gmcombobox" and target.widget.ComboBox or target.widget
      ComboOptions.Populate(widget, target.params)
    end
  elseif "SETCOMBOBOXVALUE" == updateName then
    if target.type ~= "combobox" and target.type ~= "gmcombobox" then
      return Result(false, "InvalidUpdateTarget", "SETCOMBOBOXVALUE requires combobox")
    end
    target.params = target.params or {}
    if nil == ComboOptions.FindIndex(target.params, payload) then
      return Result(false, "InvalidOption", "\228\184\139\230\139\137\233\128\137\233\161\185\228\184\141\229\173\152\229\156\168: " .. tostring(payload))
    end
    target.params.value = Copy(payload)
    if IsWidgetValid(target.widget) then
      local widget = target.type == "gmcombobox" and target.widget.ComboBox or target.widget
      if not ComboOptions.Select(widget, target.params, payload) then
        return Result(false, "InvalidOption", "\228\184\139\230\139\137\233\128\137\233\161\185\228\184\141\229\173\152\229\156\168: " .. tostring(payload))
      end
    end
  elseif "GRAPHDATA" == updateName then
    if target.type ~= "graph" then
      return Result(false, "InvalidUpdateTarget", "GRAPHDATA requires graph")
    end
    target.params = target.params or {}
    local data = payload
    if type(data) == "table" and 2 == #data and type(data[1]) == "number" and type(data[2]) == "number" then
      data = {data}
    end
    if type(data) ~= "table" then
      return Result(false, "InvalidUpdate", "GRAPHDATA\229\191\133\233\161\187\230\152\175\230\149\176\230\141\174\231\130\185\230\149\176\231\187\132")
    end
    local history = target.params.data or {}
    for _, point in ipairs(data) do
      if type(point) ~= "table" or type(point[1]) ~= "number" or type(point[2]) ~= "number" then
        return Result(false, "InvalidUpdate", "GRAPHDATA requires numeric point pairs")
      end
    end
    for _, point in ipairs(data) do
      history[#history + 1] = Copy(point)
    end
    local maximum = tonumber(target.params.maxdatanum) or 1000
    if maximum > 0 then
      local overflow = #history - maximum
      if overflow > 0 then
        local retained = {}
        for i = overflow + 1, #history do
          retained[#retained + 1] = history[i]
        end
        history = retained
      end
    end
    target.params.data = history
    local widget = target.widget
    if IsWidgetValid(widget) and nil ~= widget.AddPoints and type(widget.AddPoints.Clear) == "function" then
      widget.AddPoints:Clear()
      for i = 1, #data do
        local point = data[i]
        if type(point) == "table" and nil ~= point[1] and nil ~= point[2] and UE ~= nil and "function" == type(UE.FVector2f) then
          local vector = UE.FVector2f()
          vector.X = point[1]
          vector.Y = point[2]
          widget.AddPoints:Add(vector)
        end
      end
      if "function" == type(widget.AddPointData) then
        widget:AddPointData()
      end
    end
  elseif "EDITINPUTBUTTON" == updateName then
    local plan, failure = PrepareEditInputButton(target, payload)
    if nil == plan then
      return failure
    end
    ApplyEditInputButton(target, plan)
  elseif "MAPDATA" == updateName then
    if target.type ~= "map" then
      return Result(false, "InvalidUpdateTarget", "MAPDATA requires map")
    end
    target.params = target.params or {}
    if type(payload) ~= "table" then
      return Result(false, "InvalidUpdate", "MAPDATA\229\143\130\230\149\176\230\151\160\230\149\136")
    end
    if nil ~= payload.points then
      if "table" ~= type(payload.points) then
        return Result(false, "InvalidUpdate", "MAPDATA points\229\191\133\233\161\187\230\152\175\230\149\176\231\187\132")
      end
      local stagedPoints, count = {}, 0
      for index, point in ipairs(payload.points) do
        if type(point) ~= "table" or nil == point.id or nil == point.pos then
          return Result(false, "InvalidUpdate", "MAPDATA\231\130\185\229\191\133\233\161\187\229\140\133\229\144\171id\229\146\140pos")
        end
        count = index
        stagedPoints[index] = Copy(point)
      end
      if count ~= #payload.points then
        return Result(false, "InvalidUpdate", "MAPDATA points\229\191\133\233\161\187\230\152\175\232\191\158\231\187\173\230\149\176\231\187\132")
      end
      for key in pairs(payload.points) do
        if type(key) ~= "number" or key < 1 or 0 ~= key % 1 or key > count then
          return Result(false, "InvalidUpdate", "MAPDATA points\229\191\133\233\161\187\230\152\175\232\191\158\231\187\173\230\149\176\231\187\132")
        end
      end
      target.params.points = stagedPoints
    elseif payload.type ~= nil and nil ~= payload.id then
      target.params.points = target.params.points or {}
      local points = target.params.points
      if payload.type == "add" then
        if nil == payload.pos then
          return Result(false, "InvalidUpdate", "MAPDATA\230\150\176\229\162\158\231\130\185\231\188\186\229\176\145pos")
        end
        points[#points + 1] = {
          id = payload.id,
          pos = payload.pos,
          color = payload.color or target.params.color
        }
      elseif payload.type == "edit" then
        for i = 1, #points do
          if points[i].id == payload.id then
            points[i].pos = payload.pos or points[i].pos
            points[i].color = payload.color or points[i].color
            break
          end
        end
      elseif payload.type == "remove" then
        for i = #points, 1, -1 do
          if points[i].id == payload.id then
            table.remove(points, i)
            break
          end
        end
      else
        return Result(false, "InvalidUpdate", "MAPDATA\231\177\187\229\158\139\230\151\160\230\149\136")
      end
    else
      return Result(false, "InvalidUpdate", "MAPDATA\231\188\186\229\176\145points\230\136\150\231\130\185\230\147\141\228\189\156")
    end
    local widget = target.widget
    if IsWidgetValid(widget) and nil ~= payload.points then
      widget:ClearAllPoints()
      for _, point in ipairs(target.params.points) do
        widget:AddInitPoints(point.id, point.pos, point.color or target.params.color)
      end
    elseif IsWidgetValid(widget) and payload.type ~= nil and nil ~= payload.id then
      local position = payload.pos
      if payload.type == "add" and "function" == type(widget.AddInitPoints) then
        widget:AddInitPoints(payload.id, position, payload.color or target.params.color)
      elseif payload.type == "edit" then
        local method = position and nil ~= UE.FVector3D and getmetatable(position) == UE.FVector3D and widget.EditMapPoint3D or widget.EditMapPoint2D
        if type(method) == "function" then
          widget[method == widget.EditMapPoint3D and "EditMapPoint3D" or "EditMapPoint2D"](widget, payload.id, "edit", position, payload.color)
        end
      elseif payload.type == "remove" then
        local method = widget.RemoveMapPoint
        if type(method) == "function" then
          method(widget, payload.id)
        end
      end
    end
  else
    return Result(false, "UnsupportedUpdate", "\228\184\141\230\148\175\230\140\129\231\154\132QAGM\229\162\158\233\135\143\230\155\180\230\150\176")
  end
  return Result(true, "Updated", "QAGM\232\138\130\231\130\185\229\183\178\230\155\180\230\150\176")
end

function Updates.Update(owner, ownerId, gmId, widgetId, generation, updateType, payload)
  if not owner:IsCurrent(ownerId, gmId, generation) then
    return Result(false, "StaleGeneration", "QAGM\229\174\143\232\138\130\231\130\185generation\229\183\178\229\164\177\230\149\136")
  end
  local entry = owner.ByGmId[tonumber(gmId)]
  local target = NodeIndex(entry, "UpdateNodeIndex", entry.nodes).ById[tonumber(widgetId)]
  if nil == target then
    return Result(false, "UnknownWidget", "QAGM\232\138\130\231\130\185\228\184\141\229\173\152\229\156\168")
  end
  local templateNodes = entry.layout and entry.layout.content
  local templateTarget = templateNodes == entry.nodes and target or NodeIndex(entry, "TemplateNodeIndex", templateNodes).ById[tonumber(widgetId)]
  if string.upper(tostring(updateType or "")) == "EDITINPUTBUTTON" and nil ~= templateTarget and templateTarget ~= target then
    local ok, plan, failure = Support.GuardedCall(PrepareEditInputButton, templateTarget, payload)
    if not ok then
      owner:AddDiagnostic("QAGM template node update: " .. tostring(plan))
      return Result(false, "UpdateFailed", tostring(plan))
    end
    if nil == plan then
      return failure
    end
  end
  entry.IsApplyingUpdate = true
  local ok, result = Support.GuardedCall(owner.ApplyNodeUpdate, owner, target, updateType, payload)
  entry.IsApplyingUpdate = false
  if not ok then
    owner:AddDiagnostic("QAGM node update: " .. tostring(result))
    return Result(false, "UpdateFailed", tostring(result))
  end
  if true ~= result.Accepted then
    return result
  end
  if nil ~= templateTarget and templateTarget ~= target then
    local templateResult = owner:ApplyNodeUpdate(templateTarget, updateType, payload)
    if true ~= templateResult.Accepted then
      return templateResult
    end
  end
  return result
end

return Updates
