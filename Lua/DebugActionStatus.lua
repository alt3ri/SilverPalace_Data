local Status = {}

local function Set(owner, text)
  owner.LastResultSummary = text
  if 2 == owner.ShowMode then
    owner:ApplyMinimalState(true)
  end
end

function Status.WrapTree(owner, root)
  owner.DebugActionCallbacks = owner.DebugActionCallbacks or {}
  owner.DebugActionTrackingActive = true
  
  local function Visit(node, inheritedTitle)
    local title = node.title or inheritedTitle or "\232\176\131\232\175\149\229\145\189\228\187\164"
    local params = node.params
    if node.type == "button" and params and type(params.clickcallback) == "function" then
      local record = owner.DebugActionCallbacks[params]
      if nil == record or record.Wrapped ~= params.clickcallback then
        local original = params.clickcallback
        local current = {Original = original}
        
        local function wrapped(...)
          if not owner.DebugActionTrackingActive or owner.bIsShow ~= true or owner.DebugActionCallbacks == nil or owner.DebugActionCallbacks[params] ~= current then
            return
          end
          Set(owner, "\229\183\178\232\167\166\229\143\145\239\188\154" .. tostring(title))
          local returned = table.pack(xpcall(original, debug.traceback, ...))
          if not returned[1] then
            Set(owner, "\230\137\167\232\161\140\230\138\165\233\148\153\239\188\154" .. tostring(title))
            error(returned[2], 0)
          end
          local result = returned[2]
          if false == result or "table" == type(result) and false == result.Accepted then
            Set(owner, "\230\156\170\230\142\165\229\143\151\239\188\154" .. tostring(title))
          end
          return table.unpack(returned, 2, returned.n)
        end
        
        current.Wrapped = wrapped
        owner.DebugActionCallbacks[params] = current
        params.clickcallback = wrapped
      end
    end
    for _, child in ipairs(node.content or node.childs or params and params.childs or {}) do
      Visit(child, title)
    end
  end
  
  Visit(root, root.name)
end

function Status.Clear(owner)
  owner.DebugActionTrackingActive = false
  for params, record in pairs(owner.DebugActionCallbacks or {}) do
    if params.clickcallback == record.Wrapped then
      params.clickcallback = record.Original
    end
  end
  owner.DebugActionCallbacks = nil
  owner.LastResultSummary = nil
end

return Status
