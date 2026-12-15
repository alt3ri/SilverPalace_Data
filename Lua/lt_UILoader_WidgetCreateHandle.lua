local lt_UILoader_WidgetCreateHandle = {}

function lt_UILoader_WidgetCreateHandle:OnConstruct(UILoader, WidgetInfoTbl, ParentSubModule, Tag)
  self.UILoader = UILoader
  self.WidgetInfoTbl = WidgetInfoTbl
  self.ParentSubModule = ParentSubModule
  self.Tag = Tag
  self.Delegate_OnWidgetCreated = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnWidgetLoaded = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnWidgetLoadFailed = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnWidgetCreateFailed = _SP.DeclarationUtil.LuaDelegate()
  self.bAutoInitializeController = true
  self.bHaveLoaded = false
  self.CreateWidgetInfo = {}
  self.WidgetIDList = _SP.DeclarationUtil.LuaTuple()
  self.UIAssetLoadingHandleIDList = {}
  self.bIsActive = true
  self.OwnControllerIDTbl = {}
end

function lt_UILoader_WidgetCreateHandle:BindWidgetCreatedEvent(LuaObject, CallBack, ...)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.Delegate_OnWidgetCreated:Bind(LuaObject, CallBack, ...)
end

function lt_UILoader_WidgetCreateHandle:BindWidgetLoadedEvent(LuaObject, CallBack, ...)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.Delegate_OnWidgetLoaded:Bind(LuaObject, CallBack, ...)
end

function lt_UILoader_WidgetCreateHandle:UnBindWidgetCreatedEvent()
  self.Delegate_OnWidgetCreated:UnBind()
end

function lt_UILoader_WidgetCreateHandle:BindWidgetCreateFailedEvent(LuaObject, CallBack, ...)
  if not self.bIsActive then
    return
  end
  self.Delegate_OnWidgetCreateFailed:Bind(LuaObject, CallBack, ...)
  self.bCreationFailureBound = self.Delegate_OnWidgetCreateFailed:IsBinded()
  self:DeliverWidgetCreationFailure()
end

function lt_UILoader_WidgetCreateHandle:UnBindWidgetCreateFailedEvent()
  self.bCreationFailureBound = false
  self.Delegate_OnWidgetCreateFailed:UnBind()
end

function lt_UILoader_WidgetCreateHandle:DeliverWidgetCreationFailure()
  if not (self.bIsActive and self.CreationFailureReason and self.bCreationFailureBound) or self.bCreationFailureDelivered then
    return
  end
  self.bCreationFailureDelivered = true
  self.Delegate_OnWidgetCreateFailed:ExecuteIfBind(self.CreationFailureReason, self.FailedControllerID)
end

function lt_UILoader_WidgetCreateHandle:OnUserWidgetCreationFailed(ControllerID, Reason)
  if not self.bIsActive then
    return
  end
  self.CreationFailureReason = Reason
  self.FailedControllerID = ControllerID
  self.bCreationFailureDelivered = false
  self:DeliverWidgetCreationFailure()
end

function lt_UILoader_WidgetCreateHandle:BindWidgetLoadFailedEvent(LuaObject, CallBack, ...)
  if not self.bIsActive then
    return
  end
  self.Delegate_OnWidgetLoadFailed:Bind(LuaObject, CallBack, ...)
  if self.LoadFailureReason then
    self.Delegate_OnWidgetLoadFailed:ExecuteIfBind(self.LoadFailureReason)
  end
end

function lt_UILoader_WidgetCreateHandle:UnBindWidgetLoadedEvent()
  self.Delegate_OnWidgetLoaded:UnBind()
end

function lt_UILoader_WidgetCreateHandle:SetAutoInitializeController(bNeedAuto)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.bAutoInitializeController = bNeedAuto
end

function lt_UILoader_WidgetCreateHandle:CreateWidget_Inner(CreateWidgetInfo)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  local UILoader = self.UILoader
  local ControllerIDs = UILoader:CreateUserWidget_Dynamic(self.UIAssetLoadingHandleIDList, self.bAutoInitializeController, self.ParentSubModule, self.ParentSubModule.ViewModelID, self, self.OnUserWidgetCreated, CreateWidgetInfo.Params)
  for _, ControllerID in ipairs(ControllerIDs) do
    if self.bIsActive then
      self.OwnControllerIDTbl[ControllerID] = true
    else
      UILoader:DestroyCreatedUserWidget(ControllerID)
    end
  end
  if self.bIsActive and ControllerIDs[1] then
    UILoader:BindUserWidgetCreationFailed(ControllerIDs[1], self, self.OnUserWidgetCreationFailed)
  end
