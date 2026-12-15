local c_UMG_Common_Tab_Primary_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Tab_Primary_Base:OnInitialize()
  self.Data = nil
  self.SelectIndex = 1
  self.ItemClickBindHandles = {}
  self.RedDotHandleMap = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_Common_Tab_Primary")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_Common_Tab_Primary_Base:OnUnInitialize()
  self:ClearView()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Common_Tab_Primary_Base:OnShow()
end

function c_UMG_Common_Tab_Primary_Base:Common_Out_OnAnimationEnd()
  self:ClearView()
end

function c_UMG_Common_Tab_Primary_Base:ClearView()
  self:ClearItemClickBinds()
  if self.WidgetBP and self.WidgetBP.List_Tab then
    self.WidgetBP.List_Tab:BP_SetListItems(0)
  end
  if self.RedDotUIModule then
    for _, RedDotHandle in pairs(self.RedDotHandleMap or {}) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
  end
  self.RedDotHandleMap = {}
  self.Data = nil
  self.SelectIndex = 1
end

function c_UMG_Common_Tab_Primary_Base:ClearItemClickBinds()
  for Index, Handle in pairs(self.ItemClickBindHandles or {}) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.ItemClickBindHandles[Index] = nil
  end
  self.ItemClickBindHandles = {}
end

function c_UMG_Common_Tab_Primary_Base:FormatView(Params)
  if type(Params) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Common_Tab_Primary_Base:FormatView] Params invalid")
    return
  end
  if "table" ~= type(Params.IconPathList) or #Params.IconPathList <= 0 then
    _SP.Logger.LogWarn("[c_UMG_Common_Tab_Primary_Base:FormatView] IconPathList empty")
    return
  end
  if not self.WidgetBP or not self.WidgetBP.List_Tab then
    _SP.Logger.LogWarn("[c_UMG_Common_Tab_Primary_Base:FormatView] List_Tab missing")
    return
  end
  self:ClearView()
  local Normalized = {}
  _SP.CopyTable(Params, Normalized)
  if "table" ~= type(Normalized.RedDotInfoList) then
    Normalized.RedDotInfoList = {}
  end
  Normalized.SelectIndex = Normalized.SelectIndex or 1
  self.Data = Normalized
  self.WidgetBP.List_Tab:BP_SetListItems(#Normalized.IconPathList)
  self.SelectIndex = 0
  self:SelectTabByIndex(Normalized.SelectIndex, true)
end

function c_UMG_Common_Tab_Primary_Base:SelectTabByIndex(Index, bNotify)
  local IconPathList = self.Data and self.Data.IconPathList
  if type(IconPathList) ~= "table" or #IconPathList <= 0 then
    return
  end
  local Count = #IconPathList
  Index = Index or 1
  Index = ((Index - 1) % Count + Count) % Count + 1
  if nil == bNotify then
    bNotify = true
  end
  self:JumpToTabUseIndex(Index, bNotify)
end

function c_UMG_Common_Tab_Primary_Base:JumpToTabUseIndex(Index, bNotify)
  if not self.WidgetBP or not self.WidgetBP.List_Tab then
    return
  end
  local ListTab = self.WidgetBP.List_Tab
  local OldIndex = self.SelectIndex
  if OldIndex and OldIndex > 0 and OldIndex ~= Index then
    local OldWidget = ListTab:GetEntryWidgetFromItem(OldIndex - 1)
    if OldWidget then
      OldWidget:NativeSetSelect(false)
    end
  end
  self.SelectIndex = Index
  if self.Data then
    self.Data.SelectIndex = Index
  end
  local ListIndex = self.SelectIndex - 1
  if ListTab.BP_SetSelectedItem then
    ListTab:BP_SetSelectedItem(ListIndex)
  end
  if ListTab.BP_ScrollItemIntoView then
    ListTab:BP_ScrollItemIntoView(ListIndex)
  end
  local Widget = ListTab:GetEntryWidgetFromItem(ListIndex)
  if Widget then
    Widget:NativeSetSelect(true)
  end
  if false ~= bNotify then
    self:NotifyTabSelected()
  end
end

function c_UMG_Common_Tab_Primary_Base:NotifyTabSelected()
  local Cb = self.Data and self.Data.OnTabSelected
  if type(Cb) == "function" then
    Cb(self.SelectIndex)
  end
end

function c_UMG_Common_Tab_Primary_Base:BindEvent_List_Tab_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if nil == Index or not Widget then
    return
  end
  local LuaIndex = Index + 1
  if self.ItemClickBindHandles[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBindHandles[LuaIndex])
    self.ItemClickBindHandles[LuaIndex] = nil
  end
  if Widget.Btn_ClickArea and Widget.Btn_ClickArea.OnClicked then
    self.ItemClickBindHandles[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedButtonItem, LuaIndex)
  end
  if Widget.NativeSetSelect then
    Widget:NativeSetSelect(self.SelectIndex == LuaIndex)
  end
  local IconPathList = self.Data and self.Data.IconPathList
  if IconPathList and IconPathList[LuaIndex] then
    local IconPath = IconPathList[LuaIndex]
    if self.IconLoader then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTabIcon, LuaIndex, IconPath)
    end
  else
    _SP.Logger.LogError(string.format("[c_UMG_Common_Tab_Primary_Base:BindEvent_List_Tab_BP_OnEntryInitialized] IconPath nil Index=%s", tostring(LuaIndex)))
  end
  if self.RedDotUIModule and Widget.UMG_Common_RedDot then
    if self.RedDotHandleMap[LuaIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleMap[LuaIndex])
      self.RedDotHandleMap[LuaIndex] = nil
    end
    local RedDotInfo = self.Data and self.Data.RedDotInfoList and self.Data.RedDotInfoList[LuaIndex]
    if RedDotInfo and RedDotInfo.RedDotConfigType then
      self.RedDotHandleMap[LuaIndex] = self.RedDotUIModule:RegisterRedDotWidget(RedDotInfo.RedDotConfigType, Widget.UMG_Common_RedDot, RedDotInfo.DynamicID)
    end
  end
end

function c_UMG_Common_Tab_Primary_Base:BindEvent_List_Tab_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  if nil == Index then
    return
  end
  local LuaIndex = Index + 1
  if self.ItemClickBindHandles[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBindHandles[LuaIndex])
    self.ItemClickBindHandles[LuaIndex] = nil
  end
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotHandleMap[LuaIndex]
    if RedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
      self.RedDotHandleMap[LuaIndex] = nil
    end
  end
end

function c_UMG_Common_Tab_Primary_Base:OnLoadTabIcon(Image, Index, RequestedPath)
  if not (Image and self.WidgetBP) or not self.WidgetBP.List_Tab then
    return
  end
  if not (self.Data and self.Data.IconPathList) or self.Data.IconPathList[Index] ~= RequestedPath then
    return
  end
  local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget.NativeSetIcon then
    Widget:NativeSetIcon(Image)
  end
end

function c_UMG_Common_Tab_Primary_Base:OnClickedButtonItem(DeleID, Index)
  if self.SelectIndex == Index then
    return
  end
  self:JumpToTabUseIndex(Index, true)
end

return c_UMG_Common_Tab_Primary_Base
