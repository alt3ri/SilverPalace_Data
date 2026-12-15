local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Tree = {}
local DefaultStyle = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroStyle").Default

function Tree.Copy(value, nodeOnly)
  local seen = {}
  local visited = {}
  local includeField
  if nodeOnly then
    function includeField(container, key)
      return container ~= value and container ~= value.params or "childs" ~= key and "children" ~= key
    end
  end
  
  local function Preserve(node)
    if type(node) ~= "table" or visited[node] then
      return
    end
    visited[node] = true
    for key, child in pairs(node) do
      if nil == includeField or includeField(node, key) then
        if "clickobject" == key or "callobject" == key or "_qagmOriginalOwner" == key then
          if type(child) == "table" then
            seen[child] = child
          end
        elseif "ParameterSpecs" == key and type(child) == "table" then
          seen[child] = child
        else
          Preserve(child)
        end
      end
    end
  end
  
  Preserve(value)
  return Support.Copy(value, seen, includeField)
end

function Tree.Visit(nodes, callback)
  for index = 1, #(nodes or {}) do
    local node = nodes[index]
    callback(node)
    Tree.Visit(node.childs, callback)
  end
end

function Tree.LowerCards(content)
  local paths = {}
  Tree.Visit(content, function(node)
    paths[node.path] = true
  end)
  
  local function Node(kind, path, params, children)
    if paths[path] then
      error("QAGM derived path conflicts: " .. path)
    end
    paths[path] = true
    local node = {
      type = kind,
      path = path,
      params = params or {},
      childs = children
    }
    node.params.childs = children
    return node
  end
  
  local function Lower(node)
    for index = 1, #(node.childs or {}) do
      Lower(node.childs[index])
    end
    if node.type == "button" and #(node.childs or {}) > 1 then
      node.childs = {
        Node("horizontalbox", node.path .. "/__inputs", {}, node.childs)
      }
      node.params.childs = node.childs
    end
    if node.type ~= "qagmcard" then
      return
    end
    local params, path = node.params, node.path
    local command = params.command
    local gmKey = command.Key or command.Id
    local actionGmKey = params.actionGmKey or command.ProfileKey or gmKey
    local header, body, actions = {}, {}, {}
    
    local function Stamp(child)
      local childParams = child.params or {}
      childParams.gmKey = childParams.gmKey or gmKey
      childParams.actionGmKey = childParams.actionGmKey or actionGmKey
      child.params = childParams
      for _, nested in ipairs(child.childs or {}) do
        Stamp(nested)
      end
    end
    
    for index = 1, #(node.childs or {}) do
      local child = node.childs[index]
      local childParams = child.params
      Stamp(child)
      if childParams.role == "name" or childParams.role == "continuous" or childParams.role == "trigger_area" then
        header[#header + 1] = child
        if childParams.role == "name" then
          child.slotsize = "Fill"
          childParams.visibility = "HitTestInvisible"
        end
      elseif childParams.role == "description" then
        childParams.visibility = "HitTestInvisible"
        child.padding_top, child.padding_bottom = 12, 12
        body[#body + 1] = child
      else
        actions[#actions + 1] = child
      end
    end
    local headerNode = Node("horizontalbox", path .. "/__header", {
      visibility = "SelfHitTestInvisible"
    }, header)
    table.insert(body, 1, headerNode)
    if #actions > 0 then
      body[#body + 1] = Node("horizontalbox", path .. "/__actions", {
        visibility = "SelfHitTestInvisible"
      }, actions)
    end
    local click = Node("button", path .. "/__execute", {
      role = "execute",
      gmKey = gmKey,
      actionGmKey = actionGmKey,
      qagmEvent = params.qagmEvent or "execute",
      clickcallback = params.clickcallback,
      clickobject = params.clickobject,
      buttoncolors = params.mainbuttoncolors or params.buttoncolors or DefaultStyle.MainButtonColors,
      enabled = command.Enabled ~= false
    }, {})
    click.actionPath = "execute"
    click.params.actionPath = "execute"
    click.alignment_h, click.alignment_v = "Fill", "Fill"
    local column = Node("verticalbox", path .. "/__body", {
      visibility = "SelfHitTestInvisible"
    }, body)
    column.alignment_h, column.alignment_v = "Fill", "Fill"
    local padding = params.bodypadding or DefaultStyle.BodyPadding
    column.padding_left, column.padding_right = padding.left, padding.right
    column.padding_top, column.padding_bottom = padding.top, padding.bottom
    local overlay = Node("overlay", path .. "/__overlay", {}, {click, column})
    overlay.alignment_v = "Fill"
    local border = Node("border", path .. "/__border", {
      backgroundcolor = params.backgroundcolor or DefaultStyle.CardSurface,
      visualRole = "card"
    }, {overlay})
    border.alignment_v = "Fill"
    node.type = "sizebox"
    params.qagmCard = true
    params.gmKey = gmKey
    params.actionGmKey = actionGmKey
    params.minheight = params.minheight or DefaultStyle.CardMinHeight
    node.childs = {border}
    params.childs = node.childs
  end
  
  for index = 1, #content do
    Lower(content[index])
  end
  return content
end

return Tree
