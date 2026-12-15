local UIPoolV2Handle = {}

local function ShallowCopyExtras(extras)
  if nil == extras then
    return {}
  end
  local copy = {}
  for k, v in pairs(extras) do
    copy[k] = v
  end
  return copy
end

function UIPoolV2Handle:OnConstruct(assetPath, initNum, handleID, controllerPath, ownerSubModule)
  self.CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  if not self.CPPUIManager then
    _SP.Logger.LogWarn("UIPoolV2Handle:OnConstruct CPPUIManager Is Nil")
    return
  end
  self.WidgetPoolV2Manager = self.CPPUIManager.WidgetPoolV2Manager
  self.HandleID = handleID
  self.AssetPath = assetPath
  self.InitNum = initNum or 0
  self.ControllerPath = controllerPath
  if self.ControllerPath == "" then
    self.ControllerPath = nil
  end
  self.OwnerSubModule = ownerSubModule
  self.UsingMap = {}
  self.PickFallbackSubModules = {}
  self.OwnerUnInitializeBindID = nil
  self.bExpanding = false
  self.ExpansionCallBack = nil
  self.ExpansionLuaObject = nil
  self.bCreateFinished = false
  self.CreateCallBack = nil
  self.CreateLuaObject = nil
  self.CreateArgs = nil
  self.NextControllerNameIndex = 0
  self.ControllerNameBase = nil
  if self.OwnerSubModule and self.OwnerSubModule.Delegate_OnSubModuleUnInitialize then
    self.OwnerUnInitializeBindID = self.OwnerSubModule.Delegate_OnSubModuleUnInitialize:Register(self, self.OnOwnerSubModuleUnInitialize)
  end
end

function UIPoolV2Handle:OnDestroy()
  self:ReleaseAll()
  self:UnbindAllSubModuleFallbacks()
  self.CreateCallBack = nil
  self.CreateLuaObject = nil
  self.CreateArgs = nil
  self.ExpansionCallBack = nil
  self.ExpansionLuaObject = nil
  self.CPPUIManager = nil
  self.WidgetPoolV2Manager = nil
  self.UsingMap = {}
  self.OwnerSubModule = nil
  self.PickFallbackSubModules = {}
  self.OwnerUnInitializeBindID = nil
  self.NextControllerNameIndex = 0
  self.ControllerNameBase = nil
end

function UIPoolV2Handle:BindCreateCallBack(luaObject, callback, ...)
  self.CreateLuaObject = luaObject
  self.CreateCallBack = callback
  self.CreateArgs = {
    ...
  }
  self:TryInvokeCreateCallBack()
end

function UIPoolV2Handle:NotifyCreateFinished()
  self.bCreateFinished = true
  self:TryInvokeCreateCallBack()
end

function UIPoolV2Handle:TryInvokeCreateCallBack()
  if not self.bCreateFinished then
    return
  end
  if type(self.CreateCallBack) ~= "function" or type(self.CreateLuaObject) ~= "table" then
    return
  end
  local callback = self.CreateCallBack
  local luaObject = self.CreateLuaObject
  local args = self.CreateArgs or {}
  self.CreateCallBack = nil
  self.CreateLuaObject = nil
  self.CreateArgs = nil
  callback(luaObject, self, table.unpack(args))
end

function UIPoolV2Handle:UnbindAllSubModuleFallbacks()
  if self.OwnerSubModule and self.OwnerUnInitializeBindID and self.OwnerSubModule.Delegate_OnSubModuleUnInitialize then
    self.OwnerSubModule.Delegate_OnSubModuleUnInitialize:UnRegister(self.OwnerUnInitializeBindID)
  end
  self.OwnerUnInitializeBindID = nil
  for subModule, bindID in pairs(self.PickFallbackSubModules) do
    if subModule and subModule.Delegate_OnSubModuleUnInitialize and bindID then
      subModule.Delegate_OnSubModuleUnInitialize:UnRegister(bindID)
    end
  end
  self.PickFallbackSubModules = {}
end

function UIPoolV2Handle:OnOwnerSubModuleUnInitialize(subModule)
  if subModule ~= self.OwnerSubModule then
    return
  end
  _SP.UIManager:DestroyUIPool(self)
end

