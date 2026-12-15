local c_UMG_Chat_Expression = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_Expression:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Data = nil
  self.ChatMainUI = self:GetSubModuleSystem("ChatMainUI")
  self.CurrentEmojiList = {}
  self.SelectedPackIndex = 1
  self.TabClickBinds = {}
  self.ItemClickBinds = {}
end

function c_UMG_Chat_Expression:OnUnInitialize()
  self:ClearView()
  self.ChatMainUI = nil
  self.CurrentEmojiList = nil
end

function c_UMG_Chat_Expression:OnShow()
  self:SetWidgetLuaBindingLocalizedText("Key_Left_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("Key_Right_Txt_Key_Text", 1000001008)
end

function c_UMG_Chat_Expression:OnHidden()
end

function c_UMG_Chat_Expression:Common_Out_OnAnimationEnd()
  self:ClearView()
  c_UMG_Chat_Expression.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_Chat_Expression:ClearView()
  self:ClearTabClickBinds()
  self:ClearItemClickBinds()
  local TabList = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  if TabList and TabList.ClearItems then
    TabList:ClearItems()
  end
  local ItemList = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if ItemList and ItemList.ClearItems then
    ItemList:ClearItems()
  end
  self.Data = nil
  self.CurrentEmojiList = {}
  self.SelectedPackIndex = 1
end

function c_UMG_Chat_Expression:SetShowData(...)
  local Data = (...)
  if type(Data) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:SetShowData] invalid data")
    Data = {}
  end
  self.Data = Data
  self.SelectedPackIndex = 1
  self:RefreshTabList()
  self:RefreshItemList()
end

function c_UMG_Chat_Expression:GetChatMainUI()
  if self.ChatMainUI == nil then
    self.ChatMainUI = self:GetSubModuleSystem("ChatMainUI")
  end
  return self.ChatMainUI
end

function c_UMG_Chat_Expression:GetEmojiPackList()
  local ChatMainUI = self:GetChatMainUI()
  if nil == ChatMainUI or nil == ChatMainUI.GetEmojiPackList then
    return {}
  end
  return ChatMainUI:GetEmojiPackList()
end

function c_UMG_Chat_Expression:GetSelectedPackID()
  local ChatMainUI = self:GetChatMainUI()
  local Pack = ChatMainUI and ChatMainUI.GetEmojiPackByIndex and ChatMainUI:GetEmojiPackByIndex(self.SelectedPackIndex)
  return Pack and Pack.ID or nil
end

function c_UMG_Chat_Expression:RefreshTabList()
  local TabList = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  if not TabList or not TabList.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:RefreshTabList] UniFallView_Tab missing")
    return
  end
  self:ClearTabClickBinds()
  TabList:BP_SetListItems(#self:GetEmojiPackList())
end

function c_UMG_Chat_Expression:RefreshItemList()
  local ItemList = self.WidgetBP and self.WidgetBP.UniFallView_Item
  if not ItemList or not ItemList.BP_SetListItems then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:RefreshItemList] UniFallView_Item missing")
    return
  end
  local PackID = self:GetSelectedPackID()
  local ChatMainUI = self:GetChatMainUI()
  if nil ~= PackID and ChatMainUI and ChatMainUI.GetEmojiListByPackID then
    self.CurrentEmojiList = ChatMainUI:GetEmojiListByPackID(PackID)
  else
    self.CurrentEmojiList = {}
  end
  self:ClearItemClickBinds()
  ItemList:BP_SetListItems(#self.CurrentEmojiList)
end

function c_UMG_Chat_Expression:ClearTabClickBinds()
  for _, BindID in pairs(self.TabClickBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.TabClickBinds = {}
end

function c_UMG_Chat_Expression:ClearItemClickBinds()
  for _, BindID in pairs(self.ItemClickBinds or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.ItemClickBinds = {}
end

function c_UMG_Chat_Expression:GetLocalizedText(TextID)
  if type(TextID) == "number" then
    return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  end
  if nil ~= TextID then
    return tostring(TextID)
  end
  return ""
end

function c_UMG_Chat_Expression:SetEntrySelect(Widget, bSelect)
  if not Widget then
    return
  end
  if Widget.WBPSetSelect then
    Widget:WBPSetSelect(true == bSelect)
  end
end

function c_UMG_Chat_Expression:LoadEntryIcon(ListWidget, Index1Based, ImageName, ResourcePath)
  if type(ResourcePath) ~= "string" or "" == ResourcePath or not ListWidget then
    return
  end
  local IconLoader = self:GetIconLoader()
  if nil == IconLoader then
    return
  end
  IconLoader:LoadIcon(ResourcePath, self, self.OnEntryIconLoaded, ListWidget, Index1Based, ImageName)
end

function c_UMG_Chat_Expression:OnEntryIconLoaded(Texture, ListWidget, Index1Based, ImageName)
  if not (nil ~= Texture and ListWidget) or type(ImageName) ~= "string" then
    return
  end
  local EntryWidget = ListWidget.GetEntryWidgetFromItem and ListWidget:GetEntryWidgetFromItem(Index1Based - 1)
  local Image = EntryWidget and EntryWidget[ImageName]
  if Image and Image.SetBrushFromTexture then
    Image:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Chat_Expression:BindEntryClick(Widget, BindMap, Index1Based, Callback)
  if not Widget or type(BindMap) ~= "table" or type(Callback) ~= "function" then
    return
  end
  local ClickTarget = Widget.Btn_ClickArea or Widget
  local ClickEvent = ClickTarget.ButtonClickedEvent or ClickTarget.OnClicked
  if nil == ClickEvent then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:BindEntryClick] click event missing, Index=%s", tostring(Index1Based))
    return
  end
  if BindMap[Index1Based] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindMap[Index1Based])
    BindMap[Index1Based] = nil
  end
  BindMap[Index1Based] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickEvent, self, Callback, Index1Based)
