local UIItemBPManager = _SP.MakeClass("Global/GlobalSystem/UIManager/g_UIManager")
local TagText = {
  [2] = 1930600005
}
local ItemBPPoolDefaultExpansion = 10

function UIItemBPManager:OnInitialize()
  self.loadIcon = {}
  self.loadIconBG = {}
  self.isShowIconBG = false
  self.loadIconDataList = {}
  self.EventIDTable = {}
  self.delegateCounter = 0
  self.loadAllDelegateList = {}
  self.ShowItemDelegateList = {}
  self.BPList = {}
  self.ControllerDelegates = {}
  self.CommonItemRequests = {}
  self.ItemBPBorrowOwners = {}
  self.ItemBPPushInProgress = {}
  self.CommonItemAssetLoads = {}
  self.ClosingItemControllers = {}
  self.bReleasingItemBPPools = false
  self.ItemBPPoolHandleMap = {}
  if _SP.UIManager then
    self.WidgetCloseHandle = _SP.UIManager:RegisterListenOnWidgetClosed(self, self.OnWidgetClosed)
  end
end

function UIItemBPManager:OnUninitialize()
  self:ReleaseAllItemBPPools()
  self.loadIcon = {}
  self.loadIconBG = {}
  self.delegateCounter = 0
  self.loadIconDelegate = {}
  self.loadIconBGDelegate = {}
  self.loadIconDataList = {}
  self.EventIDTable = {}
  self.loadAllDelegateList = {}
  self.ShowItemDelegateList = {}
  self.ControllerDelegates = {}
  if self.WidgetCloseHandle then
    _SP.UIManager:UnRegisterListenOnWidgetClosed(self.WidgetCloseHandle)
    self.WidgetCloseHandle = nil
  end
end

