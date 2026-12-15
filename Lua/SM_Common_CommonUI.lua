local SM_Common_CommonUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_CommonUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CommonUI/SMC_Common_CommonUI"):New()
SM_Common_CommonUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CommonUI/SL_Common_CommonUI"):New()
SM_Common_CommonUI.TabIconListControllerIDs = {}
SM_Common_CommonUI.TabIconListControllerTable = {}

function SM_Common_CommonUI:OnInitialize(MainModuleConfig)
  self.TabIconListControllerIDs = {}
  self.TabIconListControllerTable = {}
  self.TabIconListLoadHandleIDs = {}
  self.TabIconListCreateFinishEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_CommonUI:CreateTabIconListWidget(Tag, ParentWidget)
  self.TabIconListLoadHandleIDs[Tag] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self, {
    self.SubModuleConfig.TabIconListPath.UMG_Common_TabIconList_PC
  }, Tag, self, self.OnLoadOverTabIconListWidget, Tag, ParentWidget)
end

function SM_Common_CommonUI:OnLoadOverTabIconListWidget(HandleID, LoadedWidget, Tag, ParentWidget)
  self.TabIconListControllerIDs[Tag] = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self, self:GetViewModel().ViewModelID, self, self.OnCreateOverTabIconListWidget, Tag, ParentWidget)
end

function SM_Common_CommonUI:OnCreateOverTabIconListWidget(HandleID, Tag, ParentWidget)
  local ControllerID = self.TabIconListControllerIDs[Tag][1]
  local Controller = self:GetViewModel():GetWidgetLuaObjectByID(ControllerID)
  self.TabIconListControllerTable[Tag] = Controller
  if ParentWidget then
    ParentWidget:AddChild(Controller.WidgetBP)
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Controller.WidgetBP)
    Slot:SetAutoSize(true)
    local Anchor = UE.FAnchors()
    Anchor.Minimum = UE.FVector2D(0, 0)
    Anchor.Maximum = UE.FVector2D(1, 0)
    Slot:SetAnchors(Anchor)
    local Padding = UE.FMargin()
    Padding.Left = 0
    Padding.Right = 0
    Padding.Top = 0
    Padding.Bottom = 0
    Slot:SetOffsets(Padding)
  end
  if self.TabIconListCreateFinishEvent then
    self.TabIconListCreateFinishEvent:Broadcast(Tag)
  end
end

function SM_Common_CommonUI:RegisterOnTabIconListCreateFinished(Obj, Func)
  if self.TabIconListCreateFinishEvent then
    return self.TabIconListCreateFinishEvent:Register(Obj, Func)
  end
end

function SM_Common_CommonUI:UnRegisterOnTabIconListCreateFinished(BindID)
  if self.TabIconListCreateFinishEvent then
    self.TabIconListCreateFinishEvent:UnRegister(BindID)
  end
end

function SM_Common_CommonUI:ShowTabIconListWidget(Tag, Num, IconPathList, LuaObject, Callback, SelectIndex)
  local Controller = self.TabIconListControllerTable[Tag]
  if Controller then
    Controller:SetTabInfoList(Num, LuaObject, Callback, IconPathList, SelectIndex)
    Controller.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Controller:OnShow()
  end
end

function SM_Common_CommonUI:HideTabIconListWidget(Tag)
  local Controller = self.TabIconListControllerTable[Tag]
  if Controller then
    Controller.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    Controller:OnHidden()
  end
end

function SM_Common_CommonUI:SwitchSelectIndex(Tag, Index)
  local Controller = self.TabIconListControllerTable[Tag]
  if Controller then
    Controller:SwitchSelectIndex(Index)
  end
end

function SM_Common_CommonUI:DestroyCreatedUserWidget(Tag)
  if self.TabIconListControllerIDs[Tag] ~= nil then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.TabIconListControllerIDs[Tag][1])
    self.TabIconListControllerIDs[Tag] = nil
    self.TabIconListControllerTable[Tag] = nil
  end
  if nil ~= self.TabIconListLoadHandleIDs[Tag] then
    for _, HandleID in pairs(self.TabIconListLoadHandleIDs[Tag]) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
    self.TabIconListLoadHandleIDs[Tag] = nil
  end
end

function SM_Common_CommonUI:LockTab(Tag, Index)
  local Controller = self.TabIconListControllerTable[Tag]
  if Controller then
    Controller:LockTab(Index)
  end
end

function SM_Common_CommonUI:UnlockTab(Tag, Index)
  local Controller = self.TabIconListControllerTable[Tag]
  if Controller then
    Controller:UnlockTab(Index)
  end
end

function SM_Common_CommonUI:OnUnInitialize()
end

return SM_Common_CommonUI
