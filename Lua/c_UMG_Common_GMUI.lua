local c_UMG_Common_GMUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DebugConfigJson = "GM/DebugConfig.json"
local RemappingJson = "GM/RemappingMenu.json"
local FavoritesJson = "GM/Favorites.json"
local ParaNumMax = 6

local function TryUnregister(owner, methodName, handle)
  if nil == handle then
    return true
  end
  if nil == owner then
    return false
  end
  local method = owner[methodName]
  if type(method) ~= "function" then
    return false
  end
  local ok, result = pcall(method, owner, handle)
  return ok and false ~= result
end

function c_UMG_Common_GMUI:OnConstruct()
  _SP.Logger.Log(string.format("c_UMG_Common_GMUI:OnConstruct"))
  self.GMTable = {}
  local GMTableConfig = self.ParentSubModule.SubModuleConfig.GMTable
  self.remappingMenuTable = {}
  local fileTable = _SP.GMSystem.remappingTable
  if not fileTable then
    for i = 1, #GMTableConfig do
      self.remappingMenuTable[tostring(i)] = {
        index = i,
        text = GMTableConfig[i].Text
      }
    end
    _SP.FileLoaderHelper.SaveJsonFile(RemappingJson, self.remappingMenuTable, _SP.PathUtil.DirectoryType.Saved)
  else
    self.remappingMenuTable = fileTable
    for i = 1, #GMTableConfig do
      if not self.remappingMenuTable[tostring(i)] then
        self.remappingMenuTable[tostring(i)] = {
          index = i,
          text = GMTableConfig[i].Text
        }
      end
    end
    for indexString, value in pairs(self.remappingMenuTable) do
      local i = tonumber(indexString)
      if not GMTableConfig[i] then
        self.remappingMenuTable[indexString] = nil
      end
    end
    _SP.FileLoaderHelper.SaveJsonFile(RemappingJson, self.remappingMenuTable, _SP.PathUtil.DirectoryType.Saved)
  end
  self.debugConfig = _SP.GMSystem.gmDebugConfig or {}
  for indexString, value in pairs(self.remappingMenuTable) do
    self.GMTable[tonumber(indexString)] = GMTableConfig[value.index] or {}
  end
  for key, SubMenu in ipairs(self.GMTable) do
    if not SubMenu.SubMenuList or type(SubMenu.SubMenuList) ~= "table" then
      _SP.Logger.LogWarn("SubMenu.SubMenuList is nil !!")
      break
    end
    for SubMenuID, MenuEntryList in ipairs(SubMenu.SubMenuList) do
      if not MenuEntryList.MenuEntryList or "table" ~= type(MenuEntryList.MenuEntryList) then
        _SP.Logger.LogWarn("SubMenu.MenuEntryList is nil !!")
        break
      end
      for MenuEntryID, MenuEntry in ipairs(MenuEntryList.MenuEntryList) do
        if MenuEntry and MenuEntry.SaveConfig and MenuEntry.IsCheckBox then
          local CheckBoxSaveValue = self.debugConfig[MenuEntry.Text] or false
          if nil ~= MenuEntry.InitValue then
            CheckBoxSaveValue = MenuEntry.InitValue
          end
          local Param = {}
          local ExtraParam = {
            cmdInfo = MenuEntry,
            SubMenuID = SubMenuID,
            CheckBoxSaveValue = not CheckBoxSaveValue
          }
          if MenuEntry.ExecOnStart == true and MenuEntry.ExecuteFunc ~= "SetEnableDebug_LuaModule" and true == CheckBoxSaveValue then
            xpcall(_SP.GMSystem[MenuEntry.ExecuteFunc], _SP.Logger.LogError, _SP.GMSystem, Param, ExtraParam)
          end
          if MenuEntry.ExecuteFunc == "SetEnableDebug_LuaModule" then
            xpcall(_SP.GMSystem.SetEnableDebug_LuaModule_FromSave, _SP.Logger.LogError, _SP.GMSystem, Param, ExtraParam)
          end
        end
      end
    end
  end
  self.favoritesConfig = _SP.GMSystem.gmFavorites or {
    Menu = {},
    SubMenu = {},
    MenuEntry = {}
  }
  self.favoritesConfig.Menu = self.favoritesConfig.Menu or {}
  self.favoritesConfig.SubMenu = self.favoritesConfig.SubMenu or {}
  self.favoritesConfig.MenuEntry = self.favoritesConfig.MenuEntry or {}
  self.MenuId = 1
  self.SubMenuId = 1
  self:BuildFavoriteDisplayOrders()
end

function c_UMG_Common_GMUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.MenuId = 1
  self.SubMenuId = 1
  self.MenuEntryBtnBinds = {}
  self.MenuEntryRightClickBtnBinds = {}
  self.BtnRightClickEventHandler = {}
  self:InitDelegate()
  self.bindId1 = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.FallView_Menu.OnSimpleFallViewRefreshItem, self, self.OnRefreshMenuList)
  self.bindId2 = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.FallView_SubMenu.OnSimpleFallViewRefreshItem, self, self.OnRefreshSubMenuList)
  self.MenuEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.FallView_MenuEntry.BP_OnEntryInitialized, self, self.OnMenuEntryInitialized)
  self.MenuEntryReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.FallView_MenuEntry.BP_OnEntryReleased, self, self.OnMenuEntryReleased)
  self.bindId4 = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.FallView_CommandMenu.OnSimpleFallViewRefreshItem, self, self.RefreshRecentCommands)
  self.BindID_StateChange = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self.BindID_OpenDebugPanel = _SP.GMSystem.OnOpenDebugPanel:Register(self, self.OpenDebugPanel)
end