end

function c_UMG_Chat_Expression:BindEvent_UniFallView_Tab_BP_OnEntryInitialized(Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local Index1Based = Index + 1
  local ChatMainUI = self:GetChatMainUI()
  local Pack = ChatMainUI and ChatMainUI.GetEmojiPackByIndex and ChatMainUI:GetEmojiPackByIndex(Index1Based)
  if nil == Pack then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:TabInit] Pack missing, Index=%s", tostring(Index1Based))
    return
  end
  Widget:NativeSetPlayAnimation(false)
  self:SetEntrySelect(Widget, Index1Based == self.SelectedPackIndex)
  self:LoadEntryIcon(self.WidgetBP.UniFallView_Tab, Index1Based, "Img_Expression", Pack.TabIconPath)
  self:BindEntryClick(Widget, self.TabClickBinds, Index1Based, self.OnTabClicked)
  Widget:NativeSetPlayAnimation(true)
end

function c_UMG_Chat_Expression:BindEvent_UniFallView_Tab_BP_OnEntryReleased(Index, Widget)
  if nil == Index then
    return
  end
  local Index1Based = Index + 1
  if self.TabClickBinds and self.TabClickBinds[Index1Based] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickBinds[Index1Based])
    self.TabClickBinds[Index1Based] = nil
  end
end

function c_UMG_Chat_Expression:OnTabClicked(_, Index1Based)
  if nil == Index1Based or Index1Based == self.SelectedPackIndex then
    return
  end
  local OldIndex = self.SelectedPackIndex
  self.SelectedPackIndex = Index1Based
  local TabList = self.WidgetBP and self.WidgetBP.UniFallView_Tab
  if TabList and TabList.GetEntryWidgetFromItem then
    local OldWidget = TabList:GetEntryWidgetFromItem(OldIndex - 1)
    local NewWidget = TabList:GetEntryWidgetFromItem(Index1Based - 1)
    self:SetEntrySelect(OldWidget, false)
    self:SetEntrySelect(NewWidget, true)
  end
  self:RefreshItemList()
end

function c_UMG_Chat_Expression:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local Index1Based = Index + 1
  local Emoji = self.CurrentEmojiList and self.CurrentEmojiList[Index1Based]
  if nil == Emoji then
    _SP.Logger.LogWarn("[c_UMG_Chat_Expression:ItemInit] Emoji missing, Index=%s", tostring(Index1Based))
    return
  end
  if Widget.Text_Signature and Widget.Text_Signature.SetText then
    Widget.Text_Signature:SetText(self:GetLocalizedText(Emoji.NameTextID))
  end
  self:LoadEntryIcon(self.WidgetBP.UniFallView_Item, Index1Based, "Img_Expression", Emoji.ResourcePath)
  self:BindEntryClick(Widget, self.ItemClickBinds, Index1Based, self.OnItemClicked)
end

function c_UMG_Chat_Expression:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, Widget)
  if nil == Index then
    return
  end
  local Index1Based = Index + 1
  if self.ItemClickBinds and self.ItemClickBinds[Index1Based] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBinds[Index1Based])
    self.ItemClickBinds[Index1Based] = nil
  end
end

function c_UMG_Chat_Expression:OnItemClicked(_, Index1Based)
  local Emoji = self.CurrentEmojiList and self.CurrentEmojiList[Index1Based]
  if nil == Emoji or nil == Emoji.ID then
    return
  end
  local Callback = self.Data and self.Data.OnExpressionSelected
  if type(Callback) == "function" then
    Callback(Emoji.ID)
  end
  self:CloseFloatingWindow()
end

function c_UMG_Chat_Expression:CloseFloatingWindow()
  local GFP = self:GetOtherSubModule("GlobalFloatingPrompt")
  if GFP and GFP.CloseFloatingWindow then
    GFP:CloseFloatingWindow()
  end
end

return c_UMG_Chat_Expression
