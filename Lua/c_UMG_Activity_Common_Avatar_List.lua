local c_UMG_Activity_Common_Avatar_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Activity_Common_Avatar_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BtnClickBind = {}
  self.CharacterData = {}
  self.RedDotBindMap = {}
  self.OnEntryClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RegisterRedDotFunc = nil
  self.UnRegisterRedDotFunc = nil
  self.EntryRedDotBinderLuaObject = nil
  self.LastSelectIndex = nil
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Avatar_List:OnInitialize() PlayerDetailDataModule is nil")
  end
  self.ListEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Avatar.BP_OnEntryInitialized, self, self.OnEntryItemInitialized)
  self.ListEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Avatar.BP_OnEntryReleased, self, self.OnEntryItemReleased)
  self.ListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Avatar.BP_OnListInitFinished, self, self.OnListInitFinished)
  if self.WidgetBP and self.WidgetBP.List_Dot then
    self.PaginationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.List_Dot)
  end
  if not self.PaginationController then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Avatar_List:OnInitialize() PaginationController is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("Key_R_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("Key_L_Txt_Key_Text", 1000001008)
end

function c_UMG_Activity_Common_Avatar_List:OnUnInitialize()
  if self.OnEntryClickedDelegate then
    self.OnEntryClickedDelegate:RemoveAll()
    self.OnEntryClickedDelegate = nil
  end
  if self.ListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ListEntryInitHandle)
    self.ListEntryInitHandle = nil
  end
  if self.ListEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ListEntryReleasedHandle)
    self.ListEntryReleasedHandle = nil
  end
  if self.ListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListInitFinishedHandle)
    self.ListInitFinishedHandle = nil
  end
  for _, Handle in pairs(self.BtnClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.BtnClickBind = {}
  self:ClearRedDotBinds()
  self.RegisterRedDotFunc = nil
  self.UnRegisterRedDotFunc = nil
  self.EntryRedDotBinderLuaObject = nil
  self.CharacterData = {}
  self.LastSelectIndex = nil
  self.PaginationController = nil
end

function c_UMG_Activity_Common_Avatar_List:OnShow()
end

function c_UMG_Activity_Common_Avatar_List:OnHidden()
end

function c_UMG_Activity_Common_Avatar_List:OnEntryItemInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local EntryData = self.CharacterData[Index] or {}
  local CharacterID = EntryData.CharacterID
  Widget.Img_Avatar:SetBrushFromTexture(nil)
  _SP.UIManager.UIIconManager:LoadCharacterCardIcon(CharacterID, self, self.OnCharacterListLoadIcon, Widget, "Img_Avatar", Index, CharacterID)
  if self.BtnClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnClickBind[Index])
  end
  self.BtnClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_BtnListChild, Index)
  local CharacterRare = 0
  if self.PlayerDetailDataModule then
    CharacterRare = tonumber(self.PlayerDetailDataModule:GetCharacterRareFromTable(CharacterID) or 0) or 0
  end
  Widget.Switcher_State:SetActiveWidgetIndex(CharacterRare > 4 and 2 or 1)
  local bFinished = EntryData.bFinished
  Widget.Img_Complete:SetVisibility(bFinished and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if self.RedDotBindMap[Index] then
    self:_UnregisterEntryRedDot(self.RedDotBindMap[Index])
  end
  self.RedDotBindMap[Index] = nil
  self.RedDotBindMap[Index] = self:_RegisterEntryRedDot(Widget, EntryData)
  Widget.Select:SetVisibility(Index == self.LastSelectIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Activity_Common_Avatar_List:OnCharacterListLoadIcon(Texture, EntryWidget, WidgetName, Index, CharacterID)
  local EntryData = self.CharacterData[Index]
  if not (Texture and EntryData) or EntryData.CharacterID ~= CharacterID then
    return
  end
  if self.WidgetBP.List_Avatar:GetEntryWidgetFromItem(Index - 1) ~= EntryWidget then
    return
  end
  if EntryWidget and EntryWidget[WidgetName] then
    EntryWidget[WidgetName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Activity_Common_Avatar_List:OnEntryItemReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.BtnClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnClickBind[Index])
    self.BtnClickBind[Index] = nil
  end
  if self.RedDotBindMap[Index] then
    self:_UnregisterEntryRedDot(self.RedDotBindMap[Index])
    self.RedDotBindMap[Index] = nil
  end
end

function c_UMG_Activity_Common_Avatar_List:OnListInitFinished()
  if self.LastSelectIndex then
    self:ApplySelectedItem(self.LastSelectIndex)
  end
end

function c_UMG_Activity_Common_Avatar_List:OnClicked_BtnListChild(DelegateID, Index)
  if self.LastSelectIndex == Index then
    return
  end
  self:ApplySelectedItem(Index)
end

function c_UMG_Activity_Common_Avatar_List:ApplySelectedItem(TableIndex)
  self:SelectedItem(TableIndex)
  if self.OnEntryClickedDelegate then
    self.OnEntryClickedDelegate:Broadcast(TableIndex)
  end
  if self.PaginationController then
    self.PaginationController:SetNewIndex(TableIndex)
  end
end

function c_UMG_Activity_Common_Avatar_List:SelectedItem(TableIndex)
  if self.LastSelectIndex then
    local LastSelectWidget = self.WidgetBP.List_Avatar:GetEntryWidgetFromItem(self.LastSelectIndex - 1)
    if LastSelectWidget then
      LastSelectWidget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local NewSelectWidget = self.WidgetBP.List_Avatar:GetEntryWidgetFromItem(TableIndex - 1)
  if NewSelectWidget then
    NewSelectWidget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.LastSelectIndex = TableIndex
  self.WidgetBP.List_Avatar:BP_ScrollItemIntoView(TableIndex - 1)
  self.WidgetBP.List_Avatar:BP_SetSelectedItem(TableIndex - 1)
end

function c_UMG_Activity_Common_Avatar_List:RegisterOnItemClicked(LuaObject, Callback, ...)
  if self.OnEntryClickedDelegate == nil then
    return -1
  end
  return self.OnEntryClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Activity_Common_Avatar_List:UnRegisterOnItemClicked(BindID)
  if self.OnEntryClickedDelegate ~= nil then
    self.OnEntryClickedDelegate:UnRegister(BindID)
  end
end

function c_UMG_Activity_Common_Avatar_List:SetEntryRedDotBinder(RegisterFunc, UnRegisterFunc, LuaObject)
  self.RegisterRedDotFunc = RegisterFunc
  self.UnRegisterRedDotFunc = UnRegisterFunc
  self.EntryRedDotBinderLuaObject = LuaObject
end

function c_UMG_Activity_Common_Avatar_List:SetTableData(ItemTable, DefaultSelectedIndex)
  self.CharacterData = ItemTable or {}
  self.LastSelectIndex = DefaultSelectedIndex
  local CharacterCount = _SP.CountOfTableValue(self.CharacterData)
  self.WidgetBP.List_Avatar:BP_ResetItems(CharacterCount)
  if self.PaginationController then
    self.PaginationController:InitPointWidget(CharacterCount, DefaultSelectedIndex or 1)
  end
end

function c_UMG_Activity_Common_Avatar_List:ClearData(BindID)
  self:UnRegisterOnItemClicked(BindID)
  self.LastSelectIndex = nil
  self.CharacterData = {}
  self.WidgetBP.List_Avatar:ClearItems()
  self.WidgetBP.List_Dot.UniFallView:ClearItems()
  self:ClearRedDotBinds()
end

function c_UMG_Activity_Common_Avatar_List:ClearRedDotBinds()
  for _, RegisterID in pairs(self.RedDotBindMap or {}) do
    if RegisterID then
      self:_UnregisterEntryRedDot(RegisterID)
    end
  end
  self.RedDotBindMap = {}
end

function c_UMG_Activity_Common_Avatar_List:_RegisterEntryRedDot(Widget, EntryData)
  if not self.RegisterRedDotFunc then
    return
  end
  if self.EntryRedDotBinderLuaObject then
    return self.RegisterRedDotFunc(self.EntryRedDotBinderLuaObject, Widget, EntryData)
  end
  return self.RegisterRedDotFunc(Widget, EntryData)
end

function c_UMG_Activity_Common_Avatar_List:_UnregisterEntryRedDot(RegisterID)
  if not self.UnRegisterRedDotFunc then
    return
  end
  if self.EntryRedDotBinderLuaObject then
    self.UnRegisterRedDotFunc(self.EntryRedDotBinderLuaObject, RegisterID)
  else
    self.UnRegisterRedDotFunc(RegisterID)
  end
end

return c_UMG_Activity_Common_Avatar_List
