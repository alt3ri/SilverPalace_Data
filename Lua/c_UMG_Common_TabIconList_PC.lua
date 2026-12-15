local c_UMG_Common_TabIconList_PC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_TabIconList_PC:OnInitialize()
  self.TabBtnListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_TabList.BP_OnEntryInitialized, self, self.OnTabBtnListEntryInitialized)
  self.ItemBindIDTable = {}
  self.IconBindIDTable = {}
  self.SelectWidget = nil
  self.LockedTabs = {}
end

function c_UMG_Common_TabIconList_PC:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBtnListInitHandle)
end

function c_UMG_Common_TabIconList_PC:SetTabInfoList(Num, LuaObject, Callback, IconPathList, SelectIndex)
  self.TabListNum = Num
  self.TabListLuaObject = LuaObject
  self.TabListCallback = Callback
  self.IconPathList = IconPathList
  self.FirstSelectIndex = SelectIndex
end

function c_UMG_Common_TabIconList_PC:SwitchSelectIndex(Index)
  self:OnItemClicked(nil, Index)
end

function c_UMG_Common_TabIconList_PC:OnShow()
  self:OnInitNavigation()
  if self.TabListNum > 0 then
    self.WidgetBP.UniFallView_TabList:BP_SetListItems(self.TabListNum)
  end
end

function c_UMG_Common_TabIconList_PC:OnTabBtnListEntryInitialized(DelegateID, ItemIndex, Widget)
  local Index = ItemIndex + 1
  if self.IconPathList and self.IconPathList[Index] then
    local IconPath = self.IconPathList[Index]
    local handle = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(IconPath, self, self.OnLoadItemIcon, Widget)
    self.IconBindIDTable[Widget] = handle
  end
  if self.ItemBindIDTable[Index] then
    for _, ID in pairs(self.ItemBindIDTable[Index]) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ID)
    end
  end
  if self.FirstSelectIndex == Index then
    self.SelectWidget = Widget
    self.SelectWidget:PlayAnimation(self.SelectWidget.Anim_Tab_Panel_Select)
  end
  self.ItemBindIDTable[Index] = {}
  self.ItemBindIDTable[Index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnPressed, self, self.OnItemPressed, Widget)
  self.ItemBindIDTable[Index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnReleased, self, self.OnItemReleased, Widget)
  self.ItemBindIDTable[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnHovered, self, self.OnItemHovered, Widget, Index)
  self.ItemBindIDTable[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnUnhovered, self, self.OnItemUnhovered, Widget, Index)
  self.ItemBindIDTable[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnItemClicked, Index)
end

function c_UMG_Common_TabIconList_PC:OnItemPressed(DelegateID, Widget)
  Widget:PlayAnimation(Widget.Anim_Tab_Panel_Click)
end

function c_UMG_Common_TabIconList_PC:OnItemReleased(DelegateID, Widget)
  Widget:PlayAnimationReverse(Widget.Anim_Tab_Panel_Click)
  if self.SelectWidget == Widget then
    self.SelectWidget:PlayAnimation(self.SelectWidget.Anim_Tab_Panel_Select)
  end
end

function c_UMG_Common_TabIconList_PC:OnItemHovered(DelegateID, Widget, Index)
  if nil == Widget or self.SelectWidget == Widget then
    return
  end
  if self.LockedTabs[Index] then
    return
  end
  Widget:StopAnimation(Widget.Anim_Tab_Panel_Disperse)
  Widget:PlayAnimation(Widget.Anim_Tab_Panel_Focus)
end

function c_UMG_Common_TabIconList_PC:OnItemUnhovered(DelegateID, Widget, Index)
  if nil == Widget or self.SelectWidget == Widget then
    return
  end
  if self.LockedTabs[Index] then
    return
  end
  Widget:StopAnimation(Widget.Anim_Tab_Panel_Focus)
  Widget:PlayAnimation(Widget.Anim_Tab_Panel_Disperse)
end

