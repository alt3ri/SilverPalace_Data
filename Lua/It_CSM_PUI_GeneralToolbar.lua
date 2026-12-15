local It_CSM_PUI_GeneralToolbar = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_GeneralToolbar:OnConstruct_Extend()
  self.bNeedCheckInputDevice = true
  self.BindHandles = {}
  self.BindHandles.Items = {}
  self.RedDotHandleMap = {}
  self.IconPathList = {}
  self:BindUniFallViewEvent()
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Common_Tab_Primary_" .. self.ID)
  self.OnTabSelected = _SP.DeclarationUtil.LuaDelegate()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  self.RedDotUIModule = _SP.ModuleManager:GetSubModule("RedDotUI")
end

function It_CSM_PUI_GeneralToolbar:OnDestruct_Extend()
  self:UnBindEventOnTabSelected()
  self:UnBindUniFallViewEvent()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, RedDotHandle in pairs(self.RedDotHandleMap) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
  end
  self.RedDotHandleMap = {}
end

function It_CSM_PUI_GeneralToolbar:SetTabIconList(InTabIconPathList, BaseSelect, RedDotInfoList)
  self.IconPathList = InTabIconPathList
  self.SelectIndex = BaseSelect or 1
  self.RedDotInfoList = RedDotInfoList or {}
  self.WidgetBP.List_Tab:BP_SetListItems(#self.IconPathList)
  if BaseSelect then
    self.OnTabSelected:ExecuteIfBind(self.SelectIndex)
  end
end

function It_CSM_PUI_GeneralToolbar:SelectTabByIndex(NewSelect)
  NewSelect = NewSelect or 1
  self:JumpToTabUseIndex(math.max(1, math.min(NewSelect, #self.IconPathList)))
end

function It_CSM_PUI_GeneralToolbar:BindEventOnTabSelected(LuaObject, CallBack)
  self.OnTabSelected:Bind(LuaObject, CallBack)
end

function It_CSM_PUI_GeneralToolbar:UnBindEventOnTabSelected()
  self.OnTabSelected:UnBind()
end

function It_CSM_PUI_GeneralToolbar:PrevTab()
  local index = math.max(1, self.SelectIndex - 1)
  self:SimulateClickTab(index)
end

function It_CSM_PUI_GeneralToolbar:NextTab()
  local index = math.min(#self.IconPathList, self.SelectIndex + 1)
  self:SimulateClickTab(index)
end

function It_CSM_PUI_GeneralToolbar:SimulateClickTab(index)
  if self.WidgetBP.List_Tab then
    self.WidgetBP.List_Tab:BP_ScrollItemIntoView(index - 1)
    local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(index - 1)
    if Widget and Widget.Btn_ClickArea and Widget.Btn_ClickArea.OnClicked then
      Widget.Btn_ClickArea.OnClicked:Broadcast()
    end
  end
end

function It_CSM_PUI_GeneralToolbar:BindUniFallViewEvent()
  self:UnBindUniFallViewEvent()
  self.BindHandles.Initialized = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.BindHandles.Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function It_CSM_PUI_GeneralToolbar:UnBindUniFallViewEvent()
  for _, v in pairs(self.BindHandles.Items) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.BindHandles.Items = {}
  if self.BindHandles.Initialized then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandles.Initialized)
  end
  self.BindHandles.Initialized = nil
  if self.BindHandles.Released then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandles.Released)
  end
  self.BindHandles.Released = nil
end

function It_CSM_PUI_GeneralToolbar:OnEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  self.BindHandles.Items[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedButtonItem, Index)
  Widget:NativeSetSelect(self.SelectIndex == Index)
  if self.IconPathList[Index] then
    self.IconLoader:LoadIcon(self.IconPathList[Index], self, self.OnLoadTabIcon, Index)
  else
    _SP.Logger.LogError("c_UMG_BagSelectColumn:OnEntryInitialized() itemFilterData.TabIcon is nil ")
  end
  if self.RedDotUIModule then
    local RedDotInfo = self.RedDotInfoList[Index]
    if RedDotInfo and RedDotInfo.RedDotConfigType then
      self.RedDotHandleMap[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotInfo.RedDotConfigType, Widget.UMG_Common_RedDot, RedDotInfo.DynamicID)
    end
  end
end

function It_CSM_PUI_GeneralToolbar:OnEntryReleased(DeleID, Index, Widget)
  Index = Index + 1
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandles.Items[Index])
  self.BindHandles.Items[Index] = nil
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotHandleMap[Index]
    if RedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
      self.RedDotHandleMap[Index] = nil
    end
  end
end

function It_CSM_PUI_GeneralToolbar:OnLoadTabIcon(Image, Index)
  local widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index - 1)
  if Image and widget then
    widget:NativeSetIcon(Image)
  end
end

function It_CSM_PUI_GeneralToolbar:OnClickedButtonItem(DeleID, Index)
  if self.SelectIndex == Index then
    return
  end
  self:JumpToTabUseIndex(Index)
end

function It_CSM_PUI_GeneralToolbar:JumpToTabUseIndex(Index)
  local ItemsNum = self.WidgetBP.List_Tab:GetListItems()
  for i = 1, ItemsNum do
    local EntryWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(i - 1)
    if EntryWidget then
      EntryWidget:NativeSetSelect(false)
    end
  end
  self.SelectIndex = Index
  local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.SelectIndex - 1)
  if not Widget then
    self.WidgetBP.List_Tab:BP_ScrollItemIntoTop(Index - 1)
    Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.SelectIndex - 1)
  end
  if Widget then
    Widget:NativeSetSelect(true)
  end
  self.OnTabSelected:ExecuteIfBind(self.SelectIndex)
end

function It_CSM_PUI_GeneralToolbar:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    if self.WidgetBP.Key_Console_L and self.WidgetBP.Key_Console_R then
      self.WidgetBP.Key_Console_L:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Key_Console_R:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Key_Console_L:WBPSetText("<img id=\"Gamepad_LeftShoulder\"/>")
      self.WidgetBP.Key_Console_R:WBPSetText("<img id=\"Gamepad_RightShoulder\"/>")
    end
  elseif 1 == InputDeviceType and self.WidgetBP.Key_Console_L and self.WidgetBP.Key_Console_R then
    self.WidgetBP.Key_Console_L:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Key_Console_R:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Key_Console_L:WBPSetText("<img id=\"Q\"/>")
    self.WidgetBP.Key_Console_R:WBPSetText("<img id=\"E\"/>")
  end
end

return It_CSM_PUI_GeneralToolbar
