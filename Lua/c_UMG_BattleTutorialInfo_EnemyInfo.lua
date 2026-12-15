local c_UMG_BattleTutorialInfo_EnemyInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_EnemyInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Icon_Element_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Icon_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EntryControllerIDs = {}
  self.SelectedIndex = nil
  self.EnemyInfoList = nil
  self:BindEnemyListDelegates()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  if Config and Config.EnemyTipsTextID then
    self:SetWidgetLuaBindingLocalizedText("Text_Tips_Text", Config.EnemyTipsTextID)
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnShow()
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnHidden()
  self:StopSyncSelectTick()
  self:CancelLoadIcon(self, self.OnEnemyElementIconLoaded)
  self.EnemyElementIconPath = nil
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnUnInitialize()
  self:StopSyncSelectTick()
  self:CancelLoadIcon(self, self.OnEnemyElementIconLoaded)
  self.EnemyElementIconPath = nil
  self:UnbindEnemyListDelegates()
  self:ClearEnemyEntryBinds()
end

function c_UMG_BattleTutorialInfo_EnemyInfo:BindEnemyListDelegates()
  if self.EnemyListInitHandle then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if nil == ListWidget or nil == ListWidget.BP_OnEntryInitialized or nil == ListWidget.BP_OnEntryReleased then
    if not self.EnemyListDelegateMissingLogged then
      self.EnemyListDelegateMissingLogged = true
      _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_EnemyInfo list delegate nil init=%s release=%s", tostring(nil ~= ListWidget and nil ~= ListWidget.BP_OnEntryInitialized), tostring(nil ~= ListWidget and nil ~= ListWidget.BP_OnEntryReleased)))
    end
    return
  end
  self.EnemyListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryInitialized, self, self.OnEnemyEntryInitialized)
  self.EnemyListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryReleased, self, self.OnEnemyEntryReleased)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:UnbindEnemyListDelegates()
  if self.EnemyListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyListInitHandle)
    self.EnemyListInitHandle = nil
  end
  if self.EnemyListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EnemyListReleaseHandle)
    self.EnemyListReleaseHandle = nil
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ClearEnemyEntryBinds()
  local IndexList = {}
  if self.EntryControllerIDs == nil then
    return
  end
  for ListIndex, _ in pairs(self.EntryControllerIDs) do
    IndexList[#IndexList + 1] = ListIndex
  end
  for Index = 1, #IndexList do
    self:ReleaseEnemyEntry(IndexList[Index])
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnEnemyEntryInitialized(DelegateID, Index, Widget, EntryControllerID)
  self:SetupEnemyEntry("delegate", Index, Widget, EntryControllerID)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnEnemyEntryReleased(DelegateID, Index, Widget)
  self:ReleaseEnemyEntry(Index + 1)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnEnemyEntryClicked(ListIndex)
  if self.SelectedIndex == ListIndex then
    return
  end
  if self.EnemyInfoList == nil or self.EnemyInfoList[ListIndex] == nil then
    return
  end
  local PrevIndex = self.SelectedIndex
  self.SelectedIndex = ListIndex
  self:ApplySelectedEnemy()
  self:SetEnemyEntrySelected(PrevIndex, false)
  self:SetEnemyEntrySelected(ListIndex, true)
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if ListWidget and ListWidget.BP_SetSelectedItem then
    ListWidget:BP_SetSelectedItem(ListIndex - 1)
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:SelectAdjacentEnemy(Step)
  local Count = self.EnemyInfoList and #self.EnemyInfoList or 0
  if Count <= 0 then
    return false
  end
  local Curr = self.SelectedIndex or 1
  local Next = Curr + Step
  if Next < 1 then
    Next = 1
  elseif Count < Next then
    Next = Count
  end
  if Next ~= self.SelectedIndex then
    self:OnEnemyEntryClicked(Next)
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if ListWidget and ListWidget.BP_ScrollItemIntoView then
    ListWidget:BP_ScrollItemIntoView(Next - 1)
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy dpad step=%s index=%s count=%s", tostring(Step), tostring(Next), tostring(Count))
  return true
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ScheduleSyncSelectToFocus()
  if self.SyncSelectTickHandle then
    return
  end
  if _SP.LuaCoreTicker == nil or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick then
    return
  end
  self.LastFocusWidget = nil
  self.SyncSelectTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnSyncSelectTick)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:StopSyncSelectTick()
  if self.SyncSelectTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.SyncSelectTickHandle)
  end
  self.SyncSelectTickHandle = nil
  self.LastFocusWidget = nil
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnSyncSelectTick()
  self:SyncSelectToFocusedEntry()