function c_UMG_Common_GMUI:InitDelegate()
  self.WidgetBP.FallView_Menu:SetShowItemCount(99)
  self.WidgetBP.FallView_SubMenu:SetShowItemCount(99)
  self.WidgetBP.FallView_CommandMenu:SetShowItemCount(99)
  local menu_arr = self.WidgetBP.FallView_Menu:GetAllContainerItem():ToTable()
  local submenu_arr = self.WidgetBP.FallView_SubMenu:GetAllContainerItem():ToTable()
  local command_arr = self.WidgetBP.FallView_CommandMenu:GetAllContainerItem():ToTable()
  self.BtnClickEventHandler = {}
  for i = 1, 99 do
    local delegateID
    local menu_w = menu_arr[i]
    local submenu_w = submenu_arr[i]
    local command_w = command_arr[i]
    if menu_w then
      delegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(menu_w.Button_Event.OnClicked, self, function()
        self:OnClickedMenuByDisplayIndex(i + self.WidgetBP.FallView_Menu.CurrentTopIndex)
      end)
      table.insert(self.BtnClickEventHandler, delegateID)
      delegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(menu_w.Button_Event.OnRightClicked, self, self.OnRightClickMenuByDisplayIndex, i)
      table.insert(self.BtnRightClickEventHandler, delegateID)
    end
    if submenu_w then
      delegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(submenu_w.Button_Event.OnClicked, self, function()
        self:OnClickedSubMenuByDisplayIndex(i + self.WidgetBP.FallView_SubMenu.CurrentTopIndex)
      end)
      table.insert(self.BtnClickEventHandler, delegateID)
      delegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(submenu_w.Button_Event.OnRightClicked, self, self.OnRightClickSubMenuByDisplayIndex, i)
      table.insert(self.BtnRightClickEventHandler, delegateID)
    end
    if command_w then
      delegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(command_w.Button_RecentCommand.OnClicked, self, function()
        self:OnClickedRecentCommand(i + self.WidgetBP.FallView_CommandMenu.CurrentTopIndex)
      end)
      table.insert(self.BtnClickEventHandler, delegateID)
    end
  end
end

function c_UMG_Common_GMUI:GetMenuConfigIndex(menuId)
  local remapping = self.remappingMenuTable[tostring(menuId)]
  return remapping and remapping.index or menuId
end

function c_UMG_Common_GMUI:GetMenuFavoriteKey(menuId)
  return tostring(self:GetMenuConfigIndex(menuId))
end

function c_UMG_Common_GMUI:GetSubMenuFavoriteKey(menuId, subMenuId)
  return self:GetMenuFavoriteKey(menuId) .. "_" .. tostring(subMenuId)
end

function c_UMG_Common_GMUI:GetMenuEntryFavoriteKey(entry)
  if not entry then
    return ""
  end
  return entry.ExecuteFunc or entry.Text or ""
end

function c_UMG_Common_GMUI:IsFavorite(category, key)
  if not key or "" == key then
    return false
  end
  local favTable = self.favoritesConfig and self.favoritesConfig[category]
  return favTable and true == favTable[key]
end

function c_UMG_Common_GMUI:SaveFavoritesConfig()
  _SP.GMSystem.gmFavorites = self.favoritesConfig
  _SP.FileLoaderHelper.SaveJsonFile(FavoritesJson, self.favoritesConfig, _SP.PathUtil.DirectoryType.Saved)
end