function UIPoolV2Handle:OnPickFallbackSubModuleUnInitialize(subModule)
  local toPush = {}
  for widget, info in pairs(self.UsingMap) do
    if info.SubModule == subModule then
      toPush[#toPush + 1] = widget
    end
  end
  for i = 1, #toPush do
    self:Push(toPush[i])
  end
end

function UIPoolV2Handle:TryRegisterPickFallback(subModule)
  if nil == subModule or nil == subModule.Delegate_OnSubModuleUnInitialize then
    return
  end
  if nil ~= self.PickFallbackSubModules[subModule] then
    return
  end
  self.PickFallbackSubModules[subModule] = subModule.Delegate_OnSubModuleUnInitialize:Register(self, self.OnPickFallbackSubModuleUnInitialize)
end

function UIPoolV2Handle:TryUnregisterPickFallbackIfIdle(subModule)
  if nil == subModule or nil == self.PickFallbackSubModules[subModule] then
    return
  end
  for _, info in pairs(self.UsingMap) do
    if info.SubModule == subModule then
      return
    end
  end
  local bindID = self.PickFallbackSubModules[subModule]
  if subModule.Delegate_OnSubModuleUnInitialize then
    subModule.Delegate_OnSubModuleUnInitialize:UnRegister(bindID)
  end
  self.PickFallbackSubModules[subModule] = nil
end

function UIPoolV2Handle:HasControllerPath()
  return self.ControllerPath ~= nil and self.ControllerPath ~= ""
end

function UIPoolV2Handle:GetControllerNameBase()
  if self.ControllerNameBase ~= nil and self.ControllerNameBase ~= "" then
    return self.ControllerNameBase
  end
  local s = tostring(self.AssetPath or "")
  local name = s:match("([^/\\]+)$") or s
  name = name:match("^([^%.]+)") or name
  name = name:gsub("_C$", "")
  if "" == name then
    name = "UIPoolV2Item"
  end
  self.ControllerNameBase = name
  return name
end

function UIPoolV2Handle:AllocateUniqueControllerName()
  self.NextControllerNameIndex = (self.NextControllerNameIndex or 0) + 1
  return string.format("%s_%d", self:GetControllerNameBase(), self.NextControllerNameIndex)
end

function UIPoolV2Handle:Pick(subModule, parentController, extras)
  if not self.WidgetPoolV2Manager then
    return nil
  end
  if self:HasControllerPath() and (nil == subModule or nil == parentController or nil == parentController.ControllerID) then
    _SP.Logger.LogWarn("UIPoolV2Handle:Pick missing SubModule/ParentController HandleID=%s", tostring(self.HandleID))
    return nil
  end
  local widget = self.WidgetPoolV2Manager:PickWidgetByHandleID(self.HandleID)
  if nil == widget then
    return nil
  end
  local controllerID
  if self:HasControllerPath() then
    local dynamicInfo = ShallowCopyExtras(extras)
    dynamicInfo.LuaFile = self.ControllerPath
    dynamicInfo.WidgetPath = self.AssetPath
    dynamicInfo.ControllerName = self:AllocateUniqueControllerName()
    controllerID = _SP.UIManager.UILoader:CreateDynamicControllerFromExistingUserWidget(widget, subModule, parentController.ControllerID, dynamicInfo, extras and extras.EntryWidgetIndex or nil, extras and extras.WidgetNameInWidgetTree or nil)
    if nil == controllerID then
      self.WidgetPoolV2Manager:PushWidgetByHandleID(self.HandleID, widget)
      _SP.Logger.LogWarn("UIPoolV2Handle:Pick CreateDynamicController failed HandleID=%s", tostring(self.HandleID))
      return nil
    end
    local viewModel = subModule.GetViewModel and subModule:GetViewModel() or nil
    local controller = viewModel and viewModel:GetWidgetLuaObjectByID(controllerID) or nil
    if nil ~= controller and nil ~= controller.OnInitialize_ControllerBase then
      controller:OnInitialize_ControllerBase()
    end
  end
  self.UsingMap[widget] = {
    Widget = widget,
    ControllerID = controllerID,
    SubModule = subModule
  }
  self:TryRegisterPickFallback(subModule)
  if self:HasControllerPath() then
    return widget, controllerID
  end
  return widget
end

function UIPoolV2Handle:DestroyUsingController(info)
  if info and info.ControllerID then
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(info.ControllerID)
    info.ControllerID = nil
  end
end

function UIPoolV2Handle:Push(widget)
  if not self.WidgetPoolV2Manager or nil == widget then
    return
  end
  local info = self.UsingMap[widget]
  if nil == info then
    _SP.Logger.LogWarn("UIPoolV2Handle:Push widget not in UsingMap HandleID=%s", tostring(self.HandleID))
    return
  end
  local subModule = info.SubModule
  self:DestroyUsingController(info)
  self.WidgetPoolV2Manager:PushWidgetByHandleID(self.HandleID, widget)
  self.UsingMap[widget] = nil
  self:TryUnregisterPickFallbackIfIdle(subModule)
end

function UIPoolV2Handle:Release(widget)
  if not self.WidgetPoolV2Manager or nil == widget then
    return
  end
  local info = self.UsingMap[widget]
  if nil == info then
    _SP.Logger.LogWarn("UIPoolV2Handle:Release widget not in UsingMap HandleID=%s", tostring(self.HandleID))
    return
  end
  local subModule = info.SubModule
  self:DestroyUsingController(info)
  local arr = UE.TArray(UE.UUserWidget)
  arr:Add(widget)
  self.WidgetPoolV2Manager:ReleaseByHandleID(self.HandleID, arr)
  self.UsingMap[widget] = nil
  self:TryUnregisterPickFallbackIfIdle(subModule)
end

function UIPoolV2Handle:ReleaseAll()
  if not self.WidgetPoolV2Manager then
    return
  end
  for widget, info in pairs(self.UsingMap) do
    self:DestroyUsingController(info)
  end
  self.UsingMap = {}
  self:UnbindAllSubModuleFallbacks()
  self.WidgetPoolV2Manager:ReleaseHandleAll(self.HandleID)
end

function UIPoolV2Handle:GetFreeNum()
  if not self.WidgetPoolV2Manager then
    return 0
  end
  return self.WidgetPoolV2Manager:GetHandleFreeNum(self.HandleID)
end

function UIPoolV2Handle:OnExpansionBegin(luaObject, callback)
  self.bExpanding = true
  if type(callback) == "function" and type(luaObject) == "table" then
    self.ExpansionLuaObject = luaObject
    self.ExpansionCallBack = callback
  end
end

function UIPoolV2Handle:OnExpansionFinish()
  self.bExpanding = false
  if self.ExpansionCallBack ~= nil then
    local callback = self.ExpansionCallBack
    local luaObject = self.ExpansionLuaObject
    self.ExpansionCallBack = nil
    self.ExpansionLuaObject = nil
    callback(luaObject, self.HandleID)
  end
end

function UIPoolV2Handle:IsExpanding()
  return self.bExpanding == true
end

function UIPoolV2Handle:IsCreateFinishedAndIdle()
  return self.bCreateFinished == true and not self:IsExpanding()
end

function UIPoolV2Handle:GetAssetPath()
  return self.AssetPath
end

return UIPoolV2Handle