end

function c_UMG_BattleTutorialInfo_EnemyInfo:MatchEnemyEntryWidget(Widget)
  if nil == Widget then
    return nil
  end
  if self.EntryWidgets then
    for ListIndex, EntryWidget in pairs(self.EntryWidgets) do
      if EntryWidget == Widget then
        return ListIndex
      end
    end
  end
  if nil == self.EntryControllerIDs or nil == self.ViewModel then
    return nil
  end
  for ListIndex, ControllerID in pairs(self.EntryControllerIDs) do
    local ItemController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    local EntryWidget = ItemController and ItemController.WidgetBP
    if nil ~= EntryWidget and EntryWidget == Widget then
      return ListIndex
    end
  end
  return nil
end

function c_UMG_BattleTutorialInfo_EnemyInfo:FindEnemyIndexByWidget(Widget)
  if nil == Widget then
    return nil
  end
  local Current = Widget
  for _ = 1, 12 do
    if nil == Current then
      return nil
    end
    local ListIndex = self:MatchEnemyEntryWidget(Current)
    if nil ~= ListIndex then
      return ListIndex
    end
    local Next
    if Current.GetOuter then
      Next = Current:GetOuter()
    end
    if (nil == Next or Next == Current) and Current.GetParent then
      Next = Current:GetParent()
    end
    if nil == Next or Next == Current then
      return nil
    end
    Current = Next
  end
  return nil
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ResetMainEnemyNavStick()
  local ViewModel = self.ViewModel
  if nil == ViewModel then
    return
  end
  local MainController
  if ViewModel.GetWidgetLuaObjectByID and self.ParentControllerID then
    MainController = ViewModel:GetWidgetLuaObjectByID(self.ParentControllerID)
  end
  if (nil == MainController or nil == MainController.ResetEnemyNavStickRight) and ViewModel.GetWidgetLuaObject then
    MainController = ViewModel:GetWidgetLuaObject("UMG_BattleTutorialInfo_Main")
  end
  if MainController and MainController.ResetEnemyNavStickRight then
    MainController:ResetEnemyNavStickRight()
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:SyncSelectToFocusedEntry()
  local UIManager = _SP.UIManager and _SP.UIManager.UIManager
  local NavigationManager = UIManager and UIManager.NavigationManager
  if nil == NavigationManager or nil == NavigationManager.GetCurrentFocusWidget then
    return
  end
  local FocusWidget = NavigationManager:GetCurrentFocusWidget()
  if FocusWidget == self.LastFocusWidget then
    return
  end
  self.LastFocusWidget = FocusWidget
  local ListIndex = self:FindEnemyIndexByWidget(FocusWidget)
  local FocusName
  if FocusWidget and FocusWidget.GetName then
    FocusName = FocusWidget:GetName()
  end
  if "Btn_Mail" ~= FocusName then
    self:ResetMainEnemyNavStick()
  end
  if nil == ListIndex then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy focus select miss focus=%s", tostring(FocusName))
    return
  end
  if ListIndex == self.SelectedIndex then
    return
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy focus select index=%s focus=%s", tostring(ListIndex), tostring(FocusName))
  self:OnEnemyEntryClicked(ListIndex)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:Refresh()
  self:BindEnemyListDelegates()
  local UISystem = self:GetSubModuleSystem("BattleTutorialInfoUISystem")
  local EnemyList = UISystem and UISystem:GetEnemyInfoList() or nil
  if nil == EnemyList then
    EnemyList = {}
  end
  self.EnemyInfoList = EnemyList
  if #EnemyList > 0 then
    self.SelectedIndex = 1
  else
    self.SelectedIndex = nil
  end
  self:ApplySelectedEnemy()
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Item
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy controller refresh count=%s listNil=%s", tostring(#EnemyList), tostring(nil == ListWidget))
  if nil == ListWidget then
    if not self.EnemyListMissingLogged then
      self.EnemyListMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo:Refresh UniFallView_Item nil")
    end
    return
  end
  ListWidget:BP_SetListItems(#EnemyList)
  if self.SelectedIndex and ListWidget.BP_SetSelectedItem then
    ListWidget:BP_SetSelectedItem(self.SelectedIndex - 1)
  end
  self:ScheduleSyncSelectToFocus()
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ApplySelectedEnemy()
  local Info
  if self.EnemyInfoList and self.SelectedIndex then
    Info = self.EnemyInfoList[self.SelectedIndex]
  end
  if nil == Info then
    self:SetWidgetLuaBindingValue("Text_Name_Text", "")
    self:SetWidgetLuaBindingValue("ItemInfo_Text_Description_Text", "")
    self:ApplyEnemyElementIcon(nil)
    return
  end
  if type(Info.Name) == "number" and Info.Name > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", Info.Name)
  else
    self:SetWidgetLuaBindingValue("Text_Name_Text", "")
  end
  if "number" == type(Info.Desc) and Info.Desc > 0 then
    self:SetWidgetLuaBindingLocalizedText("ItemInfo_Text_Description_Text", Info.Desc)
  else
    self:SetWidgetLuaBindingValue("ItemInfo_Text_Description_Text", "")
  end
  self:ApplyEnemyElementIcon(Info.ElementIconPath)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ApplyEnemyElementIcon(IconPath)
  self:CancelLoadIcon(self, self.OnEnemyElementIconLoaded)
  if type(IconPath) ~= "string" or "" == IconPath then
    self.EnemyElementIconPath = nil
    self:SetWidgetLuaBindingValue("Icon_Element_Visibility", UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy element hasIcon=false")
    return
  end
  self.EnemyElementIconPath = IconPath
  self:SetWidgetLuaBindingValue("Icon_Element_Visibility", UE.ESlateVisibility.Collapsed)
  local Loaded = self:LoadIcon(IconPath, self, self.OnEnemyElementIconLoaded)
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy element hasIcon=true load=%s", tostring(Loaded))
  if not Loaded then
    self.EnemyElementIconPath = nil
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:OnEnemyElementIconLoaded(Texture)
  if self.EnemyElementIconPath == nil or nil == Texture then
    self:SetWidgetLuaBindingValue("Icon_Element_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("Icon_Element_SetBrushFromTexture", Texture)
  self:SetWidgetLuaBindingValue("Icon_Element_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:GetEnemyItemController(Widget, EntryControllerID)
  if self.ViewModel == nil then
    return nil
  end
  local ItemController
  if EntryControllerID then
    ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  end
  if nil == ItemController and Widget then
    ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  end
  if ItemController and ItemController.SetIconPath and ItemController.IconLoader then
    return ItemController
  end
  return nil
end

function c_UMG_BattleTutorialInfo_EnemyInfo:ReleaseEnemyEntry(ListIndex)
  if nil == ListIndex or nil == self.EntryControllerIDs then
    return
  end
  local ControllerID = self.EntryControllerIDs[ListIndex]
  self.EntryControllerIDs[ListIndex] = nil
  if self.EntryWidgets then
    self.EntryWidgets[ListIndex] = nil
  end
  if nil == ControllerID or nil == self.ViewModel then
    return
  end
  for _, Id in pairs(self.EntryControllerIDs) do
    if Id == ControllerID then
      return
    end
  end
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if ItemController and ItemController.ClearCustomClick then
    ItemController:ClearCustomClick()
  elseif ItemController and ItemController.UnBindClickedEvent_Btn_ClickArea then
    ItemController:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  self:SetupEnemyEntry("bind", Index, Widget, EntryControllerID)
end

function c_UMG_BattleTutorialInfo_EnemyInfo:SetupEnemyEntry(Source, Index, Widget, EntryControllerID)
  local ListIndex
  local IndexOk, IndexValue = pcall(function()
    return Index + 1
  end)
  if IndexOk and type(IndexValue) == "number" then
    ListIndex = IndexValue
  end
  local ListCount = self.EnemyInfoList and #self.EnemyInfoList or 0
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy entry source=%s index=%s indexType=%s listIndex=%s listCount=%s widget=%s controllerId=%s", tostring(Source), tostring(Index), type(Index), tostring(ListIndex), tostring(ListCount), tostring(nil ~= Widget), tostring(EntryControllerID))
  if nil == ListIndex or nil == Widget then
    return
  end
  local Info = self.EnemyInfoList and self.EnemyInfoList[ListIndex]
  if nil == Info then
    local UISystem = self:GetSubModuleSystem("BattleTutorialInfoUISystem")
    local EnemyList = UISystem and UISystem:GetEnemyInfoList() or nil
    Info = EnemyList and EnemyList[ListIndex]
    if Info and self.EnemyInfoList == nil then
      self.EnemyInfoList = EnemyList
    end
  end
  if nil == Info then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy entry info nil listIndex=%s", tostring(ListIndex))
    return
  end
  local ItemController = self:EnsureEnemyItemController(Widget, EntryControllerID, ListIndex)
  if nil == ItemController then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy item controller nil listIndex=%s", tostring(ListIndex))
    return
  end
  self:FillEnemyEntry(ItemController, Info, ListIndex)
  if nil == self.EntryWidgets then
    self.EntryWidgets = {}
  end
  self.EntryWidgets[ListIndex] = Widget
end

function c_UMG_BattleTutorialInfo_EnemyInfo:EnsureEnemyItemController(Widget, EntryControllerID, ListIndex)
  local ItemController
  if self.ViewModel then
    if EntryControllerID then
      ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    end
    if nil == ItemController and Widget then
      ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    end
  end
  if ItemController and nil == ItemController.IconLoader and ItemController.OnInitialize_ControllerBase then
    ItemController:OnInitialize_ControllerBase()
  end
  if ItemController and ItemController.SetCustomIcon then
    return ItemController
  end
  local UILoader = _SP.UIManager and _SP.UIManager.UILoader
  if nil == Widget or nil == UILoader or nil == UILoader.CreateDynamicControllerFromExistingUserWidget then
    return nil
  end
  if nil == self.ParentSubModule or nil == self.ControllerID then
    return nil
  end
  local Config = self.ParentSubModule.SubModuleConfig
  local RuntimeWidgetInfo = Config and Config.RuntimeWidgetInfo
  local WidgetInfo = RuntimeWidgetInfo and RuntimeWidgetInfo.EnemyItem
  if nil == WidgetInfo then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_EnemyInfo:EnsureEnemyItemController widget info nil")
    return nil
  end
  local ControllerID = UILoader:CreateDynamicControllerFromExistingUserWidget(Widget, self.ParentSubModule, self.ControllerID, WidgetInfo, ListIndex, WidgetInfo.WidgetNameInWidgetTree)
  if nil == ControllerID or ControllerID <= 0 or self.ViewModel == nil then
    return nil
  end
  ItemController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == ItemController then
    return nil
  end
  if nil == ItemController.WidgetBP then
    ItemController.WidgetBP = Widget
  end
  if nil == ItemController.IconLoader and ItemController.OnInitialize_ControllerBase then
    ItemController:OnInitialize_ControllerBase()
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy create item controller id=%s index=%s", tostring(ControllerID), tostring(ListIndex))
  return ItemController
end

function c_UMG_BattleTutorialInfo_EnemyInfo:FillEnemyEntry(ItemController, Info, ListIndex)
  self:ReleaseEnemyEntry(ListIndex)
  self.EntryControllerIDs[ListIndex] = ItemController.ControllerID
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy fill index=%s controllerId=%s icon=%s", tostring(ListIndex), tostring(ItemController.ControllerID), tostring(Info.IconPath ~= nil and Info.IconPath ~= ""))
  if ItemController.SetCustomIcon then
    ItemController:SetCustomIcon(Info.IconPath, ListIndex == self.SelectedIndex, Info.Level)
  end
  if ItemController.BindCustomClick then
    ItemController:BindCustomClick(self, self.OnEnemyEntryClicked, ListIndex)
  end
end

function c_UMG_BattleTutorialInfo_EnemyInfo:SetEnemyEntrySelected(ListIndex, bSelect)
  if nil == ListIndex or nil == self.EntryControllerIDs or nil == self.ViewModel then
    return
  end
  local ControllerID = self.EntryControllerIDs[ListIndex]
  if nil == ControllerID then
    return
  end
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if ItemController and ItemController.SetSelect then
    ItemController:SetSelect(true == bSelect)
  end
end

return c_UMG_BattleTutorialInfo_EnemyInfo