function c_UMG_Common_TabIconList_PC:OnItemClicked(DelegateID, Index)
  local Widget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(Index - 1)
  if nil == Widget or self.SelectWidget == Widget then
    return
  end
  self.TabListCallback(self.TabListLuaObject, Index)
  if self.LockedTabs[Index] then
    _SP.Logger.LogFormat("c_UMG_Common_TabIconList_PC:OnItemClicked - Tab %d \229\183\178\232\162\171\233\148\129\229\174\154\239\188\140\230\151\160\230\179\149\231\130\185\229\135\187", Index)
    return
  end
  if self.SelectWidget then
    self.SelectWidget:StopAnimation(self.SelectWidget.Anim_Tab_Panel_Select)
    self.SelectWidget:PlayAnimation(self.SelectWidget.Anim_Tab_Panel_UnSelect)
  end
  self.SelectWidget = Widget
  self.SelectWidget:StopAnimation(self.SelectWidget.Anim_Tab_Panel_UnSelect)
  self.SelectWidget:PlayAnimation(self.SelectWidget.Anim_Tab_Panel_Select)
end

function c_UMG_Common_TabIconList_PC:OnLoadItemIcon(Image, Widget)
  Widget.Img_Icon:SetBrushFromTexture(Image)
  self.IconBindIDTable[Widget] = nil
end

function c_UMG_Common_TabIconList_PC:ClearBindDelegate()
  for k, v in pairs(self.ItemBindIDTable) do
    for _, ID in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ID)
    end
  end
  self.ItemBindIDTable = {}
end

function c_UMG_Common_TabIconList_PC:ClearIconBindDelegate()
  for k, v in pairs(self.IconBindIDTable) do
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(v)
  end
  self.IconBindIDTable = {}
end

function c_UMG_Common_TabIconList_PC:OnHidden()
  self:OnUnInitNavigation()
  self:ClearBindDelegate()
  self:ClearIconBindDelegate()
  self.WidgetBP.UniFallView_TabList:ClearItems()
  self.TabListNum = 0
  self.TabListLuaObject = nil
  self.TabListCallback = nil
  self.IconPathList = nil
  self.FirstSelectIndex = nil
  self.SelectWidget = nil
  self.LockedTabs = {}
end

function c_UMG_Common_TabIconList_PC:LockTab(Index)
  if Index and Index > 0 and Index <= self.TabListNum then
    self.LockedTabs[Index] = true
    local Widget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      _SP.Logger.LogFormat("c_UMG_Common_TabIconList_PC:LockTab - Tab %d \229\183\178\233\148\129\229\174\154", Index)
    end
  else
    _SP.Logger.LogWarn("c_UMG_Common_TabIconList_PC:LockTab - \230\151\160\230\149\136\231\154\132Tab\231\180\162\229\188\149: %d", Index or 0)
  end
end

function c_UMG_Common_TabIconList_PC:UnlockTab(Index)
  if Index and Index > 0 and Index <= self.TabListNum then
    self.LockedTabs[Index] = false
    local Widget = self.WidgetBP.UniFallView_TabList:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      Widget.Btn_Select:SetIsEnabled(true)
      if Widget.Img_Lock then
        Widget.Img_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      _SP.Logger.LogFormat("c_UMG_Common_TabIconList_PC:UnlockTab - Tab %d \229\183\178\232\167\163\233\148\129", Index)
    end
  else
    _SP.Logger.LogWarn("c_UMG_Common_TabIconList_PC:UnlockTab - \230\151\160\230\149\136\231\154\132Tab\231\180\162\229\188\149: %d", Index or 0)
  end
end

function c_UMG_Common_TabIconList_PC:OnInitNavigation()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Common_TabIconList_PC:OnUnInitNavigation()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_Common_TabIconList_PC:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.SPRichTextBlock_RightKey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.SPRichTextBlock_LeftKey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.SPRichTextBlock_RightKey:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.SPRichTextBlock_LeftKey:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Common_TabIconList_PC
