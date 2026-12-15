local c_UMG_CharacterBuff_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterBuff_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Ellipsis_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_BuffList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_SquareList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Ellipsis02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CharacterBuffSystem = self.ParentSubModule.SubSystems.CharacterBuff
  self.CharacterBuffSystem.OnEventBuffChanged:Bind(self, self.OnShowBuff)
  self.BuffList = {}
  self.LastBuffNum = 0
  self.LastBuffData = {}
  self.IsResetList = true
  self.IsFinishInit = true
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.BuffColorMap = {
    [1] = "B2F47F",
    [2] = "B3443C",
    [3] = "FFE089",
    [4] = "61EAFF"
  }
  self.BuffIconHandle = {}
  self.BuffIcon = {}
  self.BuffEntryBindList = {}
  self.BuffEntryBindList[#self.BuffEntryBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_SquareList.BP_OnItemRemoveEnd, self, self.UniFallView_SquareList_OnRemoveEntry)
  self.BuffEntryBindList[#self.BuffEntryBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_BuffList.BP_OnItemRemoveEnd, self, self.UniFallView_BuffList_OnRemoveEntry)
  _SP.Logger.Log("c_UMG_CharacterBuff_V2 OnInitialize")
end

function c_UMG_CharacterBuff_V2:OnUnInitialize()
  self.CharacterBuffSystem.OnEventBuffChanged:UnBind()
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
  end
  for _, v in pairs(self.BuffEntryBindList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BuffEntryBindList = {}
  for _, v in pairs(self.BuffIconHandle) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.BuffIconHandle = {}
  self.BuffIcon = {}
  _SP.Logger.Log("c_UMG_CharacterBuff_V2 OnUnInitialize")
end

function c_UMG_CharacterBuff_V2:OnShow()
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local IsFight = CurrentWorldState == UE.EWorldState.EWS_Fight
  self:ResetData()
  self:SetWidgetLuaBindingValue("UniFallView_BuffList_Visibility", IsFight and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UniFallView_SquareList_Visibility", IsFight and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterBuff_V2:OnHidden()
end

function c_UMG_CharacterBuff_V2:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS, fromState.EWS)
end

function c_UMG_CharacterBuff_V2:ShowByWorldState(CurWorldState, OldWorldState)
  if OldWorldState == UE.EWorldState.EWS_Fight then
    self:ResetData()
    self:SetWidgetLuaBindingValue("UniFallView_BuffList_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UniFallView_SquareList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.Logger.Log("c_UMG_CharacterBuff_V2:ShowByWorldState OldWorldState == UE.EWorldState.EWS_Fight")
  elseif CurWorldState == UE.EWorldState.EWS_Fight then
    self:ResetData()
    self:SetWidgetLuaBindingValue("UniFallView_BuffList_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UniFallView_SquareList_Visibility", UE.ESlateVisibility.Collapsed)
    _SP.Logger.Log("c_UMG_CharacterBuff_V2:ShowByWorldState CurWorldState == UE.EWorldState.EWS_Fight")
  end
end

function c_UMG_CharacterBuff_V2:ResetData()
  self.IsResetList = true
  self.IsFinishInit = true
  self.LastBuffData = {}
  self.RemovedBuffIDList = {}
  self.BuffList = {}
end

function c_UMG_CharacterBuff_V2:GetBuffListWidget()
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local IsFight = CurrentWorldState == UE.EWorldState.EWS_Fight
  if IsFight then
    return self.WidgetBP.UniFallView_BuffList, "Image_Ellipsis_Visibility"
  else
    return self.WidgetBP.UniFallView_SquareList, "Image_Ellipsis02_Visibility"
  end
end

function c_UMG_CharacterBuff_V2:RebuildBuffList(InBuffList)
  local NewBuffList = {}
  local LastBuffDataMap = self.LastBuffData or {}
  local NewBuffDataMap = {}
  local RemovedBuffIDMap = {}
  local LuaIndex = 0
  for Index, BuffData in ipairs(InBuffList) do
    local BuffUID = BuffData.OutsideBuffData and BuffData.OutsideBuffData.ID or BuffData.BuffEffectID
    local BuffID = BuffData.BuffEffectID
    if BuffID and 0 ~= BuffID then
      local BuffExpireTime = 0
      if BuffData.OutsideBuffData == nil then
        BuffExpireTime = BuffData.LifeExpireTime
      elseif -1 ~= BuffData.LifeTime then
        BuffExpireTime = self.CharacterBuffSystem.BuffLeftTime[BuffID] or 0
      else
        BuffExpireTime = BuffData.LifeTime
      end
      local BuffLifeTime = BuffData.LifeTime
      local BuffPercent = 0 ~= BuffLifeTime and BuffExpireTime / BuffLifeTime or 0
      local LastBuffData = LastBuffDataMap[BuffUID]
      local BuffInfo = {
        BuffID = BuffID,
        BuffLevel = BuffData.BuffGrade,
        BuffPercent = BuffPercent,
        LastBuffLevel = LastBuffData and LastBuffData.BuffLevel or -1,
        LastBuffPercent = LastBuffData and LastBuffData.BuffPercent or 0,
        IsNewBuff = nil == LastBuffData
      }
      LuaIndex = LuaIndex + 1
      NewBuffList[LuaIndex] = BuffInfo
      NewBuffDataMap[BuffUID] = {
        BuffLevel = BuffInfo.BuffLevel,
        BuffPercent = BuffInfo.BuffPercent,
        Index = LuaIndex
      }
    end
  end
  for BuffUID, LastBuffData in pairs(LastBuffDataMap) do
    if not NewBuffDataMap[BuffUID] then
      RemovedBuffIDMap[LastBuffData.Index] = BuffUID
    end
  end
  self.LastBuffData = NewBuffDataMap
  self.RemovedBuffIDList = RemovedBuffIDMap
  return NewBuffList
end

function c_UMG_CharacterBuff_V2:OnShowBuff(BuffList)
  if self.IsFinishInit == false then
    return
  end
  local InBuffList = self:RebuildBuffList(BuffList)
  local NewBuffNum = #InBuffList
  local OldBuffNum = #self.BuffList
  self.LastBuffNum = NewBuffNum
  local ListWidget, Ellipsis = self:GetBuffListWidget()
  local WidgetNum = ListWidget:GetEntryListNum()
  if NewBuffNum ~= OldBuffNum or WidgetNum ~= NewBuffNum or self.IsResetList then
    self.IsResetList = false
    self.IsFinishInit = false
    self.BuffList = InBuffList
    _SP.Logger.Log("c_UMG_CharacterBuff_V2:OnShowBuff NewBuffNum:" .. NewBuffNum .. " OldBuffNum:" .. OldBuffNum)
    local RemoveNum = _SP.CountOfTableValue(self.RemovedBuffIDList)
    if RemoveNum > 0 then
      for Index, _ in pairs(self.RemovedBuffIDList) do
        ListWidget:RemoveItemByAnim(Index - 1, "Common_Out", 0.25, 0)
      end
    else
      ListWidget:BP_ResetItems(NewBuffNum)
    end
    if 0 == NewBuffNum then
      self:UpdateListInitFinished(ListWidget, Ellipsis)
      self.LastBuffData = {}
    end
  else
    for Index = 1, NewBuffNum do
      self:UpdateBuffChildData(Index, InBuffList[Index])
    end
    self.BuffList = InBuffList
  end
end

function c_UMG_CharacterBuff_V2:BindEvent_UniFallView_BuffList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:BindEvent_UniFallView_BuffList_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:BindEvent_UniFallView_BuffList_BP_OnEntryInitialized EntryController is nil")
    return
  end
  self:InitBuffListEntry(Index, EntryController, Widget)
end

function c_UMG_CharacterBuff_V2:BindEvent_UniFallView_BuffList_BP_OnListInitFinished()
  self:UpdateListInitFinished(self.WidgetBP.UniFallView_BuffList, "Image_Ellipsis_Visibility")
end

function c_UMG_CharacterBuff_V2:BindEvent_UniFallView_SquareList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:BindEvent_UniFallView_SquareList_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:BindEvent_UniFallView_SquareList_BP_OnEntryInitialized EntryController is nil")
    return
  end
  self:InitBuffListEntry(Index, EntryController, Widget)
end

function c_UMG_CharacterBuff_V2:BindEvent_UniFallView_SquareList_BP_OnListInitFinished()
  self:UpdateListInitFinished(self.WidgetBP.UniFallView_SquareList, "Image_Ellipsis02_Visibility")
end

function c_UMG_CharacterBuff_V2:InitBuffListEntry(Index, EntryController, Widget)
  EntryController:InitWidget()
  local LuaIndex = Index + 1
  local BuffData = self.BuffList[LuaIndex]
  if BuffData then
    local BuffConfig = self.CharacterBuffSystem:GetBuffInfo(BuffData.BuffID)
    if not BuffConfig then
      _SP.Logger.Log("c_UMG_CharacterBuff_V2:InitBuffListEntry BuffConfig is nil, BuffID:" .. BuffData.BuffID)
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local Icon = self:GetLoadBuffIcon(BuffData.BuffID, BuffConfig.IconPath)
    EntryController:UpdateBuffChildData(BuffData, Icon, true)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:InitBuffListEntry ElementData is nil")
  end
end

function c_UMG_CharacterBuff_V2:UpdateListInitFinished(ListWidget, VMName)
  local ListShowNum = ListWidget:GetItemNumWithoutScroll() or 0
  local ExtraNum = self.LastBuffNum - ListShowNum
  local Visibility = ExtraNum > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue(VMName, Visibility)
  self.IsFinishInit = true
end

function c_UMG_CharacterBuff_V2:UpdateBuffChildData(LuaIndex, NewBuffData)
  local Widget = self:GetBuffListWidget():GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if EntryController then
      local OldBuffData = self.BuffList[LuaIndex]
      local IsSameBuff = OldBuffData and OldBuffData.BuffID == NewBuffData.BuffID
      local Icon
      if not IsSameBuff then
        local BuffConfig = self.CharacterBuffSystem:GetBuffInfo(NewBuffData.BuffID)
        if BuffConfig then
          Icon = self:GetLoadBuffIcon(NewBuffData.BuffID, BuffConfig.IconPath)
        else
          _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:UpdateBuffWidget BuffConfig is nil, BuffID:" .. NewBuffData.BuffID)
        end
      end
      EntryController:UpdateBuffChildData(NewBuffData, Icon, not IsSameBuff)
    else
      _SP.Logger.LogWarn("c_UMG_CharacterBuff_V2:UpdateBuffWidget EntryController is nil")
    end
  end
end

function c_UMG_CharacterBuff_V2:UniFallView_SquareList_OnRemoveEntry()
  if self.LastBuffNum > 0 then
    self.IsFinishInit = false
  end
  self.WidgetBP.UniFallView_SquareList:BP_ResetItems(self.LastBuffNum)
end

function c_UMG_CharacterBuff_V2:UniFallView_BuffList_OnRemoveEntry()
  if self.LastBuffNum > 0 then
    self.IsFinishInit = false
  end
  self.WidgetBP.UniFallView_BuffList:BP_ResetItems(self.LastBuffNum)
end

function c_UMG_CharacterBuff_V2:GetLoadBuffIcon(BuffID, BuffIconPath)
  if not BuffIconPath then
    _SP.Logger.Log("c_UMG_Common_MonsterBossHealthWidget_V2:GetLoadBuffIcon BuffIconPath is nil, BuffID: " .. BuffID)
    return
  end
  local _BuffIcon = self.BuffIcon[BuffID]
  local Handle
  if not _BuffIcon then
    Handle, _BuffIcon = _SP.UIManager.UIItemBPManager:SyncLoadAsset(self.ControllerID, BuffIconPath)
    self.BuffIcon[BuffID] = _BuffIcon
    self.BuffIconHandle[#self.BuffIconHandle + 1] = Handle
    self.WidgetBP.TextureRefs:Add(_BuffIcon)
  end
  return _BuffIcon
end

function c_UMG_CharacterBuff_V2:Linear2Area(x)
  if x <= 0 then
    return 0
  end
  if x >= 1 then
    return 1
  end
  local term1 = (x - 0.5) * math.sqrt(x - x * x)
  local term2 = math.asin(2 * x - 1) / 4
  local term3 = math.pi / 8
  local total = term1 + term2 + term3
  return total / 0.8
end

function c_UMG_CharacterBuff_V2:ProgressBar_Repercent(area)
  local tolerance = 1.0E-5
  local left, right = 0.0, 1
  local max_iterations = 10
  local mid = 0.5
  for _ = 1, max_iterations do
    mid = (left + right) / 2
    local current_area = self:Linear2Area(mid)
    if tolerance > math.abs(current_area - area) then
      return mid
    elseif area > current_area then
      left = mid
    else
      right = mid
    end
  end
  return mid
end

return c_UMG_CharacterBuff_V2
