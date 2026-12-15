local s_CSM_IP_NormalItemGet = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UIPoolDefaultCapacity = 10

function s_CSM_IP_NormalItemGet:OnConstruct(waitingList)
  self.OnGetItemEvent = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimOutBegin_Event = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimUpdate_Event = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimFinish_Event = _SP.DeclarationUtil.LuaDelegate()
  self.OnAllTipsFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DisplayWidgets = {}
  self.WaitingItemList = {}
  self.ShowItemList = {}
  self.UIPoolHandleList = {}
  self.UIPoolExpectCount = 0
  self.bintick = false
  self.bHasActiveBatch = false
  self.bAcceptingBatch = false
end

function s_CSM_IP_NormalItemGet:OnInitialize(waitingList)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.BagDataSys = self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
    if self.BagDataSys then
    end
  end
  if waitingList then
    self.waitingListHandle = waitingList:RegisterWaitingList("ItemGetSystem")
  end
  self.UIPoolExpectCount = 0
  for type, itemPath in pairs(self.ParentSubModule.SubModuleConfig.NormalItemPath) do
    local PoolHandle = _SP.UIManager:CreateUIPool(itemPath, UIPoolDefaultCapacity, self.ParentSubModule, nil, self, self.OnUIPoolCreatedFinished, type)
    if PoolHandle then
      self.UIPoolExpectCount = self.UIPoolExpectCount + 1
    else
      _SP.Logger.LogError("[NormalItemGet] CreateUIPool failed type=%s path=%s", tostring(type), tostring(itemPath))
    end
  end
  self.AniInWaitingTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AniInWaitingTimer:Bind(self, self.AnimInFinish)
  self.AniOutWaitingTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AniOutWaitingTimer:Bind(self, self.AnimOutWaiting)
  self.AniOutPlayTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AniOutPlayTimer:Bind(self, self.AnimOutFinish)
  self.MaxDisplayCount = self.ParentSubModule.SubModuleConfig.MaxDisplayCount
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.UIControllerSubModule then
    self.bInHUD = false
  end
  if _SP.SystemFunctionController then
    self.SystemSwitchFinishHandle = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self.OnSystemGroupSwitchFinished)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function s_CSM_IP_NormalItemGet:OnUnInitialize()
  for itemType, UIPoolHandle in pairs(self.UIPoolHandleList) do
    _SP.UIManager:DestroyUIPool(UIPoolHandle)
  end
  self.UIPoolHandleList = {}
  self.UIPoolExpectCount = 0
  self.ExpansionLock = false
  if self.AniInWaitingTimer ~= nil then
    self.AniInWaitingTimer:UnBind()
    self.AniInWaitingTimer:Reset()
    self.AniInWaitingTimer = nil
  end
  if nil ~= self.AniOutWaitingTimer then
    self.AniOutWaitingTimer:UnBind()
    self.AniOutWaitingTimer:Reset()
    self.AniOutWaitingTimer = nil
  end
  if nil ~= self.AniOutPlayTimer then
    self.AniOutPlayTimer:UnBind()
    self.AniOutPlayTimer:Reset()
    self.AniOutPlayTimer = nil
  end
  if self.UIControllerSubModule then
    self.bInHUD = true
  end
  if _SP.SystemFunctionController and self.SystemSwitchFinishHandle then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self.SystemSwitchFinishHandle)
    self.SystemSwitchFinishHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if self.OnAllTipsFinished then
    self.OnAllTipsFinished:RemoveAll()
  end
  self.bHasActiveBatch = false
  self.bAcceptingBatch = false
end

function s_CSM_IP_NormalItemGet:OnSystemGroupSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if Result ~= _SP.SystemFunctionController.Config.SwitchResult.Success then
    return
  end
  if _SP.SystemFunctionController then
    local SystemFunctionGroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
    local _, missMatch = _SP.SystemFunctionController:GetCurrentGroupsByCategory({
      SystemFunctionGroupCategory.Background,
      SystemFunctionGroupCategory.Floating
    })
    if #missMatch > 0 then
      self.bInHUD = false
      self.bintick = false
    else
      self.bintick = true
      self.bInHUD = true
      if #self.WaitingItemList > 0 then
        self.ParentSubModule:GetViewModel():OpenWidget("UMG_NormalItemGetList")
        self:TryAddItem()
      end
    end
  end
end

function s_CSM_IP_NormalItemGet:OnInputDeviceChanged(DeviceType)
  if 3 == DeviceType then
    self.MaxDisplayCount = 2
  else
    self.MaxDisplayCount = self.ParentSubModule.SubModuleConfig.MaxDisplayCount
  end
end