end

function lt_UILoader_WidgetCreateHandle:IsLoaded()
  return self.bHaveLoaded
end

function lt_UILoader_WidgetCreateHandle:LoadWidget()
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  if self.bHaveLoaded == true then
    return
  end
  if self.WidgetInfoTbl ~= nil then
    self.UIAssetLoadingHandleIDList = self.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, self.WidgetInfoTbl, self.Tag, self, self.OnUserWidgetLoaded)
    if self.UIAssetLoadingHandleIDList[1] then
      self.UILoader:BindUserWidgetLoadFailed(self.UIAssetLoadingHandleIDList[1], self, self.OnUserWidgetLoadFailed)
    end
  end
end

function lt_UILoader_WidgetCreateHandle:OnUserWidgetLoadFailed(HandleID, Reason)
  if not self.bIsActive or self.LoadFailureReason then
    return
  end
  self.LoadFailureReason = Reason
  self.bHaveLoaded = false
  self.CreateWidgetInfo = {}
  self.Delegate_OnWidgetLoadFailed:ExecuteIfBind(Reason)
end

function lt_UILoader_WidgetCreateHandle:OnUserWidgetLoaded(UIAssetLoadingHandleIDList, LoadedAssetList)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.bHaveLoaded = true
  local PendingCreates = self.CreateWidgetInfo
  self.CreateWidgetInfo = {}
  self.Delegate_OnWidgetLoaded:ExecuteIfBind()
  for _, CreateInfo in ipairs(PendingCreates) do
    if not self.bIsActive then
      break
    end
    self:CreateWidget_Inner(CreateInfo)
  end
end

function lt_UILoader_WidgetCreateHandle:CreateWidget(...)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  if self.bHaveLoaded == true then
    self:CreateWidget_Inner({
      Params = {
        ...
      }
    })
  else
    self.CreateWidgetInfo[#self.CreateWidgetInfo + 1] = {
      Params = {
        ...
      }
    }
  end
end

function lt_UILoader_WidgetCreateHandle:OnUserWidgetCreated(ControllerIDList, CreateParams)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  for k, v in pairs(ControllerIDList) do
    self.WidgetIDList:add(v, true)
  end
  CreateParams = CreateParams or {}
  self.Delegate_OnWidgetCreated:ExecuteIfBind(ControllerIDList, table.unpack(CreateParams))
end

function lt_UILoader_WidgetCreateHandle:DestroyWidget(ControllerID)
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.OwnControllerIDTbl[ControllerID] = nil
  self.UILoader:DestroyCreatedUserWidget(ControllerID)
end

function lt_UILoader_WidgetCreateHandle:ReleaseAll()
  if self.bIsActive == false then
    _SP.Logger.LogWarn("lt_UILoader_WidgetCreateHandle bIsActive is false")
    return
  end
  self.bIsActive = false
  local LoadingIDs = {}
  for i = 1, #self.UIAssetLoadingHandleIDList do
    LoadingIDs[i] = self.UIAssetLoadingHandleIDList[i]
  end
  self.UIAssetLoadingHandleIDList = {}
  for ControllerID in pairs(self.OwnControllerIDTbl) do
    self.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
  for k, v in pairs(self.WidgetIDList) do
    if not self.OwnControllerIDTbl[k] then
      self.UILoader:DestroyCreatedUserWidget(k)
    end
  end
  for k, v in ipairs(LoadingIDs) do
    self.UILoader:ReleaseLoadedAsset(v)
  end
  self.WidgetIDList = {}
  self.OwnControllerIDTbl = {}
  self.CreateWidgetInfo = {}
  self.UIAssetLoadingHandleIDList = {}
  self.UILoader = nil
  self.Delegate_OnWidgetCreated:UnBind()
  self.Delegate_OnWidgetLoaded:UnBind()
  self.Delegate_OnWidgetLoadFailed:UnBind()
  self:UnBindWidgetCreateFailedEvent()
end

return lt_UILoader_WidgetCreateHandle
