local It_CSM_PUI_UniFallView = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_UniFallView:OnConstruct_Extend()
  self.BindHandler = {}
  self.BindIndexMap = {}
end

function It_CSM_PUI_UniFallView:OnDestruct_Extend()
  self:UnRegisterUniFallViewBind()
end

function It_CSM_PUI_UniFallView:RegisterUniFallViewBind(InData)
  self.InData = {
    LuaObject = InData.LuaObject,
    BP_OnEntryInitialized = InData.BP_OnEntryInitialized,
    BP_OnEntryInitializedParam = InData.BP_OnEntryInitializedParam or {},
    BP_OnEntryReleased = InData.BP_OnEntryReleased,
    BP_OnEntryReleasedParam = InData.BP_OnEntryReleasedParam or {},
    BP_OnListInitFinished = InData.BP_OnListInitFinished,
    BP_OnListInitFinishedParam = InData.BP_OnListInitFinishedParam or {},
    BP_OnFinishedScrolling = InData.BP_OnFinishedScrolling,
    BP_OnMouseButtonDownOrUp = InData.BP_OnMouseButtonDownOrUp,
    BP_OnMouseWheel = InData.BP_OnMouseWheel,
    ItemBindFunc = InData.ItemBindFunc,
    ItemUnBindFunc = InData.ItemUnBindFunc
  }
  if not self.InData.LuaObject then
    _SP.Logger.LogWarn("It_CSM_PUI_UniFallView:RegisterUniFallViewBind InData.LuaObject is nil")
    return
  end
  self:UnRegisterUniFallViewBind()
  if self.InData.BP_OnEntryInitialized ~= nil then
    self.BindHandler.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.BP_OnEntryInitialized, self, self.OnUniFallViewItemInitialized, self.InData.BP_OnEntryInitializedParam)
  end
  if self.InData.BP_OnEntryReleased ~= nil then
    self.BindHandler.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.BP_OnEntryReleased, self, self.OnUniFallViewItemReleased, self.InData.BP_OnEntryReleasedParam)
  end
  if self.InData.BP_OnListInitFinished ~= nil then
    self.BindHandler.Finished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.BP_OnListInitFinished, self, self.OnUniFallViewListInitFinished, self.InData.BP_OnListInitFinishedParam)
  end
  if self.InData.BP_OnMouseWheel ~= nil then
    self.BindHandler.MouseWheel = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.BP_OnMouseWheel, self, self.OnUniFallViewMouseWheel)
  end
  if self.InData.BP_OnFinishedScrolling ~= nil then
    self.BindHandler.FinishedScrolling = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.BP_OnFinishedScrolling, self, self.OnUniFallViewFinishedScrolling)
  end
  if self.InData.BP_OnMouseButtonDownOrUp ~= nil then
    self.BindHandler.MouseButton = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.BP_OnMouseButtonDownOrUp, self, self.OnUniFallViewMouseButtonDownOrUp)
  end
end

function It_CSM_PUI_UniFallView:UnRegisterUniFallViewBind()
  if self.InData and self.InData.ItemUnBindFunc ~= nil then
    for index, Widget in pairs(self.BindIndexMap) do
      self.InData.ItemUnBindFunc(self.InData.LuaObject, index, Widget)
    end
  end
  for k, v in pairs(self.BindHandler) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindIndexMap = {}
end

function It_CSM_PUI_UniFallView:OnUniFallViewItemInitialized(DelegateID, Index, Widget, Param)
  local realIndex = Index + 1
  if self.BindIndexMap[realIndex] then
    local oldWidget = self.BindIndexMap[realIndex]
    if self.InData.ItemUnBindFunc ~= nil then
      self.InData.ItemUnBindFunc(self.InData.LuaObject, realIndex, oldWidget)
    end
  end
  self.BindIndexMap[realIndex] = Widget
  if nil ~= self.InData.ItemBindFunc then
    self.InData.ItemBindFunc(self.InData.LuaObject, realIndex, Widget)
  end
  if nil ~= self.InData.BP_OnEntryInitialized then
    self.InData.BP_OnEntryInitialized(self.InData.LuaObject, realIndex, Widget, table.unpack(Param))
  end
end

function It_CSM_PUI_UniFallView:OnUniFallViewItemReleased(DelegateID, Index, Widget, Param)
  local realIndex = Index + 1
  if self.InData.ItemUnBindFunc ~= nil then
    self.InData.ItemUnBindFunc(self.InData.LuaObject, realIndex, Widget)
  end
  self.BindIndexMap[realIndex] = nil
  if nil ~= self.InData.BP_OnEntryReleased then
    self.InData.BP_OnEntryReleased(self.InData.LuaObject, realIndex, Widget, table.unpack(Param))
  end
end

function It_CSM_PUI_UniFallView:OnUniFallViewListInitFinished(DelegateID, Param)
  if self.InData.BP_OnListInitFinished ~= nil then
    self.InData.BP_OnListInitFinished(self.InData.LuaObject, table.unpack(Param))
  end
end

function It_CSM_PUI_UniFallView:OnUniFallViewMouseWheel(DelegateID, wheelDelta)
  if self.InData.BP_OnMouseWheel ~= nil then
    self.InData.BP_OnMouseWheel(self.InData.LuaObject, wheelDelta)
  end
end

function It_CSM_PUI_UniFallView:OnUniFallViewFinishedScrolling(DelegateID)
  if self.InData.BP_OnFinishedScrolling ~= nil then
    self.InData.BP_OnFinishedScrolling(self.InData.LuaObject)
  end
end

function It_CSM_PUI_UniFallView:OnUniFallViewMouseButtonDownOrUp(DelegateID, state)
  if self.InData.BP_OnMouseButtonDownOrUp ~= nil then
    self.InData.BP_OnMouseButtonDownOrUp(self.InData.LuaObject, 1 == state)
  end
end

function It_CSM_PUI_UniFallView:GetListLength()
  return self.WidgetBP:GetEntryListNum()
end

function It_CSM_PUI_UniFallView:BP_ResetItems(InNumber)
  self.WidgetBP:BP_ResetItems(InNumber)
end

function It_CSM_PUI_UniFallView:BP_SetListItems(InNumber)
  self.WidgetBP:BP_SetListItems(InNumber)
end

function It_CSM_PUI_UniFallView:AddListItemAtEnd()
  return self.WidgetBP:AddItem()
end

function It_CSM_PUI_UniFallView:AddListItemAtEndByNum(InNumber)
  return self.WidgetBP:AddItems(InNumber)
end

function It_CSM_PUI_UniFallView:RemoveListItemByIndex(ListIndex)
  return self.WidgetBP:GetEntryWidgetFromItem(ListIndex - 1)
end

function It_CSM_PUI_UniFallView:RemoveItemByIndexArray(IndexArray)
  return self.WidgetBP:RemoveItemByIndexArray(IndexArray)
end

return It_CSM_PUI_UniFallView