function s_CSM_IP_NormalItemGet:OnCoreTick(DeltaTime)
  if self.bintick then
    self.AniInWaitingTimer:TickEvent(DeltaTime)
    self.AniOutWaitingTimer:TickEvent(DeltaTime)
    self.AniOutPlayTimer:TickEvent(DeltaTime)
    if self.AniOutPlayTimer:IsStart() then
      self.OnAnimUpdate_Event:ExecuteIfBind(self.AniOutPlayTimer:GetTimerPercent())
    end
  end
end

function s_CSM_IP_NormalItemGet:PushNewBatch(RequestList)
  self.bHasActiveBatch = true
  self.bAcceptingBatch = true
  for _, Request in ipairs(RequestList) do
    if Request.ItemType == self.ParentSubModule.SubModuleConfig.NormalItemType.Item then
      self:OnBagItemChanged(Request.List)
    elseif Request.ItemType == self.ParentSubModule.SubModuleConfig.NormalItemType.Affinity then
      self:OnAffinityChanged(Request.List)
    end
  end
  self.bAcceptingBatch = false
  self:_TryNotifyAllTipsFinished()
end

function s_CSM_IP_NormalItemGet:OnBagItemChanged(changedItemDataList)
  _SP.Logger.LogFormat("[NormalItemGet] OnBagItemChanged ENTER inputCount=%d, bInHUD=%s, bintick=%s, bInAnim=%s, ShowLen=%d, WaitingLen=%d, ExpansionLock=%s", changedItemDataList and #changedItemDataList or -1, tostring(self.bInHUD), tostring(self.bintick), tostring(self.bInAnim), #self.ShowItemList, #self.WaitingItemList, tostring(self.ExpansionLock))
  local Count = 0
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if ItemTable then
    table.sort(changedItemDataList, function(a, b)
      local ItemAInfo = ItemTable[a.ItemID]
      local ItemBInfo = ItemTable[b.ItemID]
      local rareA = ItemAInfo and ItemAInfo.Rare or 0
      local rareB = ItemBInfo and ItemBInfo.Rare or 0
      local itemIDA = a.ItemID and a.ItemID or 0
      local itemIDB = b.ItemID and b.ItemID or 0
      if rareA == rareB then
        return itemIDA < itemIDB
      else
        return rareA > rareB
      end
    end)
  end
  for index, itemData in pairs(changedItemDataList) do
    _SP.Logger.LogFormat("[NormalItemGet] OnBagItemChanged item ItemID=%s, item_num=%s, ItemType=%s", tostring(itemData.ItemID), tostring(itemData.item_num), tostring(itemData.ItemType))
    if itemData.item_num and itemData.item_num > 0 and itemData.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
      itemData.NormalItemType = self.ParentSubModule.SubModuleConfig.NormalItemType.Item
      self.WaitingItemList[#self.WaitingItemList + 1] = itemData
      Count = Count + 1
    else
      _SP.Logger.LogWarn("[NormalItemGet] OnBagItemChanged item REJECTED: item_num=" .. tostring(itemData.item_num) .. ", ItemType=" .. tostring(itemData.ItemType))
    end
  end
  if not self.bInHUD then
    _SP.Logger.LogFormat("[NormalItemGet] OnBagItemChanged - bInHUD=false, skip OpenWidget+TryAddItem, WaitingLen=%d", #self.WaitingItemList)
  elseif Count > 0 then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_NormalItemGetList")
    self:TryAddItem()
  else
    _SP.Logger.LogWarn("[NormalItemGet] OnBagItemChanged - Count=0, nothing added")
  end
end

function s_CSM_IP_NormalItemGet:OnAffinityChanged(AffinityData)
  AffinityData.NormalItemType = self.ParentSubModule.SubModuleConfig.NormalItemType.Affinity
  self.WaitingItemList[#self.WaitingItemList + 1] = AffinityData
  if self.bInHUD then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_NormalItemGetList")
    self:TryAddItem()
  end
end

function s_CSM_IP_NormalItemGet:TryAddItem()
  _SP.Logger.LogFormat("[NormalItemGet] TryAddItem - bInAnim=%s, ShowLen=%d, WaitingLen=%d, ExpansionLock=%s", tostring(self.bInAnim), #self.ShowItemList, #self.WaitingItemList, tostring(self.ExpansionLock))
  if not self.bInAnim and #self.ShowItemList < 2 * self.MaxDisplayCount then
    if #self.ShowItemList < self.MaxDisplayCount then
      self.bInAnim = true
    end
    self:AddItem()
  else
    _SP.Logger.LogWarn("[NormalItemGet] TryAddItem GATED - bInAnim=" .. tostring(self.bInAnim) .. ", ShowLen=" .. tostring(#self.ShowItemList) .. " / max=" .. tostring(2 * self.MaxDisplayCount))
  end
end

function s_CSM_IP_NormalItemGet:AddItem()
  if self.ExpansionLock then
    _SP.Logger.LogWarn("[NormalItemGet] AddItem GATED - ExpansionLock=true")
    return
  end
  local ItemInfo = table.remove(self.WaitingItemList, 1)
  if not ItemInfo then
    _SP.Logger.LogError("[NormalItemGet] AddItem ItemInfo is nil")
    return
  end
  _SP.Logger.LogFormat("[NormalItemGet] AddItem PICK - NormalItemType=%s, RemainingWaiting=%d", tostring(ItemInfo.NormalItemType), #self.WaitingItemList)
  local curUIPoolHandle = self.UIPoolHandleList[ItemInfo.NormalItemType]
  if not curUIPoolHandle then
    _SP.Logger.LogError("[NormalItemGet] AddItem UIPoolHandle is nil. NormalItemType=%s, PoolKeys=%s", tostring(ItemInfo.NormalItemType), tostring(self.UIPoolHandleList and "non-nil" or "nil"))
    return
  end
  local Widget = curUIPoolHandle:Pick(self.ParentSubModule, nil)
  if not Widget then
    _SP.Logger.Log("[NormalItemGet] AddItem UIPoolHandle Expansion - set ExpansionLock=true, return")
    self.ExpansionLock = true
    table.insert(self.WaitingItemList, 1, ItemInfo)
    _SP.UIManager:ExpandUIPoolAsync(curUIPoolHandle, UIPoolDefaultCapacity / 2, self, self.OnExpansionUIFinish)
    return
  end
  self.DisplayWidgets[#self.DisplayWidgets + 1] = Widget
  self.ShowItemList[#self.ShowItemList + 1] = ItemInfo
  if #self.ShowItemList <= self.MaxDisplayCount then
    self.bInAnim = true
    if not self.AniInWaitingTimer:IsStart() then
      self.AniInWaitingTimer:Start(true, 0.05)
    end
    self.OnGetItemEvent:ExecuteIfBind(ItemInfo, Widget, true)
    self.AniOutWaitingTimer:Reset()
    self.AniOutWaitingTimer:Start(false, 2)
  else
    self.bInAnim = false
    self.OnGetItemEvent:ExecuteIfBind(ItemInfo, Widget, false)
  end
  _SP.Logger.Log("s_CSM_IP_NormalItemGet: AddItem()" .. "  ShowItemList.Length = " .. _SP.SPUtil.CountTableNum(self.ShowItemList) .. "  WaitingItemList.Length = " .. #self.WaitingItemList)
end

function s_CSM_IP_NormalItemGet:AnimInFinish()
  _SP.Logger.LogFormat("[NormalItemGet] AnimInFinish - ShowLen=%d, WaitingLen=%d", #self.ShowItemList, #self.WaitingItemList)
  self.bInAnim = false
  if #self.ShowItemList < self.MaxDisplayCount and #self.WaitingItemList > 0 then
    self:TryAddItem()
  elseif #self.ShowItemList < 2 * self.MaxDisplayCount and #self.WaitingItemList > 0 then
    self:TryAddItem()
  elseif #self.ShowItemList >= 2 * self.MaxDisplayCount or #self.WaitingItemList <= 0 then
    self.AniInWaitingTimer:Reset()
    self.AniOutWaitingTimer:Reset()
    self.AniOutWaitingTimer:Start(false, 2)
  end
end

function s_CSM_IP_NormalItemGet:AnimOutWaiting()
  self.bInAnim = true
  local Len = #self.ShowItemList
  self.OnAnimOutBegin_Event:ExecuteIfBind(Len)
  local OutTime = 0.5 * Len
  local MaxTime = 0.5 * self.MaxDisplayCount
  if OutTime > MaxTime then
    OutTime = MaxTime
  end
  self.AniOutPlayTimer:Start(false, OutTime)
end

function s_CSM_IP_NormalItemGet:AnimOutFinish()
  _SP.Logger.LogFormat("[NormalItemGet] AnimOutFinish ENTER - ShowLen=%d, WaitingLen=%d", #self.ShowItemList, #self.WaitingItemList)
  self.bInAnim = false
  local ViewModel = self.ParentSubModule:GetViewModel()
  self.ItemList_Lua = ViewModel and ViewModel:GetWidgetLuaObject("UMG_NormalItemGetList") or nil
  if self.ItemList_Lua then
    self.ItemList_Lua:OnAnimFinish()
  else
    _SP.Logger.LogWarn("[NormalItemGet] AnimOutFinish - UMG_NormalItemGetList lua object not found")
  end
  local curItemInfo = {}
  local curWidget = {}
  for i = 1, #self.ShowItemList do
    if i <= self.ParentSubModule.SubModuleConfig.MaxDisplayCount then
      curItemInfo = table.remove(self.ShowItemList, 1)
      curWidget = table.remove(self.DisplayWidgets, 1)
      local curUIPoolHandle = self.UIPoolHandleList[curItemInfo.NormalItemType]
      if curUIPoolHandle then
        curUIPoolHandle:Push(curWidget)
      else
        _SP.Logger.LogError("s_CSM_IP_NormalItemGet:AddItem UIPoolHandle is nil. ItemPath \239\188\154%s.", curItemInfo.NormalItemType)
      end
    end
  end
  if #self.ShowItemList > 0 then
    self.AniOutWaitingTimer:Start(false, 2)
  end
  if #self.WaitingItemList > 0 then
    self:TryAddItem()
  end
  self:_TryNotifyAllTipsFinished()
end

function s_CSM_IP_NormalItemGet:_TryNotifyAllTipsFinished()
  if not self.bHasActiveBatch or self.bAcceptingBatch or self.ExpansionLock or self.bInAnim then
    return
  end
  if #self.WaitingItemList > 0 or #self.ShowItemList > 0 then
    return
  end
  self.bHasActiveBatch = false
  self.OnAllTipsFinished:Broadcast()
end

function s_CSM_IP_NormalItemGet:BackToMainUI()
  self.bintick = true
  self.bInHUD = true
  if #self.WaitingItemList > 0 then
    self.ParentSubModule:GetViewModel():OpenWidget("UMG_NormalItemGetList")
    self:TryAddItem()
  end
end

function s_CSM_IP_NormalItemGet:LeaveMainUI()
  self.bInHUD = false
  self.bintick = false
end

function s_CSM_IP_NormalItemGet:OnInitializeNetworkData(waitingList)
end

function s_CSM_IP_NormalItemGet:OnActive()
end

function s_CSM_IP_NormalItemGet:OnClear(waitingList)
  local bShouldNotifyFinished = self.bHasActiveBatch
  for Index, Widget in ipairs(self.DisplayWidgets) do
    local ItemInfo = self.ShowItemList[Index]
    local UIPoolHandle = ItemInfo and self.UIPoolHandleList[ItemInfo.NormalItemType] or nil
    if UIPoolHandle then
      UIPoolHandle:Push(Widget)
    end
  end
  self.DisplayWidgets = {}
  self.WaitingItemList = {}
  self.ShowItemList = {}
  self.ExpansionLock = false
  self.bInAnim = false
  self.bAcceptingBatch = false
  if self.AniInWaitingTimer then
    self.AniInWaitingTimer:Reset()
  end
  if self.AniOutWaitingTimer then
    self.AniOutWaitingTimer:Reset()
  end
  if self.AniOutPlayTimer then
    self.AniOutPlayTimer:Reset()
  end
  self.bHasActiveBatch = false
  if bShouldNotifyFinished then
    self.OnAllTipsFinished:Broadcast()
  end
end

function s_CSM_IP_NormalItemGet:OnUIPoolCreatedFinished(UIPoolHandle, type)
  if not UIPoolHandle then
    return
  end
  self.UIPoolHandleList[type] = UIPoolHandle
  local poolCount = _SP.SPUtil.CountTableNum(self.UIPoolHandleList)
  local expectCount = self.UIPoolExpectCount or 0
  _SP.Logger.LogFormat("[NormalItemGet] OnUIPoolCreatedFinished - type=%s, poolCount=%d/%d", tostring(type), poolCount, expectCount)
  if poolCount == expectCount and self.waitingListHandle then
    self.waitingListHandle:OnWaitingOver()
    self.waitingListHandle = nil
  end
end

function s_CSM_IP_NormalItemGet:OnExpansionUIFinish(handleID)
  _SP.Logger.LogFormat("[NormalItemGet] OnExpansionUIFinish - handleID=%s, clear ExpansionLock, retry TryAddItem", tostring(handleID))
  self.ExpansionLock = false
  local ItemInfo = self.WaitingItemList[1]
  if not ItemInfo then
    self:_TryNotifyAllTipsFinished()
    return
  end
  local UIPoolHandle = self.UIPoolHandleList[ItemInfo.NormalItemType]
  if UIPoolHandle and 0 == UIPoolHandle:GetFreeNum() then
    _SP.Logger.LogWarn("[NormalItemGet] Expansion produced no free widget; wait for batch release or timed retry")
    self.bInAnim = true
    self.AniInWaitingTimer:Reset()
    if #self.ShowItemList > 0 then
      if not self.AniOutWaitingTimer:IsStart() and not self.AniOutPlayTimer:IsStart() then
        self.AniOutWaitingTimer:Start(false, 2)
      end
    else
      self.AniInWaitingTimer:Start(false, 1)
    end
    return
  end
  if not self.AniOutPlayTimer:IsStart() then
    self.bInAnim = false
  end
  self:TryAddItem()
  self:_TryNotifyAllTipsFinished()
end

return s_CSM_IP_NormalItemGet
