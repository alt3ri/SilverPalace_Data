local ParserResources = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMRegistryResources")
local LayoutParser = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Registry/QAGMLayoutParser")
local Tree = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroTree")
local Facade = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade")
local Region = {}
Region.__index = Region

function Region.New(owner, host, rootType)
  return setmetatable({
    Owner = owner,
    Host = host,
    RootType = rootType,
    Generation = 0,
    Resources = nil,
    PendingResources = nil,
    Root = nil
  }, Region)
end

function Region:ReleaseResources(resources)
  if nil == resources then
    return true
  end
  local released = true
  for i = #(resources.Handlers or {}), 1, -1 do
    local handle = resources.Handlers[i]
    local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
    if ok and false ~= result then
      table.remove(resources.Handlers, i)
    else
      released = false
    end
  end
  for i = #(resources.Widgets or {}), 1, -1 do
    local widget = resources.Widgets[i]
    local ok, result = pcall(widget.RemoveFromParent, widget)
    if ok and false ~= result then
      table.remove(resources.Widgets, i)
    else
      released = false
    end
  end
  return released and 0 == #(resources.Handlers or {}) and 0 == #(resources.Widgets or {})
end

function Region:Mount(nodes, params)
  local parser = self.Owner.Registry:GetParserModule()
  if nil == parser or nil == self.Host then
    return false, "QAGM region host unavailable"
  end
  if not self:ReleaseResources(self.PendingResources) then
    return false, "QAGM region previous cleanup failed"
  end
  self.PendingResources = nil
  local resources = {
    Widgets = {},
    Handlers = {}
  }
  local runtimeNodes = Tree.Copy(nodes)
  local candidate = self.Generation + 1
  
  local function Guard(list)
    for _, node in ipairs(list or {}) do
      node.params = node.params or {}
      local p = node.params
      for _, field in ipairs({
        "clickcallback",
        "onvaluechanged",
        "onmousedown"
      }) do
        local callback = p[field]
        if type(callback) == "function" then
          p[field] = function(...)
            if self.Generation ~= candidate or self.Owner.ExamplePreview == nil then
              return false
            end
            return callback(...)
          end
        end
      end
      Guard(p.childs or node.childs)
    end
  end
  
  Guard(runtimeNodes)
  local ok, handlers, metadata, root = xpcall(function()
    return LayoutParser.ParseContentBox(parser, {name = "QAGMRegion", content = runtimeNodes}, {
      LayoutVersion = 1,
      RootType = self.RootType,
      RootParams = params,
      Resources = resources
    })
  end, debug.traceback)
  if not ok then
    if not self:ReleaseResources(resources) then
      self.PendingResources = resources
    end
    return false, handlers
  end
  if nil == root then
    if not self:ReleaseResources(resources) then
      self.PendingResources = resources
    end
    return false, "empty parser root"
  end
  if nil ~= self.Resources and not self:ReleaseResources(self.Resources) then
    if not self:ReleaseResources(resources) then
      self.PendingResources = resources
    end
    return false, "QAGM region previous cleanup failed"
  end
  local mounted, reason = pcall(function()
    local slot = self.Host:AddChild(root)
    local accepted, detail = ParserResources.ConfigureMountedSlot(self.Owner.Registry, slot)
    if not accepted then
      error(detail)
    end
  end)
  if not mounted then
    if not self:ReleaseResources(resources) then
      self.PendingResources = resources
    end
    return false, reason
  end
  self.Generation = candidate
  self.Resources, self.Root, self.Nodes = resources, root, runtimeNodes
  return true
end

function Region:Destroy()
  self.Generation = self.Generation + 1
  if self.Handle then
    local ok, result = pcall(function()
      return require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Unregister(self.Handle)
    end)
    if not ok then
      return false, tostring(result)
    end
    if type(result) ~= "table" or result.Accepted ~= true then
      return false, result and result.Message or "QAGM unregister unavailable"
    end
    self.Handle, self.Entry = nil, nil
  end
  if not self:ReleaseResources(self.Resources) then
    return false, "QAGM region resource cleanup failed"
  end
  if not self:ReleaseResources(self.PendingResources) then
    return false, "QAGM region pending cleanup failed"
  end
  self.Resources, self.Root, self.Nodes = nil, nil, nil
  self.PendingResources = nil
  return true
end

function Region:MountMacro(builder)
  local result = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Commit(builder)
  if nil == result or result.Accepted ~= true then
    return false, result and result.Message or "Unavailable: QAGM macros disabled"
  end
  local entry = result.Entry or self.Owner.Registry:Get(builder.OwnerId, builder.GmKey)
  if nil == entry or true ~= entry.IsMounted then
    local ok, unregisterResult = pcall(function()
      return require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroFacade"):Unregister(result.RegistrationHandle)
    end)
    if not ok or type(unregisterResult) ~= "table" or unregisterResult.Accepted ~= true then
      self.Handle, self.Entry = result.RegistrationHandle, entry
    end
    return false, "QAGM parameter macro did not mount"
  end
  self.Generation = self.Generation + 1
  self.Handle, self.Entry = result.RegistrationHandle, entry
  self.Nodes, self.Root = entry.nodes, entry.ContentBox
  return true
end

function Region:Update(path, kind, value)
  return Facade:UpdateNode({
    Handle = self.Handle,
    Path = path,
    UpdateType = kind,
    Value = value
  })
end

return Region