function c_UMG_Common_GMUI:ApplyFavoritesIcon(widget, category, key)
  if widget and widget.Image_Favorites then
    widget.Image_Favorites:SetVisibility(self:IsFavorite(category, key) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_GMUI:ShowFavoriteToast(displayName, bFavorited)
  local popupModule = self:GetOtherSubModule("Popup")
  if not popupModule then
    return
  end
  local name = displayName or ""
  local message = bFavorited and "\229\183\178\230\148\182\232\151\143: " .. name or "\229\183\178\229\143\150\230\182\136\230\148\182\232\151\143: " .. name
  popupModule:GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
end

function c_UMG_Common_GMUI:ToggleFavorite(category, key, widget, displayName)
  if not key or "" == key then
    return
  end
  local favTable = self.favoritesConfig[category]
  local bFavorited = not favTable[key]
  if bFavorited then
    favTable[key] = true
  else
    favTable[key] = nil
  end
  self:SaveFavoritesConfig()
  self:ApplyFavoritesIcon(widget, category, key)
  self:ShowFavoriteToast(displayName, bFavorited)
end

function c_UMG_Common_GMUI:SortIndicesByFavorite(count, isFavoriteFn)
  local favoriteIndices = {}
  local normalIndices = {}
  for i = 1, count do
    if isFavoriteFn(i) then
      favoriteIndices[#favoriteIndices + 1] = i
    else
      normalIndices[#normalIndices + 1] = i
    end
  end
  local result = {}
  for _, index in ipairs(favoriteIndices) do
    result[#result + 1] = index
  end
  for _, index in ipairs(normalIndices) do
    result[#result + 1] = index
  end
  return result
end

function c_UMG_Common_GMUI:SortEntryListByFavorite(entryList)
  local favoriteEntries = {}
  local normalEntries = {}
  for _, entry in ipairs(entryList or {}) do
    if self:IsFavorite("MenuEntry", self:GetMenuEntryFavoriteKey(entry)) then
      favoriteEntries[#favoriteEntries + 1] = entry
    else
      normalEntries[#normalEntries + 1] = entry
    end
  end
  local result = {}
  for _, entry in ipairs(favoriteEntries) do
    result[#result + 1] = entry
  end
  for _, entry in ipairs(normalEntries) do
    result[#result + 1] = entry
  end
  return result
end

function c_UMG_Common_GMUI:PruneInvalidFavorites()
  local validMenuKeys = {}
  for _, value in pairs(self.remappingMenuTable) do
    validMenuKeys[tostring(value.index)] = true
  end
  for key in pairs(self.favoritesConfig.Menu) do
    if not validMenuKeys[key] then
      self.favoritesConfig.Menu[key] = nil
    end
  end
  local validSubMenuKeys = {}
  for menuId, menuData in pairs(self.GMTable) do
    local subMenuList = menuData.SubMenuList or {}
    for subMenuId in ipairs(subMenuList) do
      validSubMenuKeys[self:GetSubMenuFavoriteKey(menuId, subMenuId)] = true
    end
  end
  for key in pairs(self.favoritesConfig.SubMenu) do
    if not validSubMenuKeys[key] then
      self.favoritesConfig.SubMenu[key] = nil
    end
  end
  local validEntryKeys = {}
  for _, menuData in pairs(self.GMTable) do
    local subMenuList = menuData.SubMenuList or {}
    for _, subMenu in ipairs(subMenuList) do
      for _, entry in ipairs(subMenu.MenuEntryList or {}) do
        local entryKey = self:GetMenuEntryFavoriteKey(entry)
        if "" ~= entryKey then
          validEntryKeys[entryKey] = true
        end
      end
    end
  end
  for key in pairs(self.favoritesConfig.MenuEntry) do
    if not validEntryKeys[key] then
      self.favoritesConfig.MenuEntry[key] = nil
    end
  end
end

function c_UMG_Common_GMUI:BuildMenuDisplayOrder()
  local menuCount = #self.GMTable
  self.MenuDisplayOrder = self:SortIndicesByFavorite(menuCount, function(menuId)
    return self:IsFavorite("Menu", self:GetMenuFavoriteKey(menuId))
  end)
end

function c_UMG_Common_GMUI:BuildSubMenuDisplayOrder()
  local menuData = self.GMTable[self.MenuId]
  if not menuData then
    self.SubMenuDisplayOrder = {}
    return
  end
  local subMenuList = menuData.SubMenuList or {}
  local subMenuCount = #subMenuList
  self.SubMenuDisplayOrder = self:SortIndicesByFavorite(subMenuCount, function(subMenuId)
    return self:IsFavorite("SubMenu", self:GetSubMenuFavoriteKey(self.MenuId, subMenuId))
  end)
end

function c_UMG_Common_GMUI:BuildMenuEntryDisplayOrder()
  local menuData = self.GMTable[self.MenuId]
  if not menuData then
    self.MenuEntryDisplayOrder = {}
    return
  end
  local subMenuList = menuData.SubMenuList or {}
  local subMenu = subMenuList[self.SubMenuId] or {}
  local entryList = subMenu.MenuEntryList or {}
  self.MenuEntryDisplayOrder = self:SortIndicesByFavorite(#entryList, function(entryIndex)
    local entry = entryList[entryIndex]
    return self:IsFavorite("MenuEntry", self:GetMenuEntryFavoriteKey(entry))
  end)
end

function c_UMG_Common_GMUI:BuildFavoriteDisplayOrders()
  self:PruneInvalidFavorites()
  self:BuildMenuDisplayOrder()
  self:BuildSubMenuDisplayOrder()
  self:BuildMenuEntryDisplayOrder()
end

function c_UMG_Common_GMUI:GetRawMenuEntryList()
  if self.searchEntryList then
    return self.searchEntryList
  end
  local subMenuList = self.GMTable[self.MenuId].SubMenuList or {}
  local subMenu = subMenuList[self.SubMenuId] or {}
  return subMenu.MenuEntryList or {}
end

function c_UMG_Common_GMUI:OnClickedMenuByDisplayIndex(displayIndex)
  local menuId = self.MenuDisplayOrder and self.MenuDisplayOrder[displayIndex]
  if menuId then
    self:OnClickedMenuItem(menuId)
  end
end

function c_UMG_Common_GMUI:OnClickedSubMenuByDisplayIndex(displayIndex)
  local subMenuId = self.SubMenuDisplayOrder and self.SubMenuDisplayOrder[displayIndex]
  if subMenuId then
    self:OnClickedSubMenuItem(subMenuId)
  end
end

function c_UMG_Common_GMUI:OnRightClickMenuByDisplayIndex(DelegateID, slotIndex)
  local displayIndex = slotIndex + self.WidgetBP.FallView_Menu.CurrentTopIndex
  local menuId = self.MenuDisplayOrder and self.MenuDisplayOrder[displayIndex]
  if not menuId then
    return
  end
  local arr = self.WidgetBP.FallView_Menu:GetAllContainerItem()
  local widget = arr:Get(slotIndex)
  local menuData = self.GMTable[menuId]
  self:ToggleFavorite("Menu", self:GetMenuFavoriteKey(menuId), widget, menuData and menuData.Text)
end

function c_UMG_Common_GMUI:OnRightClickSubMenuByDisplayIndex(DelegateID, slotIndex)
  local displayIndex = slotIndex + self.WidgetBP.FallView_SubMenu.CurrentTopIndex
  local subMenuId = self.SubMenuDisplayOrder and self.SubMenuDisplayOrder[displayIndex]
  if not subMenuId then
    return
  end
  local arr = self.WidgetBP.FallView_SubMenu:GetAllContainerItem()
  local widget = arr:Get(slotIndex)
  local subMenuList = self.GMTable[self.MenuId].SubMenuList or {}
  local subMenuData = subMenuList[subMenuId]
  self:ToggleFavorite("SubMenu", self:GetSubMenuFavoriteKey(self.MenuId, subMenuId), widget, subMenuData and subMenuData.Text)
end

function c_UMG_Common_GMUI:OnRightClickMenuEntry(DelegateID, entryIndex)
  local menuEntryList = self:GetDisplayMenuEntryList()
  local entry = menuEntryList[entryIndex]
  if not entry then
    return
  end
  local widget = self.WidgetBP.FallView_MenuEntry:GetEntryWidgetFromItem(entryIndex - 1)
  self:ToggleFavorite("MenuEntry", self:GetMenuEntryFavoriteKey(entry), widget, entry.Text)
end

function c_UMG_Common_GMUI:OnRefreshMenuList()
  local topIdx = self.WidgetBP.FallView_Menu.CurrentTopIndex
  local arr = self.WidgetBP.FallView_Menu:GetAllContainerItem()
  for i = 1, arr:Num() do
    local displayIndex = i + topIdx
    local menuId = self.MenuDisplayOrder and self.MenuDisplayOrder[displayIndex]
    local v = menuId and self.GMTable[menuId]
    if v then
      local wid = arr:Get(i)
      wid.TextBlock_Name:SetText(v.Text)
      if menuId == self.MenuId then
        wid.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        wid.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      self:ApplyFavoritesIcon(wid, "Menu", self:GetMenuFavoriteKey(menuId))
    end
  end
end

function c_UMG_Common_GMUI:OnRefreshSubMenuList()
  local subMenuList = self.GMTable[self.MenuId].SubMenuList or {}
  local topIdx = self.WidgetBP.FallView_SubMenu.CurrentTopIndex
  local arr = self.WidgetBP.FallView_SubMenu:GetAllContainerItem()
  for i = 1, arr:Num() do
    local displayIndex = i + topIdx
    local subMenuId = self.SubMenuDisplayOrder and self.SubMenuDisplayOrder[displayIndex]
    local v = subMenuId and subMenuList[subMenuId]
    if v then
      local wid = arr:Get(i)
      wid.TextBlock_Name:SetText(v.Text)
      if subMenuId == self.SubMenuId then
        wid.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        wid.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      self:ApplyFavoritesIcon(wid, "SubMenu", self:GetSubMenuFavoriteKey(self.MenuId, subMenuId))
    end
  end
end

function c_UMG_Common_GMUI:GetDisplayMenuEntryList()
  if self.searchEntryList then
    return self.searchEntryList
  end
  local rawList = self:GetRawMenuEntryList()
  local order = self.MenuEntryDisplayOrder or {}
  local result = {}
  for _, entryIndex in ipairs(order) do
    local entry = rawList[entryIndex]
    if entry then
      result[#result + 1] = entry
    end
  end
  return result
end

function c_UMG_Common_GMUI:GetCheckBoxValue(entry)
  if not entry then
    return false
  end
  if entry.IgnoreSavedConfig == true then
    self.ignoreSavedCheckBoxInitialized = self.ignoreSavedCheckBoxInitialized or {}
    if true ~= self.ignoreSavedCheckBoxInitialized[entry.Text] then
      self.debugConfig[entry.Text] = true == entry.InitValue
      self.ignoreSavedCheckBoxInitialized[entry.Text] = true
    end
  end
  local bChecked = self.debugConfig[entry.Text]
  if nil == bChecked and entry.InitValue ~= nil then
    bChecked = entry.InitValue
  end
  return true == bChecked
end

function c_UMG_Common_GMUI:ApplyMenuEntryWidgetData(Widget, entry)
  if not Widget or not entry then
    return
  end
  Widget.TextBlock_Name:SetText(entry.Text)
  Widget.CheckBox_Entry:SetVisibility(entry.IsCheckBox and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
  if entry.IsCheckBox then
    local bChecked = self:GetCheckBoxValue(entry)
    Widget.CheckBox_Entry:SetIsChecked(bChecked)
  end
  if entry.RegisterKeyGroup and entry.RegisterKey then
    local SplitArray = _SP.SPUtil.split(entry.RegisterKey, "Key_")
    local ShowText = entry.Text .. "(" .. SplitArray[2] .. ")"
    Widget.TextBlock_Name:SetText(ShowText)
  end
  self:ApplyFavoritesIcon(Widget, "MenuEntry", self:GetMenuEntryFavoriteKey(entry))
end

function c_UMG_Common_GMUI:ClearMenuEntryButtonBind(entryIndex)
  local handle = self.MenuEntryBtnBinds[entryIndex]
  if nil == handle then
    return true
  end
  if not TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", handle) then
    return false
  end
  self.MenuEntryBtnBinds[entryIndex] = nil
  return true
end

function c_UMG_Common_GMUI:ClearMenuEntryRightClickButtonBind(entryIndex)
  local handle = self.MenuEntryRightClickBtnBinds[entryIndex]
  if nil == handle then
    return true
  end
  if not TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", handle) then
    return false
  end
  self.MenuEntryRightClickBtnBinds[entryIndex] = nil
  return true
end

function c_UMG_Common_GMUI:OnMenuEntryInitialized(DelegateID, Index, Widget)
  local entryIndex = Index + 1
  local menuEntryList = self:GetDisplayMenuEntryList()
  local entry = menuEntryList[entryIndex]
  if not entry or not Widget then
    return
  end
  self:ApplyMenuEntryWidgetData(Widget, entry)
  if not self:ClearMenuEntryButtonBind(entryIndex) or not self:ClearMenuEntryRightClickButtonBind(entryIndex) then
    return
  end
  self.MenuEntryBtnBinds[entryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnClicked, self, self.OnClickedMenuEntry, entryIndex)
  self.MenuEntryRightClickBtnBinds[entryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnRightClicked, self, self.OnRightClickMenuEntry, entryIndex)
end

function c_UMG_Common_GMUI:OnMenuEntryReleased(DelegateID, Index, Widget)
  local entryIndex = Index + 1
  self:ClearMenuEntryButtonBind(entryIndex)
  self:ClearMenuEntryRightClickButtonBind(entryIndex)
end

function c_UMG_Common_GMUI:OnRefreshMenuEntryList()
  local list = self:GetDisplayMenuEntryList()
  local count = #list
  local fallView = self.WidgetBP.FallView_MenuEntry
  if fallView:GetEntryListNum() == count then
    fallView:ResetAllItems()
  else
    fallView:BP_SetListItems(count)
  end
end

function c_UMG_Common_GMUI:OnRefreshCommandMenu()
end

function c_UMG_Common_GMUI:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self:BuildFavoriteDisplayOrders()
  self:RefreshMenus()
  self:RefreshSubMenus()
  self:RefreshMenuEntry()
  local cmdList = _SP.GMSystem:GetRecentCommandList()
  self.WidgetBP.FallView_CommandMenu:SetShowItemCount(#cmdList)
end

function c_UMG_Common_GMUI:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  if self.ParentSubModule and type(self.ParentSubModule.ShowQAGMButton) == "function" then
    self.ParentSubModule:ShowQAGMButton()
  end
end

function c_UMG_Common_GMUI:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if ArriveState == UE.ESPGameMainLevelSwitchState.SwitchMainLevelOver then
    for key, SubMenu in ipairs(self.GMTable) do
      if not SubMenu.SubMenuList or type(SubMenu.SubMenuList) ~= "table" then
        _SP.Logger.LogWarn("SubMenu.SubMenuList is nil !!")
        break
      end
      for SubMenuID, MenuEntryList in ipairs(SubMenu.SubMenuList) do
        if not MenuEntryList.MenuEntryList or "table" ~= type(MenuEntryList.MenuEntryList) then
          _SP.Logger.LogWarn("SubMenu.MenuEntryList is nil !!")
          break
        end
        for MenuEntryID, MenuEntry in ipairs(MenuEntryList.MenuEntryList) do
          if MenuEntry and MenuEntry.SaveConfig then
            local CheckBoxSaveValue = self.debugConfig[MenuEntry.Text] or false
            if self.debugConfig[MenuEntry.Text] == nil and nil ~= MenuEntry.InitValue then
              CheckBoxSaveValue = MenuEntry.InitValue
            end
            local Param = {}
            local ExtraParam = {
              cmdInfo = MenuEntry,
              SubMenuID = SubMenuID,
              CheckBoxSaveValue = not CheckBoxSaveValue
            }
            if MenuEntry.ExecuteFunc ~= "SetEnableDebug_LuaModule" and MenuEntry.ExecOnStart ~= true and true == CheckBoxSaveValue then
              xpcall(_SP.GMSystem[MenuEntry.ExecuteFunc], _SP.Logger.LogError, _SP.GMSystem, Param, ExtraParam)
            end
          end
          if MenuEntry and MenuEntry.RegisterKeyGroup and MenuEntry.RegisterKey then
            local Param = {}
            local ExtraParam = {
              cmdInfo = MenuEntry,
              SubMenuID = SubMenuID,
              CheckBoxSaveValue = nil
            }
            local localInputSystem = self:GetOtherSubModule("InputSystem")
            if nil ~= localInputSystem then
            end
          end
        end
      end
    end
  end
  self:RefreshMenuEntry()
end

function c_UMG_Common_GMUI:ClearAllDebug()
  for key, SubMenu in ipairs(self.GMTable) do
    if not SubMenu.SubMenuList or type(SubMenu.SubMenuList) ~= "table" then
      _SP.Logger.LogWarn("SubMenu.SubMenuList is nil !!")
      break
    end
    for SubMenuID, MenuEntryList in ipairs(SubMenu.SubMenuList) do
      if not MenuEntryList.MenuEntryList or "table" ~= type(MenuEntryList.MenuEntryList) then
        _SP.Logger.LogWarn("SubMenu.MenuEntryList is nil !!")
        break
      end
      for MenuEntryID, MenuEntry in ipairs(MenuEntryList.MenuEntryList) do
        if MenuEntry and MenuEntry.SaveConfig then
          local CheckBoxSaveValue = false
          local Param = {}
          local ExtraParam = {
            cmdInfo = MenuEntry,
            SubMenuID = SubMenuID,
            CheckBoxSaveValue = not CheckBoxSaveValue
          }
          if MenuEntry.ExecuteFunc ~= "SetEnableDebug_LuaModule" then
            xpcall(_SP.GMSystem[MenuEntry.ExecuteFunc], _SP.Logger.LogError, _SP.GMSystem, Param, ExtraParam)
          end
        end
      end
    end
  end
  self.debugConfig = {}
  _SP.FileLoaderHelper.SaveJsonFile(DebugConfigJson, self.debugConfig, _SP.PathUtil.DirectoryType.Saved)
  self:RefreshMenuEntry()
end

function c_UMG_Common_GMUI:ClearHistory()
  local cmdList = _SP.GMSystem:GetRecentCommandList()
  self.WidgetBP.FallView_CommandMenu:SetShowItemCount(#cmdList)
end

function c_UMG_Common_GMUI:Button_Execute_OnButtonClicked()
  local cmd = self.WidgetBP.EditableText_Cmd:GetText()
  self:ExecuteCommand({ExecuteFunc = cmd}, self.ParentSubModule.SubModuleConfig.GMType.Command)
end

function c_UMG_Common_GMUI:Button_Execute1_OnButtonClicked()
  local params = {}
  for i = 1, ParaNumMax do
    local para = self.WidgetBP["EditableText_Para" .. i]:GetText()
    params[#params + 1] = para
  end
  self:ExecuteCommandWithParam(self.lastEntry, self.ParentSubModule.SubModuleConfig.GMType.ExecuteFunc, nil, params)
end

function c_UMG_Common_GMUI:OnClickedMenuItem(menuId)
  if menuId == self.MenuId then
    return
  end
  local arr = self.WidgetBP.FallView_Menu:GetAllContainerItem()
  local topIdx = self.WidgetBP.FallView_Menu.CurrentTopIndex
  for i = 1, arr:Num() do
    local wid = arr:Get(i)
    local displayIndex = i + topIdx
    local id = self.MenuDisplayOrder and self.MenuDisplayOrder[displayIndex]
    if id == menuId then
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.MenuId = menuId
  self.SubMenuId = 1
  self:RefreshSubMenus()
  self:RefreshMenuEntry()
end

function c_UMG_Common_GMUI:OnClickedSubMenuItem(subMenuId)
  self.SubMenuId = subMenuId
  local arr = self.WidgetBP.FallView_SubMenu:GetAllContainerItem()
  local topIdx = self.WidgetBP.FallView_SubMenu.CurrentTopIndex
  for i = 1, arr:Num() do
    local wid = arr:Get(i)
    local displayIndex = i + topIdx
    local id = self.SubMenuDisplayOrder and self.SubMenuDisplayOrder[displayIndex]
    if id == subMenuId then
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self:RefreshMenuEntry()
end

function c_UMG_Common_GMUI:OnClickedMenuEntry(DelegateID, entryIndex)
  local menuEntryList = self:GetDisplayMenuEntryList()
  if not menuEntryList then
    return
  end
  local entry = menuEntryList[entryIndex] or {}
  local CheckBoxSaveValue
  local fallView = self.WidgetBP.FallView_MenuEntry
  for i = 0, fallView:GetEntryListNum() - 1 do
    local wid = fallView:GetEntryWidgetFromItem(i)
    if wid then
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if entry.IsCheckBox then
    local wid = fallView:GetEntryWidgetFromItem(entryIndex - 1)
    if wid then
      local checkWgt = wid.CheckBox_Entry
      local bChecked = checkWgt:IsChecked()
      checkWgt:SetIsChecked(not bChecked)
      wid.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      CheckBoxSaveValue = bChecked
      self.debugConfig[entry.Text] = not bChecked
      if entry.SaveConfig and entry.InitValue == nil then
        _SP.FileLoaderHelper.SaveJsonFile(DebugConfigJson, self.debugConfig, _SP.PathUtil.DirectoryType.Saved)
      end
    end
  end
  local ParamNum = entry.ParaNum or 0
  local ParaNames = entry.ParaNames or {}
  for i = 1, ParaNumMax do
    if ParaNames[i] then
      self.WidgetBP["TextBlock_para" .. i]:SetText(ParaNames[i])
      self.WidgetBP["EditableText_Para" .. i]:SetHintText(ParaNames[i])
    else
      self.WidgetBP["TextBlock_para" .. i]:SetText("Para" .. i)
      self.WidgetBP["EditableText_Para" .. i]:SetHintText("Para" .. i)
    end
  end
  if ParamNum > 0 then
    self.WidgetBP.Button_Execute1:SetVisibility(UE.ESlateVisibility.Visible)
    if self.lastEntry ~= entry then
      self.lastEntry = entry
      if entry.ExecuteFunc == "OneKeyOPenIssue" then
        self.WidgetBP.SizeBox_ExtraInfo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.EditableText_ExtraMessage:SetText("")
      else
        self.WidgetBP.SizeBox_ExtraInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      return
    end
  else
    self.lastEntry = entry
    self.WidgetBP.Button_Execute1:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.SizeBox_ExtraInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:ExecuteCommand(entry, self.ParentSubModule.SubModuleConfig.GMType.ExecuteFunc, CheckBoxSaveValue, entry.IsCheckBox and entry.SaveConfig and entry.InitValue == nil)
end

function c_UMG_Common_GMUI:ExecuteCommand(cmdInfo, GMType, CheckBoxSaveValue, bConfigSaved)
  if not cmdInfo or cmdInfo.ExecuteFunc == "" then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget("command is empty")
    end
    return
  end
  local Params = {}
  for i = 1, ParaNumMax do
    local para = self.WidgetBP["EditableText_Para" .. i]:GetText()
    if para then
      Params[#Params + 1] = para
    end
  end
  self:ExecuteCommandWithParam(cmdInfo, GMType, CheckBoxSaveValue, Params, bConfigSaved)
end

function c_UMG_Common_GMUI:BuildGMCommandToastMessage(cmdInfo, GMType, checkBoxSaveValue, params, bConfigSaved)
  local GMTypeConfig = self.ParentSubModule.SubModuleConfig.GMType
  local infoParts = {}
  local displayName = cmdInfo.Text or cmdInfo.ExecuteFunc or "Unknown"
  infoParts[#infoParts + 1] = displayName
  if cmdInfo.ExecuteFunc and cmdInfo.Text and cmdInfo.ExecuteFunc ~= cmdInfo.Text then
    infoParts[#infoParts + 1] = "Func: " .. cmdInfo.ExecuteFunc
  elseif GMType == GMTypeConfig.Command and cmdInfo.ExecuteFunc then
    infoParts[#infoParts + 1] = "Cmd: " .. cmdInfo.ExecuteFunc
  elseif GMType == GMTypeConfig.ExecuteFunc and cmdInfo.ExecuteFunc and not cmdInfo.Text then
    infoParts[#infoParts + 1] = "Func: " .. cmdInfo.ExecuteFunc
  end
  if GMType == GMTypeConfig.Command then
    infoParts[#infoParts + 1] = "Type: Console"
  else
    infoParts[#infoParts + 1] = "Type: Lua"
  end
  local paramParts = {}
  for _, value in ipairs(params or {}) do
    if nil ~= value and tostring(value) ~= "" then
      paramParts[#paramParts + 1] = tostring(value)
    end
  end
  if #paramParts > 0 then
    infoParts[#infoParts + 1] = "Params: " .. table.concat(paramParts, ", ")
  end
  if cmdInfo.IsCheckBox then
    local checked = self:GetCheckBoxValue(cmdInfo)
    infoParts[#infoParts + 1] = "CheckBox: " .. (checked and "ON" or "OFF")
  end
  if cmdInfo.SaveConfig then
    local saveText = "SaveConfig: Yes"
    if true == bConfigSaved then
      saveText = saveText .. ", Saved: Yes"
    elseif false == bConfigSaved then
      saveText = saveText .. ", Saved: No"
    elseif cmdInfo.IsCheckBox and nil ~= checkBoxSaveValue and nil == cmdInfo.InitValue then
      saveText = saveText .. ", Saved: Yes"
    end
    infoParts[#infoParts + 1] = saveText
  else
    infoParts[#infoParts + 1] = "SaveConfig: No"
  end
  if cmdInfo.AutoClose then
    infoParts[#infoParts + 1] = "AutoClose: Yes"
  end
  return "GM: " .. table.concat(infoParts, " | ")
end

function c_UMG_Common_GMUI:ExecuteCommandWithParam(cmdInfo, GMType, checkBoxSaveValue, params, bConfigSaved)
  local ExtraParam = {
    cmdInfo = cmdInfo,
    SubMenuID = self.SubMenuId,
    CheckBoxSaveValue = checkBoxSaveValue
  }
  local GMTypeConfig = self.ParentSubModule.SubModuleConfig.GMType
  local DefaultParams = cmdInfo.DefaultParams or {}
  if GMType == GMTypeConfig.Command then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cmdInfo.ExecuteFunc)
  elseif GMType == GMTypeConfig.ExecuteFunc then
    if cmdInfo.ExecuteFunc == "OneKeyOPenIssue" then
      local extraText = self.WidgetBP.EditableText_ExtraMessage:GetText() or ""
      if "" ~= extraText then
        params[7] = extraText
      end
    end
    xpcall(_SP.GMSystem[cmdInfo.ExecuteFunc], _SP.Logger.LogError, _SP.GMSystem, params, ExtraParam, DefaultParams)
    if cmdInfo.AutoClose then
      self:Button_Close_OnButtonClicked()
    end
  end
  if self:GetOtherSubModule("Popup") then
    local toastMessage = self:BuildGMCommandToastMessage(cmdInfo, GMType, checkBoxSaveValue, params, bConfigSaved)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(toastMessage)
  end
  _SP.GMSystem:AddRecentCommand(cmdInfo, GMType, params)
  local cmdList = _SP.GMSystem:GetRecentCommandList()
  self.WidgetBP.FallView_CommandMenu:SetShowItemCount(#cmdList)
end

function c_UMG_Common_GMUI:OnClickedRecentCommand(index)
  local cmdInfo = _SP.GMSystem:GetRecentCommand(index)
  if not cmdInfo then
    _SP.Logger.LogWarn("c_UMG_Common_GMUI:OnClickedRecentCommand cmdInfo is nil index : " .. index)
    return
  end
  local cmdConfig = cmdInfo[1]
  if not cmdConfig then
    _SP.Logger.LogWarn("c_UMG_Common_GMUI:OnClickedRecentCommand cmdConfig is nil index : " .. index)
    return
  end
  local CheckBoxSaveValue
  local bChecked = false
  if cmdConfig.IsCheckBox then
    local command_arr = self.WidgetBP.FallView_CommandMenu:GetAllContainerItem()
    local command_w = command_arr:Get(index)
    local checkWidget = command_w.CheckBox_RecentEntry
    if nil ~= checkWidget then
      bChecked = self:GetCheckBoxValue(cmdConfig)
      checkWidget:SetIsChecked(not bChecked)
    end
    if cmdConfig.IgnoreSavedConfig == true then
      CheckBoxSaveValue = bChecked
      self.debugConfig[cmdConfig.Text] = not bChecked
    end
    if cmdConfig.SaveConfig then
      CheckBoxSaveValue = not bChecked
      self.debugConfig[cmdConfig.Text] = CheckBoxSaveValue
      _SP.FileLoaderHelper.SaveJsonFile(DebugConfigJson, self.debugConfig, _SP.PathUtil.DirectoryType.Saved)
    end
  end
  local bConfigSaved = cmdConfig.IsCheckBox and cmdConfig.SaveConfig or false
  self:ExecuteCommandWithParam(cmdInfo[1], cmdInfo[2], CheckBoxSaveValue, cmdInfo[3], bConfigSaved)
  self:RefreshMenuEntry()
end

function c_UMG_Common_GMUI:RefreshRecentCommands()
  local cmdList = _SP.GMSystem:GetRecentCommandList()
  local command_arr = self.WidgetBP.FallView_CommandMenu:GetAllContainerItem()
  local topIdx = self.WidgetBP.FallView_CommandMenu.CurrentTopIndex
  for i = 1, command_arr:Num() do
    local command_w = command_arr:Get(i)
    local cmd = cmdList[i + topIdx] or {}
    if command_w then
      command_w.Button_RecentCommand:SetVisibility(nil ~= cmd[1] and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
      if cmd[1] then
        if cmd[3] and cmd[3][1] and "" ~= cmd[3][1] then
          if nil ~= cmd[1].Text then
            local str = ""
            for index, value in ipairs(cmd[3]) do
              if 1 ~= index then
                str = str .. ","
              end
              str = str .. value
            end
            command_w.TextBlock_RecentCommand:SetText(cmd[1].Text .. "(" .. str .. ")")
          end
        else
          command_w.TextBlock_RecentCommand:SetText(cmd[1].Text or cmd[1].ExecuteFunc)
        end
        local checkWidget = command_w.CheckBox_RecentEntry
        checkWidget:SetVisibility(cmd[1].IsCheckBox and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
        local bChecked = self:GetCheckBoxValue(cmd[1])
        checkWidget:SetIsChecked(bChecked)
      end
    end
  end
end

function c_UMG_Common_GMUI:RefreshMenus()
  self.WidgetBP.FallView_Menu:SetShowItemCount(#self.MenuDisplayOrder or 0)
  self:OnRefreshMenuList()
end

function c_UMG_Common_GMUI:RefreshSubMenus()
  self:BuildSubMenuDisplayOrder()
  self:BuildMenuEntryDisplayOrder()
  self.WidgetBP.FallView_SubMenu:SetShowItemCount(#self.SubMenuDisplayOrder or 0)
  self:OnRefreshSubMenuList()
end

function c_UMG_Common_GMUI:RefreshMenuEntry()
  self.searchEntryList = nil
  self.WidgetBP.SizeBox_ExtraInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
  local bShowInput = 1 == self.MenuId and 1 == self.SubMenuId
  self.WidgetBP.HorizontalBox_Input:SetVisibility(bShowInput and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:BuildMenuEntryDisplayOrder()
  self:OnRefreshMenuEntryList()
end

function c_UMG_Common_GMUI:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_Common_GMUI")
  self.ViewModel:OpenWidget("UMG_Common_GMEntrance")
end

function c_UMG_Common_GMUI:Button_DebugPanel_OnButtonClicked()
  return self.ParentSubModule:OpenGMPanel("UMG_Common_DebugPanel", "UMG_Common_GMUI")
end

function c_UMG_Common_GMUI:OpenDebugPanel(bOpen)
  if bOpen then
    local opened = self.ParentSubModule:OpenGMPanel("UMG_Common_GMUI")
    if not opened and self.ParentSubModule.IsTearingDown ~= true and self.ParentSubModule.bIsActive ~= false then
      _SP.GMSystem.bGMPanelOpened = true == self.bIsShow
    end
    return opened
  else
    self.ViewModel:CloseWidget("UMG_Common_GMUI")
    self.ViewModel:OpenWidget("UMG_Common_GMEntrance")
  end
end

function c_UMG_Common_GMUI:EditableText_Search_OnTextCommitted(newText, commitMethod)
  local w = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  local search = w.EditableText_Search:GetText()
  self.searchEntryList = nil
  if search and "" ~= search then
    self.searchEntryList = {}
    for key, SubMenu in ipairs(self.GMTable) do
      if not SubMenu.SubMenuList or type(SubMenu.SubMenuList) ~= "table" then
        _SP.Logger.LogWarn("SubMenu.SubMenuList is nil !!")
        break
      end
      for SubMenuID, MenuEntryList in ipairs(SubMenu.SubMenuList) do
        if not MenuEntryList.MenuEntryList or "table" ~= type(MenuEntryList.MenuEntryList) then
          _SP.Logger.LogWarn("SubMenu.MenuEntryList is nil !!")
          break
        end
        for MenuEntryID, MenuEntry in ipairs(MenuEntryList.MenuEntryList) do
          if string.find(MenuEntry.Text, search) then
            self.searchEntryList[#self.searchEntryList + 1] = MenuEntry
          end
        end
      end
    end
    self.searchEntryList = self:SortEntryListByFavorite(self.searchEntryList)
  end
  self:OnRefreshMenuEntryList()
end

function c_UMG_Common_GMUI:OnUnInitialize()
  local cleanupOk = true
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  if not TryUnregister(_SP.SceneManager.OnMainLevelSwitchStateChange, "UnRegister", self.BindID_StateChange) then
    cleanupOk = false
  else
    self.BindID_StateChange = nil
  end
  if not TryUnregister(_SP.GMSystem.OnOpenDebugPanel, "UnRegister", self.BindID_OpenDebugPanel) then
    cleanupOk = false
  else
    self.BindID_OpenDebugPanel = nil
  end
  if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", self.bindId1) then
    self.bindId1 = nil
  else
    cleanupOk = false
  end
  if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", self.bindId2) then
    self.bindId2 = nil
  else
    cleanupOk = false
  end
  if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", self.bindId4) then
    self.bindId4 = nil
  else
    cleanupOk = false
  end
  if self.MenuEntryInitHandle then
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", self.MenuEntryInitHandle) then
      self.MenuEntryInitHandle = nil
    else
      cleanupOk = false
    end
  end
  if self.MenuEntryReleaseHandle then
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", self.MenuEntryReleaseHandle) then
      self.MenuEntryReleaseHandle = nil
    else
      cleanupOk = false
    end
  end
  for entryIndex, bindId in pairs(self.MenuEntryBtnBinds or {}) do
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", bindId) then
      self.MenuEntryBtnBinds[entryIndex] = nil
    else
      cleanupOk = false
    end
  end
  for entryIndex, bindId in pairs(self.MenuEntryRightClickBtnBinds or {}) do
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppDelegate", bindId) then
      self.MenuEntryRightClickBtnBinds[entryIndex] = nil
    else
      cleanupOk = false
    end
  end
  for index = #(self.BtnClickEventHandler or {}), 1, -1 do
    local btnEventHandler = self.BtnClickEventHandler[index]
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppMulticastDelegate", btnEventHandler) then
      table.remove(self.BtnClickEventHandler, index)
    else
      cleanupOk = false
    end
  end
  for index = #(self.BtnRightClickEventHandler or {}), 1, -1 do
    local btnEventHandler = self.BtnRightClickEventHandler[index]
    if TryUnregister(_SP.DelegateEntry, "UnRegisterCppMulticastDelegate", btnEventHandler) then
      table.remove(self.BtnRightClickEventHandler, index)
    else
      cleanupOk = false
    end
  end
  for key, SubMenu in ipairs(self.GMTable) do
    if not SubMenu.SubMenuList or "table" ~= type(SubMenu.SubMenuList) then
      _SP.Logger.LogWarn("SubMenu.SubMenuList is nil !!")
      break
    end
    for SubMenuID, MenuEntryList in ipairs(SubMenu.SubMenuList) do
      if not MenuEntryList.MenuEntryList or "table" ~= type(MenuEntryList.MenuEntryList) then
        _SP.Logger.LogWarn("SubMenu.MenuEntryList is nil !!")
        break
      end
      for MenuEntryID, MenuEntry in ipairs(MenuEntryList.MenuEntryList) do
        if MenuEntry and MenuEntry.RegisterKeyGroup and MenuEntry.RegisterKey then
          local InputSystem = self:GetOtherSubModule("InputSystem")
          if nil ~= InputSystem then
          end
        end
      end
    end
  end
  return cleanupOk
end

return c_UMG_Common_GMUI