function UIItemBPManager:OnUIPoolReleasedForLevelSwitch()
  local WasReleasing = self.bReleasingItemBPPools
  self.bReleasingItemBPPools = true
  self.ItemBPPoolHandleMap = {}
  self.BPList = {}
  local DelegateIDs = {}
  for DelegateID in pairs(self.CommonItemRequests) do
    DelegateIDs[#DelegateIDs + 1] = DelegateID
  end
  self.loadAllDelegateList, self.EventIDTable = {}, {}
  self.CommonItemAssetLoads = {}
  self.loadIcon, self.loadIconBG, self.loadIconDataList = {}, {}, {}
  for _, DelegateID in ipairs(DelegateIDs) do
    self:ReleaseCommonItemLoad(DelegateID)
  end
  self.bReleasingItemBPPools = WasReleasing
end

function UIItemBPManager:OnWidgetClosed(ControllerID)
  if nil == ControllerID or self.ClosingItemControllers[ControllerID] then
    return
  end
  self.ClosingItemControllers[ControllerID] = true
  local Delegates = self.ControllerDelegates[ControllerID]
  if nil ~= Delegates then
    self.ControllerDelegates[ControllerID] = nil
    for i = 1, #Delegates do
      local DelegateID = Delegates[i]
      self:ReleaseShowItemLoad(DelegateID)
      self:ReleaseCommonItemLoad(DelegateID, true)
    end
  end
  self.ClosingItemControllers[ControllerID] = nil
end

function UIItemBPManager:NewDelegateID(ControllerID)
  self.delegateCounter = self.delegateCounter + 1
  local DelegateID = self.delegateCounter
  if nil == ControllerID then
    return DelegateID
  end
  if nil == self.ControllerDelegates[ControllerID] then
    self.ControllerDelegates[ControllerID] = {}
  end
  self.ControllerDelegates[ControllerID][#self.ControllerDelegates[ControllerID] + 1] = self.delegateCounter
  return DelegateID
end

function UIItemBPManager:LoadItemAsset(DelegateID, ItemDataList, TableType, BPType, luaObject, callback, ...)
  local Request = self.CommonItemRequests[DelegateID]
  if not Request then
    _SP.Logger.LogError("UIItemBPManager:LoadItemAsset request missing or expired DelegateID=%s", tostring(DelegateID))
    return
  end
  local DelegateIconIDList = {}
  local DelegateIconBGIDList = {}
  local loadItemBpInfo = {}
  loadItemBpInfo.BPPath = BPType.BPPath
  loadItemBpInfo.InitNum = BPType.BPNum or ItemBPPoolDefaultExpansion
  loadItemBpInfo.ExpansionLock = false
  loadItemBpInfo.Count = 0
  for k, v in ipairs(ItemDataList) do
    local ItemData = self:OnBuildData(v, TableType)
    local iconBGPath = self:OnGetIconBGPath(BPType, ItemData.ItemRare)
    if ItemData.ItemIconPath and iconBGPath then
      DelegateIconIDList[#DelegateIconIDList + 1] = _SP.LoadManager:AsyncLoadAsset(ItemData.ItemIconPath, self, self.OnLoadIcon, {ItemData}, "UIManager")
      DelegateIconBGIDList[#DelegateIconBGIDList + 1] = _SP.LoadManager:AsyncLoadAsset(iconBGPath, self, self.OnLoadIconBG, {}, "UIManager")
      loadItemBpInfo.Count = loadItemBpInfo.Count + 1
    end
  end
  self.loadAllDelegateList[DelegateID] = {
    DelegateIconIDList = DelegateIconIDList,
    DelegateIconBGIDList = DelegateIconBGIDList,
    LoadItemBpInfo = loadItemBpInfo
  }
  Request.LoadInfo = self.loadAllDelegateList[DelegateID]
  Request.BPPath = loadItemBpInfo.BPPath
  for _, ID in ipairs(DelegateIconIDList) do
    self.CommonItemAssetLoads[ID] = Request
  end
  for _, ID in ipairs(DelegateIconBGIDList) do
    self.CommonItemAssetLoads[ID] = Request
  end
  if type(luaObject) ~= "table" then
    _SP.Logger.LogError("UIItemBPManager:OnAsyncGetCommonItemBP luaobject is invalid")
    return
  end
  if type(callback) ~= "function" then
    _SP.Logger.LogError("UIItemBPManager:OnAsyncGetCommonItemBP callback is invalid")
    return
  end
  _SP.Logger.Log("UIItemBPManager:OnAsyncGetCommonItemBPList DelegateID : " .. tostring(DelegateID))
  local callhandle = {
    callback = callback,
    luaobject = luaObject,
    args = (...),
    DelegateID = DelegateID
  }
  self.EventIDTable[DelegateID] = callhandle
end

function UIItemBPManager:OnAsyncGetCommonItemBPList(ControllerID, ItemDataList, ItemType, luaObject, callback, ...)
  if not ItemDataList or 0 == #ItemDataList then
    return 0
  end
  if self:IsItemBPPoolCleanupActive() or self.ClosingItemControllers[ControllerID] then
    _SP.Logger.LogWarn("UIItemBPManager:OnAsyncGetCommonItemBPList rejected during cleanup ControllerID=%s", tostring(ControllerID))
    return 0
  end
  local DelegateID = self:NewDelegateID(ControllerID)
  self.CommonItemRequests[DelegateID] = {
    ControllerID = ControllerID,
    Widgets = {}
  }
  local TableType = _SP.DataManager.DBConfig.TableType.C_ItemUITable
  self:LoadItemAsset(DelegateID, ItemDataList, TableType, ItemType, luaObject, callback, ...)
  return DelegateID
end

function UIItemBPManager:OnAsyncGetTaskItemBPList(ControllerID, ItemDataList, ItemType, luaObject, callback, ...)
  if not ItemDataList or 0 == #ItemDataList then
    return 0
  end
  local DelegateID = self:NewDelegateID(ControllerID)
  return DelegateID
end

function UIItemBPManager:OnGetIconBGPath(ItemType, itemRare)
  local sizeType = ItemType == _SP.UIManager.UIManagerConfig.BPType.DropItem and _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K or _SP.DataManager.DataEnumTypeConfig.ItemBgType.SmallDown_2K
  return _SP.UIManager.UIIconManager:OnGetItemBgPath(sizeType, itemRare)
end

function UIItemBPManager:OnBuildIconBP(widgetBP, Icon, IconBG, Num)
  if widgetBP then
    if Icon then
      widgetBP.Image_ItemIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      widgetBP.Image_ItemIcon:SetBrushFromTexture(Icon, true)
    else
      widgetBP.Image_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if IconBG then
      widgetBP.Image_ItemBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      widgetBP.Image_ItemBg:SetBrushFromTexture(IconBG)
    else
      widgetBP.Image_ItemBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Num and Num > 0 then
      widgetBP.TextBlock_ItemNum:SetText(Num)
      if widgetBP.Image_NumBg then
        widgetBP.Image_NumBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      if widgetBP.Image_NumBg then
        widgetBP.Image_NumBg:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      widgetBP.TextBlock_ItemNum:SetText("")
    end
  end
  return widgetBP
end

function UIItemBPManager:OnLoadIcon(DelegateID, Object, ItemData, ErrorCode)
  if not self.CommonItemAssetLoads[DelegateID] then
    return
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnLoadIcon load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    self.loadIcon[DelegateID] = false
    self.loadIconDataList[DelegateID] = ItemData
    self:OnCheckLoadIcon()
    return
  end
  if nil == Object then
    _SP.Logger.LogError("UIItemBPManager:OnLoadIcon Object is nil, DelegateID=%s", tostring(DelegateID))
    self.loadIcon[DelegateID] = false
    self.loadIconDataList[DelegateID] = ItemData
    self:OnCheckLoadIcon()
    return
  end
  self.loadIcon[DelegateID] = Object
  self.loadIconDataList[DelegateID] = ItemData
  self:OnCheckLoadIcon()
end

function UIItemBPManager:OnLoadIconBG(DelegateID, Object, ErrorCode)
  if not self.CommonItemAssetLoads[DelegateID] then
    return
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnLoadIconBG load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    self.loadIconBG[DelegateID] = false
    self:OnCheckLoadIcon()
    return
  end
  if nil == Object then
    _SP.Logger.LogError("UIItemBPManager:OnLoadIconBG Object is nil, DelegateID=%s", tostring(DelegateID))
    self.loadIconBG[DelegateID] = false
    self:OnCheckLoadIcon()
    return
  end
  self.loadIconBG[DelegateID] = Object
  self:OnCheckLoadIcon()
end

function UIItemBPManager:IsItemBPPoolCleanupActive()
  local Switcher = _SP.SceneManager and _SP.SceneManager.CurrentSwitcher
  local State = Switcher and Switcher.LoadingInfo and Switcher.LoadingInfo.CurrentState
  local SwitchState = UE.ESPGameMainLevelSwitchState
  return self.bReleasingItemBPPools or State and SwitchState and State >= SwitchState.BeforeTravelToEmptyLevel and State < SwitchState.ConstructMainModule
end

function UIItemBPManager:IsItemBPPoolCurrent(PoolHandle)
  return PoolHandle and self.ItemBPPoolHandleMap[PoolHandle.AssetPath] == PoolHandle and _SP.UIManager.UIPoolHandleMap[PoolHandle.HandleID] == PoolHandle
end

function UIItemBPManager:EnsureItemBPPool(bpPath, initNum)
  if not bpPath or self:IsItemBPPoolCleanupActive() then
    return nil
  end
  local PoolHandle = self.ItemBPPoolHandleMap[bpPath]
  if PoolHandle and _SP.UIManager.UIPoolHandleMap[PoolHandle.HandleID] == PoolHandle then
    return PoolHandle
  end
  PoolHandle = _SP.UIManager:CreateUIPool(bpPath, math.floor(initNum or ItemBPPoolDefaultExpansion), nil, nil, self, self.OnItemBPPoolCreated, bpPath)
  if not PoolHandle then
    _SP.Logger.LogWarn("UIItemBPManager:EnsureItemBPPool CreateUIPool failed path=%s", tostring(bpPath))
    return nil
  end
  self.ItemBPPoolHandleMap[bpPath] = PoolHandle
  return PoolHandle
end

function UIItemBPManager:OnItemBPPoolCreated(UIPoolHandle, bpPath)
  if not UIPoolHandle then
    return
  end
  if _SP.UIManager.UIPoolHandleMap[UIPoolHandle.HandleID] ~= UIPoolHandle then
    return
  end
  if self.ItemBPPoolHandleMap[bpPath] ~= UIPoolHandle then
    _SP.UIManager:DestroyUIPool(UIPoolHandle)
    return
  end
  self.ItemBPPoolHandleMap[bpPath] = UIPoolHandle
  self:ClearItemBPPoolWaitLock(bpPath)
  self:OnCheckLoadIcon()
end

function UIItemBPManager:OnItemBPPoolExpansion(handleID)
  local ExpandedBPPath
  for bpPath, PoolHandle in pairs(self.ItemBPPoolHandleMap) do
    if PoolHandle and PoolHandle.HandleID == handleID then
      ExpandedBPPath = bpPath
      break
    end
  end
  if ExpandedBPPath then
    self:ClearItemBPPoolWaitLock(ExpandedBPPath)
    self:OnCheckLoadIcon()
  end
end

function UIItemBPManager:ClearItemBPPoolWaitLock(bpPath)
  for _, delegate in pairs(self.loadAllDelegateList) do
    if delegate.LoadItemBpInfo and delegate.LoadItemBpInfo.BPPath == bpPath then
      delegate.LoadItemBpInfo.ExpansionLock = false
    end
  end
end

function UIItemBPManager:GetItemBPFromPool(bpPath, count, initNum)
  local PoolHandle = self:EnsureItemBPPool(bpPath, initNum)
  if not PoolHandle then
    return nil, false
  end
  if not PoolHandle:IsCreateFinishedAndIdle() then
    return nil, true
  end
  count = math.floor(count or 0)
  if count <= 0 then
    return {}, false, PoolHandle, {}
  end
  local freeNum = PoolHandle:GetFreeNum() or 0
  if count > freeNum then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, math.max(count - freeNum, ItemBPPoolDefaultExpansion), self, self.OnItemBPPoolExpansion)
    return nil, true
  end
  local widgets = {}
  local BorrowInfos = {}
  local bDuplicateWidget = false
  for i = 1, count do
    local widget = PoolHandle:Pick(nil, nil)
    if not widget then
      for j = 1, #widgets do
        self:PushCommonItemWidget(PoolHandle, widgets[j], BorrowInfos[widgets[j]])
      end
      if not self:IsItemBPPoolCurrent(PoolHandle) then
        return nil, false, PoolHandle
      end
      _SP.UIManager:ExpandUIPoolAsync(PoolHandle, math.max(count - #widgets, ItemBPPoolDefaultExpansion), self, self.OnItemBPPoolExpansion)
      return nil, true
    end
    widgets[#widgets + 1] = widget
    if BorrowInfos[widget] then
      bDuplicateWidget = true
    end
    BorrowInfos[widget] = PoolHandle.UsingMap[widget]
  end
  local bCurrent = not bDuplicateWidget and self:IsItemBPPoolCurrent(PoolHandle)
  for _, Widget in ipairs(widgets) do
    if not BorrowInfos[Widget] or PoolHandle.UsingMap[Widget] ~= BorrowInfos[Widget] or self.ItemBPBorrowOwners[Widget] then
      bCurrent = false
      break
    end
  end
  if not bCurrent then
    for _, Widget in ipairs(widgets) do
      self:PushCommonItemWidget(PoolHandle, Widget, BorrowInfos[Widget])
    end
    _SP.Logger.LogWarn("UIItemBPManager:GetItemBPFromPool borrow changed during Pick path=%s", tostring(bpPath))
    return nil, false, PoolHandle, nil, self:IsItemBPPoolCurrent(PoolHandle)
  end
  return widgets, false, PoolHandle, BorrowInfos
end

function UIItemBPManager:RegisterCommonItemWidgets(Request, PoolHandle, widgets, BorrowInfos)
  Request.PoolHandle = PoolHandle
  for i = 1, #widgets do
    local Widget = widgets[i]
    Request.Widgets[Widget] = BorrowInfos[Widget]
    self.ItemBPBorrowOwners[Widget] = Request
  end
end

function UIItemBPManager:PushCommonItemWidget(PoolHandle, Widget, BorrowInfo)
  if self:IsItemBPPoolCurrent(PoolHandle) and BorrowInfo and PoolHandle.UsingMap[Widget] == BorrowInfo and not self.ItemBPBorrowOwners[Widget] and not self.ItemBPPushInProgress[Widget] then
    self.ItemBPPushInProgress[Widget] = BorrowInfo
    PoolHandle:Push(Widget)
    self.ItemBPPushInProgress[Widget] = nil
  end
end

function UIItemBPManager:ReturnCommonItemWidgets(Request)
  local Widgets = Request.Widgets
  Request.Widgets = {}
  local ToPush = {}
  for Widget, BorrowInfo in pairs(Widgets) do
    if self.ItemBPBorrowOwners[Widget] == Request then
      self.ItemBPBorrowOwners[Widget] = nil
      ToPush[Widget] = BorrowInfo
    end
  end
  for Widget, BorrowInfo in pairs(ToPush) do
    self:PushCommonItemWidget(Request.PoolHandle, Widget, BorrowInfo)
  end
end

function UIItemBPManager:RecycleItemBP(bpPath, widgets)
  if not (bpPath and widgets) or 0 == #widgets then
    return
  end
  local ToPush = {}
  for i = 1, #widgets do
    local Widget = widgets[i]
    local Request = self.ItemBPBorrowOwners[Widget]
    local PoolHandle = Request and Request.PoolHandle or self.ItemBPPoolHandleMap[bpPath]
    if Request then
      if Request.BPPath == bpPath then
        ToPush[Widget] = {
          PoolHandle = PoolHandle,
          BorrowInfo = Request.Widgets[Widget]
        }
        Request.Widgets[Widget] = nil
        self.ItemBPBorrowOwners[Widget] = nil
      end
    elseif PoolHandle then
      ToPush[Widget] = {
        PoolHandle = PoolHandle,
        BorrowInfo = PoolHandle.UsingMap[Widget]
      }
    end
  end
  for Widget, Entry in pairs(ToPush) do
    self:PushCommonItemWidget(Entry.PoolHandle, Widget, Entry.BorrowInfo)
  end
end

function UIItemBPManager:ReleaseAllItemBPPools()
  local WasReleasing = self.bReleasingItemBPPools
  self.bReleasingItemBPPools = true
  local Pools = self.ItemBPPoolHandleMap
  self:OnUIPoolReleasedForLevelSwitch()
  for _, PoolHandle in pairs(Pools) do
    if PoolHandle then
      _SP.UIManager:DestroyUIPool(PoolHandle)
    end
  end
  self.ItemBPPoolHandleMap = {}
  self.bReleasingItemBPPools = WasReleasing
end

function UIItemBPManager:OnCheckLoadIcon()
  if self.delegateCounter <= 0 then
    return
  end
  for i = 1, self.delegateCounter do
    local delegate = self.loadAllDelegateList[i]
    if delegate then
      local DelegateIconIDList = delegate.DelegateIconIDList
      local DelegateIconBGIDList = delegate.DelegateIconBGIDList
      local loadItemBpInfo = delegate.LoadItemBpInfo
      local needIconNum = #DelegateIconIDList
      local IconLoaded = true
      local BGLoaded = true
      for _, ID in ipairs(DelegateIconIDList) do
        if self.loadIcon[ID] == nil then
          IconLoaded = false
          break
        end
      end
      for _, ID in ipairs(DelegateIconBGIDList) do
        if -1 ~= ID and nil == self.loadIconBG[ID] then
          BGLoaded = false
          break
        end
      end
      local bWaitingPool = loadItemBpInfo.ExpansionLock
      if not self.BPList[i] and not loadItemBpInfo.ExpansionLock then
        local widgets, PoolHandle, BorrowInfos, bRetryPick
        for Attempt = 1, 2 do
          widgets, bWaitingPool, PoolHandle, BorrowInfos, bRetryPick = self:GetItemBPFromPool(loadItemBpInfo.BPPath, loadItemBpInfo.Count, loadItemBpInfo.InitNum)
          if not bRetryPick or self.loadAllDelegateList[i] ~= delegate then
            break
          end
        end
        if not widgets and self.loadAllDelegateList[i] ~= delegate then
          return
        end
        if not widgets and PoolHandle and not bWaitingPool then
          _SP.Logger.LogError("UIItemBPManager:OnCheckLoadIcon cancel invalid borrow DelegateID=%s", tostring(i))
          self:ReleaseCommonItemLoad(i)
          return
        end
        if widgets then
          local Request = self.CommonItemRequests[i]
          if not Request or self.loadAllDelegateList[i] ~= delegate then
            for _, Widget in ipairs(widgets) do
              self:PushCommonItemWidget(PoolHandle, Widget, BorrowInfos[Widget])
            end
            return
          end
          self:RegisterCommonItemWidgets(Request, PoolHandle, widgets, BorrowInfos)
          self.BPList[i] = widgets
        end
      end
      loadItemBpInfo.ExpansionLock = nil == self.BPList[i] and bWaitingPool
      if not (IconLoaded and BGLoaded) or loadItemBpInfo.ExpansionLock or not self.BPList[i] then
        return
      end
      for j = 1, needIconNum do
        local DelegateIconID = DelegateIconIDList[j]
        local icon = self.loadIcon[DelegateIconID]
        local iconBG
        if DelegateIconBGIDList[j] >= 0 then
          iconBG = self.loadIconBG[DelegateIconBGIDList[j]]
        end
        local widget = self.BPList[i][j]
        local itemNum = self.loadIconDataList[DelegateIconID].ItemNum and self.loadIconDataList[DelegateIconID].ItemNum or nil
        self:OnBuildIconBP(widget, icon, iconBG, itemNum)
        self.loadIcon[DelegateIconID] = nil
        if DelegateIconBGIDList[j] >= 0 then
          self.loadIconBG[DelegateIconBGIDList[j]] = nil
        end
      end
      if self.EventIDTable[i] then
        local callhandle = self.EventIDTable[i]
        local BPList = self.BPList[i]
        local Request = self.CommonItemRequests[i]
        self:ReleaseCommonItemLoad(i, false)
        if self.CommonItemRequests[i] == Request then
          callhandle.callback(callhandle.luaobject, BPList, callhandle.args)
        end
      else
        self:ReleaseCommonItemLoad(i, true)
      end
    end
  end
end

function UIItemBPManager:OnBuildData(ItemData, TableType)
  local tableData = _SP.DataManager:GetTable(TableType)
  if not tableData or 0 == _SP.SPUtil.CountTableNum(tableData) then
    return ItemData
  end
  if TableType == _SP.DataManager.DBConfig.TableType.C_ItemUITable then
    local ItemTableReader = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader or nil
    if nil ~= ItemTableReader then
      do
        local v = ItemTableReader:GetItemUIConfig(ItemData.ItemID)
        if nil ~= v then
          ItemData.ItemName = v.ItemName
          ItemData.ItemIconPath = v.Icon
          ItemData.ItemRare = v.Rare
        end
        return ItemData
      end
    end
    for _, v in pairs(tableData) do
      if v.ID == ItemData.ItemID then
        ItemData.ItemName = v.ItemName
        ItemData.ItemIconPath = v.Icon
        ItemData.ItemRare = v.Rare
        break
      end
    end
  end
  return ItemData
end

function UIItemBPManager:OnShowItemBP(ControllerID, widgetBP, ItemID, ItemType, args, IsListItem)
  local ListDelegateID = self:NewDelegateID(ControllerID)
  local delegateList = {}
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("UIItemBPManager : PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
  if not ItemTableReader then
    _SP.Logger.LogWarn("UIItemBPManager : ItemTableReader is nil")
    return
  end
  if not widgetBP then
    _SP.Logger.LogWarn("UIItemBPManager : widgetBP is nil")
    return
  end
  if not ItemID then
    _SP.Logger.LogWarn("UIItemBPManager : ItemID is nil")
    return
  end
  if not ItemType then
    _SP.Logger.LogWarn("UIItemBPManager : ItemType is nil")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("UIItemBPManager : itemData is nil ItemID: " .. ItemID)
    return
  end
  if args.bShowSatiety then
    local retVal = ItemTableReader:GetItemUseType(ItemID)
    if retVal and retVal.bShowSatiety then
      widgetBP.Overlay_Hunger:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if itemData.AttrData and itemData.AttrData.Satiety then
        widgetBP.TextBlock_HungerIncrease:SetText("+" .. tostring(itemData.AttrData.Satiety))
      end
    end
  elseif widgetBP.Overlay_Hunger then
    widgetBP.Overlay_Hunger:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local ItemIconName = itemData.Icon
  local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(ItemType, itemData.Rare)
  if widgetBP.Image_ItemIcon then
    widgetBP.Image_ItemIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if widgetBP.ItemHead then
    widgetBP.ItemHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if widgetBP.Image_WeaponIcon then
    widgetBP.Image_WeaponIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemBgType.Circle then
      if ItemIconName and widgetBP.Image_ItemHead then
        widgetBP.ItemHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local delegateId = self:GetAndHandleAsset(ItemIconName, self, self.OnShowHeadIcon, {
          widgetBP.Image_ItemHead
        }, "UIManager", IsListItem)
        if delegateId then
          delegateList[#delegateList + 1] = delegateId
        end
      end
    else
      local ItemIcon = itemData.Icon
      local ItemIconName = ItemIcon
      if ItemIconName and widgetBP.Image_ItemHead then
        widgetBP.ItemHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local delegateId = self:GetAndHandleAsset(ItemIconName, self, self.OnShowHeadIcon, {
          widgetBP.Image_ItemHead
        }, "UIManager", IsListItem)
        if delegateId then
          delegateList[#delegateList + 1] = delegateId
        end
      end
    end
  elseif ItemIconName and widgetBP.Image_ItemIcon then
    local WidgetIconObj
    if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive and widgetBP.Image_WeaponIcon then
      WidgetIconObj = widgetBP.Image_WeaponIcon
    else
      WidgetIconObj = widgetBP.Image_ItemIcon
    end
    WidgetIconObj:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local delegateId = self:GetAndHandleAsset(ItemIconName, self, self.OnShowIcon, {WidgetIconObj}, "UIManager", IsListItem)
    if delegateId then
      delegateList[#delegateList + 1] = delegateId
    end
  end
  if ItemBGName and widgetBP.Image_ItemBg then
    local delegateId = self:GetAndHandleAsset(ItemBGName, self, self.OnShowIconBG, {
      widgetBP.Image_ItemBg
    }, "UIManager", IsListItem)
    if delegateId then
      delegateList[#delegateList + 1] = delegateId
    end
  end
  if args.bShowMarkers then
    local buffIconPath
    if itemData.AttrData and itemData.AttrData.BuffIcon then
      buffIconPath = itemData.AttrData.BuffIcon
    end
    if widgetBP.Image_Markers then
      widgetBP.Overlay_Markers:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if buffIconPath then
        local delegateId = self:GetAndHandleAsset(buffIconPath, self, self.OnShowItemMarker, {
          widgetBP.Image_Markers
        }, "UIManager", IsListItem)
        if delegateId then
          delegateList[#delegateList + 1] = delegateId
        end
      end
    end
  elseif widgetBP.Image_Markers then
    widgetBP.Overlay_Markers:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if args.bShowItemNum then
    local BagData = PlayerDetailDataModule:GetSubModuleSystem("BagData")
    if not BagData then
      _SP.Logger.LogWarn("UIItemBPManager : BagData is nil")
      return
    end
    local Num = 1
    if args.Num then
      Num = args.Num
    else
      Num = 0 == BagData:GetItemNumByID(ItemID) and "" or tostring(BagData:GetItemNumByID(ItemID))
    end
    if widgetBP.TextBlock_ItemNum then
      widgetBP.TextBlock_ItemNum:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      widgetBP.TextBlock_ItemNum:SetText(Num)
    end
    if widgetBP.Image_NumBg then
      widgetBP.Image_NumBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    if widgetBP.TextBlock_ItemNum then
      widgetBP.TextBlock_ItemNum:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if widgetBP.Image_NumBg then
      widgetBP.Image_NumBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.ShowItemDelegateList[ListDelegateID] = delegateList
  return ListDelegateID
end

function UIItemBPManager:PreLoadAsset(ControllerID, ItemID, ItemType, args)
  local ListDelegateID = self:NewDelegateID(ControllerID)
  local delegateList = {}
  local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
  if not ItemTableReader then
    _SP.Logger.LogWarn("UIItemBPManager : ItemTableReader is nil")
    return
  end
  if not ItemID then
    _SP.Logger.LogWarn("UIItemBPManager : ItemID is nil")
    return
  end
  if not ItemType then
    _SP.Logger.LogWarn("UIItemBPManager : ItemType is nil")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("UIItemBPManager : itemData is nil ItemID: " .. ItemID)
    return
  end
  local ItemIconName = itemData.Icon
  local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(ItemType, itemData.Rare)
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemBgType.Circle then
      if ItemIconName then
        local delegateId = _SP.LoadManager:AsyncLoadAsset(ItemIconName, self, self.OnPreLoadFinished, {}, "UIManager")
        if delegateId then
          delegateList[#delegateList + 1] = delegateId
        end
      end
    else
      local ItemIcon = itemData.Icon
      local ItemIconName = ItemIcon
      if ItemIconName then
        local delegateId = _SP.LoadManager:AsyncLoadAsset(ItemIconName, self, self.OnPreLoadFinished, {}, "UIManager")
        if delegateId then
          delegateList[#delegateList + 1] = delegateId
        end
      end
    end
  elseif ItemIconName then
    local delegateId = _SP.LoadManager:AsyncLoadAsset(ItemIconName, self, self.OnPreLoadFinished, {}, "UIManager")
    if delegateId then
      delegateList[#delegateList + 1] = delegateId
    end
  end
  if ItemBGName then
    local delegateId = _SP.LoadManager:AsyncLoadAsset(ItemBGName, self, self.OnPreLoadFinished, {}, "UIManager")
    if delegateId then
      delegateList[#delegateList + 1] = delegateId
    end
  end
  if args.bShowMarkers then
    local buffIconPath
    if itemData.AttrData and itemData.AttrData.BuffIcon then
      buffIconPath = itemData.AttrData.BuffIcon
    end
    if buffIconPath then
      local delegateId = _SP.LoadManager:AsyncLoadAsset(buffIconPath, self, self.OnPreLoadFinished, {}, "UIManager")
      if delegateId then
        delegateList[#delegateList + 1] = delegateId
      end
    end
  end
  self.ShowItemDelegateList[ListDelegateID] = delegateList
  return ListDelegateID
end

function UIItemBPManager:OnPreLoadFinished(DelegateID, ItemIcon, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnPreLoadFinished load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if nil == ItemIcon then
    _SP.Logger.LogError("UIItemBPManager:OnPreLoadFinished ItemIcon is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function UIItemBPManager:SyncLoadAsset(ControllerID, Path)
  local ListDelegateID = self:NewDelegateID(ControllerID)
  local DelID, AssetObject = _SP.LoadManager:SyncLoadAsset(Path, "UIManager")
  local delegateList = {}
  delegateList[#delegateList + 1] = DelID
  self.ShowItemDelegateList[ListDelegateID] = delegateList
  return ListDelegateID, AssetObject
end

function UIItemBPManager:AsyncLoadAsset(ControllerID, Path, Object, Callback, ...)
  local ListDelegateID = self:NewDelegateID(ControllerID)
  local Params = {
    ...
  }
  local DelID = _SP.LoadManager:AsyncLoadAsset(Path, self, self.OnAsyncLoadAssetFinished, {
    Object,
    Callback,
    Params,
    Path
  }, "UIManager")
  local delegateList = {}
  delegateList[#delegateList + 1] = DelID
  self.ShowItemDelegateList[ListDelegateID] = delegateList
  return ListDelegateID
end

function UIItemBPManager:OnAsyncLoadAssetFinished(DelegateID, AssetObject, CallbackObject, Callback, Params, Path, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnAsyncLoadAssetFinished load failed, Path=%s, DelegateID=%s, ErrorCode=%s", tostring(Path), tostring(DelegateID), tostring(ErrorCode))
  elseif nil == AssetObject then
    _SP.Logger.LogError("UIItemBPManager:OnAsyncLoadAssetFinished AssetObject is nil, Path=%s, DelegateID=%s", tostring(Path), tostring(DelegateID))
  end
  if nil ~= Callback then
    Callback(CallbackObject, DelegateID, AssetObject, table.unpack(Params), ErrorCode)
  end
end

function UIItemBPManager:GetAndHandleAsset(Path, Object, Callback, Params, Tag, IsListItem)
  if true ~= IsListItem then
    local DelID = _SP.LoadManager:AsyncLoadAsset(Path, Object, Callback, Params, Tag)
    return DelID
  end
  local AssetObject = _SP.LoadManager:ResolveObject(Path)
  local DelID = 0
  if nil == AssetObject then
    DelID, AssetObject = _SP.LoadManager:SyncLoadAsset(Path, Tag)
    Callback(Object, DelID, AssetObject, table.unpack(Params))
    return DelID
  end
  Callback(Object, DelID, AssetObject, table.unpack(Params))
end

function UIItemBPManager:OnGetAttrIconPath(ID)
  local itemAttrTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemAttrTable)
  if not itemAttrTable then
    _SP.Logger.LogCfgError("P_ItemAttrTable", nil, nil, "UIItemBPManager : itemAttrTable is nil")
    return
  end
  if itemAttrTable[ID] then
    return itemAttrTable[ID].BuffIcon or nil
  else
    return nil
  end
end

function UIItemBPManager:OnGetBuffIconPath(ID)
  local itemBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable)
  if not itemBuffTable then
    _SP.Logger.LogCfgError("P_ItemEffectTable", nil, nil, "UIItemBPManager : itemBuffTable is nil")
    return
  end
  local IdNum = tonumber(ID)
  local itemEffectTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable)
  if not itemEffectTypeTable then
    _SP.Logger.LogCfgError("P_ItemEffectTypeTable", nil, nil, "UIItemBPManager : itemEffectTypeTable is nil")
    return
  end
  if itemEffectTypeTable[itemBuffTable[IdNum].TypeID] then
    return itemEffectTypeTable[itemBuffTable[IdNum].TypeID].BuffIcon or nil
  end
  return nil
end

function UIItemBPManager:OnShowIcon(DelegateID, ItemIcon, WidgetBP, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnShowIcon load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if nil == ItemIcon then
    _SP.Logger.LogError("UIItemBPManager:OnShowIcon ItemIcon is nil, DelegateID=%s", tostring(DelegateID))
    return
  end
  if WidgetBP and WidgetBP:IsValid() then
    WidgetBP:SetBrushFromTexture(ItemIcon)
  end
end

function UIItemBPManager:OnShowHeadIcon(DelegateID, ItemIcon, WidgetBP, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnShowHeadIcon load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if ItemIcon and WidgetBP and WidgetBP:IsValid() then
    WidgetBP:SetBrushFromTexture(ItemIcon)
  else
    _SP.Logger.LogError("UIItemBPManager:OnShowHeadIcon ItemIcon or WidgetBP is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function UIItemBPManager:OnShowIconBG(DelegateID, ItemBG, WidgetBP, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnShowIconBG load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if ItemBG and WidgetBP and WidgetBP:IsValid() then
    WidgetBP:SetBrushFromTexture(ItemBG)
  else
    _SP.Logger.LogError("UIItemBPManager:OnShowIconBG ItemBG or WidgetBP is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function UIItemBPManager:OnShowItemMarker(DelegateID, ItemMarker, WidgetBP, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIItemBPManager:OnShowItemMarker load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if ItemMarker and WidgetBP and WidgetBP:IsValid() then
    WidgetBP:SetBrushFromTexture(ItemMarker)
  else
    _SP.Logger.LogError("UIItemBPManager:OnShowItemMarker ItemMarker or WidgetBP is nil, DelegateID=%s", tostring(DelegateID))
  end
end

function UIItemBPManager:ReleaseCommonItemLoad(delegateId, bPushToPool)
  if nil == bPushToPool then
    bPushToPool = true
  end
  local Request = self.CommonItemRequests[delegateId]
  local loadInfo = self.loadAllDelegateList[delegateId] or Request and Request.LoadInfo
  self.loadAllDelegateList[delegateId] = nil
  self.BPList[delegateId] = nil
  self.EventIDTable[delegateId] = nil
  if Request then
    Request.LoadInfo = nil
    if bPushToPool then
      self.CommonItemRequests[delegateId] = nil
      local Delegates = self.ControllerDelegates[Request.ControllerID]
      if Delegates then
        for i = #Delegates, 1, -1 do
          if Delegates[i] == delegateId then
            table.remove(Delegates, i)
            break
          end
        end
        if 0 == #Delegates then
          self.ControllerDelegates[Request.ControllerID] = nil
        end
      end
      self:ReturnCommonItemWidgets(Request)
    end
  end
  self:ReleaseCommonItemAssetHandles(loadInfo)
end

function UIItemBPManager:ReleaseCommonItemAssetHandles(loadInfo)
  if not loadInfo then
    return
  end
  local DelegateIconIDList = loadInfo.DelegateIconIDList
  local DelegateIconBGIDList = loadInfo.DelegateIconBGIDList
  for _, ID in ipairs(DelegateIconIDList or {}) do
    self.CommonItemAssetLoads[ID] = nil
    self.loadIcon[ID], self.loadIconDataList[ID] = nil, nil
  end
  for _, ID in ipairs(DelegateIconBGIDList or {}) do
    self.CommonItemAssetLoads[ID] = nil
    self.loadIconBG[ID] = nil
  end
  if DelegateIconIDList and #DelegateIconIDList > 0 then
    for i = 1, #DelegateIconIDList do
      if -1 ~= DelegateIconIDList[i] then
        _SP.LoadManager:ReleaseLoadHandle(DelegateIconIDList[i])
      end
    end
  end
  if DelegateIconBGIDList and #DelegateIconBGIDList > 0 then
    for i = 1, #DelegateIconBGIDList do
      if -1 ~= DelegateIconBGIDList[i] then
        _SP.LoadManager:ReleaseLoadHandle(DelegateIconBGIDList[i])
      end
    end
  end
end

function UIItemBPManager:ReleaseShowItemLoad(ListDelegateID)
  local delegateIdList = self.ShowItemDelegateList[ListDelegateID]
  if not delegateIdList then
    return
  end
  if delegateIdList and #delegateIdList > 0 then
    for i = 1, #delegateIdList do
      if -1 ~= delegateIdList[i] then
        _SP.LoadManager:ReleaseLoadHandle(delegateIdList[i])
      end
    end
  end
  self.ShowItemDelegateList[ListDelegateID] = nil
end

function UIItemBPManager:SetItemSpecialState(WidgetBP, State)
  if not WidgetBP or not WidgetBP.Slot_State then
    _SP.Logger.LogWarn("UIItemBPManager:SetItemSpecialState WidgetBP or WidgetBP.Slot_State is not valid.")
    return
  end
  if State == _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None then
    WidgetBP.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  WidgetBP.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if State == _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Forbidden then
    WidgetBP.Slot_State:SetActiveByTag("Ban")
  else
    WidgetBP.Slot_State:SetActiveByTag("Received")
    local receivedWidget = WidgetBP.Slot_State:GetActiveChildWidget()
    if State == _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive then
      if receivedWidget then
        receivedWidget:NativeSetState(1)
      end
    elseif State == _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received and receivedWidget then
      receivedWidget:NativeSetState(0)
    end
  end
end

function UIItemBPManager:SetItemFurnitureSize(WidgetBP, SizeType)
  local Slot = WidgetBP.Slot_CornerGroup
  Slot:SetActiveByTag("Furniture")
  local CornerGroup = Slot:GetActiveChildWidget()
  if not CornerGroup then
    Slot:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("UIItemBPManager:SetItemFurnitureSize missing Furniture tag widget")
    return
  end
  local SizeEnum = _SP.DataManager.DataEnumTypeConfig.HomeDecorationSizeType
  local SizeTexts = {
    [SizeEnum.XS] = "XS",
    [SizeEnum.S] = "S",
    [SizeEnum.M] = "M",
    [SizeEnum.L] = "L",
    [SizeEnum.XL] = "XL",
    [SizeEnum.XXL] = "XXL",
    [SizeEnum.XXXL] = "XXXL"
  }
  local SizeText = SizeTexts[SizeType]
  CornerGroup.CornerTag_Size.Text_Size:SetText(SizeText or "")
  local SizeVisibility = SizeText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Slot:SetVisibility(SizeVisibility)
end

function UIItemBPManager:ShowCommonItemBP(ControllerID, WidgetBP, ItemBgType, ItemID, ItemText, TagGroup, IsListItem, CornerTagTable)
  if not WidgetBP then
    _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP WidgetBP is nil")
    return
  end
  if not ItemBgType then
    _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP ItemBgType is nil")
    return
  end
  if WidgetBP.Slot_CornerGroup then
    WidgetBP.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  WidgetBP.Slot_State:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  WidgetBP.Btn_ClickArea:SetIsEnabled(true)
  if -1 == ItemBgType then
    if WidgetBP.Slot_Empty then
      WidgetBP.Slot_Empty:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    WidgetBP.Slot_Empty:SetActiveByTag("Empty")
    WidgetBP.ItemContent:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if WidgetBP.Slot_Empty then
    WidgetBP.Slot_Empty:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  WidgetBP.ItemContent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ListDelegateID = self:NewDelegateID(ControllerID)
  local delegateList = {}
  local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
  if not ItemTableReader then
    _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP ItemTableReader is nil")
    return
  end
  if not ItemID then
    _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP ItemID is nil")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP itemData is nil ItemID: " .. ItemID)
    return
  end
  local WidgetIconObj
  local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(ItemBgType, itemData.Rare)
  if ItemBGName then
    WidgetIconObj = WidgetBP.ItemContent.Img_Bg_Quality
    if WidgetIconObj then
      local delegateId = self:GetAndHandleAsset(ItemBGName, self, self.OnShowIcon, {WidgetIconObj}, "UIManager", IsListItem)
      if delegateId then
        delegateList[#delegateList + 1] = delegateId
      end
    else
      _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP ItemWidget Img_Bg_Quality is nil")
    end
  end
  if WidgetBP.ItemContent and WidgetBP.ItemContent.VX_Gold then
    if itemData.Rare == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
      WidgetBP.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      WidgetBP.ItemContent.VX_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local ItemIconName = itemData.Icon
  WidgetIconObj = WidgetBP.ItemContent.Img_Item
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    ItemIconName = itemData.Icon
  end
  if ItemIconName and "" ~= ItemIconName then
    if WidgetIconObj then
      local delegateId = self:GetAndHandleAsset(ItemIconName, self, self.OnShowIcon, {WidgetIconObj}, "UIManager", IsListItem)
      if delegateId then
        delegateList[#delegateList + 1] = delegateId
      end
    else
      _SP.Logger.LogWarn("UIItemBPManager : ShowCommonItemBP ItemWidget Img_Item is nil")
    end
  end
  if WidgetBP.ItemContent.Txt_Num then
    local TextNode = WidgetBP.ItemContent.Txt_Num
    if ItemBgType ~= _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common and WidgetBP.ItemContent.Overlay_Num then
      TextNode = WidgetBP.ItemContent.Overlay_Num
    end
    if ItemText then
      TextNode:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      WidgetBP.ItemContent.Txt_Num:SetText(ItemText)
      WidgetBP.ItemContent.Txt_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      TextNode:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if TagGroup and WidgetBP.Slot_CornerGroup then
    WidgetBP.Slot_CornerGroup:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    WidgetBP.Slot_CornerGroup:SetActiveByTag(TagGroup)
  end
  if CornerTagTable and WidgetBP.Slot_CornerTag and CornerTagTable.corner_tag_index then
    local corner_tag_index = CornerTagTable.corner_tag_index + 1
    local corner_tag_type = CornerTagTable.corner_tag_type
    local corner_tag_text = CornerTagTable.corner_tag_text
    WidgetBP.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local corner_tag = _SP.UIManager.UIManagerConfig.CommonItemCornerTagType[corner_tag_index] or ""
    WidgetBP.Slot_CornerTag:SetActiveByTag(corner_tag)
    if corner_tag_type then
      local TagWidget = WidgetBP.Slot_CornerTag:GetActiveChildWidget()
      if TagWidget and TagWidget.ImgBgColor and TagWidget.Text_CornerTag and TagWidget.Img_Bg then
        local index = corner_tag_type - 1 >= 0 and corner_tag_type - 1 or 0
        TagWidget:WBPSetState(index)
        TagWidget.Text_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if corner_tag_text then
          TagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(corner_tag_text))
        elseif TagText[corner_tag_type] then
          TagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TagText[corner_tag_type]))
        else
          TagWidget.Text_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
  self.ShowItemDelegateList[ListDelegateID] = delegateList
  return ListDelegateID
end

return UIItemBPManager
